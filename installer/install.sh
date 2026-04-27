#!/usr/bin/env bash
# Claude x Ollama Brain - one-click installer (Linux)
# Run: chmod +x install.sh && ./install.sh

set -e
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TEMPLATE_DIR="$SCRIPT_DIR/vault-template"

CORAL='\033[38;5;209m'
BLUE='\033[38;5;75m'
GREEN='\033[38;5;78m'
MUTED='\033[38;5;245m'
RESET='\033[0m'
BOLD='\033[1m'

banner() { printf "\n${CORAL}${BOLD}━━━ %s ━━━${RESET}\n" "$1"; }
ok()     { printf "  ${GREEN}✓${RESET} %s\n" "$1"; }
info()   { printf "  ${BLUE}→${RESET} %s\n" "$1"; }
muted()  { printf "  ${MUTED}%s${RESET}\n" "$1"; }
warn()   { printf "  ${CORAL}!${RESET} %s\n" "$1"; }
ask()    { printf "\n${CORAL}?${RESET} %s " "$1"; }

clear
cat <<'EOF'

   ██████╗  ██████╗  █████╗ ██╗███╗   ██╗
   ██╔══██╗██╔════╝ ██╔══██╗██║████╗  ██║
   ██████╔╝██║  ███╗███████║██║██╔██╗ ██║
   ██╔══██╗██║   ██║██╔══██║██║██║╚██╗██║
   ██████╔╝╚██████╔╝██║  ██║██║██║ ╚████║
   ╚═════╝  ╚═════╝ ╚═╝  ╚═╝╚═╝╚═╝  ╚═══╝

   Claude × Ollama × Obsidian — local memory installer

EOF

[[ -d "$TEMPLATE_DIR" ]] || { printf "${CORAL}Error:${RESET} vault-template/ not found.\n"; exit 1; }

# Detect package manager
if command -v apt-get &>/dev/null; then PM=apt
elif command -v dnf &>/dev/null;     then PM=dnf
elif command -v pacman &>/dev/null;  then PM=pacman
else PM=unknown; fi

ok "Detected package manager: $PM"
banner "Step 1 · Checking dependencies"

# curl
if ! command -v curl &>/dev/null; then
  info "Installing curl…"
  case $PM in
    apt)    sudo apt-get update && sudo apt-get install -y curl ;;
    dnf)    sudo dnf install -y curl ;;
    pacman) sudo pacman -S --noconfirm curl ;;
    *) warn "Install curl manually, then re-run." ; exit 1 ;;
  esac
fi
ok "curl present"

# Ollama (official one-liner — works on every distro)
if command -v ollama &>/dev/null; then
  ok "Ollama is installed"
else
  info "Installing Ollama (official installer)…"
  curl -fsSL https://ollama.com/install.sh | sh
fi

# Obsidian — try flatpak first (cleanest cross-distro), then snap, then AppImage instructions
if command -v obsidian &>/dev/null || flatpak list 2>/dev/null | grep -q md.obsidian.Obsidian; then
  ok "Obsidian is installed"
else
  if command -v flatpak &>/dev/null; then
    info "Installing Obsidian (flatpak)…"
    flatpak install -y flathub md.obsidian.Obsidian || warn "Flatpak install failed — see https://obsidian.md/download"
  elif command -v snap &>/dev/null; then
    info "Installing Obsidian (snap)…"
    sudo snap install obsidian --classic || warn "Snap install failed — see https://obsidian.md/download"
  else
    warn "No flatpak/snap found. Download Obsidian manually: https://obsidian.md/download"
  fi
fi

# Claude Desktop — no official Linux build yet
warn "Claude Desktop has no official Linux build."
muted "Use Claude in your browser at https://claude.ai, or try the community AppImage."
muted "MCP filesystem can still be wired via the web app's API or a third-party client."

banner "Step 2 · Starting Ollama and pulling models"

