#!/usr/bin/env bash
# Deploy the 5 Local Brain buttons (📋 🔍 🔄 📥 📂) into Obsidian vault(s).
# Idempotent: safe to re-run after any button edit.
#
# Usage:
#   ./deploy-buttons.sh                       # auto-discover from obsidian.json
#   ./deploy-buttons.sh "/path/to/Vault" ...  # one or more explicit vaults

set -euo pipefail

OBSIDIAN_REGISTRY="$HOME/Library/Application Support/obsidian/obsidian.json"
SRC_DIR="/Users/exe/Documents/Obsidian Vault/Projects Brain/Tools"

BUTTONS=(
  "📋 Open Dashboard.md"
  "🔍 Ask Brain.md"
  "🔄 Sync Brain.md"
  "📥 Intake Project.md"
  "📂 Import Project.md"
  "🤖 Models.md"
  "📐 View Mermaid.md"
  "🎨 View Excalidraw.md"
)
TITLES=(
  "📋 Open Dashboard"
  "🔍 Ask Brain"
  "🔄 Sync Brain"
  "📥 Intake (new project)"
  "📂 Import (existing folder)"
  "🤖 Models"
  "📐 View Mermaid"
  "🎨 View Excalidraw"
)
CTIMES=(
  1777238000000
  1777238050000
  1777238100000
  1777238200000
  1777238300000
  1777238400000
  1777238500000
  1777238600000
)

# Resolve vault list: explicit args, or auto-discover.
if [ $# -gt 0 ]; then
  VAULTS=("$@")
else
  VAULTS=()
  while IFS= read -r line; do
    VAULTS+=("$line")
  done < <(python3 - <<PY
import json, pathlib
data = json.loads(pathlib.Path("$OBSIDIAN_REGISTRY").read_text())
for v in data.get("vaults", {}).values():
    p = pathlib.Path(v["path"])
    if (p/".obsidian").is_dir():
        print(p)
PY
  )
fi

for VAULT in "${VAULTS[@]}"; do
  if [ ! -d "$VAULT/.obsidian" ]; then
    echo "✖ skip (no .obsidian): $VAULT"
    continue
  fi
  echo "→ $VAULT"

  for f in "${BUTTONS[@]}"; do
    if [ ! -f "$VAULT/$f" ] || ! cmp -s "$SRC_DIR/$f" "$VAULT/$f"; then
      cp "$SRC_DIR/$f" "$VAULT/$f"
      echo "    ✔ $f"
    fi
  done

  python3 <<PY
import json, pathlib
vault = pathlib.Path("$VAULT")
items = [
    {"type": "file", "ctime": ${CTIMES[0]}, "path": "${BUTTONS[0]}", "title": "${TITLES[0]}"},
    {"type": "file", "ctime": ${CTIMES[1]}, "path": "${BUTTONS[1]}", "title": "${TITLES[1]}"},
    {"type": "file", "ctime": ${CTIMES[2]}, "path": "${BUTTONS[2]}", "title": "${TITLES[2]}"},
    {"type": "file", "ctime": ${CTIMES[3]}, "path": "${BUTTONS[3]}", "title": "${TITLES[3]}"},
    {"type": "file", "ctime": ${CTIMES[4]}, "path": "${BUTTONS[4]}", "title": "${TITLES[4]}"},
    {"type": "file", "ctime": ${CTIMES[5]}, "path": "${BUTTONS[5]}", "title": "${TITLES[5]}"},
    {"type": "file", "ctime": ${CTIMES[6]}, "path": "${BUTTONS[6]}", "title": "${TITLES[6]}"},
    {"type": "file", "ctime": ${CTIMES[7]}, "path": "${BUTTONS[7]}", "title": "${TITLES[7]}"},
]
bookmarks_file = vault / ".obsidian/bookmarks.json"
existing = []
if bookmarks_file.exists():
    try:
        existing = json.loads(bookmarks_file.read_text()).get("items", [])
    except Exception:
        existing = []
ours_titles = {x["title"] for x in items}
ours_ctimes = {x["ctime"] for x in items}
preserved = [x for x in existing if x.get("title") not in ours_titles and x.get("ctime") not in ours_ctimes]
final = items + preserved
bookmarks_file.write_text(json.dumps({"items": final}, indent=2))
print(f"    ✔ bookmarks.json: {len(final)} items ({len(items)} ours, {len(preserved)} preserved)")
PY
done

echo ""
echo "Done. Reload each vault in Obsidian."
