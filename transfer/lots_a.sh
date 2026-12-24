#!/bin/bash
# lots_a.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  ms-a01) A=1; P="aa1:1-40 aa2:1-48 ab1:1-31 ab2:1-26";;
  ms-a02) A=1; P="ab2:27-31 ab3:1-40 ac1:1-31 ac2:1-35 ac3:1-14";;
  ms-a03) A=1; P="ac3:15-45 ad1:1-57 ad2:1-21";;
  ms-a04) A=1; P="ad2:22-52 ae1:1-34 ae2:1-38";;
  ms-a05) A=1; P="ae2:39-66 af1:1-67 af2:1-12";;
  ms-a06) A=1; P="af2:13-64 ag1:1-27 ag2:1-29";;
  ms-a07) A=1; P="ag2:30-59 ah1:1-44 ah2:1-30";;
  ms-a08) A=1; P="ah2:31-32 ah3:1-44 ai1:1-50 ai2:1-2";;
  ms-a09) A=1; P="ai2:3-67 aj1:1-10";;
  ms-a10) A=1; P="aj1:11-53 aj2:1-43 ak1:1-13";;
  ms-a11) A=1; P="ak1:14-63 ak2:1-41";;
  ms-a12) A=1; P="ak2:42-65 al1:1-46 al2:1-28";;
  ms-a13) A=1; P="al2:29-39 am1:1-28 am2:1-64";;
  ms-a14) A=1; P="an1:1-34 an2:1-45 ao1:1-10";;
  ms-a15) A=1; P="ao1:11-34 ao2:1-43 ao3:1-15";;
  ms-a16) A=1; P="ao3:16-27 ap1:1-52 ap2:1-36";;
  ms-a17) A=1; P="ap2:37-53 aq1:1-65 aq2:1-19";;
  ms-a19) A=1; P="aq2:20-33 aq3:1-98";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/ms.py exec bash transfer/setup7.sh $1 $P
