#!/bin/bash
# lots_sn.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  sn-a01) A=1; P="ba1:1-8";;
  sn-a02) A=1; P="ba1:9-16";;
  sn-a03) A=1; P="ba1:17-38 ba2:1-33 ba3:1-41 bb1:1-34";;
  sn-a04) A=1; P="bb1:35-35 bc1:1-52 bc2:1-10";;
  sn-a05) A=1; P="bc2:11-43 bd1:1-46 bd2:1-39 bd3:1-58 be1:1-10";;
  sn-a06) A=1; P="be1:11-27 be2:1-48 bf1:1-50";;
  sn-a07) A=1; P="bf1:51-72 bf2:1-45 bg1:1-59";;
  sn-a08) A=1; P="bg2:1-50 bh1:1-29 bh2:1-51 bh3:1-36 bi1:1-1";;
  sn-a09) A=1; P="bi1:2-49 bi2:1-28 bi3:1-54 bj1:1-22";;
  sn-a10) A=1; P="bj1:23-32 bj2:1-29 bj3:1-38";;
  sn-a11) A=1; P="bj3:39-51 bk1:1-63 bk2:1-35";;
  sn-a12) A=1; P="bk2:36-58 bl1:1-53 bm1:1-22";;
  sn-a13) A=1; P="bm1:23-35 bm2:1-19";;
  sn-a14) A=1; P="bm2:20-60 bn1:1-31 bn2:1-44";;
  sn-a15) A=1; P="bn2:45-46 bo1:1-51 bo2:1-39 bp1:1-71 bq1:1-8";;
  sn-a16) A=1; P="bq1:9-16";;
  sn-a17) A=1; P="bq1:17-30";;
  sn-a19) A=1; P="bq1:31-143";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/sn.py exec bash transfer/setup7.sh $1 $P
