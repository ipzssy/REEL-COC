#!/bin/bash
# lots_aide9.sh dx|sb : trois scènes recalculées avec les mains ouvertes (liste fixe ; les tranches déjà poussées sont sautées)
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  dx-a03) P="lf1:1-35";;
  dx-a04) P="lf1:36-69";;
  dx-a05) P="lm2:1-24";;
  dx-a06) P="lm2:25-47";;
  sb-a07) P="pb3:1-22";;
  sb-a10) P="pb3:23-44";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
JOB=6 SCRIPT=r2bl/$1.py exec bash transfer/setup7.sh $1 $P
