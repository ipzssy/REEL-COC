#!/bin/bash
# lots_so.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  so-a01) A=1; P="ja1:1-37 ja2:1-49 jb1:1-18";;
  so-a02) A=1; P="jb1:19-31 jb2:1-34 jb3:1-52 jc1:1-11";;
  so-a03) A=1; P="jc1:12-31 jc2:1-42 jd1:1-35 jd2:1-19 jd3:1-21";;
  so-a04) A=1; P="jd3:22-48 je1:1-56";;
  so-a05) A=1; P="je1:57-68 jf1:1-41 jf2:1-40 jf3:1-51 jg1:1-3";;
  so-a06) A=1; P="jg1:4-39 jg2:1-47 jh1:1-14";;
  so-a07) A=1; P="jh1:15-52 jh2:1-40 ji1:1-52 ji2:1-10";;
  so-a08) A=1; P="ji2:11-27 ji3:1-51 jj1:1-23";;
  so-a09) A=1; P="jj1:24-48 jj2:1-14";;
  so-a10) A=1; P="jj2:15-46 jk1:1-58 jk2:1-37";;
  so-a11) A=1; P="jk2:38-55 jl1:1-80 jl2:1-4";;
  so-a12) A=1; P="jl2:5-36 jm1:1-48 jm2:1-25 jm3:1-61 jn1:1-8";;
  so-a13) A=1; P="jn1:9-48 jn2:1-64";;
  so-a14) A=1; P="jn2:65-77 jo1:1-32 jo2:1-43";;
  so-a15) A=1; P="jo2:44-67 jp1:1-44 jp2:1-22 jp3:1-25 jp4:1-2";;
  so-a16) A=1; P="jp4:3-29 jp5:1-26 jq1:1-35 jq2:1-10";;
  so-a17) A=1; P="jq2:11-41 jr1:1-53 jr2:1-2";;
  so-a19) A=1; P="jr2:3-57 js1:1-34 js2:1-104";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/so.py exec bash transfer/setup7.sh $1 $P
