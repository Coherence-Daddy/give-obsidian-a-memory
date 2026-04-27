---
type: shortcut
tags: [ask]
---

# 🔍 Ask the Brain

Quick semantic search across your vaults — no need to open a Claude Code session manually.

### → [Run ask.command](file:///Users/exe/local-brain/ask.command)

(Reading view, `Cmd+E`.)

**Not sure what this button does?** → [Open the visual walkthrough](file:///Users/exe/local-brain/walkthroughs/ask.html) — flow-chart guide with a plain-English analogy first, then a technical section.

---

**What happens:**
1. Dialog: type your question (e.g. *"how does the auth flow work in Coherence Daddy?"*).
2. Pick scope: **both** vaults, **projects** only, or **personal** only.
3. Terminal opens with Claude Code, `/ask` auto-firing with your query.
4. Claude returns the top semantic matches with file paths, then you can keep chatting to dig deeper.

**Tips:**
- Phrase questions naturally — semantic search beats keyword matching here.
- Need to filter by project too? Open Claude Code directly and run `/ask "<query>" "<project name>"`.
- Empty results usually mean you need to `/sync` first (or click 🔄 Sync Brain).
