#!/usr/bin/env bash
# Local Brain — one-click semantic ask.
# Prompts for a query, opens Claude Code with /ask auto-firing.

set -e
cd "$(dirname "$0")"

# Engine selection (toggled by 🤖 Models button, optionally augmented by .env).
. ./engine.conf
PREFIX=$(./engine-prefix.sh)

# 0. Confirm engine.
ENGINE_CHOICE=$(osascript <<EOF
try
  set theChoice to button returned of (display dialog "Engine for this run: $ACTIVE_ENGINE\n\n(Switch via the 🤖 Models button if you want a different one.)" buttons {"Cancel", "Change…", "Continue"} default button "Continue" with title "🔍 Local Brain · Ask")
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

# 1. Ask for the query.
QUERY=$(osascript <<'EOF'
try
  set result to text returned of (display dialog "What do you want to find in your brain?" default answer "" with title "🔍 Local Brain · Ask")
  return result
on error
  return ""
end try
EOF
)

if [ -z "$QUERY" ]; then
  echo "Cancelled."
  exit 0
fi

# 2. Optionally scope to a vault.
VAULT=$(osascript <<'EOF'
try
  set choice to choose from list {"both", "projects", "personal"} with prompt "Search which vault?" default items {"both"} with title "🔍 Local Brain · Ask"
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

# 3. Build the slash command. /ask supports: <query> [project] [vault]
if [ "$VAULT" = "both" ]; then
  CMD="/ask \"$QUERY\""
else
  CMD="/ask \"$QUERY\" \"\" \"$VAULT\""
fi

# 4. Open Claude Code with /ask pre-loaded.
osascript <<EOF
tell application "Terminal"
  activate
  do script "cd /Users/exe/local-brain && clear && echo '🔍 Local Brain — Ask' && echo '   Query: $QUERY' && echo '   Scope: $VAULT' && echo '   Engine: $ACTIVE_ENGINE' && echo '────────────────────────────────────' && echo && $PREFIX '$CMD'"
end tell
EOF
