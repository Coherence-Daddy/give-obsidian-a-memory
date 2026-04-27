#!/usr/bin/env bash
# Local Brain — one-click project intake.
# Prompts for a project name + vault, scaffolds the folder, then opens
# a Terminal session ready for `/intake "<name>"` in Claude Code.

set -e
cd "$(dirname "$0")"

# Engine selection (toggled by 🤖 Models button, optionally augmented by .env).
. ./engine.conf
PREFIX=$(./engine-prefix.sh)

# 0. Confirm engine.
ENGINE_CHOICE=$(osascript <<EOF
try
  set theChoice to button returned of (display dialog "Engine for this run: $ACTIVE_ENGINE\n\n(Switch via the 🤖 Models button if you want a different one.)" buttons {"Cancel", "Change…", "Continue"} default button "Continue" with title "📥 Local Brain · Intake")
  return theChoice
on error
  return "Cancel"
end try
EOF
)
case "$ENGINE_CHOICE" in
  "Cancel") echo "Cancelled."; exit 0 ;;
  "Change…") open "/Users/exe/local-brain/models.command"; exit 0 ;;
esac

# 1. Ask for project name via native macOS dialog.
NAME=$(osascript <<'EOF'
try
  set result to text returned of (display dialog "New project name:" default answer "" with title "📥 Local Brain · Intake")
  return result
on error
  return ""
end try
EOF
)

if [ -z "$NAME" ]; then
  echo "Cancelled."
  exit 0
fi

# 2. Ask which vault to scaffold into.
VAULT=$(osascript <<'EOF'
try
  set choice to choose from list {"projects", "personal"} with prompt "Which vault?" default items {"projects"} with title "📥 Local Brain · Intake"
  if choice is false then return ""
  return item 1 of choice
on error
  return ""
end try
EOF
)

if [ -z "$VAULT" ]; then
  echo "Cancelled."
  exit 0
fi

echo "🧠 Scaffolding '$NAME' in vault '$VAULT'..."
TARGET=$(./venv/bin/python3 src/brain_manager.py scaffold "$VAULT" "$NAME")
echo "✅ Created: $TARGET"

# 3. Open a fresh Terminal at the project folder with a banner telling the
#    user the exact slash command to run inside Claude Code.
osascript <<EOF
tell application "Terminal"
  activate
  do script "cd \"$TARGET\" && clear && echo '🧠 Local Brain — Intake for: $NAME' && echo '   Engine: $ACTIVE_ENGINE' && echo '   Auto-running: /intake \"$NAME\"' && echo '────────────────────────────────────' && echo && $PREFIX '/intake \"$NAME\"'"
end tell
EOF
