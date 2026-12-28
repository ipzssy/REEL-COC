#!/bin/bash
# lots_dt.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  dt-a01) A=1; P="ia1:1-41 ia2:1-46 ib1:1-56";;
  dt-a02) A=1; P="ib1:57-57 ib2:1-69 ic1:1-41";;
  dt-a03) A=1; P="ic1:42-43 ic2:1-19";;
  dt-a04) A=1; P="ic2:20-29 ic3:1-32";;
  dt-a05) A=1; P="ic3:33-39 id1:1-28";;
  dt-a06) A=1; P="id1:29-35";;
  dt-a07) A=1; P="id2:1-28 ie1:1-54 if1:1-23";;
  dt-a08) A=1; P="if1:24-51 if2:1-46 ig1:1-41";;
  dt-a09) A=1; P="ig1:42-46 ig2:1-27 ih1:1-54 ih2:1-27";;
  dt-a10) A=1; P="ih2:28-36 ii1:1-67 ij1:1-27";;
  dt-a11) A=1; P="ij1:28-60 ij2:1-61 ik1:1-42";;
  dt-a12) A=1; P="ik1:43-84 il1:1-38 il2:1-36 il3:1-9";;
  dt-a13) A=1; P="il3:10-34 im1:1-50 im2:1-12";;
  dt-a14) A=1; P="im2:13-20";;
  dt-a15) A=1; P="im2:21-46 in1:1-41 in2:1-48 io1:1-7";;
  dt-a16) A=1; P="io1:8-20";;
  dt-a17) A=1; P="io1:21-28";;
  dt-a19) A=1; P="io1:29-66 io2:1-112";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/dt.py exec bash transfer/setup7.sh $1 $P
