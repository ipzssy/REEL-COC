#!/bin/bash
# lots_lf.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  lf-a01) A=1; P="ga1:1-19";;
  lf-a02) A=1; P="ga1:20-55 ga2:1-45";;
  lf-a03) A=1; P="ga2:46-46 gb1:1-59 gb2:1-38 gc1:1-23";;
  lf-a04) A=1; P="gc1:24-67 gc2:1-52 gd1:1-1";;
  lf-a05) A=1; P="gd1:2-53 gd2:1-34 ge1:1-23";;
  lf-a06) A=1; P="ge1:24-34 ge2:1-38 ge3:1-53 gf1:1-9";;
  lf-a07) A=1; P="gf1:10-65 gf2:1-28 gf3:1-2";;
  lf-a08) A=1; P="gf3:3-52 gg1:1-42";;
  lf-a09) A=1; P="gg1:43-57 gg2:1-48 gg3:1-39 gh1:1-9";;
  lf-a10) A=1; P="gh1:10-36 gh2:1-46 gi1:1-41";;
  lf-a11) A=1; P="gi1:42-66 gi2:1-39 gj1:1-6";;
  lf-a12) A=1; P="gj1:7-51 gj2:1-39 gj3:1-1";;
  lf-a13) A=1; P="gj3:2-39 gk1:1-22";;
  lf-a14) A=1; P="gk1:23-54 gk2:1-36";;
  lf-a15) A=1; P="gk2:37-54 gl1:1-52 gl2:1-3";;
  lf-a16) A=1; P="gl2:4-40 gl3:1-12";;
  lf-a17) A=1; P="gl3:13-42 gl4:1-49";;
  lf-a19) A=1; P="gl4:50-117";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/lf.py exec bash transfer/setup7.sh $1 $P
