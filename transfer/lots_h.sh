#!/bin/bash
# lots_h.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  ha-a01) A=1; P="ha1:1-46 ha2:1-34 hb1:1-52";;
  ha-a02) A=1; P="hb1:53-66 hb2:1-32 hb3:1-20 hc1:1-55";;
  ha-a03) A=1; P="hc1:56-62 hd1:1-80 hd2:1-22";;
  ha-a04) A=1; P="hd2:23-42 hd3:1-30 he1:1-44 he2:1-4";;
  ha-a05) A=1; P="he2:5-27 he3:1-45 hf1:1-29";;
  ha-a06) A=1; P="hf1:30-85 hf2:1-42";;
  ha-a07) A=1; P="hf2:43-57 hg1:1-34 hg2:1-26 hh1:1-20";;
  ha-a08) A=1; P="hh1:21-53 hh2:1-21 hh3:1-20 hh4:1-14";;
  ha-a09) A=1; P="hh4:15-47 hi1:1-39 hi2:1-25";;
  ha-a10) A=1; P="hi2:26-60 hj1:1-40 hj2:1-19";;
  ha-a11) A=1; P="hj2:20-64 hk1:1-50";;
  ha-a12) A=1; P="hk1:51-56 hk2:1-28 hl1:1-48 hl2:1-6";;
  ha-a13) A=1; P="hl2:7-48 hm1:1-23 hm2:1-23";;
  ha-a14) A=1; P="hm3:1-54 hn1:1-37";;
  ha-a15) A=1; P="hn1:38-51 hn2:1-22 hn3:1-42";;
  ha-a16) A=1; P="hn3:43-46 ho1:1-57 ho2:1-23";;
  ha-a17) A=1; P="ho2:24-49 hp1:1-53";;
  ha-a18) A=1; P="hp1:54-59 hp2:1-25 hq1:1-24 hq2:1-12";;
  ha-a19) A=1; P="hq2:13-100";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/sl.py exec bash transfer/setup7.sh $1 $P
