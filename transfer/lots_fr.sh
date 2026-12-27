#!/bin/bash
# lots_fr.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  fr-a01) A=1; P="wa1:1-52 wa2:1-53 wb1:1-6";;
  fr-a02) A=1; P="wb1:7-33 wb2:1-48 wc1:1-42 wc2:1-36";;
  fr-a03) A=1; P="wc2:37-54 wd1:1-67 we1:1-5";;
  fr-a04) A=1; P="we1:6-81 we2:1-31 wf1:1-33";;
  fr-a05) A=1; P="wf1:34-77 wg1:1-43 wg2:1-9";;
  fr-a06) A=1; P="wg2:10-27 wg3:1-43 wg4:1-44 wh1:1-32 wh2:1-4";;
  fr-a07) A=1; P="wh2:5-42 wi1:1-65 wi2:1-8";;
  fr-a08) A=1; P="wi2:9-41 wj1:1-49";;
  fr-a09) A=1; P="wj1:50-71 wj2:1-55 wk1:1-17";;
  fr-a10) A=1; P="wk1:18-42 wk2:1-38 wl1:1-10";;
  fr-a11) A=1; P="wl1:11-53 wl2:1-45 wl3:1-48";;
  fr-a12) A=1; P="wl3:49-56 wm1:1-64 wm2:1-2";;
  fr-a13) A=1; P="wm2:3-52 wn1:1-37 wn2:1-30";;
  fr-a14) A=1; P="wn2:31-53 wo1:1-32 wo2:1-35";;
  fr-a15) A=1; P="wo2:36-52 wp1:1-69 wp2:1-14";;
  fr-a16) A=1; P="wp2:15-49 wq1:1-30 wq2:1-39 wr1:1-26";;
  fr-a17) A=1; P="wr1:27-65 wr2:1-57";;
  fr-a19) A=1; P="wr2:58-130";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/fr.py exec bash transfer/setup7.sh $1 $P
