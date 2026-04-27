"""Local Brain — Obsidian → BGE-M3 → Qdrant pipeline.

Commands (run via `python brain_manager.py <cmd> ...`):
  index <vault> [project]     Index a vault (incremental by mtime)
  index-all                   Index every configured vault
  search <query> [project] [vault]
  scaffold <vault> <project>  Create a new project from _templates
  dashboard                   (Re)build dashboard.html at the projects root
  diagram <project>           Print the project's infrastructure.md
  status                      Health + vector count + per-project breakdown
  watch [interval_sec]        Re-index changed files in a loop
"""

import os
import re
import sys
import json
import time
import glob
import hashlib
import uuid
from datetime import datetime
from typing import List, Dict, Any, Optional, Tuple

import requests
import yaml
from qdrant_client import QdrantClient
from qdrant_client.http.models import (
    PointStruct, VectorParams, Distance,
    Filter, FieldCondition, MatchValue,
)

# ---------------------------------------------------------------------------
# Configuration
# ---------------------------------------------------------------------------
VAULT_PATHS = {
    "projects": "/Users/exe/Documents/Obsidian Vault/Projects Brain",
    "personal": "/Users/exe/Documents/Obsidian Vault/Personal Vault/Personal Vault",
}
QDRANT_URL = "http://localhost:6333"
EMBEDDING_URL = "http://localhost:8001/embed"
COLLECTION_NAME = "local_brain"
EMBED_MODEL = "BAAI/bge-m3"
VECTOR_DIM = 1024
STATE_FILE = "/Users/exe/local-brain/.brain_state.json"  # mtime cache
EXCLUDED_DIRS = ("/_templates/", "/.obsidian/", "/.trash/", "/node_modules/")
EXCLUDED_NAMES = ("dashboard.html", ".DS_Store")

CLAUDE_MEMORY_DIR = os.path.expanduser("~/.claude/memory")
CLAUDE_MEMORY_INDEX = os.path.join(CLAUDE_MEMORY_DIR, "MEMORY.md")


# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------
def _load_state() -> Dict[str, float]:
    if os.path.exists(STATE_FILE):
        try:
            with open(STATE_FILE) as f:
                return json.load(f)
        except Exception:
            return {}
    return {}


def _save_state(state: Dict[str, float]) -> None:
    os.makedirs(os.path.dirname(STATE_FILE), exist_ok=True)
    with open(STATE_FILE, "w") as f:
        json.dump(state, f, indent=2)


def _parse_frontmatter(text: str) -> Tuple[Dict[str, Any], str]:
    """Return (frontmatter dict, body) — empty dict if none."""
    if not text.startswith("---"):
        return {}, text
    end = text.find("\n---", 3)
    if end == -1:
        return {}, text
    raw = text[3:end].strip()
    body = text[end + 4:].lstrip("\n")
    try:
        fm = yaml.safe_load(raw) or {}
        if not isinstance(fm, dict):
            return {}, text
        return fm, body
    except yaml.YAMLError:
        return {}, text


def _is_excluded(path: str) -> bool:
    if any(d in path for d in EXCLUDED_DIRS):
        return True
    if os.path.basename(path) in EXCLUDED_NAMES:
        return True
    return False


