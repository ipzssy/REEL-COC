#!/bin/bash
# lots_j.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  ja-a01) A=1; P="ja1:1-46 ja2:1-31 jb1:1-53";;
  ja-a02) A=1; P="jb1:54-74 jb2:1-47 jc1:1-30";;
  ja-a03) A=1; P="jc1:31-73 jc2:1-32";;
  ja-a04) A=1; P="jc2:33-51 jd1:1-60 jd2:1-1";;
  ja-a05) A=1; P="jd2:16-43 je1:1-48 je2:1-45";;
  ja-a06) A=1; P="je2:46-50 jf1:1-46 jg1:1-77";;
  ja-a07) A=1; P="jd2:2-15 jg1:78-78 jg2:1-38 jh1:1-26 jh2:1-5 ji1:27-39";;
  ja-a08) A=1; P="jh2:6-49 ji1:1-26";;
  ja-a09) A=1; P="ji1:40-50";;
  ja-a10) A=1; P="ji2:29-37 ji3:1-34 jj1:1-41 jj2:1-36 jk1:1-34";;
  ja-a11) A=1; P="ji2:12-28 jk1:35-69 jk2:1-22";;
  ja-a12) A=1; P="jk2:23-28 jk3:1-33 jl1:1-46";;
  ja-a13) A=1; P="jl1:47-55 jl2:1-33 jm1:1-43";;
  ja-a14) A=1; P="jm1:44-69 jm2:1-25 jn1:1-39";;
  ja-a15) A=1; P="ji2:1-11 jn1:40-54 jn2:1-34 jo1:1-6";;
  ja-a16) A=1; P="jo1:7-63 jo2:1-52";;
  ja-a17) A=1; P="jo2:53-59 jp1:1-66 jp2:1-33 jp3:1-37";;
  ja-a19) A=1; P="jp3:38-64 jq1:1-162";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/je.py exec bash transfer/setup7.sh $1 $P
