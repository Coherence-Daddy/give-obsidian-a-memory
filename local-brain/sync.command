#!/usr/bin/env bash
# Local Brain — one-click sync.
# Double-clickable from Finder, or invoked via the "🔄 Sync Brain" note in Obsidian.
# Asks which vault to re-index, then opens Terminal with the result + dashboard rebuild.

set -e
cd "$(dirname "$0")"

VAULT=$(osascript <<'EOF'
try
  set choice to choose from list {"both", "projects", "personal"} with prompt "Sync which vault?" default items {"both"} with title "🔄 Local Brain · Sync"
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

echo "🧠 Local Brain — syncing ($VAULT)..."
echo "──────────────────────────────"
if [ "$VAULT" = "both" ]; then
  ./venv/bin/python3 src/brain_manager.py index-all
else
  ./venv/bin/python3 src/brain_manager.py index "$VAULT"
fi
./venv/bin/python3 src/brain_manager.py dashboard
echo "──────────────────────────────"
echo "✅ Done. Status:"
./venv/bin/python3 src/brain_manager.py status
echo ""
echo "Press any key to close this window..."
read -n 1 -s
