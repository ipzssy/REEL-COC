#!/bin/bash
# lots_p.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case $1-$SUB in
  pa-a01) A=1; P="pa1:1-42 pa2:1-42";;
  pa-a02) A=1; P="pa2:43-51 pb1:1-47 pb2:1-28";;
  pa-a03) A=1; P="pb2:29-55 pc1:1-33 pc2:1-25";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/me.py exec bash transfer/setup7.sh $1 $P
