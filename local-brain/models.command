#!/usr/bin/env bash
# Local Brain — engine selector.
# Shows current engine + health, lets you toggle between Anthropic and Ollama.

set -e
cd "$(dirname "$0")"

CONF="./engine.conf"
. "$CONF"

# Source .env (if present) to detect override keys.
ENV_LOADED="(no .env file)"
if [ -f ./.env ]; then
  set -a; . ./.env; set +a
  ENV_LOADED="✓ .env loaded"
fi

# Health checks.
ANTHROPIC_OK="✖ not installed"
OLLAMA_OK="✖ not configured"
if command -v "$ANTHROPIC_BIN" >/dev/null 2>&1; then
  if [ -n "${ANTHROPIC_API_KEY:-}" ]; then
    ANTHROPIC_OK="✓ binary + ANTHROPIC_API_KEY from .env"
  else
    ANTHROPIC_OK="✓ binary (using Claude Code native auth)"
  fi
fi
if [ -n "${OLLAMA_API_KEY:-}" ]; then
  model="${OLLAMA_MODEL:-gpt-oss:120b}"
  OLLAMA_OK="✓ direct via .env (model: $model)"
elif zsh -ic "command -v $OLLAMA_BIN >/dev/null 2>&1" 2>/dev/null; then
  OLLAMA_OK="✓ via claude-gemma (Two-Engine router)"
fi

# Pretty status block.
STATUS="Current engine: $ACTIVE_ENGINE
Environment: $ENV_LOADED

Anthropic:
  $ANTHROPIC_OK

Ollama:
  $OLLAMA_OK

(Override either by editing .env in /Users/exe/local-brain/
 — see .env.example for the template.)"

# Show status + offer toggle.
CHOICE=$(osascript <<EOF
try
  set theChoice to button returned of (display dialog "$STATUS" with title "🤖 Local Brain · Models" buttons {"Cancel", "Switch to Ollama", "Switch to Anthropic"} default button "Cancel")
  return theChoice
on error
  return "Cancel"
end try
EOF
)

case "$CHOICE" in
  "Switch to Ollama")
    HAS_KEY=0
    HAS_ROUTER=0
    [ -n "${OLLAMA_API_KEY:-}" ] && HAS_KEY=1
    if zsh -ic "command -v $OLLAMA_BIN >/dev/null 2>&1" 2>/dev/null; then HAS_ROUTER=1; fi
    if [ $HAS_KEY -eq 0 ] && [ $HAS_ROUTER -eq 0 ]; then
      osascript -e 'display alert "Ollama not available" message "Add OLLAMA_API_KEY to /Users/exe/local-brain/.env, OR install the Two-Engine Setup to get the claude-gemma router. Then click Models again." as critical'
      exit 1
    fi
    sed -i '' 's/^ACTIVE_ENGINE=.*/ACTIVE_ENGINE=ollama/' "$CONF"
    osascript -e 'display notification "Engine switched to Ollama" with title "🤖 Local Brain"'
    ;;
  "Switch to Anthropic")
    sed -i '' 's/^ACTIVE_ENGINE=.*/ACTIVE_ENGINE=anthropic/' "$CONF"
    osascript -e 'display notification "Engine switched to Anthropic (claude)" with title "🤖 Local Brain"'
    ;;
  *)
    echo "No change."
    ;;
esac

# Print the new state for clarity.
. "$CONF"
echo "ACTIVE_ENGINE is now: $ACTIVE_ENGINE"
