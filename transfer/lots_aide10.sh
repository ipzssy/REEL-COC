#!/bin/bash
# lots_aide10.sh sb : la fin de l'histoire recalculée (liste fixe ; les tranches déjà poussées sont sautées)
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  sb-a01) P="pn1:1-20";;
  sb-a02) P="pn1:21-40";;
  sb-a03) P="pn2:1-21";;
  sb-a04) P="pn2:22-42";;
  sb-a05) P="pn2:43-63";;
  sb-a06) P="po1:1-24";;
  sb-a07) P="po1:25-48";;
  sb-a08) P="po1:49-72";;
  sb-a09) P="po1:73-96";;
  sb-a10) P="po1:97-120";;
  sb-a11) P="po1:121-144";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
JOB=6 SCRIPT=r2bl/$1.py exec bash transfer/setup7.sh $1 $P
