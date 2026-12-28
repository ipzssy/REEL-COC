#!/bin/bash
# lots_mu.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  mu-a01) A=1; P="la1:1-58 la2:1-53 lb1:1-49";;
  mu-a02) A=1; P="lb1:50-51 lb2:1-62 lb3:1-58 lc1:1-14";;
  mu-a03) A=1; P="lc1:15-56 lc2:1-41 lc3:1-29";;
  mu-a04) A=1; P="lc3:30-32 ld1:1-78 le1:1-32";;
  mu-a05) A=1; P="le1:33-36 le2:1-26 le3:1-48 lf1:1-38";;
  mu-a06) A=1; P="lf1:39-70 lg1:1-58 lg2:1-30";;
  mu-a07) A=1; P="lg2:31-38 lh1:1-59 lh2:1-39 li1:1-9";;
  mu-a08) A=1; P="li1:10-68 li2:1-37 li3:1-8";;
  mu-a09) A=1; P="li3:9-41 lj1:1-49";;
  mu-a10) A=1; P="lj1:50-56 lj2:1-50 lk1:1-41 lk2:1-8";;
  mu-a11) A=1; P="lk2:9-53 ll1:1-50";;
  mu-a12) A=1; P="ll1:51-66 ll2:1-33 lm1:1-42 lm2:1-14";;
  mu-a13) A=1; P="lm2:15-35 ln1:1-43 ln2:1-42 lo1:1-3";;
  mu-a14) A=1; P="lo1:4-77 lp1:1-17";;
  mu-a15) A=1; P="lp1:18-54 lq1:1-52";;
  mu-a16) A=1; P="lq1:53-63 lq2:1-35 lq3:1-37 lr1:1-26";;
  mu-a17) A=1; P="lr1:27-50 lr2:1-39 ls1:1-40";;
  mu-a19) A=1; P="ls1:41-144";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/mu.py exec bash transfer/setup7.sh $1 $P
