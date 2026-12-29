#!/bin/bash
# lots_aide15.sh <lot> : début de quatre vidéos, repris par cinq machines (liste fixe ; les tranches déjà poussées sont sautées)
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  zo-a09) P="ua1:1-46";;
  zo-a10) P="ua2:1-30 ub1:1-19";;
  yo-a11) P="va1:1-42";;
  yo-a19) P="va2:1-31 vb1:1-15";;
  bq-a12) P="wa1:1-39";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
JOB=6 SCRIPT=r2bl/$1.py exec bash transfer/setup7.sh $1 $P
