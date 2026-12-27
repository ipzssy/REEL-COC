#!/bin/bash
# lots_cv.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  cv-a01) A=1; P="xa1:1-8";;
  cv-a02) A=1; P="xa1:9-75";;
  cv-a03) A=1; P="xa1:76-88 xa2:1-38 xa3:1-45 xb1:1-40 xb2:1-34 xc1:1-56 xc2:1-19";;
  cv-a04) A=1; P="xc2:20-59 xd1:1-52";;
  cv-a05) A=1; P="xd1:53-80 xe1:1-52 xe2:1-47 xf1:1-45 xf2:1-40 xg1:1-20";;
  cv-a06) A=1; P="xg1:21-30 xg2:1-56 xg3:1-30";;
  cv-a07) A=1; P="xg3:31-50 xh1:1-53 xh2:1-44";;
  cv-a08) A=1; P="xh2:45-79 xi1:1-41 xi2:1-71 xj1:1-40";;
  cv-a09) A=1; P="xj1:41-49 xj3:1-53 xj2:1-57 xk1:1-53 xk2:1-25 xl1:1-29";;
  cv-a10) A=1; P="xl1:30-51 xl2:1-40 xm1:1-42 xm2:1-44";;
  cv-a11) A=1; P="xm2:45-53 xn1:1-47";;
  cv-a12) A=1; P="xn1:48-79 xn2:1-80 xo1:1-22";;
  cv-a13) A=1; P="xo1:23-45 xo2:1-8";;
  cv-a14) A=1; P="xo2:9-56 xp1:1-39 xp2:1-6";;
  cv-a15) A=1; P="xp2:7-47 xq1:1-39";;
  cv-a16) A=1; P="xq1:40-64 xr1:1-74 xr3:1-15";;
  cv-a17) A=1; P="xr3:16-60";;
  cv-a19) A=1; P="xr2:1-107";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/cv.py exec bash transfer/setup7.sh $1 $P
