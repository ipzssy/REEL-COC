#!/bin/bash
# lots_ef.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  ef-a01) A=1; P="ja1:1-43 ja2:1-37 jb1:1-9";;
  ef-a02) A=1; P="jb1:10-37 jb2:1-39 jc1:1-1";;
  ef-a03) A=1; P="jc1:2-75 jc2:1-31 jd1:1-27";;
  ef-a04) A=1; P="jd1:28-70 jd2:1-29";;
  ef-a05) A=1; P="jd2:30-56 jd3:1-45 je1:1-43 je2:1-34";;
  ef-a06) A=1; P="jf1:1-50";;
  ef-a07) A=1; P="jf1:51-53 jg1:1-38 jg2:1-13";;
  ef-a08) A=1; P="jg2:14-59 jh1:1-56 ji1:1-12";;
  ef-a09) A=1; P="ji1:13-50 ji2:1-34 jj1:1-21";;
  ef-a10) A=1; P="jj1:22-91 jk1:1-24";;
  ef-a11) A=1; P="jk1:25-48 jk2:1-36 jl1:1-12";;
  ef-a12) A=1; P="jl1:13-72 jm1:1-38";;
  ef-a13) A=1; P="jm1:39-66 jm2:1-30 jm3:1-23";;
  ef-a14) A=1; P="jm3:24-43 jn1:1-46 jn2:1-14";;
  ef-a15) A=1; P="jn2:15-59 jo1:1-17";;
  ef-a16) A=1; P="jo1:18-33 jo2:1-69";;
  ef-a17) A=1; P="jo2:70-77";;
  ef-a19) A=1; P="jo2:78-114";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/ef.py exec bash transfer/setup7.sh $1 $P
