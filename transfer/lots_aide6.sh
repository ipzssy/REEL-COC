#!/bin/bash
# lots_aide6.sh ef2 : quatre plans de ef refaits (liste fixe ; les tranches déjà poussées sont sautées)
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  ef2-a04) P="jm2:1-22";;
  ef2-a06) P="jm2:23-30 jm3:1-14";;
  ef2-a08) P="jm3:15-36";;
  ef2-a09) P="jm3:37-43 jo1:1-15";;
  ef2-a10) P="jo1:16-33 jo2:1-4";;
  ef2-a12) P="jo2:5-26";;
  ef2-a13) P="jo2:27-48";;
  ef2-a14) P="jo2:49-70";;
  ef2-a15) P="jo2:71-92";;
  ef2-a16) P="jo2:93-114";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
JOB=6 SCRIPT=r2bl/${1%2}.py exec bash transfer/setup7.sh $1 $P
