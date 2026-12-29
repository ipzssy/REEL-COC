#!/bin/bash
# lots_aide13.sh <lot> : un plan corrigé à recalculer, partagé entre six machines (liste fixe ; les tranches déjà poussées sont sautées)
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  ku-a12) P="nl1:2-10";;
  ku-a02) P="nl1:11-19";;
  ku-a03) P="nl1:20-28";;
  ku-a05) P="nl1:29-37";;
  ku-a09) P="nl1:38-46";;
  ku-a17) P="nl1:47-54";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
JOB=6 SCRIPT=r2bl/$1.py exec bash transfer/setup7.sh $1 $P
