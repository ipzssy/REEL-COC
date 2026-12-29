#!/bin/bash
# lots_dg.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  dg-a01) A=1; P="la1:1-57 la2:1-32 lb1:1-37 lb2:1-1";;
  dg-a02) A=1; P="lb2:2-26 lb3:1-37 lc1:1-49";;
  dg-a03) A=1; P="lc1:50-51 lc2:1-45 ld1:1-44";;
  dg-a04) A=1; P="ld1:45-63 ld2:1-56 le1:1-15";;
  dg-a05) A=1; P="le1:16-38 le2:1-65 lf1:1-5";;
  dg-a06) A=1; P="lf1:6-27 lf2:1-57 lg1:1-16";;
  dg-a07) A=1; P="lg1:17-65 lg2:1-44";;
  dg-a08) A=1; P="lg4:1-26 lh1:1-59";;
  dg-a09) A=1; P="lh1:60-72 lh2:1-21 lh3:1-33";;
  dg-a10) A=1; P="lh3:34-40 li1:1-48 li2:1-31";;
  dg-a11) A=1; P="li2:32-38 lj1:1-45 lj2:1-24";;
  dg-a12) A=1; P="lj2:25-41 lk1:1-60 lm1:1-9";;
  dg-a13) A=1; P="lm1:10-36 lm2:1-45 ln1:1-16";;
  dg-a14) A=1; P="ln1:17-22 ln2:1-28 ln3:1-23 lo1:1-16";;
  dg-a15) A=1; P="lo1:17-43 lo2:1-46";;
  dg-a16) A=1; P="lo2:47-50 lp1:1-43 lp2:1-40";;
  dg-a17) A=1; P="lp2:41-49 lp3:1-25 lp4:1-51";;
  dg-a19) A=1; P="lp4:52-53 lp5:1-82";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/dg.py exec bash transfer/setup7.sh $1 $P
