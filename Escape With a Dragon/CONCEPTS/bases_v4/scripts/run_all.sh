#!/bin/sh
# Rend les 3 concepts V4 (10 vues chacun), un seul Blender à la fois (PC à 8 Go de RAM), puis plans et planches.
# Usage : sh scripts/run_all.sh [rapide]      (VUES=aerien_6,vol pour ne rendre que certaines vues)
BL="C:/Program Files/Blender Foundation/Blender 4.5/blender.exe"
cd "$(dirname "$0")"
for c in sanctuaire forteresse celeste; do
  "$BL" -b -P "concept_$c.py" -- 0 ../rendus $1 > "../rendus/journal_$c.txt" 2>&1
  echo "$c : $(grep -c 'rendu :' ../rendus/journal_$c.txt) rendus"
done
python planche.py
