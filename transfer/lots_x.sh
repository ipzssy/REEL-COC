#!/bin/bash
# lots_x.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case $1-$SUB in
  xa-a01) A=1; P="xa1:1-45 xa2:1-44";;
  xa-a02) A=1; P="xa2:45-49 xb1:1-50 xb2:1-34";;
  xa-a03) A=1; P="xb2:35-52 xc1:1-46 xc2:1-26";;
  xa-a04) A=1; P="xc2:27-49 xc3:1-63 xd1:1-3";;
  xa-a05) A=1; P="xd1:4-54 xd2:1-39";;
  xa-a06) A=1; P="xd2:40-68 xe1:1-38 xe2:1-22";;
  xa-a07) A=1; P="xe2:23-72 xf1:1-39";;
  xa-a08) A=1; P="xf1:40-60 xg1:1-44 xg2:1-25";;
  xa-a09) A=1; P="xg2:26-54 xh1:1-50 xh2:1-10";;
  xa-a10) A=1; P="xh2:11-54 xi1:1-40 xj1:1-6";;
  xa-a11) A=1; P="xj1:7-28 xj2:1-22 xj3:1-42 xj4:1-3";;
  xa-a12) A=1; P="xj4:4-36 xk1:1-57";;
  xa-a13) A=1; P="xk1:58-68 xk2:1-50 xl1:1-28";;
  xa-a14) A=1; P="xl2:1-38 xm1:1-51";;
  xa-a15) A=1; P="xm1:52-76 xm2:1-65";;
  xa-a16) A=1; P="xm2:66-72 xn1:1-39 xn2:1-40 xo1:1-3";;
  xa-a17) A=1; P="xo1:4-27 xo2:1-27 xp1:1-39";;
  xa-a18) A=1; P="xp1:40-68 xq1:1-56 xq2:1-4";;
  xa-a19) A=1; P="xq2:5-94";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/xo.py exec bash transfer/setup7.sh $1 $P
