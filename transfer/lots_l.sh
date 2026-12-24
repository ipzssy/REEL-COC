#!/bin/bash
# lots_l.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  la-a01) A=1; P="la1:1-40 la2:1-51 lb1:1-43 lb2:1-1";;
  la-a02) A=1; P="lb2:2-50 lb3:1-41 lc1:1-36";;
  la-a03) A=1; P="lc1:37-47 lc2:1-55 ld1:1-25 ld2:1-21";;
  la-a04) A=1; P="ld2:22-31 le1:1-58 le2:1-32";;
  la-a05) A=1; P="le2:33-76 lf1:1-53 lf2:1-3";;
  la-a06) A=1; P="lf2:4-79 lg1:1-24";;
  la-a07) A=1; P="lg1:25-52 lg2:1-46 lh1:1-23";;
  la-a08) A=1; P="lh1:24-52 lh2:1-59 li1:1-3";;
  la-a09) A=1; P="li1:4-71 li2:1-32";;
  la-a10) A=1; P="li2:33-70 lj1:1-29 lj2:1-28";;
  la-a11) A=1; P="lj2:29-60 lk1:1-66";;
  la-a12) A=1; P="lk1:67-67 lk2:1-36 ll1:1-35 ll2:1-18";;
  la-a13) A=1; P="ll2:19-46 lm1:1-34 lm2:1-27 lm3:1-2";;
  la-a14) A=1; P="lm3:3-35 ln1:1-60";;
  la-a15) A=1; P="ln1:61-70 ln2:1-49 lo1:1-22";;
  la-a16) A=1; P="lo1:23-80 lp1:1-29";;
  la-a17) A=1; P="lp1:30-57 lp2:1-43 lq1:1-9";;
  la-a18) A=1; P="lq1:10-58 lq2:1-20";;
  la-a19) A=1; P="lq2:21-110";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/pu.py exec bash transfer/setup7.sh $1 $P
