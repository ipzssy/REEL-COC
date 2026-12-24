#!/bin/bash
# lots_j.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  ja-a01) A=1; P="ja1:1-46 ja2:1-31 jb1:1-24";;
  ja-a02) A=1; P="jb1:25-74 jb2:1-47 jc1:1-12";;
  ja-a03) A=1; P="jc1:13-73 jc2:1-30";;
  ja-a04) A=1; P="jc2:31-51 jd1:1-60 jd2:1-8";;
  ja-a05) A=1; P="jd2:9-43 je1:1-48 je2:1-6";;
  ja-a06) A=1; P="je2:7-50 jf1:1-46 jg1:1-24";;
  ja-a07) A=1; P="jg1:25-78 jg2:1-31";;
  ja-a08) A=1; P="jg2:32-38 jh1:1-26 jh2:1-49 ji1:1-3";;
  ja-a09) A=1; P="ji1:4-50 ji2:1-28";;
  ja-a10) A=1; P="ji2:29-37 ji3:1-34 jj1:1-41 jj2:1-36 jk1:1-34";;
  ja-a11) A=1; P="jk1:35-69 jk2:1-28 jk3:1-9";;
  ja-a12) A=1; P="jk3:10-33 jl1:1-54";;
  ja-a13) A=1; P="jl1:55-55 jl2:1-33 jm1:1-48";;
  ja-a14) A=1; P="jm1:49-69 jm2:1-25 jn1:1-24";;
  ja-a15) A=1; P="jn1:25-54 jn2:1-34 jo1:1-4";;
  ja-a16) A=1; P="jo1:5-63 jo2:1-52";;
  ja-a17) A=1; P="jo2:53-59 jp1:1-66 jp2:1-33 jp3:1-37";;
  ja-a19) A=1; P="jp3:38-64 jq1:1-162";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/je.py exec bash transfer/setup7.sh $1 $P
