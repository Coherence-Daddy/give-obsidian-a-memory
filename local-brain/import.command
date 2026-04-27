#!/usr/bin/env bash
# Local Brain — one-click import of an existing local project.
# Opens a folder picker, then a Terminal with Claude Code ready to run /import.

set -e
cd "$(dirname "$0")"

# Engine selection (toggled by 🤖 Models button, optionally augmented by .env).
. ./engine.conf
PREFIX=$(./engine-prefix.sh)

# 0. Confirm engine (or jump to Models picker).
ENGINE_CHOICE=$(osascript <<EOF
try
  set theChoice to button returned of (display dialog "Engine for this run: $ACTIVE_ENGINE\n\n(Switch via the 🤖 Models button if you want a different one.)" buttons {"Cancel", "Change…", "Continue"} default button "Continue" with title "📂 Local Brain · Import")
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

# 1. Folder picker.
PROJECT_PATH=$(osascript <<'EOF'
try
  set folderRef to choose folder with prompt "Select the project folder you want the brain to know about:"
  return POSIX path of folderRef
on error
  return ""
end try
EOF
)

if [ -z "$PROJECT_PATH" ]; then
  echo "Cancelled."
  exit 0
fi

# 1b. Ask which vault to write the brain entry into.
VAULT=$(osascript <<'EOF'
try
  set choice to choose from list {"projects", "personal"} with prompt "Write the brain entry into which vault?" default items {"projects"} with title "📂 Local Brain · Import"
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

# Strip any trailing slash for cleaner display
PROJECT_PATH="${PROJECT_PATH%/}"
DEFAULT_NAME=$(basename "$PROJECT_PATH")

# 2. Confirm/edit project name.
NAME=$(osascript <<EOF
try
  set result to text returned of (display dialog "Project name (as it'll appear in the brain):" default answer "$DEFAULT_NAME" with title "📂 Local Brain · Import")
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

echo "📂 Source: $PROJECT_PATH"
echo "🧠 Brain entry: $NAME"

# 3. Open Claude Code in the source folder so it can read raw files easily,
#    with a banner showing the exact slash command to run.
osascript <<EOF
tell application "Terminal"
  activate
  do script "cd \"$PROJECT_PATH\" && clear && echo '🧠 Local Brain — Import: $NAME' && echo '   Source: $PROJECT_PATH' && echo '   Vault: $VAULT' && echo '   Engine: $ACTIVE_ENGINE' && echo '   Auto-running: /import' && echo '────────────────────────────────────' && echo && $PREFIX '/import \"$PROJECT_PATH\" \"$NAME\" \"$VAULT\"'"
end tell
EOF
