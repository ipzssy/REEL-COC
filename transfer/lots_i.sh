#!/bin/bash
# lots_i.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  ia-a01) A=1; P="ia1:1-46 ia2:1-45 ib1:1-47 ib2:1-9";;
  ia-a02) A=1; P="ib2:10-53 ic1:1-34 ic2:1-29 ic3:1-25";;
  ia-a03) A=1; P="ic3:26-58 id1:1-64 id2:1-18";;
  ia-a04) A=1; P="id2:19-25 id3:1-34 ie1:1-40 ie2:1-25";;
  ia-a05) A=1; P="ie2:26-26 ie3:1-32 if1:1-53 if2:1-25";;
  ia-a06) A=1; P="if2:26-37 ig1:1-29 ig2:1-69";;
  ia-a07) A=1; P="ig2:70-82 ih1:1-67 ii1:1-25";;
  ia-a08) A=1; P="ii1:26-36 ii2:1-68 ij1:1-16";;
  ia-a09) A=1; P="ij1:17-48 ik1:1-42";;
  ia-a10) A=1; P="ik1:43-68 ik2:1-63 il1:1-7";;
  ia-a11) A=1; P="il1:8-32 il2:1-61 im1:1-1";;
  ia-a12) A=1; P="im1:2-46 im2:1-50";;
  ia-a13) A=1; P="im2:51-75 in1:1-71 in2:1-8";;
  ia-a14) A=1; P="in2:9-27 in3:1-45 io1:1-19";;
  ia-a15) A=1; P="io1:20-44 io2:1-45 ip1:1-9";;
  ia-a16) A=1; P="ip1:10-52 ip2:1-52 iq1:1-6";;
  ia-a17) A=1; P="iq1:7-80 iq2:1-24";;
  ia-a19) A=1; P="iq2:25-27 iq3:1-108";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/vg.py exec bash transfer/setup7.sh $1 $P
