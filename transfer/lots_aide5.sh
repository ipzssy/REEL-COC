#!/bin/bash
# lots_aide5.sh tb2 : dernier plan de tb refait (liste fixe ; les tranches déjà poussées sont sautées)
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  tb2-a01) P="zs2:1-19";;
  tb2-a08) P="zs2:20-38";;
  tb2-a09) P="zs2:39-57";;
  tb2-a10) P="zs2:58-76";;
  tb2-a11) P="zs2:77-95";;
  tb2-a12) P="zs2:96-113";;
  bl2-a17) P="de2:1-17";;
  bl2-a19) P="de2:18-33";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
JOB=6 SCRIPT=r2bl/${1%2}.py exec bash transfer/setup7.sh $1 $P