# ---------------------------------------------------------------------------
# BrainManager
# ---------------------------------------------------------------------------
class BrainManager:
    def __init__(self):
        self.client = QdrantClient(url=QDRANT_URL)
        self._ensure_collection()

    def _ensure_collection(self):
        existing = {c.name for c in self.client.get_collections().collections}
        if COLLECTION_NAME not in existing:
            print(f"Creating collection {COLLECTION_NAME} (dim={VECTOR_DIM}, model={EMBED_MODEL})...")
            self.client.create_collection(
                collection_name=COLLECTION_NAME,
                vectors_config=VectorParams(size=VECTOR_DIM, distance=Distance.COSINE),
            )
        # Stamp model metadata so future-you knows what produced these vectors.
        try:
            self.client.update_collection(
                collection_name=COLLECTION_NAME,
                # qdrant-py exposes metadata via params; just tag via a payload index instead
            )
        except Exception:
            pass
        # Ensure payload indexes for fast filtering.
        for field in ("vault", "project", "file_path"):
            try:
                self.client.create_payload_index(
                    collection_name=COLLECTION_NAME,
                    field_name=field,
                    field_schema="keyword",
                )
            except Exception:
                pass

    # ---------------- embedding ----------------
    def get_embedding(self, text: str) -> List[float]:
        r = requests.post(EMBEDDING_URL, json={"texts": [text]}, timeout=60)
        r.raise_for_status()
        data = r.json()
        if "dense_embeddings" in data and data["dense_embeddings"]:
            return data["dense_embeddings"][0]
        if isinstance(data, list) and data:
            return data[0]
        if isinstance(data, dict) and "embeddings" in data:
            return data["embeddings"][0]
        raise ValueError(f"Unexpected embedding API response: {data}")

    def chunk_text(self, text: str, chunk_size: int = 500) -> List[str]:
        chunks: List[str] = []
        cur = ""
        for line in text.splitlines():
            if len(cur) + len(line) < chunk_size:
                cur += line + "\n"
            else:
                if cur.strip():
                    chunks.append(cur.strip())
                cur = line + "\n"
        if cur.strip():
            chunks.append(cur.strip())
        return chunks

    # ---------------- indexing ----------------
    def index_vault(self, vault_key: str = "projects",
                    project_filter: Optional[str] = None,
                    force: bool = False) -> Dict[str, int]:
        base = VAULT_PATHS.get(vault_key)
        if not base or not os.path.isdir(base):
            print(f"Vault '{vault_key}' not found on disk: {base}")
            return {"files_seen": 0, "files_indexed": 0, "chunks": 0}

        scope = os.path.join(base, project_filter) if project_filter else base
        # All content is .md now (mermaid lives in fenced blocks inside .md).
        # We still pick up legacy .mmd files if any exist.
        files = (
            glob.glob(os.path.join(scope, "**/*.md"), recursive=True)
            + glob.glob(os.path.join(scope, "**/*.mmd"), recursive=True)
        )
        files = [f for f in files if not _is_excluded(f)]

        state = _load_state()
        indexed = 0
        chunk_total = 0

        for fp in files:
            mtime = os.path.getmtime(fp)
            key = f"{vault_key}::{fp}"
            if not force and state.get(key) == mtime:
                continue
            try:
                with open(fp, "r", encoding="utf-8") as f:
                    raw = f.read()
            except Exception as e:
                print(f"  skip {fp}: {e}")
                continue

            fm, body = _parse_frontmatter(raw)
            content_hash = hashlib.md5(raw.encode()).hexdigest()
            project = self._infer_project(fp, base)

            # Remove old chunks for this file before re-upserting.
            try:
                self.client.delete(
                    collection_name=COLLECTION_NAME,
                    points_selector=Filter(
                        must=[FieldCondition(key="file_path", match=MatchValue(value=fp))]
                    ),
                )
            except Exception:
                pass

            chunks = self.chunk_text(body if body.strip() else raw)
            for i, chunk in enumerate(chunks):
                if not chunk.strip():
                    continue
                vector = self.get_embedding(chunk)
                payload = {
                    "file_path": fp,
                    "chunk_index": i,
                    "content": chunk,
                    "vault": vault_key,
                    "project": project,
                    "tags": fm.get("tags", []) if isinstance(fm.get("tags"), list) else [],
                    "type": fm.get("type", "note"),
                    "frontmatter": fm,
                    "updated_at": datetime.fromtimestamp(mtime).isoformat(),
                    "indexed_at": datetime.now().isoformat(),
                    "hash": content_hash,
                    "embed_model": EMBED_MODEL,
                }
                point_id = str(uuid.uuid5(uuid.NAMESPACE_DNS, f"{vault_key}_{fp}_{i}"))
                self.client.upsert(
                    collection_name=COLLECTION_NAME,
                    points=[PointStruct(id=point_id, vector=vector, payload=payload)],
                )
                chunk_total += 1
            state[key] = mtime
            indexed += 1
            print(f"  [{vault_key}/{project}] {os.path.basename(fp)} ({len(chunks)} chunks)")

        _save_state(state)
        self._write_memory_reference(vault_key, base)
        print(f"Vault '{vault_key}': {indexed}/{len(files)} files re-embedded, {chunk_total} chunks.")
        return {"files_seen": len(files), "files_indexed": indexed, "chunks": chunk_total}

    # Container folders that group projects rather than being projects themselves.
    # When a file lives at <container>/<project>/..., we treat <project> as the project name.
    _CONTAINER_FOLDERS = {"Projects", "Tools", "_Claude_Ollama_Human"}

    def _infer_project(self, fp: str, base: str) -> str:
        rel = os.path.relpath(fp, base)
        parts = rel.split(os.sep)
        if len(parts) <= 1:
            return "_root"
        first = parts[0]
        # If the first segment is a known container, descend one level for the project.
        if first in self._CONTAINER_FOLDERS and len(parts) >= 3:
            return parts[1]
        # File directly inside a container (e.g. Projects/Home.md) has no project of its own.
        if first in self._CONTAINER_FOLDERS:
            return f"_{first.lower()}"
        return first

    # ---------------- search ----------------
    def search(self, query: str, project: Optional[str] = None,
               vault: Optional[str] = None, top_k: int = 5) -> List[Dict[str, Any]]:
        vec = self.get_embedding(query)
        must: List[Any] = []
        if project:
            must.append(FieldCondition(key="project", match=MatchValue(value=project)))
        if vault:
            must.append(FieldCondition(key="vault", match=MatchValue(value=vault)))
        flt = Filter(must=must) if must else None
        res = self.client.query_points(
            collection_name=COLLECTION_NAME,
            query=vec, limit=top_k, query_filter=flt,
        ).points
        return [r.payload for r in res]

    # ---------------- scaffolding ----------------
    def scaffold_project(self, vault_key: str, project_name: str) -> str:
        base = VAULT_PATHS[vault_key]
        target = os.path.join(base, project_name)
        templates = os.path.join(VAULT_PATHS["projects"], "_templates")
        os.makedirs(target, exist_ok=True)
        for name in ("infrastructure.md", "README.md", ".brain.yml"):
            src = os.path.join(templates, name)
            dst = os.path.join(target, name)
            if os.path.exists(src) and not os.path.exists(dst):
                with open(src) as f:
                    data = f.read()
                with open(dst, "w") as f:
                    f.write(data)
        return target

    # ---------------- dashboard ----------------
    def build_html_dashboard(self) -> str:
        out = [
            "<!DOCTYPE html><html><head><meta charset='utf-8'><title>Projects Dashboard</title>",
            "<style>",
            "body{font-family:-apple-system,sans-serif;background:#0e1116;color:#e6edf3;padding:24px;}",
            ".card{background:#161b22;border:1px solid #30363d;border-radius:8px;padding:16px;margin-bottom:12px;}",
            ".dot{display:inline-block;width:10px;height:10px;border-radius:50%;margin-right:6px;}",
            ".green{background:#2ea043;}.blue{background:#1f6feb;}",
            ".red{background:#f85149;animation:pulse 1.2s infinite;}",
            "@keyframes pulse{0%{opacity:1;}50%{opacity:0.4;}100%{opacity:1;}}",
            "h2{margin:0 0 8px 0;font-size:18px;}ul{margin:6px 0 0 18px;padding:0;}",
            "a{color:#58a6ff;text-decoration:none;}",
            ".vault-tag{color:#8b949e;font-size:11px;margin-left:6px;}",
            "</style></head><body>",
            "<h1>📋 Projects Dashboard</h1>",
        ]
        for vault_key, base in VAULT_PATHS.items():
            if not os.path.isdir(base):
                continue
            for project in sorted(os.listdir(base)):
                pdir = os.path.join(base, project)
                if not os.path.isdir(pdir) or project.startswith((".", "_")):
                    continue
                todo_file = os.path.join(pdir, "notes", "todo.md")
                if not os.path.exists(todo_file):
                    todo_file = os.path.join(pdir, "todo.md")
                todos, suggestions, priorities = [], [], []
                if os.path.exists(todo_file):
                    with open(todo_file) as f:
                        for line in f:
                            m = re.match(r"\s*-\s*\[ \]\s*(.+)", line)
                            if not m:
                                continue
                            text = m.group(1).strip()
                            if text.startswith("(!)") or "#priority" in text:
                                priorities.append(text)
                            elif text.startswith("(suggestion)"):
                                suggestions.append(text)
                            else:
                                todos.append(text)
                dots = ""
                if todos:
                    dots += "<span class='dot green'></span>"
                if suggestions:
                    dots += "<span class='dot blue'></span>"
                if priorities:
                    dots += "<span class='dot red'></span>"
                vault_root = base.rstrip("/").split("/")[-1]
                href = f"obsidian://open?vault={vault_root}&file={project}/README"
                out.append(f"<div class='card'><h2>{dots}<a href='{href}'>{project}</a> <span class='vault-tag'>[{vault_key}]</span></h2>")
                if priorities:
                    out.append("<strong>🔴 Priority</strong><ul>" + "".join(f"<li>{t}</li>" for t in priorities) + "</ul>")
                if todos:
                    out.append("<strong>🟢 Todos</strong><ul>" + "".join(f"<li>{t}</li>" for t in todos) + "</ul>")
                if suggestions:
                    out.append("<strong>🔵 Suggestions</strong><ul>" + "".join(f"<li>{t}</li>" for t in suggestions) + "</ul>")
                if not (priorities or todos or suggestions):
                    out.append("<small style='color:#8b949e'>No pending items.</small>")
                out.append("</div>")
        out.append(f"<p style='color:#8b949e;font-size:12px'>Generated {datetime.now().isoformat(timespec='seconds')}</p>")
        out.append("</body></html>")
        path = os.path.join(VAULT_PATHS["projects"], "dashboard.html")
        with open(path, "w") as f:
            f.write("\n".join(out))
        return path

    # ---------------- diagram ----------------
    def get_diagram(self, project: str) -> Optional[str]:
        for base in VAULT_PATHS.values():
            p = os.path.join(base, project, "infrastructure.md")
            if os.path.exists(p):
                return p
        return None

    # ---------------- status ----------------
    def status(self) -> Dict[str, Any]:
        info: Dict[str, Any] = {"collection": COLLECTION_NAME, "model": EMBED_MODEL}
        try:
            col = self.client.get_collection(COLLECTION_NAME)
            info["vectors_total"] = col.points_count
        except Exception as e:
            info["error"] = str(e)
            return info
        per_vault: Dict[str, int] = {}
        for v in VAULT_PATHS:
            cnt = self.client.count(
                collection_name=COLLECTION_NAME,
                count_filter=Filter(must=[FieldCondition(key="vault", match=MatchValue(value=v))]),
            ).count
            per_vault[v] = cnt
        info["per_vault"] = per_vault
        info["state_file"] = STATE_FILE
        info["state_files_tracked"] = len(_load_state())
        return info

    # ---------------- memory bridge ----------------
    def _write_memory_reference(self, vault_key: str, base_path: str) -> None:
        """Drop a small reference into Claude's memory index pointing at this vault."""
        try:
            os.makedirs(CLAUDE_MEMORY_DIR, exist_ok=True)
            ref_path = os.path.join(CLAUDE_MEMORY_DIR, f"reference_local_brain_{vault_key}.md")
            with open(ref_path, "w") as f:
                f.write(
                    f"# Reference: Local Brain — {vault_key}\n\n"
                    f"Vault path: `{base_path}`\n"
                    f"Indexed by `brain_manager.py` into Qdrant collection `{COLLECTION_NAME}` "
                    f"(model `{EMBED_MODEL}`).\n\n"
                    f"Query with `/ask <query> [--project <name>] [--vault {vault_key}]`.\n"
                )
            # Append index line if not present.
            line = f"- [reference] Local Brain — {vault_key} → reference_local_brain_{vault_key}.md\n"
            if os.path.exists(CLAUDE_MEMORY_INDEX):
                with open(CLAUDE_MEMORY_INDEX) as f:
                    existing = f.read()
                if line.strip() not in existing:
                    with open(CLAUDE_MEMORY_INDEX, "a") as f:
                        f.write(line)
            else:
                with open(CLAUDE_MEMORY_INDEX, "w") as f:
                    f.write("# MEMORY Index\n\n" + line)
        except Exception as e:
            print(f"  (memory bridge skipped: {e})")


