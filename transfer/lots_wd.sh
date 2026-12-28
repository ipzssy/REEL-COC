#!/bin/bash
# lots_wd.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  wd-a01) A=1; P="aa1:1-47 aa2:1-8";;
  wd-a02) A=1; P="aa2:9-43 ab2:1-41";;
  wd-a03) A=1; P="ab2:42-52 ab1:1-28 ab3:1-26 ac1:1-37 ac2:1-22";;
  wd-a04) A=1; P="ac2:23-50 ad1:1-29";;
  wd-a05) A=1; P="ad1:30-87 ad2:1-16";;
  wd-a06) A=1; P="ad2:17-40 ae1:1-43 ae2:1-19";;
  wd-a07) A=1; P="ae2:20-41 af1:1-47 af2:1-39 ag1:1-20";;
  wd-a08) A=1; P="ag1:21-44 ag2:1-39 ah1:1-45 ah2:1-26";;
  wd-a09) A=1; P="ah2:27-55 ai1:1-37";;
  wd-a10) A=1; P="ai1:38-44 ai2:1-47 aj1:1-9";;
  wd-a11) A=1; P="aj1:10-41 aj2:1-34";;
  wd-a12) A=1; P="aj2:35-42 ak1:1-43 ak2:1-26 al1:1-1";;
  wd-a13) A=1; P="al1:2-44 al2:1-21";;
  wd-a14) A=1; P="al2:22-28 am1:1-39 am2:1-47 an1:1-6";;
  wd-a15) A=1; P="an1:7-54 an2:1-13";;
  wd-a16) A=1; P="an2:14-27 an3:1-21";;
  wd-a17) A=1; P="an3:22-25 ao1:1-62 ao2:1-35";;
  wd-a19) A=1; P="ao2:36-122";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/wd.py exec bash transfer/setup7.sh $1 $P
