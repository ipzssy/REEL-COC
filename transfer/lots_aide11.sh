#!/bin/bash
# lots_aide11.sh <lot> : tranches d'une machine en retard confiées à d'autres (liste fixe ; les tranches déjà poussées sont sautées)
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  zq-a05) P="za1:1-42";;
  zq-a07) P="za2:1-19";;
  wd-a08) P="aa1:1-47";;
  wd-a09) P="aa2:1-8";;
  vc-a10) P="ba1:1-8 ba1:9-38";;
  jm-a11) P="yb2:1-32";;
  jm-a12) P="yb1:1-38";;
  vc-a13) P="bb3:1-46";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
JOB=6 SCRIPT=r2bl/$1.py exec bash transfer/setup7.sh $1 $P
