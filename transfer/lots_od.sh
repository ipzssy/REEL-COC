#!/bin/bash
# lots_od.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  od-a01) A=1; P="ja1:1-36";;
  od-a02) A=1; P="ja1:37-39 ja2:1-33 jb1:1-22";;
  od-a03) A=1; P="jb1:23-60 jb2:1-31 jb3:1-28";;
  od-a04) A=1; P="jb3:29-41 jc1:1-34 jc2:1-28";;
  od-a05) A=1; P="jc2:29-43 jd1:1-46 jd2:1-39";;
  od-a06) A=1; P="jd2:40-50 jd3:1-28 jd4:1-50 je1:1-12";;
  od-a07) A=1; P="je1:13-31 je2:1-10";;
  od-a08) A=1; P="je2:11-53 jf1:1-48";;
  od-a09) A=1; P="jf1:49-55 jf2:1-58 jg1:1-5";;
  od-a10) A=1; P="jg1:6-48";;
  od-a11) A=1; P="jg1:49-52 jg2:1-78";;
  od-a12) A=1; P="jg2:79-80 jh1:1-35 jh2:1-49 jh3:1-4";;
  od-a13) A=1; P="jh3:5-25 jh4:1-34 ji1:1-33";;
  od-a14) A=1; P="ji1:34-77 jj1:1-34";;
  od-a15) A=1; P="jj1:35-57 jj2:1-55";;
  od-a16) A=1; P="jj2:56-64 jk1:1-33 jk2:1-28";;
  od-a17) A=1; P="jk2:29-42 jl1:1-32 jl2:1-43";;
  od-a19) A=1; P="jl2:44-133";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/od.py exec bash transfer/setup7.sh $1 $P