if ! curl -s http://localhost:11434/api/tags &>/dev/null; then
  info "Starting Ollama service…"
  if command -v systemctl &>/dev/null && systemctl list-unit-files | grep -q ollama; then
    sudo systemctl enable --now ollama
  else
    nohup ollama serve >/dev/null 2>&1 &
  fi
  sleep 3
fi
ok "Ollama is running"

for model in llama3.1 nomic-embed-text; do
  if ollama list 2>/dev/null | grep -q "^$model"; then
    ok "Model '$model' already pulled"
  else
    info "Pulling model '$model' (this can take a few minutes)…"
    ollama pull "$model"
  fi
done

banner "Step 3 · Creating your vault"

DEFAULT_VAULT="$HOME/Documents/Obsidian Vault/Brain"
ask "Where should your Brain vault live? [${DEFAULT_VAULT}]"
read -r VAULT_PATH
VAULT_PATH="${VAULT_PATH:-$DEFAULT_VAULT}"
VAULT_PATH="${VAULT_PATH/#\~/$HOME}"

if [[ -d "$VAULT_PATH" ]]; then
  ask "Vault already exists at $VAULT_PATH. Overwrite? (y/N)"
  read -r confirm
  if [[ "$confirm" == "y" || "$confirm" == "Y" ]]; then
    rm -rf "$VAULT_PATH"
    mkdir -p "$VAULT_PATH"
    cp -R "$TEMPLATE_DIR/." "$VAULT_PATH/"
    ok "Vault created at $VAULT_PATH"
  else
    muted "Skipping vault creation."
  fi
else
  mkdir -p "$VAULT_PATH"
  cp -R "$TEMPLATE_DIR/." "$VAULT_PATH/"
  ok "Vault created at $VAULT_PATH"
fi

banner "Step 4 · Writing MCP config (for any future Linux Claude client)"

CFG_DIR="$HOME/.config/Claude"
CFG="$CFG_DIR/claude_desktop_config.json"
mkdir -p "$CFG_DIR"

[[ -f "$CFG" ]] && cp "$CFG" "$CFG.backup-$(date +%s)" && ok "Backed up existing config"

cat > "$CFG" <<JSON
{
  "mcpServers": {
    "filesystem": {
      "command": "npx",
      "args": [
        "-y",
        "@modelcontextprotocol/server-filesystem",
        "$VAULT_PATH"
      ]
    }
  }
}
JSON
ok "MCP config written: $CFG"

banner "Step 5 · Opening Obsidian"

if command -v obsidian &>/dev/null; then
  obsidian "obsidian://open?path=$(printf %s "$VAULT_PATH" | sed 's| |%20|g')" &>/dev/null &
elif flatpak list 2>/dev/null | grep -q md.obsidian.Obsidian; then
  flatpak run md.obsidian.Obsidian &>/dev/null &
else
  muted "Open Obsidian manually → Open folder as vault → $VAULT_PATH"
fi

banner "All done"

cat <<EOF

  ${GREEN}${BOLD}Your Brain is live.${RESET}

  ${BOLD}What just happened${RESET}
    • Installed Ollama and (where possible) Obsidian
    • Pulled local models (llama3.1, nomic-embed-text)
    • Created a fresh vault at: ${BLUE}$VAULT_PATH${RESET}
    • Wrote MCP config at: ${BLUE}$CFG${RESET}

  ${BOLD}Linux note${RESET}
    Claude Desktop has no official Linux client yet. Options:
      • Use claude.ai in your browser (web Claude can't call MCP).
      • Use Claude Code (the CLI) — it reads the same MCP config:
          ${MUTED}npm i -g @anthropic-ai/claude-code${RESET}

  ${BOLD}Try it${RESET}
    1. Obsidian opened your new vault — click ${CORAL}🏠 Welcome${RESET}
    2. Open ${CORAL}Tools/🔍 Ask Brain${RESET}

EOF
