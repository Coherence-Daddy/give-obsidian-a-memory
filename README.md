# Claude forgets you. Your notes don't.

> Stop renting your memory. Run a real one on your own machine in 5 minutes.

[![Live tutorial](https://img.shields.io/badge/Live%20tutorial-coherencedaddy.com-FF6B4A?style=for-the-badge)](https://coherencedaddy.com/tutorials/give-obsidian-a-memory)
[![Made by Coherence Daddy](https://img.shields.io/badge/Made%20by-Coherence%20Daddy-0E0E10?style=for-the-badge)](https://coherencedaddy.com)

Claude is the smartest model on earth with the memory of a goldfish. This repo gives it a permanent one — built on the notes you already write in Obsidian, indexed by a local model, searched by meaning instead of keywords. No cloud. No subscription tier. No leash.

**One file. Double-click. Done.**

## Quick install

```bash
# macOS
curl -L -O https://raw.githubusercontent.com/Coherence-Daddy/give-obsidian-a-memory/main/installer/install.command
chmod +x install.command && open install.command
```

```powershell
# Windows
Invoke-WebRequest -Uri https://raw.githubusercontent.com/Coherence-Daddy/give-obsidian-a-memory/main/installer/install.bat -OutFile install.bat
.\install.bat
```

```bash
# Linux
curl -L -O https://raw.githubusercontent.com/Coherence-Daddy/give-obsidian-a-memory/main/installer/install.sh
chmod +x install.sh && ./install.sh
```

The installer brews the dependencies, pulls the local models (`llama3.1`, `nomic-embed-text`), copies the vault template, wires `claude_desktop_config.json`, and opens both apps. ~3–8 minutes total. See [`installer/README.md`](installer/README.md) for the per-platform details and caveats.

## What you get

- **Obsidian** — your notes editor, pre-configured with a clean coral-dark theme, color-coded folders, and a starter vault that knows where everything goes.
- **Claude Desktop** — wired to read your vault via MCP. Ask it anything in plain English.
- **Ollama** — runs `llama3.1` and `nomic-embed-text` locally so your notes never leave your machine.
- **A vault template** — `🏠 Home`, `Tools/`, `Projects/`, `_Claude_Ollama_Human/`, and the conventions Claude reads to behave consistently.

## What this is *not*

- Not a SaaS. Nothing leaves your laptop.
- Not a memory feature. It's a **brain** — your notes, embedded once, queryable forever.
- Not a code repo. Source stays where it lives. The vault holds the *map*.

## Walkthrough

The 16-slide visual setup guide is the canonical entry point:

→ **[coherencedaddy.com/tutorials/give-obsidian-a-memory](https://coherencedaddy.com/tutorials/give-obsidian-a-memory)**

The same HTML is mirrored at [`presentation/index.html`](presentation/index.html) in this repo if you want to fork or run it offline.

## Companion tutorial

If you want Claude Desktop + Claude Code paired with Ollama (no Obsidian, just terminal cost-cutting), see:

→ **[Coherence-Daddy/use-ollama-to-enhance-claude](https://github.com/Coherence-Daddy/use-ollama-to-enhance-claude)** — *Save 90% on Claude Code quota by routing through Ollama.*

## Repo layout

```
presentation/
  index.html          # the 16-slide tutorial (self-contained)
  cd-face-coral.png
installer/
  install.command     # macOS double-click installer
  install.bat         # Windows launcher
  install.ps1         # Windows worker (called by install.bat)
  install.sh          # Linux installer
  README.md           # per-platform notes + caveats
vault-template/
  🏠 Home.md
  Tools/              # the action notes Claude can run
  Projects/           # empty; fills as you import
  _Claude_Ollama_Human/  # conventions Claude reads
  .obsidian/          # pre-configured plugins + coral-dark snippet
```

## Why this exists

Every Claude user has hit the same wall: you teach it the context, it forgets, you teach it again. Anthropic's memory feature lives in their database, on their schedule, behind their pricing. This is the opposite — a local memory you control, that works the way you already think (writing notes in Markdown), with a model that finds them by *meaning*.

## License

[MIT](LICENSE) — built by [Coherence Daddy](https://coherencedaddy.com).
