#!/bin/bash
# lots_h.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  ha-a01) A=1; P="ha1:1-46 ha2:1-34 hb1:1-47";;
  ha-a02) A=1; P="hb1:48-66 hb2:1-32 hb3:1-20 hc1:1-37";;
  ha-a03) A=1; P="hc1:46-62 hc1:38-45 hd1:1-80 hd2:1-4";;
  ha-a04) A=1; P="hd2:5-42 hd3:1-30 he1:1-19";;
  ha-a05) A=1; P="he1:20-44 he2:1-27 he3:1-42";;
  ha-a06) A=1; P="he3:43-45 hf1:1-85 hf2:1-6";;
  ha-a07) A=1; P="hf2:7-57 hg1:1-34 hg2:1-7";;
  ha-a08) A=1; P="hg2:8-26 hh1:1-53 hh2:1-14";;
  ha-a09) A=1; P="hh3:5-20 hh4:1-47 hi1:1-39 hi2:1-60 hj1:1-30 hh2:15-21 hh3:1-4 hj1:31-40 hj2:1-44";;
  ha-a10) A=1; P="hj2:45-64 hk1:1-56 hk2:1-10";;
  ha-a11) A=1; P="hk2:11-28 hl1:1-48 hl2:1-9";;
  ha-a12) A=1; P="hl2:10-48 hm1:1-23 hm2:1-23 hm3:1-1";;
  ha-a13) A=1; P="hm3:2-54 hn1:1-33";;
  ha-a14) A=1; P="hn1:34-51 hn2:1-22 hn3:1-33";;
  ha-a15) A=1; P="hn3:34-46 ho1:1-57 ho2:1-4";;
  ha-a16) A=1; P="ho2:5-49 hp1:1-41";;
  ha-a17) A=1; P="hp1:42-59 hp2:1-25 hq1:1-24 hq2:1-16";;
  ha-a19) A=1; P="hq2:17-100";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/sl.py exec bash transfer/setup7.sh $1 $P
