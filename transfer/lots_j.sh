#!/bin/bash
# lots_j.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  ja-a01) A=1; P="ja1:1-46 ja2:1-31 jb1:1-47";;
  ja-a02) A=1; P="jb1:48-74 jb2:1-47 jc1:1-39";;
  ja-a03) A=1; P="jc1:40-73 jc2:1-51 jd1:1-18";;
  ja-a04) A=1; P="jd1:19-60 jd2:1-43 je1:1-6";;
  ja-a05) A=1; P="je1:7-48 je2:1-49";;
  ja-a06) A=1; P="je2:50-50 jf1:1-46 jg1:1-44";;
  ja-a07) A=1; P="jg1:45-78 jg2:1-38 jh1:1-18";;
  ja-a08) A=1; P="jh1:19-26 jh2:1-49 ji1:1-25";;
  ja-a09) A=1; P="ji1:26-50 ji2:1-37 ji3:1-29";;
  ja-a10) A=1; P="ji3:30-34 jj1:1-41 jj2:1-36 jk1:1-5";;
  ja-a11) A=1; P="jk1:6-69 jk2:1-26";;
  ja-a12) A=1; P="jk2:27-28 jk3:1-33 jl1:1-47";;
  ja-a13) A=1; P="jl1:48-55 jl2:1-33 jm1:1-42";;
  ja-a14) A=1; P="jm1:43-69 jm2:1-25 jn1:1-33";;
  ja-a15) A=1; P="jn1:34-54 jn2:1-34 jo1:1-18";;
  ja-a16) A=1; P="jo1:19-63 jo2:1-34";;
  ja-a17) A=1; P="jo2:35-59 jp1:1-48";;
  ja-a18) A=1; P="jp1:49-66 jp2:1-33 jp3:1-11";;
  ja-a19) A=1; P="jp3:12-64 jq1:1-162";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/je.py exec bash transfer/setup7.sh $1 $P
