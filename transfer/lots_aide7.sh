#!/bin/bash
# lots_aide7.sh tt2|ft2 : images refaites (liste fixe ; les tranches déjà poussées sont sautées)
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  tt2-a03) P="kg1:33-46";;
  tt2-a04) P="kg1:47-56 kg2:21-21";;
  tt2-a05) P="kk2:1-14";;
  tt2-a06) P="kk2:15-28";;
  tt2-a08) P="kk2:29-42";;
  tt2-a09) P="kk2:43-55";;
  tt2-a10) P="kp2:29-43";;
  tt2-a11) P="kp2:44-58";;
  tt2-a12) P="kp2:59-73";;
  tt2-a13) P="kp2:74-88";;
  tt2-a14) P="kp2:89-103";;
  tt2-a15) P="kp2:104-117";;
  ft2-a16) P="of2:1-16";;
  ft2-a17) P="of2:17-31";;
  ft2-a19) P="of2:32-46 ok2:22-22 ok2:44-44";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
JOB=6 SCRIPT=r2bl/${1%2}.py exec bash transfer/setup7.sh $1 $P
