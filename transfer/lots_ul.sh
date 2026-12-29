#!/bin/bash
# lots_ul.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  ul-a01) A=1; P="ha1:1-44 ha2:1-31 hb1:1-20";;
  ul-a02) A=1; P="hb1:21-51 hb2:1-26 hb3:1-41";;
  ul-a03) A=1; P="hb3:42-46 hc1:1-35 hc2:1-44 hc3:1-9";;
  ul-a04) A=1; P="hc3:10-25 hd1:1-38 hd2:1-35 hd3:1-25";;
  ul-a05) A=1; P="hd3:26-34 hd4:1-39 he1:1-50 he2:1-21";;
  ul-a06) A=1; P="he2:22-37 he3:1-63 hf1:1-41";;
  ul-a07) A=1; P="hf1:42-46 hf2:1-32 hf3:1-1";;
  ul-a08) A=1; P="hf3:2-41 hg1:1-29";;
  ul-a09) A=1; P="hg1:30-54 hg2:1-14";;
  ul-a10) A=1; P="hg2:15-34 hg3:1-9";;
  ul-a11) A=1; P="hg3:10-33 hh1:1-53 hh2:1-14";;
  ul-a12) A=1; P="hh2:15-67 hh3:1-18";;
  ul-a13) A=1; P="hh3:19-35 hi1:1-35 hi2:1-27 hi3:1-33";;
  ul-a14) A=1; P="hi3:34-35 hi4:1-36 hj1:1-46 hj2:1-9";;
  ul-a15) A=1; P="hj2:10-64 hk1:1-37";;
  ul-a16) A=1; P="hk1:38-77 hk2:1-25";;
  ul-a17) A=1; P="hk2:26-32 hk3:1-36 hl1:1-38 hl2:1-25";;
  ul-a19) A=1; P="hl2:26-132";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/ul.py exec bash transfer/setup7.sh $1 $P
