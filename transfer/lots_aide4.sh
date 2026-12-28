#!/bin/bash
# lots_aide4.sh <lot> : coup de main pour les tranches de a01 (liste fixe ; les tranches déjà poussées sont sautées)
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  pg-a05) P="xa1:1-35 xa2:1-35";;
  pg-a14) P="xb1:1-26 xb2:1-27 xb3:1-36";;
  pg-a09) P="xc1:1-49 xc2:1-43";;
  pg-a11) P="xd1:1-29";;
  dj-a11) P="ya1:1-33 ya2:1-13";;
  tb-a07) P="za1:1-25 za2:1-81";;
  tb-a03) P="zb1:1-59 zb2:1-15";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
JOB=6 SCRIPT=r2bl/$1.py exec bash transfer/setup7.sh $1 $P
