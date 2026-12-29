#!/bin/bash
# lots_aide16.sh <lot> : début de deux vidéos, repris par trois machines (liste fixe ; les tranches déjà poussées sont sautées)
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  wh-a09) P="tb1:1-28";;
  wh-a11) P="tb1:29-55";;
  hd-a10) P="xa1:1-8";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
JOB=6 SCRIPT=r2bl/$1.py exec bash transfer/setup7.sh $1 $P
