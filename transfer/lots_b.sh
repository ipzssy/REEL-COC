#!/bin/bash
# lots_b.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  bv-a01) A=1; P="ba1:1-48 ba2:1-27 bb1:1-34 bb2:1-30";;
  bv-a02) A=1; P="bb2:31-54 bb3:1-59 bc1:1-28 bc2:1-15";;
  bv-a03) A=1; P="bc2:16-61 bd1:1-36 bd2:1-25";;
  bv-a04) A=1; P="bd2:26-46 bd3:1-35 be1:1-47";;
  bv-a05) A=1; P="be1:48-50 be2:1-100";;
  bv-a06) A=1; P="be2:101-101 bf1:1-36 bf2:1-34 bf3:1-32";;
  bv-a07) A=1; P="bf3:33-68 bg1:1-63";;
  bv-a08) A=1; P="bg1:64-79 bh1:1-27 bh2:1-49";;
  bv-a09) A=1; P="bh2:50-71 bi1:1-38 bi2:1-32 bj1:1-4";;
  bv-a10) A=1; P="bj1:5-65 bj2:1-24 bj3:1-5";;
  bv-a11) A=1; P="bj3:6-49 bk1:1-39";;
  bv-a12) A=1; P="bk1:40-46 bk2:1-30 bk3:1-53";;
  bv-a13) A=1; P="bk3:54-59 bl1:1-44 bl2:1-47";;
  bv-a14) A=1; P="bl2:48-58 bm1:1-65 bm2:1-5";;
  bv-a15) A=1; P="bm2:6-51 bn1:1-27 bn2:1-5";;
  bv-a16) A=1; P="bn2:6-30 bo1:1-50 bo2:1-20";;
  bv-a17) A=1; P="bo2:21-46 bp1:1-55 bp2:1-11";;
  bv-a19) A=1; P="bp2:12-117";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/li.py exec bash transfer/setup7.sh $1 $P
