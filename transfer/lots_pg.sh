#!/bin/bash
# lots_pg.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  pg-a01) A=1; P="xa1:1-35 xa2:1-35 xb1:1-26 xb2:1-27 xb3:1-36 xc1:1-49 xc2:1-43 xd1:1-29";;
  pg-a02) A=1; P="xd1:30-33 xd2:1-41 xe1:1-72 xf1:1-33";;
  pg-a03) A=1; P="xf1:34-73 xg1:1-57";;
  pg-a04) A=1; P="xg1:58-67 xg2:1-37 xh1:1-52 xi1:1-5";;
  pg-a05) A=1; P="xi1:6-79 xj1:1-49 xj2:1-10";;
  pg-a06) A=1; P="xj2:11-44 xk1:1-53 xk2:1-24";;
  pg-a07) A=1; P="xk2:25-65 xl1:1-73";;
  pg-a08) A=1; P="xl1:74-80 xm1:1-16";;
  pg-a09) A=1; P="xm1:17-75";;
  pg-a10) A=1; P="xm1:76-100 xn1:1-36 xn2:1-2";;
  pg-a11) A=1; P="xn2:3-32 xo1:1-29";;
  pg-a12) A=1; P="xo1:30-57 xo2:1-49 xp1:1-20";;
  pg-a13) A=1; P="xp1:21-51 xp2:1-55 xq1:1-23";;
  pg-a14) A=1; P="xq1:24-60 xq2:1-32";;
  pg-a15) A=1; P="xq2:33-50 xr1:1-56 xs1:1-5";;
  pg-a16) A=1; P="xs1:6-82 xs2:1-18";;
  pg-a17) A=1; P="xs2:19-43 xt1:1-49 xt2:1-54";;
  pg-a19) A=1; P="xt2:55-112";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/pg.py exec bash transfer/setup7.sh $1 $P
