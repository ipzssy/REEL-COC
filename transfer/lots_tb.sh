#!/bin/bash
# lots_tb.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  tb-a01) A=1; P="za1:1-25 za2:1-81 zb1:1-59 zb2:1-4";;
  tb-a02) A=1; P="zb2:5-55 zc1:1-60 zc2:1-4";;
  tb-a03) A=1; P="zc2:5-47 zd1:1-36 zd2:1-62 ze1:1-12";;
  tb-a04) A=1; P="ze1:13-81 zf1:1-41";;
  tb-a05) A=1; P="zf1:42-91 zg1:1-23";;
  tb-a06) A=1; P="zg1:24-72 zg2:1-44 zh1:1-21";;
  tb-a07) A=1; P="zh1:22-76 zh2:1-59 zi1:1-18";;
  tb-a08) A=1; P="zi1:19-139 zj1:1-27";;
  tb-a09) A=1; P="zj1:28-87 zk1:1-47 zk2:1-59";;
  tb-a10) A=1; P="zk2:60-62 zl1:1-38";;
  tb-a11) A=1; P="zl1:39-40 zl2:1-30 zl3:1-29 zl4:1-28";;
  tb-a12) A=1; P="zl4:29-40 zm1:1-47 zn1:1-27";;
  tb-a13) A=1; P="zn1:28-59 zo1:1-52";;
  tb-a14) A=1; P="zo1:53-58 zo2:1-94";;
  tb-a15) A=1; P="zo2:95-108 zp1:1-71 zq1:1-23";;
  tb-a16) A=1; P="zq1:24-31";;
  tb-a17) A=1; P="zq1:32-42 zr1:1-37 zr2:1-47 zs1:1-23";;
  tb-a19) A=1; P="zs1:24-34 zs2:1-113";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/tb.py exec bash transfer/setup7.sh $1 $P
