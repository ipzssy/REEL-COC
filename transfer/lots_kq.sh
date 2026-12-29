#!/bin/bash
# lots_kq.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  kq-a01) A=1; P="za1:1-8";;
  kq-a02) A=1; P="za1:9-31";;
  kq-a03) A=1; P="za1:32-47 za2:1-35 zb1:1-53 zb2:1-40";;
  kq-a04) A=1; P="zb2:41-57 zc1:1-52 zc2:1-11";;
  kq-a05) A=1; P="zc2:12-58 zd1:1-44 zd2:1-24";;
  kq-a06) A=1; P="zd2:25-61 ze1:1-55 ze2:1-53 zf1:1-6";;
  kq-a07) A=1; P="zf1:7-63 zg1:1-43 zg2:1-17";;
  kq-a08) A=1; P="zg2:18-29 zg3:1-29 zh1:1-55 zi1:1-50";;
  kq-a09) A=1; P="zi1:51-63 zi2:1-31 zj1:1-27";;
  kq-a10) A=1; P="zj1:28-57 zj2:1-38 zk1:1-31 zk2:1-4";;
  kq-a11) A=1; P="zk2:5-45 zk3:1-28 zl1:1-24";;
  kq-a12) A=1; P="zl1:25-63 zm1:1-40 zm2:1-30 zm3:1-1";;
  kq-a13) A=1; P="zm3:2-30 zm4:1-36 zn1:1-34";;
  kq-a14) A=1; P="zn1:35-80 zo1:1-51";;
  kq-a15) A=1; P="zo1:52-55 zo2:1-41 zp1:1-51 zq1:1-4";;
  kq-a16) A=1; P="zq1:5-59 zq2:1-26 zr1:1-10";;
  kq-a17) A=1; P="zr1:11-54";;
  kq-a19) A=1; P="zr1:55-156";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/kq.py exec bash transfer/setup7.sh $1 $P
