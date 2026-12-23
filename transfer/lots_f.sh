#!/bin/bash
# lots_f.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case $1-$SUB in
  fa-n01) A=5; P="f0:1-39";;
  fa-n02) A=5; P="f1:1-43";;
  fa-n03) A=5; P="f2:1-45";;
  fa-n04) A=5; P="f3:1-41";;
  fa-n05) A=5; P="f4:1-45";;
  fa-n06) A=5; P="f5:1-37";;
  fa-n07) A=5; P="f6:1-33";;
  fa-n08) A=5; P="f7:1-35";;
  fa-n09) A=5; P="f8:1-30";;
  fa-n10) A=5; P="f9:1-29";;
  fa-n11) A=5; P="f10:1-55";;
  fa-n12) A=5; P="f11:1-33";;
  fa-n13) A=5; P="f12:1-42";;
  fa-n14) A=5; P="f13:1-34";;
  fa-n15) A=5; P="f14:1-32";;
  fa-n16) A=5; P="f15:1-48";;
  fa-n17) A=5; P="f16:1-35";;
  fa-n18) A=5; P="f17:1-75";;
  fa-n19) A=5; P="f18:1-45";;
  fa-n20) A=5; P="f19:1-33";;
  fa-n21) A=5; P="f20:1-90";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/f.py exec bash transfer/setup7.sh $1 $P
