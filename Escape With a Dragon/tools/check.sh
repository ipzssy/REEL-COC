#!/usr/bin/env bash
# Vérification complète : format, types (API Roblox réelle), tests logiques, build du place.
# 2026-12-22 : les étapes indépendantes tournent en parallèle (tests en 3 paquets) ; aucune vérification retirée.
set -uo pipefail
cd "$(dirname "$0")/.."
TYPES=tools/.cache/globalTypes.d.luau
[ -f "$TYPES" ] || { echo "Lancer tools/setup_toolchain.sh d'abord"; exit 2; }
rc=0
D=$(mktemp -d)
mkdir -p build
rojo sourcemap default.project.json -o sourcemap.json >"$D/sourcemap" 2>&1 || { rc=1; cat "$D/sourcemap"; }
stylua --check src tests >"$D/stylua" 2>&1 & P_STYLE=$!
luau-lsp analyze --definitions="$TYPES" --sourcemap=sourcemap.json --settings=.luau-lsp.json --base-luaurc=.luaurc src >"$D/types" 2>&1 & P_TYPES=$!
rojo build default.project.json -o build/EscapeWithADragon.rbxlx >"$D/build" 2>&1 & P_BUILD=$!
P_TESTS=()
for i in 1 2 3; do lune run tests/run part $i/3 >"$D/tests$i" 2>&1 & P_TESTS+=($!); done
echo "== StyLua"; wait $P_STYLE || rc=1; cat "$D/stylua"
echo "== luau-lsp analyze (types Roblox)"; wait $P_TYPES || rc=1; cat "$D/types"
echo "== Tests (Lune, 3 paquets en parallèle)"
for i in 1 2 3; do wait "${P_TESTS[$((i-1))]}" || rc=1; grep -v "^$" "$D/tests$i"; done
echo "Total : $(cat "$D"/tests? | sed -n 's/^\([0-9]*\) assertions OK.*/\1/p' | paste -sd+ | bc 2>/dev/null || cat "$D"/tests? | awk '/assertions OK/{s+=$1} END{print s}') assertions, suites en échec : $(cat "$D"/tests? | awk '/assertions OK/{for(i=1;i<=NF;i++) if($i=="suites") s+=$(i-1)} END{print s+0}')"
echo "== Build"; wait $P_BUILD || rc=1; cat "$D/build"
rm -rf "$D"
[ $rc -eq 0 ] && echo "TOUT EST VERT" || echo "ÉCHECS (voir ci-dessus)"; exit $rc
