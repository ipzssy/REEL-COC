#!/bin/bash
# lots_aide14.sh <lot> : deux plans corrigés à recalculer, partagés entre six machines (liste fixe ; les tranches déjà poussées sont sautées)
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  hg-a04) P="qi2:1-24";;
  hg-a06) P="qi2:25-49";;
  hg-a08) P="qi2:50-66 qj1:1-8";;
  hg-a13) P="qj1:9-33";;
  hg-a15) P="qj1:34-57";;
  hg-a16) P="qj1:58-81";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
JOB=6 SCRIPT=r2bl/$1.py exec bash transfer/setup7.sh $1 $P
