#!/bin/bash
# lots_aide2.sh mz : coup de main pour « Le musée de demain » (liste fixe ; les tranches déjà poussées sont sautées)
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  mz-a08) P="ma1:1-44 ma2:1-27 ma3:1-36";;
  mz-a09) P="mb1:1-51 mb1:52-71 mb2:1-38";;
  mz-a14) P="mb3:1-32 mc1:1-35 mc2:1-11";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
JOB=6 SCRIPT=r2bl/mz.py exec bash transfer/setup7.sh mz $P
