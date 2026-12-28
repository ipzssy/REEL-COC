#!/bin/bash
# lots_zq.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  zq-a01) A=1; P="za1:1-42 za2:1-19";;
  zq-a02) A=1; P="za2:20-46 zb1:1-36 zb2:1-14";;
  zq-a03) A=1; P="zb2:15-35 zb3:1-49 zc1:1-18";;
  zq-a04) A=1; P="zc1:19-36 zc2:1-40 zd1:1-8";;
  zq-a05) A=1; P="zd1:9-83 ze1:1-31";;
  zq-a06) A=1; P="ze1:32-41 ze2:1-53 zf1:1-18";;
  zq-a07) A=1; P="zf1:19-59 zg1:1-52";;
  zq-a08) A=1; P="zg1:53-56 zg2:1-28 zg3:1-32 zh1:1-41 zh2:1-3";;
  zq-a09) A=1; P="zh2:4-64 zi1:1-13";;
  zq-a10) A=1; P="zi1:14-25";;
  zq-a11) A=1; P="zi1:26-40 zi2:1-52 zj1:1-3";;
  zq-a12) A=1; P="zj1:4-31 zj2:1-42 zk1:1-38";;
  zq-a13) A=1; P="zk1:39-50 zk2:1-30 zk3:1-28 zk4:1-9";;
  zq-a14) A=1; P="zk4:10-31 zl1:1-44";;
  zq-a15) A=1; P="zl1:45-71 zm1:1-45 zm2:1-19";;
  zq-a16) A=1; P="zm2:20-69 zn1:1-32";;
  zq-a17) A=1; P="zn1:33-47 zn2:1-31";;
  zq-a19) A=1; P="zn2:32-33 zn3:1-120";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/zq.py exec bash transfer/setup7.sh $1 $P
