#!/bin/bash
# lots_dx.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  dx-a01) A=1; P="la1:1-40 la2:1-26";;
  dx-a02) A=1; P="la2:27-53";;
  dx-a03) A=1; P="la2:54-58 lb1:1-51 lb2:1-19";;
  dx-a04) A=1; P="lb2:20-32 lc1:1-48 lc2:1-30";;
  dx-a05) A=1; P="lc2:31-47 ld1:1-77";;
  dx-a06) A=1; P="ld1:78-89 ld2:1-41 le1:1-27";;
  dx-a07) A=1; P="le1:28-50 lf1:1-52";;
  dx-a08) A=1; P="lf1:53-69 lf2:1-46 lg1:1-9";;
  dx-a09) A=1; P="lg1:10-39 lg2:1-51";;
  dx-a10) A=1; P="lg2:52-57 lh1:1-59 lh2:1-20";;
  dx-a11) A=1; P="lh2:21-92";;
  dx-a12) A=1; P="lh2:93-101 li1:1-51";;
  dx-a13) A=1; P="li1:52-60 li2:1-35 lj1:1-28";;
  dx-a14) A=1; P="lj1:29-32 lj2:1-34 lk1:1-36";;
  dx-a15) A=1; P="lk1:37-54 lk2:1-56";;
  dx-a16) A=1; P="lk2:57-60 ll1:1-70 ll2:1-10";;
  dx-a17) A=1; P="ll2:11-35 lm1:1-29 lm2:1-47 ln1:1-4";;
  dx-a19) A=1; P="ln1:5-65 ln2:1-96";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/dx.py exec bash transfer/setup7.sh $1 $P
