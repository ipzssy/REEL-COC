#!/bin/bash
# lots_bq.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  bq-a01) A=1; P="wa1:1-39";;
  bq-a02) A=1; P="wa1:40-47 wa2:1-25";;
  bq-a03) A=1; P="wa2:26-36 wb1:1-17";;
  bq-a04) A=1; P="wb1:18-33 wb2:1-30 wb3:1-7";;
  bq-a05) A=1; P="wb3:8-42 wc1:1-37 wc2:1-64 wd1:1-28";;
  bq-a06) A=1; P="wd1:29-51 wd2:1-46 we1:1-38";;
  bq-a07) A=1; P="we1:39-66 we2:1-35 wf1:1-28 wf2:1-16";;
  bq-a08) A=1; P="wf2:17-41 wg1:1-42 wg2:1-69 wh1:1-5";;
  bq-a09) A=1; P="wh1:6-36 wh2:1-40";;
  bq-a10) A=1; P="wh2:41-61 wi1:1-43 wi2:1-36 wj1:1-26";;
  bq-a11) A=1; P="wj1:27-70 wk1:1-45 wk2:1-33 wl1:1-19";;
  bq-a12) A=1; P="wl1:20-43 wl2:1-35 wm1:1-31 wm2:1-3";;
  bq-a13) A=1; P="wm2:4-49 wn1:1-40 wn2:1-5";;
  bq-a14) A=1; P="wn2:6-27 wn3:1-43 wo1:1-35";;
  bq-a15) A=1; P="wo1:36-59 wo2:1-50 wp1:1-20";;
  bq-a16) A=1; P="wp1:21-79 wp2:1-47 wq1:1-4";;
  bq-a17) A=1; P="wq1:5-40 wq2:1-62 wr1:1-4";;
  bq-a19) A=1; P="wr1:5-32 wr2:1-119";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/bq.py exec bash transfer/setup7.sh $1 $P
