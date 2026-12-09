#!/usr/bin/env bash
# Aperçu de fidélité visuelle SANS Roblox Studio : exécute le vrai WorldBuilder dans Lune (DataModel émulé),
# exporte les pièces, puis les rend dans Blender (règles de forme Roblox reproduites). Sortie : REFERENCES/apercus/.
# Limites : pas de matériaux Roblox exacts, pas d'éclairage Future, pas d'interface. Ne remplace pas un test Studio.
set -euo pipefail
cd "$(dirname "$0")/../.."
PY=${BLENDER_PY:-python3}
mkdir -p build REFERENCES/apercus
rojo build default.project.json -o build/EscapeWithADragon.rbxlx
lune run tools/preview/dump.luau build/EscapeWithADragon.rbxlx build/world.json
"$PY" tools/preview/render.py -- \
	"village,0,110,170,0,0,-40" \
	"base1,-78,55,36,-170,25,62" \
	build/world.json REFERENCES/apercus
