#!/usr/bin/env bash
# Vérification complète : format, types (API Roblox réelle), tests logiques, build du place.
set -uo pipefail
cd "$(dirname "$0")/.."
TYPES=tools/.cache/globalTypes.d.luau
[ -f "$TYPES" ] || { echo "Lancer tools/setup_toolchain.sh d'abord"; exit 2; }
rc=0
echo "== StyLua"; stylua --check src tests || rc=1
echo "== Sourcemap"; rojo sourcemap default.project.json -o sourcemap.json || rc=1
echo "== luau-lsp analyze (types Roblox)"
luau-lsp analyze --definitions="$TYPES" --sourcemap=sourcemap.json --settings=.luau-lsp.json --base-luaurc=.luaurc src || rc=1
echo "== Tests (Lune)"; lune run tests/run || rc=1
echo "== Build"; mkdir -p build && rojo build default.project.json -o build/EscapeWithADragon.rbxlx || rc=1
[ $rc -eq 0 ] && echo "TOUT EST VERT" || echo "ÉCHECS (voir ci-dessus)"; exit $rc
