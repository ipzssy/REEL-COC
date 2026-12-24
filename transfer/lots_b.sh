#!/bin/bash
# lots_b.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  bv-a01) A=1; P="ba1:1-48 ba2:1-27 bb1:1-34 bb2:1-22";;
  bv-a02) A=1; P="bb2:23-54 bb3:1-59 bc1:1-28 bc2:1-3";;
  bv-a03) A=1; P="bc2:4-61 bd1:1-36 bd2:1-14";;
  bv-a04) A=1; P="bd2:15-46 bd3:1-35 be1:1-31";;
  bv-a05) A=1; P="be1:32-50 be2:1-77";;
  bv-a06) A=1; P="be2:78-101 bf1:1-36 bf2:1-34 bf3:1-4";;
  bv-a07) A=1; P="bf3:5-68 bg1:1-30";;
  bv-a08) A=1; P="bg1:31-79 bh1:1-27 bh2:1-12";;
  bv-a09) A=1; P="bh2:13-71 bi1:1-38";;
  bv-a10) A=1; P="bi2:1-32 bj1:1-60";;
  bv-a11) A=1; P="bj1:61-65 bj2:1-24 bj3:1-49 bk1:1-17";;
  bv-a12) A=1; P="bk1:18-46 bk2:1-30 bk3:1-29";;
  bv-a13) A=1; P="bk3:30-59 bl1:1-44 bl2:1-14";;
  bv-a14) A=1; P="bl2:15-58 bm1:1-47";;
  bv-a15) A=1; P="bm1:48-65 bm2:1-51 bn1:1-9";;
  bv-a16) A=1; P="bn1:10-27 bn2:1-30 bo1:1-36";;
  bv-a17) A=1; P="bo1:37-50 bo2:1-46 bp1:1-17";;
  bv-a18) A=1; P="bp1:18-55 bp2:1-29";;
  bv-a19) A=1; P="bp2:30-117";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/li.py exec bash transfer/setup7.sh $1 $P
