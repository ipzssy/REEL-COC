#!/bin/bash
# lots_j.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case $1-$SUB in
  ja-a01) A=1; P="ja1:1-46 ja2:1-31 jb1:1-18";;
  ja-a02) A=1; P="jb1:19-74 jb2:1-39";;
  ja-a03) A=1; P="jb2:40-47 jc1:1-73 jc2:1-14";;
  ja-a04) A=1; P="jc2:15-51 jd1:1-58";;
  ja-a05) A=1; P="jd1:59-60 jd2:1-43 je1:1-48 je2:1-2";;
  ja-a06) A=1; P="je2:3-50 jf1:1-46 jg1:1-1";;
  ja-a07) A=1; P="jg1:2-78 jg2:1-18";;
  ja-a08) A=1; P="jg2:19-38 jh1:1-26 jh2:1-49";;
  ja-a09) A=1; P="ji1:1-50 ji2:1-37 ji3:1-8";;
  ja-a10) A=1; P="ji3:9-34 jj1:1-41 jj2:1-28";;
  ja-a11) A=1; P="jj2:29-36 jk1:1-69 jk2:1-18";;
  ja-a12) A=1; P="jk2:19-28 jk3:1-33 jl1:1-52";;
  ja-a13) A=1; P="jl1:53-55 jl2:1-33 jm1:1-59";;
  ja-a14) A=1; P="jm1:60-69 jm2:1-25 jn1:1-54 jn2:1-6";;
  ja-a15) A=1; P="jn2:7-34 jo1:1-63 jo2:1-4";;
  ja-a16) A=1; P="jo2:5-59 jp1:1-40";;
  ja-a17) A=1; P="jp1:41-66 jp2:1-33 jp3:1-36";;
  ja-a18) A=1; P="jp3:37-64 jq1:1-67";;
  ja-a19) A=1; P="jq1:68-162";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/je.py exec bash transfer/setup7.sh $1 $P
