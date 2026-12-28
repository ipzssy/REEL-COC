#!/bin/bash
# lots_aide8.sh tp|dx|vp|rb : tranches de a01 reprises par d'autres (liste fixe ; les tranches déjà poussées sont sautées)
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  tp-a08) P="na1:1-40";;
  tp-a09) P="na2:1-32";;
  dx-a11) P="la1:1-40";;
  dx-a12) P="la2:1-26";;
  vp-a14) P="qa1:1-57";;
  vp-a15) P="qa2:1-52 qb1:1-12";;
  rb-a16) P="ma1:1-59";;
  rb-a13) P="ma2:1-50";;
  rb-a19) P="mb1:1-10";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
JOB=6 SCRIPT=r2bl/$1.py exec bash transfer/setup7.sh $1 $P
