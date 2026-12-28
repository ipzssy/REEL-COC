#!/bin/bash
# lots_ax.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  ax-a01) A=1; P="xa1:1-47 xa2:1-36 xa3:1-33 xb1:1-47 xb2:1-39 xc1:1-56";;
  ax-a02) A=1; P="xc1:57-67 xc2:1-29 xd1:1-19";;
  ax-a03) A=1; P="xd1:20-34";;
  ax-a04) A=1; P="xd1:35-40 xd2:1-34 xe1:1-34 xe2:1-2";;
  ax-a05) A=1; P="xe2:3-64 xf1:1-44";;
  ax-a06) A=1; P="xf1:45-65 xf2:1-29 xf3:1-34";;
  ax-a07) A=1; P="xf3:35-43 xg1:1-53";;
  ax-a08) A=1; P="xg1:54-64 xh1:1-49 xh2:1-12";;
  ax-a09) A=1; P="xh2:13-65";;
  ax-a10) A=1; P="xh2:66-85 xi1:1-35 xi2:1-14";;
  ax-a11) A=1; P="xi2:15-71";;
  ax-a12) A=1; P="xi2:72-74 xj1:1-40 xj2:1-34";;
  ax-a13) A=1; P="xj2:35-40 xk1:1-37";;
  ax-a14) A=1; P="xk1:38-45 xk2:1-55 xl1:1-32";;
  ax-a15) A=1; P="xl1:33-82 xm1:1-3";;
  ax-a16) A=1; P="xm1:4-10";;
  ax-a17) A=1; P="xm1:11-54 xm2:1-29";;
  ax-a19) A=1; P="xm2:30-118";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/ax.py exec bash transfer/setup7.sh $1 $P
