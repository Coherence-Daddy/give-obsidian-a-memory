---
type: shortcut
tags: [import]
---

# 📂 Import an Existing Project from Disk

Use this when you already have a project on your computer (codebase, repo, working folder) and want the brain to know about it — **without copying the source files into Obsidian**.

### → [Run import.command](file:///Users/exe/local-brain/import.command)

(Reading view, `Cmd+E`.)

**Not sure what this button does?** → [Open the visual walkthrough](file:///Users/exe/local-brain/walkthroughs/import.html) — flow-chart guide with a plain-English analogy first, then a technical section.

---

**What happens:**
1. macOS folder picker opens — pick the project folder anywhere on your disk.
2. Confirm the project name (defaults to the folder's name).
3. Terminal opens with Claude Code at the source folder.
4. Type or paste the suggested command (already shown in the banner): `/import "<path>" "<name>"`.
5. Claude scans your README, package files, top-level layout, and infers the stack.
6. Claude shows you a draft brain entry: `README.md`, `infrastructure.md` (mermaid graph), `.brain.yml`. Approve, edit, or cancel.
7. On approval, the entry is written into `Projects Brain/<name>/` and indexed.

**The vault holds the *summary*. The disk holds the *source*.**
The brain entry includes a `source_path` field pointing back at the original folder, so when you `/ask` the brain and Claude needs deeper detail, it can read raw code from there.

### What gets written into the vault

- `Projects/<name>/README.md` — purpose, owners, status
- `Projects/<name>/.brain.yml` — machine-readable manifest (paths, services, models)
- `Projects/<name>/architecture.mmd.md` — Mermaid map of the system
- `Projects/<name>/decisions.md` — running log

### What never gets written

Source code, build artifacts, `node_modules`, secrets, large binaries. The repo stays where it lives.

---

## When to use which button

| Button | Use when |
|---|---|
| 📥 **Intake** | The project is in your head, not on disk yet. Claude asks 6 questions to scaffold a fresh entry. |
| 📂 **Import** | The project already exists on your computer. Claude reads it and drafts a brain entry. |

Both end with the same shape: a `Projects Brain/<name>/` folder ready for `/ask` retrieval. They just start from different places.
