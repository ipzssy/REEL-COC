#!/bin/bash
# lots_aide12.sh <lot> : tranches d'une machine en retard confiées à d'autres (liste fixe ; les tranches déjà poussées sont sautées)
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  zq-a16) P="zk4:1-9";;
  zq-a17) P="zk4:10-20";;
  zq-a19) P="zk4:21-31";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
JOB=6 SCRIPT=r2bl/$1.py exec bash transfer/setup7.sh $1 $P
