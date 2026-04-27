---
type: shortcut
tags: [sync]
---

# 🔄 Sync the Brain

Click the link below — Terminal will open, run an incremental re-index across both vaults, rebuild the dashboard, and wait for you to press any key before closing.

### → [Run sync.command](file:///Users/exe/local-brain/sync.command)

(Reading view, `Cmd+E` to switch. First time you click, macOS may ask "Are you sure?" — click Open. After that it remembers.)

**Not sure what this button does?** → [Open the visual walkthrough](file:///Users/exe/local-brain/walkthroughs/sync.html) — flow-chart guide with a plain-English analogy first, then a technical section.

---

**What it does, under the hood:**
1. `brain_manager.py index-all` — only re-embeds files whose `mtime` changed (fast).
2. `brain_manager.py dashboard` — rebuilds `dashboard.html` with current todos.
3. `brain_manager.py status` — prints vector counts so you can confirm.

**Need more control?** Run `/sync projects` or `/sync personal` in any Claude Code session for vault-scoped sync. Run `/sync projects "Sample Project"` to scope to a single project.
