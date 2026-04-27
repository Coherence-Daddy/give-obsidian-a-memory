---
project: "_root"
type: home
tags: [home]
cssclasses: [coral-dark]
---

# 🏠 Welcome

**This vault gives Obsidian a memory and lets Claude search it for you in plain English.**

Write notes the way you always have. When you ask Claude something later — "what did I figure out about X?" or "summarize that auth project" — it actually finds the right notes and answers from them.

---

## Do you have these three things?

- [ ] **Claude Desktop** installed → [download](https://claude.ai/download)
- [ ] **Ollama** installed → [download](https://ollama.com)
- [ ] **This vault open in Obsidian** ✓ (you're here)

If all three are checked, you're ready. If not, the [one-click installer](https://github.com/Coherence-Daddy/use-ollama-to-enhance-claude) sets all of it up for you.

---

## Try it right now

1. Open **[[Tools/🔍 Ask Brain|🔍 Ask Brain]]** ← click that link.
2. Follow the one-line instruction at the top of that page.
3. Watch Claude search your notes and answer.

That's the whole product in 30 seconds.

---

## What's in this vault

| Folder | What it's for |
|---|---|
| 📁 **Projects/** | One folder per project you're working on. Notes, decisions, diagrams. |
| 🛠️ **Tools/** | The six things Claude can do: ask, import, intake, sync, dashboard, models. |
| ⚙️ **_Claude_Ollama_Human/** | Conventions and templates Claude reads. Don't worry about it. |

---

## What this is *not*

- Not a place to store source code. Your repos stay in `~/dev/` (or wherever).
- Not a replacement for your file system. It's a **map** of your work.
- Not cloud-based. Everything runs on your machine. Your notes never leave it.

---

> <details><summary>Under the hood — how it works</summary>
>
> ```mermaid
> flowchart LR
>     U([🧑 You]) -->|prompt| C[Claude Desktop]
>     C <-->|MCP filesystem| V[(📓 This Vault)]
>     C <-->|MCP ollama| O[Ollama<br/>local models]
>     O --> Q[(Qdrant<br/>vector recall)]
>     V --- Q
>     V -.points to.-> R[(💾 Your repos<br/>never copied in)]
>     classDef accent fill:#1f1f23,stroke:#FF6B4A,color:#F2F1ED,stroke-width:1.5px;
>     classDef blue   fill:#1f1f23,stroke:#5B9DF9,color:#F2F1ED,stroke-width:1.5px;
>     classDef purple fill:#1f1f23,stroke:#A37BF9,color:#F2F1ED,stroke-width:1.5px;
>     classDef muted  fill:#1f1f23,stroke:#A1A1A6,color:#A1A1A6,stroke-dasharray:4 4;
>     class C accent
>     class O blue
>     class V,Q purple
>     class R muted
> ```
>
> Claude Desktop talks to two MCP servers: one reads files from this vault, one runs local models through Ollama. Ollama embeds your notes into a Qdrant vector database so Claude can find them by *meaning*, not just keywords. Source code lives outside the vault — when Claude needs to look at it, the brain has pointers.
>
> </details>

---

```dataview
TABLE type, file.mtime as "modified"
FROM "Projects"
WHERE type
SORT file.mtime DESC
LIMIT 10
```
