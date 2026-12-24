#!/bin/bash
# lots_h.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  ha-a01) A=1; P="ha1:1-46 ha2:1-34 hb1:1-63";;
  ha-a02) A=1; P="hb1:64-66 hb2:1-32 hb3:1-20 hc1:1-62 hd1:1-12";;
  ha-a03) A=1; P="hd1:13-80 hd2:1-42 hd3:1-2";;
  ha-a04) A=1; P="hd3:3-30 he1:1-44 he2:1-27 he3:1-4";;
  ha-a05) A=1; P="he3:5-45 hf1:1-66";;
  ha-a06) A=1; P="hf1:67-85 hf2:1-57 hg1:1-32";;
  ha-a07) A=1; P="hg1:33-34 hg2:1-26 hh1:1-53 hh2:1-20";;
  ha-a08) A=1; P="hh2:21-21 hh3:1-20 hh4:1-47 hi1:1-24";;
  ha-a09) A=1; P="hi1:25-39 hi2:1-57";;
  ha-a10) A=1; P="hi2:58-60 hj1:1-40 hj2:1-49";;
  ha-a11) A=1; P="hj2:50-64 hk1:1-56 hk2:1-13";;
  ha-a12) A=1; P="hk2:14-28 hl1:1-48 hl2:1-27";;
  ha-a13) A=1; P="hl2:28-48 hm1:1-23 hm2:1-23 hm3:1-33";;
  ha-a14) A=1; P="hm3:34-54 hn1:1-51 hn2:1-7";;
  ha-a15) A=1; P="hn2:8-22 hn3:1-46 ho1:1-16";;
  ha-a16) A=1; P="ho1:17-57 ho2:1-49 hp1:1-8";;
  ha-a17) A=1; P="hp1:9-59 hp2:1-25 hq1:1-18";;
  ha-a19) A=1; P="hq1:19-24 hq2:1-100";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/sl.py exec bash transfer/setup7.sh $1 $P
