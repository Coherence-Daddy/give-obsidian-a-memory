#!/usr/bin/env bash
# Local Brain — one-click sync.
# Double-clickable from Finder, or invoked via the "🔄 Sync Brain" note in Obsidian.
# Opens in Terminal, runs incremental index + dashboard rebuild, prompts to close.

set -e
cd "$(dirname "$0")"

echo "🧠 Local Brain — syncing..."
echo "──────────────────────────────"
./venv/bin/python3 src/brain_manager.py index-all
./venv/bin/python3 src/brain_manager.py dashboard
echo "──────────────────────────────"
echo "✅ Done. Status:"
./venv/bin/python3 src/brain_manager.py status
echo ""
echo "Press any key to close this window..."
read -n 1 -s
