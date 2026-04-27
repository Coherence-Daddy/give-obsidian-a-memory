#!/usr/bin/env bash
# Claude × Ollama Brain — one-click installer (macOS)
# Double-click this file. It will set up everything you need.

set -e
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TEMPLATE_DIR="$SCRIPT_DIR/vault-template"

# Colors matching the brand
CORAL='\033[38;5;209m'
BLUE='\033[38;5;75m'
GREEN='\033[38;5;78m'
MUTED='\033[38;5;245m'
RESET='\033[0m'
BOLD='\033[1m'

banner() {
  printf "\n${CORAL}${BOLD}━━━ %s ━━━${RESET}\n" "$1"
}
ok()    { printf "  ${GREEN}✓${RESET} %s\n" "$1"; }
info()  { printf "  ${BLUE}→${RESET} %s\n" "$1"; }
muted() { printf "  ${MUTED}%s${RESET}\n" "$1"; }
ask()   { printf "\n${CORAL}?${RESET} %s " "$1"; }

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

if [[ ! -d "$TEMPLATE_DIR" ]]; then
  printf "${CORAL}Error:${RESET} vault-template/ not found next to this script.\n"
  exit 1
fi

banner "Step 1 · Checking dependencies"

# Homebrew
if ! command -v brew &>/dev/null; then
  info "Installing Homebrew (macOS package manager)…"
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  if [[ -d /opt/homebrew/bin ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
  fi
else
  ok "Homebrew is installed"
fi

# Claude Desktop
if [[ -d "/Applications/Claude.app" ]]; then
  ok "Claude Desktop is installed"
else
  info "Installing Claude Desktop…"
  brew install --cask claude || muted "(if this failed, download manually from claude.ai/download)"
fi

# Obsidian
if [[ -d "/Applications/Obsidian.app" ]]; then
  ok "Obsidian is installed"
else
  info "Installing Obsidian…"
  brew install --cask obsidian
fi

# Ollama
if command -v ollama &>/dev/null; then
  ok "Ollama is installed"
else
  info "Installing Ollama…"
  brew install ollama
fi

banner "Step 2 · Starting Ollama and pulling models"

# Start ollama service in background if not running
if ! curl -s http://localhost:11434/api/tags &>/dev/null; then
  info "Starting Ollama service…"
  brew services start ollama 2>/dev/null || (ollama serve &>/dev/null &)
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
  if [[ "$confirm" != "y" && "$confirm" != "Y" ]]; then
    muted "Skipping vault creation."
  else
    rm -rf "$VAULT_PATH"
    mkdir -p "$VAULT_PATH"
    cp -R "$TEMPLATE_DIR/." "$VAULT_PATH/"
    ok "Vault created at $VAULT_PATH"
  fi
else
  mkdir -p "$VAULT_PATH"
  cp -R "$TEMPLATE_DIR/." "$VAULT_PATH/"
  ok "Vault created at $VAULT_PATH"
fi

banner "Step 4 · Wiring Claude Desktop to the vault"

CLAUDE_CFG_DIR="$HOME/Library/Application Support/Claude"
CLAUDE_CFG="$CLAUDE_CFG_DIR/claude_desktop_config.json"
mkdir -p "$CLAUDE_CFG_DIR"

if [[ -f "$CLAUDE_CFG" ]]; then
  cp "$CLAUDE_CFG" "$CLAUDE_CFG.backup-$(date +%s)"
  ok "Backed up existing config"
fi

cat > "$CLAUDE_CFG" <<JSON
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
ok "Claude Desktop configured to read your vault"
muted "Config: $CLAUDE_CFG"

banner "Step 5 · Opening everything"

open -a Obsidian "$VAULT_PATH" 2>/dev/null || muted "(open Obsidian manually and pick 'Open folder as vault' → $VAULT_PATH)"
sleep 1
open -a Claude 2>/dev/null || muted "(open Claude Desktop manually)"

banner "All done"

cat <<EOF

  ${GREEN}${BOLD}Your Brain is live.${RESET}

  ${BOLD}What just happened${RESET}
    • Installed Claude Desktop, Obsidian, and Ollama
    • Pulled the local models (llama3.1, nomic-embed-text)
    • Created a fresh vault at: ${BLUE}$VAULT_PATH${RESET}
    • Wired Claude Desktop to read it via MCP

  ${BOLD}Try it${RESET}
    1. Obsidian opened your new vault — click ${CORAL}🏠 Welcome${RESET}
    2. Open ${CORAL}Tools/🔍 Ask Brain${RESET} and follow the instructions
    3. Ask Claude Desktop: ${MUTED}"What's in my Brain vault?"${RESET}

  ${MUTED}Press any key to close.${RESET}
EOF

read -n 1 -s