# ---------------------------------------------------------------------------
# CLI
# ---------------------------------------------------------------------------
def _main():
    if len(sys.argv) < 2:
        print(__doc__)
        return
    mgr = BrainManager()
    cmd = sys.argv[1]

    if cmd == "index":
        vault = sys.argv[2] if len(sys.argv) > 2 else "projects"
        proj = sys.argv[3] if len(sys.argv) > 3 else None
        force = "--force" in sys.argv
        mgr.index_vault(vault, proj, force=force)
        mgr.build_html_dashboard()

    elif cmd == "index-all":
        force = "--force" in sys.argv
        for v in VAULT_PATHS:
            mgr.index_vault(v, force=force)
        mgr.build_html_dashboard()

    elif cmd == "search":
        query = sys.argv[2] if len(sys.argv) > 2 else ""
        proj = sys.argv[3] if len(sys.argv) > 3 else None
        vault = sys.argv[4] if len(sys.argv) > 4 else None
        print(json.dumps(mgr.search(query, project=proj, vault=vault)))

    elif cmd == "scaffold":
        vault = sys.argv[2]; name = sys.argv[3]
        print(mgr.scaffold_project(vault, name))

    elif cmd == "dashboard":
        print(mgr.build_html_dashboard())

    elif cmd == "diagram":
        project = sys.argv[2]
        p = mgr.get_diagram(project)
        if p:
            print(p)
            with open(p) as f:
                print(f.read())
        else:
            print(f"No infrastructure.md for project '{project}'")

    elif cmd == "status":
        print(json.dumps(mgr.status(), indent=2))

    elif cmd == "watch":
        interval = int(sys.argv[2]) if len(sys.argv) > 2 else 600
        print(f"Watching every {interval}s (Ctrl-C to stop)...")
        while True:
            for v in VAULT_PATHS:
                mgr.index_vault(v)
            mgr.build_html_dashboard()
            time.sleep(interval)
    else:
        print(__doc__)


if __name__ == "__main__":
    _main()
