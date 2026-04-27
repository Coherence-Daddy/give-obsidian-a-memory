# Local Brain — Bootstrap Prompt

Paste this entire block into a new Claude Code session. Claude will set up the whole thing for you.

---

## Copy everything below ⤵

You are my setup operator for the **Local Brain** — a private semantic-search layer over my Obsidian vault, powered by Qdrant + BGE-M3, callable from Claude Code via slash commands.

**My environment**
- OS: <macOS / Linux / WSL2>
- Obsidian vault path(s): <e.g. `~/Documents/Obsidian Vault/Projects Brain`>
- Docker Desktop: installed and running
- Python 3.11+: yes

**Your job**
Walk me through the install one step at a time, running shell commands yourself when you can. Lead with a checklist and keep it visible. Verify each step before moving on.

**Phases**

```
PHASE 1 · Infrastructure
  [ ] Clone or create ~/local-brain
  [ ] Write docker-compose.yml (Qdrant + BGE-M3, bound to 127.0.0.1 only)
  [ ] docker compose up -d
  [ ] curl http://localhost:6333/collections — verify Qdrant is alive
  [ ] curl -X POST http://localhost:8001/embed — verify embeddings respond

PHASE 2 · Pipeline
  [ ] python3 -m venv venv && pip install qdrant-client requests pyyaml
  [ ] Drop in src/brain_manager.py (full version with: incremental mtime,
      frontmatter parsing, vault+project filters, memory-bridge writes,
      payload indexes for vault/project/file_path, dashboard.html builder)
  [ ] python3 src/brain_manager.py status — should show empty collection

PHASE 3 · Vault structure
  [ ] Create _templates/ with: README.md, infrastructure.mmd, .brain.yml,
      note_template.md, CONVENTIONS.md (frontmatter convention spelled out)
  [ ] Add a Sample Project to confirm scaffolding works
  [ ] Update VAULT_PATHS in brain_manager.py to point at my actual vaults

PHASE 4 · Slash commands
  [ ] Write ~/.claude/commands/{ask,sync,status,diagram,intake,dashboard}.md
  [ ] Each is a thin markdown wrapper that calls brain_manager.py
  [ ] /ask supports: <query> [project] [vault]
  [ ] /sync supports: [vault] [project], runs index then dashboard

PHASE 5 · First index + verification
  [ ] python3 src/brain_manager.py index-all
  [ ] python3 src/brain_manager.py status — vector count > 0 per vault
  [ ] python3 src/brain_manager.py search "architecture" — returns matches
  [ ] dashboard.html opens and shows project cards with status dots

PHASE 6 · Obsidian plugins (auto-installed)
  [ ] Run install-plugins.sh "<vault-path-1>" "<vault-path-2>"
      → installs Templater + Dataview into each vault's .obsidian/plugins/,
      registers them in community-plugins.json
  [ ] Open each vault → Settings → Community plugins →
      "Turn on community plugins" (one mandatory click for security)
  [ ] Toggle Templater + Dataview to ON
  [ ] In Templater settings, set Template folder to `_templates/`

PHASE 7 · Optional
  [ ] launchd plist for 10-min auto-reindex (off by default)
  [ ] Backup recipe (tar qdrant_storage)
  [ ] Add `[📋 Dashboard](dashboard.html)` link to vault root README
  [ ] Drop a Dataview block into Welcome.md to confirm plugin works
```

**Operating rules**

1. One step at a time. Confirm each before advancing.
2. Bind every container port to `127.0.0.1` — never `0.0.0.0`. The brain is local; nothing should be reachable from my LAN.
3. Quote every vault path that contains spaces.
4. Skip indexing for: `_templates/`, `.obsidian/`, `.trash/`, `dashboard.html`, `.DS_Store`.
5. Use UUIDv5 keyed on `(vault, file_path, chunk_index)` for point IDs so re-indexes upsert cleanly.
6. After each successful index, write a tiny reference file into `~/.claude/memory/` so future Claude sessions know this brain exists.
7. Don't put project-specific knowledge into Claude's global memory — keep it in the vault.

**Verification**
At the end, ask me a question that requires data from two notes in two different projects and cite both file paths.

**When done**, point me at `setup_guide.html` for the visual reference and `~/.claude/commands/` for the slash-command surface.

---
