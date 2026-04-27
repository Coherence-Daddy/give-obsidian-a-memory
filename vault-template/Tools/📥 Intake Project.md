---
type: shortcut
tags: [intake]
---

# 📥 Start a New Project

Click the link below — a dialog will ask you for the project name and which vault to put it in. The script scaffolds the folder (`README.md`, `infrastructure.md`, `.brain.yml`) and pops a Terminal with Claude Code ready, showing you the exact command to run.

### → [Run intake.command](file:///Users/exe/local-brain/intake.command)

(Reading view, `Cmd+E` to switch.)

**Not sure what this button does?** → [Open the visual walkthrough](file:///Users/exe/local-brain/walkthroughs/intake.html) — flow-chart guide with a plain-English analogy first, then a technical section.

---

**What happens, step by step:**
1. macOS dialog: type the project name (e.g. `Coherence Daddy`) → OK.
2. Pick the vault: **projects** or **personal** → OK.
3. Folder scaffolded with template files.
4. Terminal opens at the new folder with Claude Code running.
5. Type or paste: `/intake "<project-name>"` — Claude walks you through 6 questions and writes the answers into `README.md` + `.brain.yml`.
6. Claude runs `/sync` automatically when finished.

**Prefer to skip the dialog?** Just open Claude Code anywhere and run `/intake "Project Name"` directly — the slash command does the scaffolding too.
