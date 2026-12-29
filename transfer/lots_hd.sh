#!/bin/bash
# lots_hd.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  hd-a01) A=1; P="xa1:1-8";;
  hd-a02) A=1; P="xa1:9-52 xa2:1-38";;
  hd-a03) A=1; P="xa2:39-39 xb1:1-51 xb2:1-13";;
  hd-a04) A=1; P="xb2:14-21";;
  hd-a05) A=1; P="xb2:22-63 xc1:1-29";;
  hd-a06) A=1; P="xc1:30-47 xc2:1-53 xd1:1-38 xd2:1-46";;
  hd-a07) A=1; P="xd2:47-56 xe1:1-65 xe2:1-50 xf1:1-28";;
  hd-a08) A=1; P="xf1:29-30 xf2:1-50 xg1:1-36 xg2:1-36 xg3:1-16";;
  hd-a09) A=1; P="xg3:17-39 xh1:1-59 xi1:1-27";;
  hd-a10) A=1; P="xi1:28-69 xi2:1-60 xj1:1-40";;
  hd-a11) A=1; P="xj1:41-51 xj2:1-46 xk1:1-51";;
  hd-a12) A=1; P="xk2:1-26 xk3:1-28 xl1:1-2";;
  hd-a13) A=1; P="xl1:3-56 xm1:1-27 xm2:1-31 xm3:1-29 xm4:1-4";;
  hd-a14) A=1; P="xm4:5-32 xn1:1-59 xo1:1-34";;
  hd-a15) A=1; P="xo1:35-51 xo2:1-46 xp1:1-24 xp2:1-33";;
  hd-a16) A=1; P="xp2:34-42 xq1:1-63 xq2:1-41 xr1:1-27 xr2:1-3";;
  hd-a17) A=1; P="xr2:4-48";;
  hd-a19) A=1; P="xr2:49-51 xs1:1-136";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/hd.py exec bash transfer/setup7.sh $1 $P
