#!/bin/bash
# lots_l.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  la-a01) A=1; P="la1:1-40 la2:1-51 lb1:1-43 lb2:1-9";;
  la-a02) A=1; P="lb2:10-50 lb3:1-41 lc1:1-47 lc2:1-2";;
  la-a03) A=1; P="lc2:3-55 ld1:1-25 ld2:1-31 le1:1-1";;
  la-a04) A=1; P="le1:2-58 le2:1-48";;
  la-a05) A=1; P="le2:49-76 lf1:1-53 lf2:1-26";;
  la-a06) A=1; P="lf2:27-79 lg1:1-52 lg2:1-1";;
  la-a07) A=1; P="lg2:2-46 lh1:1-52 lh2:1-5";;
  la-a08) A=1; P="lh2:6-59 li1:1-41";;
  la-a09) A=1; P="li1:42-71 li2:1-69";;
  la-a10) A=1; P="li2:70-70 lj1:1-29 lj2:1-60 lk1:1-3";;
  la-a11) A=1; P="lk1:4-67 lk2:1-21";;
  la-a12) A=1; P="lk2:22-36 ll1:1-35 ll2:1-43";;
  la-a13) A=1; P="ll2:44-46 lm1:1-34 lm2:1-27 lm3:1-35";;
  la-a14) A=1; P="ln1:1-70 ln2:1-15";;
  la-a15) A=1; P="ln2:16-49 lo1:1-46";;
  la-a16) A=1; P="lo1:47-80 lp1:1-57 lp2:1-7";;
  la-a17) A=1; P="lp2:8-43 lq1:1-58 lq2:1-1";;
  la-a19) A=1; P="lq2:2-110";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/pu.py exec bash transfer/setup7.sh $1 $P
