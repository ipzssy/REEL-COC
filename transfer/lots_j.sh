#!/bin/bash
# lots_j.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  ja-a01) A=1; P="ja1:1-46 ja2:1-31 jb1:1-54";;
  ja-a02) A=1; P="jb1:55-74 jb2:1-47 jc1:1-52";;
  ja-a03) A=1; P="jc1:53-73 jc2:1-51 jd1:1-28";;
  ja-a04) A=1; P="jd1:29-60 jd2:1-43 je1:1-22";;
  ja-a05) A=1; P="je1:23-48 je2:1-50 jf1:1-21";;
  ja-a06) A=1; P="jf1:22-46 jg1:1-72";;
  ja-a07) A=1; P="jg1:73-78 jg2:1-38 jh1:1-26 jh2:1-22";;
  ja-a08) A=1; P="jh2:23-49 ji1:1-50 ji2:1-6";;
  ja-a09) A=1; P="ji2:7-37 ji3:1-34 jj1:1-27";;
  ja-a10) A=1; P="jj1:28-41 jj2:1-36 jk1:1-30";;
  ja-a11) A=1; P="jk1:31-69 jk2:1-28 jk3:1-11";;
  ja-a12) A=1; P="jk3:12-33 jl1:1-55 jl2:1-6";;
  ja-a13) A=1; P="jl2:7-33 jm1:1-64";;
  ja-a14) A=1; P="jm1:65-69 jm2:1-25 jn1:1-45";;
  ja-a15) A=1; P="jn1:46-54 jn2:1-34 jo1:1-32";;
  ja-a16) A=1; P="jo1:33-63 jo2:1-57";;
  ja-a17) A=1; P="jo2:58-59 jp1:1-66 jp2:1-33 jp3:1-37";;
  ja-a19) A=1; P="jp3:38-64 jq1:1-162";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/je.py exec bash transfer/setup7.sh $1 $P
