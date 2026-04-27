#!/usr/bin/env python3
"""
Local Brain MCP server.

Exposes 3 tools that any MCP-aware Claude client can call without slash commands:
  - brain_search(query, vault?, project?, limit?)
  - brain_status()
  - brain_list_projects(vault?)

Wraps brain_manager.py — same Qdrant collection, same embedding model.
"""
from __future__ import annotations

import json
import sys
from pathlib import Path
from typing import Optional

from mcp.server.fastmcp import FastMCP

_HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(_HERE))

import brain_manager as bm  # noqa: E402

mcp = FastMCP("local-brain")
_manager = bm.BrainManager()


@mcp.tool()
def brain_search(
    query: str,
    vault: Optional[str] = None,
    project: Optional[str] = None,
    limit: int = 8,
) -> str:
    """Semantic search across the local Obsidian brain (BGE-M3 + Qdrant).

    Args:
        query: Natural-language question or keywords.
        vault: Optional filter — "projects" or "personal". Omit for both.
        project: Optional project-name filter (e.g. "Ollama Engine").
        limit: Max results (default 8, hard cap 25).

    Returns:
        JSON list of hits: {file_path, vault, project, type, preview, source_path?}.
    """
    limit = max(1, min(25, int(limit)))
    payloads = _manager.search(query, project=project, vault=vault, top_k=limit)
    out = []
    for pl in payloads:
        out.append({
            "file_path": pl.get("file_path"),
            "vault": pl.get("vault"),
            "project": pl.get("project"),
            "type": pl.get("type"),
            "tags": pl.get("tags"),
            "preview": (pl.get("content") or pl.get("text") or "")[:400],
            "source_path": pl.get("source_path"),
            "embed_model": pl.get("embed_model"),
        })
    return json.dumps(out, indent=2)


@mcp.tool()
def brain_status() -> str:
    """Health and inventory of the local brain (Qdrant + embedder)."""
    return json.dumps(_manager.status(), indent=2)


@mcp.tool()
def brain_list_projects(vault: Optional[str] = None) -> str:
    """List indexed projects with chunk counts.

    Args:
        vault: Optional "projects" or "personal" filter.
    """
    from qdrant_client import QdrantClient
    c = QdrantClient("localhost", port=6333)
    pts, _ = c.scroll("local_brain", limit=10000, with_payload=True)
    counts: dict[tuple[str, str], int] = {}
    for p in pts:
        pl = p.payload or {}
        v = pl.get("vault") or "?"
        if vault and v != vault:
            continue
        proj = pl.get("project") or "(unfiled)"
        counts[(v, proj)] = counts.get((v, proj), 0) + 1
    out = [
        {"vault": v, "project": proj, "chunks": n}
        for (v, proj), n in sorted(counts.items())
    ]
    return json.dumps(out, indent=2)


if __name__ == "__main__":
    mcp.run()
