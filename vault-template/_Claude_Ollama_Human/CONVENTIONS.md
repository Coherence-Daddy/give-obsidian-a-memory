# Vault Conventions

This file is reference for humans and Claude. **Not indexed** (lives under `_templates/`).

## Project layout
```
<project-name>/
  README.md            # overview (frontmatter: type=readme)
  Dashboard.md         # per-project dashboard (Obsidian-rendered)
  infrastructure.md    # mermaid diagram inside a fenced ```mermaid block
  .brain.yml           # project metadata (stack, owners, pain points)
  notes/               # freeform notes (frontmatter: type=note)
  decisions/           # ADR-style entries (frontmatter: type=decision)
  notes/todo.md        # checkbox list — feeds the cross-project dashboard.html
```

## Frontmatter (every .md file)
```yaml
---
project: "Project Name"
type: note          # note | decision | diagram | readme | intake
tags: [auth, billing]
---
```

The brain reads `project`, `type`, and `tags` for filtered semantic search:
- `/ask "auth flow" --project "MyApp"` → only that project's chunks
- `/ask "billing"` (no filter) → all vaults

## Diagrams
- **Mermaid** (system / data-flow / sequence): live inside `infrastructure.md` (and any other `*.md`) as fenced ```mermaid blocks. Obsidian renders them natively.
- **Excalidraw** (whiteboard sketches, hand-drawn architecture): create via Command Palette → "Excalidraw: Create new drawing". Files live as `<name>.excalidraw.md` and render as drawings in Obsidian, plain text to the brain (it indexes any embedded captions).
- Pick mermaid for anything you'd express in text (graphs of named services); pick Excalidraw for anything you'd whiteboard (UX flows, conceptual maps).
- We don't use `.mmd` files — Obsidian doesn't render them and macOS prompts for an external app.

## Todo dashboard syntax (`notes/todo.md`)
- `- [ ] task` → 🟢 green dot
- `- [ ] (suggestion) idea from Claude` → 🔵 blue dot
- `- [ ] (!) urgent thing` or `#priority` tag → 🔴 pulsing red dot

## Two ways to add a project

| Path | Trigger | When |
|---|---|---|
| **Intake** (`/intake "<name>"` or 📥 button) | New project, lives in your head | Greenfield idea — Claude asks 6 questions, scaffolds a folder |
| **Import** (`/import "<path>" "<name>"` or 📂 button) | Existing project on disk | You already have a repo/codebase — Claude reads it, drafts a summary entry |

Both produce the same shape: `Projects Brain/<name>/{README.md, infrastructure.md, .brain.yml}`. Import additionally records `source_path` in the frontmatter so retrievals can chase raw code if needed. **Source files are never copied into the vault** — the vault is the index, not the codebase.

## Excluded from indexing
- `_templates/`
- `.obsidian/`
- `.trash/`
- `dashboard.html`, `.DS_Store`
