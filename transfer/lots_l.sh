#!/bin/bash
# lots_l.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  la-a01) A=1; P="la1:1-40 la2:1-51 lb1:1-43 lb2:1-12";;
  la-a02) A=1; P="lb2:13-50 lb3:1-41 lc1:1-47 lc2:1-5";;
  la-a03) A=1; P="lc2:6-55 ld1:1-25 ld2:1-31 le1:1-8";;
  la-a04) A=1; P="le1:9-58 le2:1-55";;
  la-a05) A=1; P="le2:56-76 lf1:1-53 lf2:1-37";;
  la-a06) A=1; P="lf2:38-79 lg1:1-52 lg2:1-14";;
  la-a07) A=1; P="lg2:15-46 lh1:1-52 lh2:1-20";;
  la-a08) A=1; P="lh2:21-59 li1:1-57";;
  la-a09) A=1; P="li1:58-71 li2:1-59";;
  la-a10) A=1; P="li2:60-70 lj1:1-29 lj2:1-54";;
  la-a11) A=1; P="lj2:55-60 lk1:1-67 lk2:1-15";;
  la-a12) A=1; P="lk2:16-36 ll1:1-35 ll2:1-37";;
  la-a13) A=1; P="ll2:38-46 lm1:1-34 lm2:1-27 lm3:1-34";;
  la-a14) A=1; P="lm3:35-35 ln1:1-70 ln2:1-11";;
  la-a15) A=1; P="ln2:12-49 lo1:1-42";;
  la-a16) A=1; P="lo1:43-80 lp1:1-57 lp2:1-4";;
  la-a17) A=1; P="lp2:5-43 lq1:1-58";;
  la-a19) A=1; P="lq2:1-110";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/pu.py exec bash transfer/setup7.sh $1 $P
