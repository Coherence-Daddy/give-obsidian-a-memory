#!/usr/bin/env bash
# Local Brain — Obsidian community-plugin installer.
# Idempotent: safe to re-run; updates plugins to latest release.
#
# Usage:
#   ./install-plugins.sh "/path/to/Vault"  ["/path/to/Another Vault"]
#
# Installs: Templater, Dataview.
# After running, open the vault once and click "Settings → Community plugins
# → Turn on community plugins" — Obsidian requires that single click for
# security. The plugins are pre-staged so they'll appear ready to toggle on.

set -euo pipefail

PLUGINS=(
  "SilentVoid13/Templater:templater-obsidian"
  "blacksmithgu/obsidian-dataview:dataview"
  "zsviczian/obsidian-excalidraw-plugin:obsidian-excalidraw-plugin"
)

if [ $# -lt 1 ]; then
  echo "Usage: $0 <vault-path> [vault-path ...]" >&2
  exit 1
fi

TMP=$(mktemp -d)
trap "rm -rf '$TMP'" EXIT

fetch_plugin() {
  local repo=$1 id=$2
  echo "  fetching $id (latest from $repo)..."
  mkdir -p "$TMP/$id"
  for asset in main.js manifest.json styles.css; do
    url=$(curl -sL "https://api.github.com/repos/$repo/releases/latest" \
      | python3 -c "import sys,json; d=json.load(sys.stdin); print(next((a['browser_download_url'] for a in d.get('assets',[]) if a['name']=='$asset'),''))")
    if [ -n "$url" ]; then
      curl -sLf "$url" -o "$TMP/$id/$asset"
    fi
  done
  if [ ! -f "$TMP/$id/main.js" ] || [ ! -f "$TMP/$id/manifest.json" ]; then
    echo "    ✖ failed to fetch $id" >&2
    return 1
  fi
}

for entry in "${PLUGINS[@]}"; do
  fetch_plugin "${entry%%:*}" "${entry##*:}"
done

for VAULT in "$@"; do
  if [ ! -d "$VAULT/.obsidian" ]; then
    echo "✖ $VAULT has no .obsidian/ — is this an Obsidian vault?" >&2
    continue
  fi
  echo ""
  echo "→ Installing into: $VAULT"
  mkdir -p "$VAULT/.obsidian/plugins"
  for entry in "${PLUGINS[@]}"; do
    id="${entry##*:}"
    cp -R "$TMP/$id" "$VAULT/.obsidian/plugins/"
    echo "    ✔ $id"
  done
  python3 - "$VAULT" <<'PY'
import json, sys, pathlib
vault = pathlib.Path(sys.argv[1])
cp_file = vault / ".obsidian/community-plugins.json"
existing = []
if cp_file.exists():
    try:
        existing = json.loads(cp_file.read_text())
    except Exception:
        existing = []
for pid in ("templater-obsidian", "dataview", "obsidian-excalidraw-plugin"):
    if pid not in existing:
        existing.append(pid)
cp_file.write_text(json.dumps(existing))
print(f"    ✔ community-plugins.json: {existing}")
PY
done

echo ""
echo "Done. Next: open each vault → Settings → Community plugins → 'Turn on community plugins' (one click). Plugins are pre-staged."
