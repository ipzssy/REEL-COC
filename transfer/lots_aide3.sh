#!/bin/bash
# lots_aide3.sh <lot> : coup de main pour les tranches de a01 et a02 (liste fixe ; les tranches déjà poussées sont sautées)
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  bi-a09) P="gb1:1-45 gb2:1-20";;
  mu-a12) P="la1:1-58";;
  mu-a03) P="la2:1-53";;
  mu-a19) P="lb1:1-49";;
  so-a08) P="ja1:1-37 ja2:1-49 jb1:1-18";;
  pn-a10) P="ka1:1-49 ka2:1-36 kb1:1-34 kb2:1-10";;
  pn-a05) P="kb2:11-62 kc1:1-43 kc2:1-58";;
  ds-a11) P="ma1:1-57 ma2:1-13";;
  ds-a14) P="ma2:14-39 ma3:1-35 mb1:1-24";;
  vi-a07) P="na1:1-64 na2:1-34";;
  vi-a15) P="na3:1-38 nb1:1-35";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
JOB=6 SCRIPT=r2bl/$1.py exec bash transfer/setup7.sh $1 $P
