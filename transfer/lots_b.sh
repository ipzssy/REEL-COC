#!/bin/bash
# lots_b.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  bv-a01) A=1; P="ba1:1-48 ba2:1-27 bb1:1-34 bb2:1-21";;
  bv-a02) A=1; P="bb2:22-54 bb3:1-59 bc1:1-28 bc2:1-1";;
  bv-a03) A=1; P="bc2:2-61 bd1:1-36 bd2:1-12";;
  bv-a04) A=1; P="bd2:13-46 bd3:1-35 be1:1-28";;
  bv-a05) A=1; P="be1:29-50 be2:1-74";;
  bv-a06) A=1; P="be2:75-101 bf1:1-36 bf2:1-32";;
  bv-a07) A=1; P="bf2:33-34 bf3:1-68 bg1:1-23";;
  bv-a08) A=1; P="bg1:24-79 bh1:1-27 bh2:1-14";;
  bv-a09) A=1; P="bh2:15-71 bi1:1-38 bi2:1-2";;
  bv-a10) A=1; P="bi2:3-32 bj1:1-63";;
  bv-a11) A=1; P="bj1:64-65 bj2:1-24 bj3:1-49 bk1:1-20";;
  bv-a12) A=1; P="bk1:21-46 bk2:1-30 bk3:1-40";;
  bv-a13) A=1; P="bk3:41-59 bl1:1-44 bl2:1-26";;
  bv-a14) A=1; P="bl2:27-58 bm1:1-59";;
  bv-a15) A=1; P="bm1:60-65 bm2:1-51 bn1:1-21";;
  bv-a16) A=1; P="bn1:22-27 bn2:1-30 bo1:1-46";;
  bv-a17) A=1; P="bo1:47-50 bo2:1-46 bp1:1-25";;
  bv-a18) A=1; P="bp1:26-55 bp2:1-33";;
  bv-a19) A=1; P="bp2:34-117";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/li.py exec bash transfer/setup7.sh $1 $P
