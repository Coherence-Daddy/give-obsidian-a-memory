#!/usr/bin/env bash
# Local Brain — open a project's infrastructure diagram and convert it to Excalidraw.
# Requires the Excalidraw community plugin.

set -e
cd "$(dirname "$0")"

VAULT=$(osascript <<'EOF'
try
  set choice to choose from list {"projects", "personal"} with prompt "Which vault?" default items {"projects"} with title "🎨 Local Brain · Excalidraw View"
  if choice is false then return ""
  return item 1 of choice
on error
  return ""
end try
EOF
)
[ -z "$VAULT" ] && { echo "Cancelled."; exit 0; }

if [ "$VAULT" = "projects" ]; then
  PROJECTS_DIR="/Users/exe/Documents/Obsidian Vault/Projects Brain/Projects"
  VAULT_NAME="Projects+Brain"
else
  PROJECTS_DIR="/Users/exe/Documents/Obsidian Vault/Personal Vault/Personal Vault/Projects"
  VAULT_NAME="Personal+Vault"
fi

LIST=$(ls -1 "$PROJECTS_DIR" 2>/dev/null | sed 's/"/\\"/g' | awk 'NF' | sed 's/^/"/;s/$/"/' | paste -sd, -)
if [ -z "$LIST" ]; then
  osascript -e 'display alert "No projects yet" message "Use the 📂 Import or 📥 Intake buttons first." as critical'
  exit 1
fi

CHOICE=$(osascript <<EOF
try
  set picks to choose from list {$LIST} with prompt "Open infrastructure as Excalidraw for which project?" with title "🎨 Local Brain · Excalidraw View"
  if picks is false then return ""
  return item 1 of picks
on error
  return ""
end try
EOF
)

if [ -z "$CHOICE" ]; then
  echo "Cancelled."
  exit 0
fi

ENCODED=$(./venv/bin/python3 -c "import urllib.parse,sys; print(urllib.parse.quote(sys.argv[1]))" "Projects/$CHOICE/infrastructure.md")
open "obsidian://open?vault=$VAULT_NAME&file=$ENCODED"

# Give Obsidian a beat to focus the file, then prompt the user how to convert.
osascript <<EOF
delay 0.6
display dialog "Now press: ⌘P → type 'Excalidraw: Convert mermaid' → Enter.

This converts the mermaid block in $CHOICE/infrastructure.md into an editable Excalidraw canvas (saved alongside as a .excalidraw.md)." buttons {"OK"} default button "OK" with title "🎨 $CHOICE — convert to Excalidraw"
EOF
