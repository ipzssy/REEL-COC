#!/bin/bash
# lots_lv.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  lv-a01) A=1; P="aa1:1-8";;
  lv-a02) A=1; P="aa1:9-30 aa2:1-52 ab4:1-61 ab1:1-14";;
  lv-a03) A=1; P="ab1:15-46 ab2:1-27";;
  lv-a04) A=1; P="ab2:28-46 ab3:1-32 ac1:1-42 ac2:1-48 ad1:1-43";;
  lv-a05) A=1; P="ad1:44-54 ae1:1-43 ae2:1-34 af1:1-3";;
  lv-a06) A=1; P="af1:4-50 ag1:1-35 ag2:1-28 ag3:1-43";;
  lv-a07) A=1; P="ah1:1-55 ai1:1-69 ai2:1-27";;
  lv-a08) A=1; P="ai2:28-35";;
  lv-a09) A=1; P="ai2:36-43";;
  lv-a10) A=1; P="ai2:44-49 ai3:1-31 aj1:1-88 ak1:1-39";;
  lv-a11) A=1; P="ak2:1-41";;
  lv-a12) A=1; P="ak2:42-52 al1:1-38 al2:1-32 am1:1-51 am2:1-42";;
  lv-a13) A=1; P="am2:43-73 an1:1-52 an2:1-69 ao1:1-1";;
  lv-a14) A=1; P="ao1:2-28";;
  lv-a15) A=1; P="ao1:29-51";;
  lv-a16) A=1; P="ao1:52-57 ap1:1-73 aq1:1-8";;
  lv-a17) A=1; P="aq1:9-82 aq2:1-62";;
  lv-a19) A=1; P="aq2:63-123";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/lv.py exec bash transfer/setup7.sh $1 $P
