#!/bin/bash
# lots_a.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  ms-a01) A=1; P="aa1:1-40 aa2:1-48 ab1:1-31 ab2:1-29";;
  ms-a02) A=1; P="ab2:30-31 ab3:1-40 ac1:1-31 ac2:1-35 ac3:1-21";;
  ms-a03) A=1; P="ac3:22-45 ad1:1-57 ad2:1-24";;
  ms-a04) A=1; P="ad2:25-52 ae1:1-34 ae2:1-43";;
  ms-a05) A=1; P="ae2:44-66 af1:1-67 af2:1-18";;
  ms-a06) A=1; P="af2:19-64 ag1:1-27 ag2:1-39";;
  ms-a07) A=1; P="ag2:40-59 ah1:1-44 ah2:1-32 ah3:1-11";;
  ms-a08) A=1; P="ah3:12-44 ai1:1-50 ai2:1-17";;
  ms-a09) A=1; P="ai2:18-67 aj1:1-26";;
  ms-a10) A=1; P="aj1:27-53 aj2:1-43 ak1:1-31";;
  ms-a11) A=1; P="ak1:32-63 ak2:1-56";;
  ms-a12) A=1; P="ak2:57-65 al1:1-46 al2:1-39 am1:1-6";;
  ms-a13) A=1; P="am1:7-28 am2:1-64 an1:1-16";;
  ms-a14) A=1; P="an1:17-34 an2:1-45 ao1:1-23";;
  ms-a15) A=1; P="ao1:24-34 ao2:1-43 ao3:1-27 ap1:1-4";;
  ms-a16) A=1; P="ap1:5-52 ap2:1-53";;
  ms-a17) A=1; P="aq1:1-65 aq2:1-33";;
  ms-a19) A=1; P="aq3:1-98";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/ms.py exec bash transfer/setup7.sh $1 $P
