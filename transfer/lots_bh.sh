#!/bin/bash
# lots_bh.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  bh-a01) A=1; P="ia1:1-46 ia2:1-53 ib1:1-9";;
  bh-a02) A=1; P="ib1:10-38 ib2:1-31 ib3:1-34";;
  bh-a03) A=1; P="ib3:35-39 ic1:1-52 ic2:1-26 ic3:1-21";;
  bh-a04) A=1; P="ic3:22-46 id1:1-48 id2:1-22";;
  bh-a05) A=1; P="id2:23-60 ie1:1-46 ie2:1-8";;
  bh-a06) A=1; P="ie2:9-34 ie3:1-37";;
  bh-a07) A=1; P="ie3:38-53 if1:1-62 if2:1-14";;
  bh-a08) A=1; P="if2:15-109 ig1:1-21";;
  bh-a09) A=1; P="ig1:22-52 ig2:1-27 ig3:1-9";;
  bh-a10) A=1; P="ig3:10-35 ih1:1-35 ih2:1-18";;
  bh-a11) A=1; P="ih2:19-33 ii1:1-52";;
  bh-a12) A=1; P="ii1:53-67 ii2:1-61 ij1:1-1";;
  bh-a13) A=1; P="ij1:2-39 ij2:1-47 ij3:1-7";;
  bh-a14) A=1; P="ij3:8-43 ik1:1-37";;
  bh-a15) A=1; P="ik1:38-38 ik2:1-31 ik3:1-56";;
  bh-a16) A=1; P="ik3:57-62 il1:1-36 il2:1-56 il3:1-25";;
  bh-a17) A=1; P="il3:26-26 il4:1-82";;
  bh-a19) A=1; P="il4:83-124";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/bh.py exec bash transfer/setup7.sh $1 $P
