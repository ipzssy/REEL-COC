#!/bin/bash
# lots_j.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  ja-a01) A=1; P="ja1:1-46 ja2:1-31 jb1:1-50";;
  ja-a02) A=1; P="jb1:51-74 jb2:1-47 jc1:1-48";;
  ja-a03) A=1; P="jc1:49-73 jc2:1-51 jd1:1-29";;
  ja-a04) A=1; P="jd1:30-60 jd2:1-43 je1:1-21";;
  ja-a05) A=1; P="je1:22-48 je2:1-50 jf1:1-18";;
  ja-a06) A=1; P="jf1:19-46 jg1:1-66";;
  ja-a07) A=1; P="jg1:67-78 jg2:1-38 jh1:1-26 jh2:1-16";;
  ja-a08) A=1; P="jh2:17-49 ji1:1-50 ji2:1-3";;
  ja-a09) A=1; P="ji2:4-37 ji3:1-34 jj1:1-25";;
  ja-a10) A=1; P="jj1:26-41 jj2:1-36 jk1:1-39";;
  ja-a11) A=1; P="jk1:40-69 jk2:1-28 jk3:1-33 jl1:1-2";;
  ja-a12) A=1; P="jl1:3-55 jl2:1-32";;
  ja-a13) A=1; P="jl2:33-33 jm1:1-69 jm2:1-16";;
  ja-a14) A=1; P="jm2:17-25 jn1:1-54 jn2:1-25";;
  ja-a15) A=1; P="jn2:26-34 jo1:1-63 jo2:1-2";;
  ja-a16) A=1; P="jo2:3-59 jp1:1-26";;
  ja-a17) A=1; P="jp1:27-66 jp2:1-33 jp3:1-3";;
  ja-a18) A=1; P="jp3:4-64 jq1:1-3";;
  ja-a19) A=1; P="jq1:4-162";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/je.py exec bash transfer/setup7.sh $1 $P
