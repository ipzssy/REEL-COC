#!/bin/bash
# lots_j.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  ja-a01) A=1; P="ja1:1-46 ja2:1-31 jb1:1-48";;
  ja-a02) A=1; P="jb1:49-74 jb2:1-47 jc1:1-42";;
  ja-a03) A=1; P="jc1:43-73 jc2:1-51 jd1:1-23";;
  ja-a04) A=1; P="jd1:24-60 jd2:1-43 je1:1-12";;
  ja-a05) A=1; P="je1:13-48 je2:1-50 jf1:1-6";;
  ja-a06) A=1; P="jf1:7-46 jg1:1-53";;
  ja-a07) A=1; P="jg1:54-78 jg2:1-38 jh1:1-26 jh2:1-1";;
  ja-a08) A=1; P="jh2:2-49 ji1:1-36";;
  ja-a09) A=1; P="ji1:37-50 ji2:1-37 ji3:1-34 jj1:1-7";;
  ja-a10) A=1; P="jj1:8-41 jj2:1-36 jk1:1-19";;
  ja-a11) A=1; P="jk1:20-69 jk2:1-28 jk3:1-12";;
  ja-a12) A=1; P="jk3:13-33 jl1:1-55 jl2:1-8";;
  ja-a13) A=1; P="jl2:9-33 jm1:1-59";;
  ja-a14) A=1; P="jm1:60-69 jm2:1-25 jn1:1-50";;
  ja-a15) A=1; P="jn1:51-54 jn2:1-34 jo1:1-36";;
  ja-a16) A=1; P="jo1:37-63 jo2:1-54";;
  ja-a17) A=1; P="jo2:55-59 jp1:1-66 jp2:1-27";;
  ja-a18) A=1; P="jp2:28-33 jp3:1-58";;
  ja-a19) A=1; P="jp3:59-64 jq1:1-162";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/je.py exec bash transfer/setup7.sh $1 $P
