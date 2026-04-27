---
type: shortcut
tags: [models]
---

# 🤖 Models

Toggle which LLM the brain's conversational layer uses. The local pipeline (BGE-M3 embeddings + Qdrant retrieval) is unchanged — only the model that *talks back* flips.

### → [Run models.command](file:///Users/exe/local-brain/models.command)

(Reading view, `Cmd+E`.)

**Not sure what this button does?** → [Open the visual walkthrough](file:///Users/exe/local-brain/walkthroughs/models.html) — flow-chart guide with a plain-English analogy first, then a technical section.

---

## Two engines

| Engine | Best for | Cost |
|---|---|---|
| **Anthropic** (`claude`) | Heavier reasoning: `/import` on real codebases, nuanced `/intake` follow-ups | Pro/Max quota or your API key |
| **Ollama Cloud** | Routine `/sync`, simple `/ask` lookups, batch retrievals | Cheap or free, your Ollama Cloud subscription |

## Three ways to wire Ollama

The brain auto-detects whichever you have:

1. **Two-Engine Setup** (`claude-gemma` shell function) — uses the claude-code-router. No config in the brain needed.
2. **Direct via `.env`** — copy `.env.example` → `.env` in `/Users/exe/local-brain/`, fill in `OLLAMA_API_KEY` (and optionally `OLLAMA_MODEL`). The brain wraps the `claude` binary with the right env vars on each call.
3. **None** — stay on Anthropic.

When you click 🤖 **Models**, the dialog shows which path is currently configured for each engine and lets you switch.

## Where keys live

- **Anthropic**: Claude Code's native OAuth (Pro/Max), or `ANTHROPIC_API_KEY` in `/Users/exe/local-brain/.env`.
- **Ollama**: either `~/.claude-code-router/config.json` (via the router) or `OLLAMA_API_KEY` in `/Users/exe/local-brain/.env`.
- **Brain stores nothing in plaintext.** `.env` is gitignored.

## Workflow tip

Flip to Ollama for a session of `/sync`-heavy work or quick lookups; flip back to Anthropic when you need Claude's reasoning depth. Each launcher reads `engine.conf` on click, so changes apply instantly.
