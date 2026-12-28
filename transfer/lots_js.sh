#!/bin/bash
# lots_js.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  js-a01) A=1; P="wa1:1-25";;
  js-a02) A=1; P="wa1:26-38 wa2:1-40 wb1:1-13";;
  js-a03) A=1; P="wb1:14-42 wc1:1-37 wc2:1-28 wc3:1-22";;
  js-a04) A=1; P="wc3:23-39 wd1:1-71 we1:1-47";;
  js-a05) A=1; P="we1:48-58 we2:1-61 wf1:1-40 wf2:1-37";;
  js-a06) A=1; P="wf2:38-44 wg1:1-36 wg2:1-30 wh1:1-38 wh2:1-1";;
  js-a07) A=1; P="wh2:2-50 wi1:1-44 wi2:1-29 wj1:1-7";;
  js-a08) A=1; P="wj1:8-39 wj2:1-42 wj3:1-1";;
  js-a09) A=1; P="wj3:2-59 wk1:1-36 wk2:1-4";;
  js-a10) A=1; P="wk2:5-38 wl1:1-28 wl2:1-66 wm1:1-3";;
  js-a11) A=1; P="wm1:4-26 wm2:1-21";;
  js-a12) A=1; P="wm2:22-83 wn1:1-58";;
  js-a13) A=1; P="wn1:59-63 wn2:1-31 wo1:1-32 wo2:1-44 wp1:1-25";;
  js-a14) A=1; P="wp1:26-30 wp2:1-41";;
  js-a15) A=1; P="wp2:42-44 wq1:1-22";;
  js-a16) A=1; P="wq1:23-55 wr1:1-53 wr2:1-7";;
  js-a17) A=1; P="wr2:8-34 wr3:1-41 ws1:1-15";;
  js-a19) A=1; P="ws1:16-55 ws2:1-57 wt1:1-27 wt2:1-105";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/js.py exec bash transfer/setup7.sh $1 $P
