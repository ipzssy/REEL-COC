#!/bin/bash
# lots_pk.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  pk-a01) A=1; P="za1:1-78 za2:1-49 zb1:1-5";;
  pk-a02) A=1; P="zb1:6-36 zb2:1-43 zc1:1-36";;
  pk-a03) A=1; P="zc1:37-62 zc2:1-37 zd1:1-28";;
  pk-a04) A=1; P="zd1:29-38 zd2:1-46 ze1:1-41 ze2:1-61";;
  pk-a05) A=1; P="zf1:1-50 zf2:1-42";;
  pk-a06) A=1; P="zf2:43-49 zg1:1-82 zh1:1-4";;
  pk-a07) A=1; P="zh1:5-50 zh2:1-45";;
  pk-a08) A=1; P="zh2:46-61 zi1:1-39 zi2:1-32 zj1:1-4";;
  pk-a09) A=1; P="zj1:5-61";;
  pk-a10) A=1; P="zj1:62-78 zk1:1-59 zk2:1-50 zl1:1-2";;
  pk-a11) A=1; P="zl1:3-37 zl2:1-44 zm1:1-3";;
  pk-a12) A=1; P="zm1:4-69 zn1:1-26";;
  pk-a13) A=1; P="zn1:27-45 zn2:1-38";;
  pk-a14) A=1; P="zn2:39-41 zo1:1-65 zp1:1-35";;
  pk-a15) A=1; P="zp1:36-49 zp2:1-41 zq1:1-18";;
  pk-a16) A=1; P="zq1:19-44 zq2:1-62";;
  pk-a17) A=1; P="zq2:63-63 zr1:1-76 zr2:1-38";;
  pk-a19) A=1; P="zr2:39-128";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/pk.py exec bash transfer/setup7.sh $1 $P
