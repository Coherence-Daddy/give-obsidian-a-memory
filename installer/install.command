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

muted "Two ways to run Ollama:"
muted "  ☁️  Cloud (recommended) — free tier, frontier models (Gemma, GLM, Kimi, Qwen3-Coder)."
muted "  🔒  Local — llama3.1 + nomic-embed-text, ~5 GB on your machine, fully private."
ask "Pull local models now? (y = local, n = skip and use cloud) [y/N]"
read -r pull_local
if [[ "$pull_local" == "y" || "$pull_local" == "Y" ]]; then
  for model in llama3.1 nomic-embed-text; do
    if ollama list 2>/dev/null | grep -q "^$model"; then
      ok "Model '$model' already pulled"
    else
      info "Pulling model '$model' (this can take a few minutes)…"
      ollama pull "$model"
    fi
  done
else
  muted "Skipping local pull. To use Ollama Cloud:"
  muted "  1. Sign up at ollama.com and generate an API key"
  muted "  2. Add OLLAMA_API_KEY to ~/local-brain/.env (Full flavor only)"
  muted "  3. Or follow: coherencedaddy.com/tutorials/use-ollama-to-enhance-claude"
fi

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

banner "Step 5 · Installing the full Local Brain system (optional)"

ask "Install the full system (semantic search via Qdrant + BGE-M3, slash commands, button launchers)? [Y/n]"
read -r install_full
install_full="${install_full:-Y}"

if [[ "$install_full" == "y" || "$install_full" == "Y" ]]; then
  LB_DIR="$HOME/local-brain"
  if [[ -d "$LB_DIR" ]]; then
    cp -R "$LB_DIR" "$LB_DIR.backup-$(date +%s)"
    muted "Existing $LB_DIR backed up"
  fi
  mkdir -p "$LB_DIR"
  cp -R "$SCRIPT_DIR/../local-brain/." "$LB_DIR/"
  chmod +x "$LB_DIR"/*.command "$LB_DIR"/*.sh 2>/dev/null
  ok "Copied system to $LB_DIR"

  # Docker + Qdrant + embedder
  if ! command -v docker &>/dev/null; then
    info "Installing Docker Desktop…"
    brew install --cask docker
    muted "Open Docker Desktop once, then re-run this installer to bring up Qdrant."
  else
    (cd "$LB_DIR" && docker compose up -d 2>&1 | tail -3)
    ok "Qdrant + embedder running on localhost"
  fi

  # Python venv
  if [[ ! -d "$LB_DIR/venv" ]]; then
    info "Creating Python venv and installing dependencies…"
    python3 -m venv "$LB_DIR/venv"
    "$LB_DIR/venv/bin/pip" install --quiet --upgrade pip
    "$LB_DIR/venv/bin/pip" install --quiet -r "$LB_DIR/requirements.txt"
    "$LB_DIR/venv/bin/pip" install --quiet "mcp[cli]"
    ok "venv ready"
  fi

  # Slash commands
  CC_DIR="$HOME/.claude/commands"
  mkdir -p "$CC_DIR"
  cp "$SCRIPT_DIR/../claude-commands/"*.md "$CC_DIR/" 2>/dev/null
  ok "Installed Claude Code slash commands (/ask /sync /import /intake /dashboard /status /diagram)"

  # MCP server registration (best-effort)
  if command -v claude &>/dev/null; then
    claude mcp add local-brain "$LB_DIR/venv/bin/python3" "$LB_DIR/src/mcp_server.py" --scope user 2>/dev/null \
      && ok "Registered local-brain MCP server with Claude Code" \
      || muted "(skip MCP register — already exists or claude not in PATH)"
  fi

  # Configure brain to point at the just-created vault
  if [[ -f "$LB_DIR/src/brain_manager.py" ]]; then
    /usr/bin/sed -i '' "s|/Users/exe/Documents/Obsidian Vault/Projects Brain|$VAULT_PATH|g" "$LB_DIR/src/brain_manager.py" 2>/dev/null || true
    ok "Pointed brain at $VAULT_PATH"
  fi

  # Initial index
  if [[ -d "$LB_DIR/venv" ]]; then
    "$LB_DIR/venv/bin/python3" "$LB_DIR/src/brain_manager.py" index 2>&1 | tail -3 || true
  fi
fi

banner "Step 6 · Opening everything"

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
    • Wired Claude Desktop to read it via filesystem MCP
    • (If you said yes) Installed the full Local Brain system at ${BLUE}~/local-brain${RESET}
      with Qdrant + BGE-M3 semantic search, 8 button launchers, 7 slash commands,
      and the local-brain MCP server for Claude Code.

  ${BOLD}Try it${RESET}
    1. Obsidian opened your new vault — click ${CORAL}🏠 Home${RESET}
    2. Open ${CORAL}Tools/🔍 Ask Brain${RESET} and follow the instructions
    3. Ask Claude Desktop: ${MUTED}"What's in my Brain vault?"${RESET}
    4. In Claude Code, try ${CORAL}/ask "what projects do I have"${RESET}

  ${BOLD}Walkthroughs${RESET}
    Open ${BLUE}walkthroughs/index.html${RESET} for plain-English flowcharts of
    every button.

  ${MUTED}Press any key to close.${RESET}
EOF

read -n 1 -s
