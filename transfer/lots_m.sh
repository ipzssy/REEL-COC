#!/bin/bash
# lots_m.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case $1-$SUB in
  ma-a01) A=1; P="wa1:1-40 wa2:1-19 wa3:1-17";;
  ma-a02) A=1; P="wa3:18-29 wb1:1-36 wb2:1-29";;
  ma-a03) A=1; P="wb2:30-41 wb3:1-51 wc1:1-14";;
  ma-a04) A=1; P="wc1:15-36 wc2:1-44 wc3:1-10";;
  ma-a05) A=1; P="wc3:11-37 wd1:1-39 wd2:1-11";;
  ma-a06) A=1; P="wd2:12-51 wd3:1-25 we1:1-12";;
  ma-a07) A=1; P="we1:13-34 we2:1-37 we3:1-18";;
  ma-a08) A=1; P="we3:19-30 wf1:1-31 wf3:1-33";;
  ma-a09) A=1; P="wf3:34-34 wf2:1-36 wg1:1-31 wg2:1-9";;
  ma-a10) A=1; P="wg2:10-47 wg3:1-28 wh0:1-11";;
  ma-a11) A=1; P="wh0:12-44 wh1:1-44";;
  ma-a12) A=1; P="wh1:45-60 wh2:1-29 wh3:1-31";;
  ma-a13) A=1; P="wh3:32-36 wh4:1-43 wi1:1-29";;
  ma-a14) A=1; P="wi1:30-37 wi6:1-37 wi2:1-32";;
  ma-a15) A=1; P="wi2:33-39 wi3:1-34 wi5:1-36";;
  ma-a16) A=1; P="wi5:37-42 wi4:1-39 wj1:1-31";;
  ma-a17) A=1; P="wj1:32-44 wj2:1-48 wk1:1-16";;
  ma-a18) A=1; P="wk1:17-30 wk2:1-50 wk3:1-13";;
  ma-a19) A=1; P="wk3:14-48 wk4:1-42";;
  mb-a01) A=1; P="wl1:1-32 wl3:1-27 wl2:1-17";;
  mb-a02) A=1; P="wl2:18-65 wm1:1-29";;
  mb-a03) A=1; P="wm1:30-46 wm2:1-31 wm3:1-28";;
  mb-a04) A=1; P="wm3:29-56 wn1:1-33 wn2:1-16";;
  mb-a05) A=1; P="wn2:17-93";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/mb.py exec bash transfer/setup7.sh $1 $P
