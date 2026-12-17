#!/bin/sh
# Rend les 9 configurations (3 concepts × 4/6/8 emplacements), un seul Blender à la fois (PC à 8 Go de RAM).
BL="C:/Program Files/Blender Foundation/Blender 4.5/blender.exe"
cd "$(dirname "$0")"
for c in sanctuaire forteresse celeste; do
  for n in 4 6 8; do
    "$BL" -b -P "concept_$c.py" -- $n ../rendus $1 > "../rendus/journal_${c}_$n.txt" 2>&1
    echo "$c $n : $(grep -c 'rendu :' ../rendus/journal_${c}_$n.txt) rendus"
  done
done
python plans_annotes.py
python planche.py
