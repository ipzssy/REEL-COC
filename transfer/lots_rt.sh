#!/bin/bash
# lots_rt.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  rt-a01) A=1; P="wa1:1-27";;
  rt-a02) A=1; P="wa1:28-46 wa2:1-32";;
  rt-a03) A=1; P="wa2:33-38 wb1:1-44 wb2:1-42";;
  rt-a04) A=1; P="wb2:43-46 wb3:1-27 wc1:1-33 wc2:1-30";;
  rt-a05) A=1; P="wc2:31-54 wd1:1-63";;
  rt-a06) A=1; P="wd1:64-76 wd2:1-42 we1:1-10";;
  rt-a07) A=1; P="we1:11-64 we2:1-46 we3:1-17";;
  rt-a08) A=1; P="we3:18-32 wf1:1-65 wg1:1-10";;
  rt-a09) A=1; P="wg1:11-60 wg2:1-30 wh1:1-6";;
  rt-a10) A=1; P="wh1:7-52 wh2:1-33 wh3:1-8";;
  rt-a11) A=1; P="wh3:9-30 wi1:1-62 wi2:1-9";;
  rt-a12) A=1; P="wi2:10-34 wj1:1-36 wj2:1-16";;
  rt-a13) A=1; P="wj2:17-52 wk1:1-42";;
  rt-a14) A=1; P="wk1:43-44 wk2:1-26 wk3:1-33";;
  rt-a15) A=1; P="wk3:34-39 wl1:1-43 wl2:1-23";;
  rt-a16) A=1; P="wl2:24-62 wm1:1-13";;
  rt-a17) A=1; P="wm1:14-48 wm2:1-13";;
  rt-a19) A=1; P="wm2:14-35 wm3:1-90";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/rt.py exec bash transfer/setup7.sh $1 $P
