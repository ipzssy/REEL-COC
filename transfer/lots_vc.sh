#!/bin/bash
# lots_vc.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  vc-a01) A=1; P="ba1:1-8";;
  vc-a02) A=1; P="ba1:9-38";;
  vc-a03) A=1; P="ba1:39-55 ba2:1-47 bb1:1-24";;
  vc-a04) A=1; P="bb1:25-32 bb2:1-26 bb3:1-46";;
  vc-a05) A=1; P="bb3:47-52 bc1:1-61 bc2:1-14";;
  vc-a06) A=1; P="bc2:15-28 bc3:1-30 bd1:1-32 bd2:1-23";;
  vc-a07) A=1; P="bd2:24-52 bd3:1-17";;
  vc-a08) A=1; P="bd3:18-57 be1:1-43 be2:1-30";;
  vc-a09) A=1; P="be2:31-78";;
  vc-a10) A=1; P="bf1:1-41 bf2:1-36";;
  vc-a11) A=1; P="bf2:37-56 bg1:1-54 bg2:1-28";;
  vc-a12) A=1; P="bg2:29-41 bh1:1-32 bh2:1-29";;
  vc-a13) A=1; P="bh2:30-51 bi1:1-38";;
  vc-a14) A=1; P="bi1:39-60 bi2:1-41 bj1:1-23";;
  vc-a15) A=1; P="bj1:24-47 bj2:1-59 bk1:1-38";;
  vc-a16) A=1; P="bk1:39-69 bk2:1-32 bl1:1-41 bl2:1-7";;
  vc-a17) A=1; P="bl2:8-36 bl3:1-42";;
  vc-a19) A=1; P="bl3:43-141";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/vc.py exec bash transfer/setup7.sh $1 $P
