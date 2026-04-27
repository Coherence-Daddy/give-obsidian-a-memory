#!/usr/bin/env bash
# Local Brain — full vault bootstrap.
# Installs community plugins + deploys all 5 buttons into every Obsidian vault.
#
# Usage:
#   ./bootstrap-vault.sh                    # auto-discover all registered vaults
#   ./bootstrap-vault.sh "/path/to/Vault"   # one specific vault
#   ./bootstrap-vault.sh --list             # just list discovered vaults

set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
OBSIDIAN_REGISTRY="$HOME/Library/Application Support/obsidian/obsidian.json"

# 1. Determine target vaults.
if [ "${1:-}" = "--list" ]; then
  python3 - <<PY
import json, pathlib
data = json.loads(pathlib.Path("$OBSIDIAN_REGISTRY").read_text())
for v in data.get("vaults", {}).values():
    p = pathlib.Path(v["path"])
    print(f"  {'✔' if (p/'.obsidian').is_dir() else '✖'} {p}")
PY
  exit 0
fi

if [ $# -gt 0 ]; then
  VAULTS=("$@")
else
  echo "→ Auto-discovering vaults from Obsidian registry..."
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
  echo "  Found ${#VAULTS[@]} vault(s)."
fi

if [ ${#VAULTS[@]} -eq 0 ]; then
  echo "✖ No vaults to bootstrap." >&2
  exit 1
fi

echo ""
echo "═══════════════════════════════════════════"
echo " Phase 1 — Community plugins"
echo "═══════════════════════════════════════════"
"$HERE/install-plugins.sh" "${VAULTS[@]}"

echo ""
echo "═══════════════════════════════════════════"
echo " Phase 2 — Buttons (📋 🔍 🔄 📥 📂)"
echo "═══════════════════════════════════════════"
"$HERE/deploy-buttons.sh" "${VAULTS[@]}"

echo ""
echo "═══════════════════════════════════════════"
echo " Phase 3 — Index"
echo "═══════════════════════════════════════════"
"$HERE/venv/bin/python3" "$HERE/src/brain_manager.py" index-all 2>&1 | tail -5 || true

echo ""
echo "═══════════════════════════════════════════"
echo "✅ Bootstrap complete."
echo "   Reload each vault in Obsidian (Cmd+R)."
echo "   First-time-only: Settings → Community plugins → 'Turn on community plugins'."
echo "═══════════════════════════════════════════"
