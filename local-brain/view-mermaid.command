#!/usr/bin/env bash
# Local Brain — open a project's infrastructure diagram (mermaid view).
# Mermaid Tools / Mermaid Themes plugins render the fenced block in Reading View.

set -e
cd "$(dirname "$0")"

VAULT=$(osascript <<'EOF'
try
  set choice to choose from list {"projects", "personal"} with prompt "Which vault?" default items {"projects"} with title "📐 Local Brain · Mermaid View"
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

# Build the project list.
LIST=$(ls -1 "$PROJECTS_DIR" 2>/dev/null | sed 's/"/\\"/g' | awk 'NF' | sed 's/^/"/;s/$/"/' | paste -sd, -)
if [ -z "$LIST" ]; then
  osascript -e 'display alert "No projects yet" message "Use the 📂 Import or 📥 Intake buttons first." as critical'
  exit 1
fi

CHOICE=$(osascript <<EOF
try
  set picks to choose from list {$LIST} with prompt "View infrastructure diagram for which project?" with title "📐 Local Brain · Mermaid View"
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

# URL-encode for obsidian:// URI (Python is the safest tool we already have).
ENCODED=$(./venv/bin/python3 -c "import urllib.parse,sys; print(urllib.parse.quote(sys.argv[1]))" "Projects/$CHOICE/infrastructure.md")
open "obsidian://open?vault=$VAULT_NAME&file=$ENCODED"

osascript -e "display notification \"Mermaid view — toggle to Reading mode if needed (Cmd+E)\" with title \"📐 $CHOICE\""
