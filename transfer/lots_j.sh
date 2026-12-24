#!/bin/bash
# lots_j.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  ja-a01) A=1; P="ja1:1-46 ja2:1-31 jb1:1-55";;
  ja-a02) A=1; P="jb1:56-74 jb2:1-47 jc1:1-57";;
  ja-a03) A=1; P="jc1:58-73 jc2:1-51 jd1:1-43";;
  ja-a04) A=1; P="jd1:44-60 jd2:1-43 je1:1-37";;
  ja-a05) A=1; P="je1:38-48 je2:1-50 jf1:1-37";;
  ja-a06) A=1; P="jf1:38-46 jg1:1-78 jg2:1-10";;
  ja-a07) A=1; P="jg2:11-38 jh1:1-26 jh2:1-40";;
  ja-a08) A=1; P="jh2:41-49 ji1:1-50 ji2:1-37 ji3:1-2";;
  ja-a09) A=1; P="ji3:3-34 jj1:1-41 jj2:1-26";;
  ja-a10) A=1; P="jj2:27-36 jk1:1-69 jk2:1-14";;
  ja-a11) A=1; P="jk2:15-28 jk3:1-33 jl1:1-50";;
  ja-a12) A=1; P="jl1:51-55 jl2:1-33 jm1:1-58";;
  ja-a13) A=1; P="jm1:59-69 jm2:1-25 jn1:1-54 jn2:1-2";;
  ja-a14) A=1; P="jn2:3-34 jo1:1-60";;
  ja-a15) A=1; P="jo1:61-63 jo2:1-59 jp1:1-16";;
  ja-a16) A=1; P="jp1:17-66 jp2:1-33 jp3:1-1";;
  ja-a17) A=1; P="jp3:2-64 jq1:1-14";;
  ja-a18) A=1; P="jq1:15-76";;
  ja-a19) A=1; P="jq1:77-162";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/je.py exec bash transfer/setup7.sh $1 $P
