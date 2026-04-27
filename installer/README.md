# One-click installer

Double-click `install.command`. That's it.

## What it does

1. Installs **Homebrew** (if missing).
2. Installs **Claude Desktop**, **Obsidian**, and **Ollama** via brew.
3. Pulls local models: `llama3.1` (chat) and `nomic-embed-text` (embeddings).
4. Copies `vault-template/` into `~/Documents/Obsidian Vault/Brain/` (asks first; lets you change the path).
5. Writes `~/Library/Application Support/Claude/claude_desktop_config.json` to wire Claude Desktop's MCP filesystem server to that vault. Backs up any existing config.
6. Opens Obsidian (on the new vault) and Claude Desktop.

Total time: ~3–8 minutes depending on whether models need to download (~5 GB combined).

## First-run note

macOS Gatekeeper will block an unsigned `.command` file. The first time:

1. **Right-click** `install.command` → **Open**
2. Click **Open** in the warning dialog
3. After this, double-click works normally

## What's bundled in `vault-template/`

- `🏠 Home.md` — friendly welcome page
- `Tools/` — six action notes (Ask, Import, Intake, Sync, Dashboard, Models)
- `Projects/` — empty, fills as you import
- `_Claude_Ollama_Human/` — conventions + templates Claude reads
- `.obsidian/` — pre-configured plugins (File Color, Iconize, Iconic, Hider, Minimal Settings, Style Settings, Dataview, Templater, Excalidraw) and the `coral-dark` CSS snippet enabled

## Platforms

| OS | File | How to run |
|---|---|---|
| **macOS** | `install.command` | Double-click. First time: right-click → Open (Gatekeeper). |
| **Windows** | `install.bat` | Double-click. Wraps `install.ps1` with the right execution policy. Requires Win10 1709+ (winget). |
| **Linux** | `install.sh` | `chmod +x install.sh && ./install.sh`. Auto-detects apt / dnf / pacman; uses flatpak or snap for Obsidian. |

### Linux caveat

Claude Desktop has **no official Linux build**. The Linux installer still sets up Ollama, Obsidian, the vault, and an MCP config file — so you can use **Claude Code** (the CLI: `npm i -g @anthropic-ai/claude-code`) which reads the same `~/.config/Claude/claude_desktop_config.json`. Web Claude (`claude.ai`) cannot call MCP.

### Windows caveat

`Anthropic.Claude` and `Ollama.Ollama` winget IDs assume current package names. If winget can't find them, the installer continues; install those two manually from their websites and re-run.

## Updating

Re-running `install.command` is safe — it asks before overwriting an existing vault and backs up any existing Claude config.
