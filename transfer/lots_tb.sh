#!/bin/bash
# lots_tb.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  tb-a01) A=1; P="za1:1-25 za2:1-81 zb1:1-59 zb2:1-15";;
  tb-a02) A=1; P="zb2:16-55 zc1:1-60 zc2:1-15";;
  tb-a03) A=1; P="zc2:16-47 zd1:1-36 zd2:1-62 ze1:1-1";;
  tb-a04) A=1; P="ze1:2-81 zf1:1-48";;
  tb-a05) A=1; P="zf1:49-91 zg1:1-72 zg2:1-18";;
  tb-a06) A=1; P="zg2:19-44 zh1:1-76 zh2:1-32";;
  tb-a07) A=1; P="zh2:33-59 zi1:1-105";;
  tb-a08) A=1; P="zi1:106-139 zj1:1-87 zk1:1-4";;
  tb-a09) A=1; P="zk1:5-47 zk2:1-54";;
  tb-a10) A=1; P="zk2:55-62 zl1:1-40 zl2:1-16";;
  tb-a11) A=1; P="zl2:17-30 zl3:1-29 zl4:1-40 zm1:1-27";;
  tb-a12) A=1; P="zm1:28-47 zn1:1-59 zo1:1-42";;
  tb-a13) A=1; P="zo1:43-50";;
  tb-a14) A=1; P="zo1:51-58 zo2:1-99";;
  tb-a15) A=1; P="zo2:100-108 zp1:1-71 zq1:1-25";;
  tb-a16) A=1; P="zq1:26-33";;
  tb-a17) A=1; P="zq1:34-42 zr1:1-37 zr2:1-47 zs1:1-26";;
  tb-a19) A=1; P="zs1:27-34 zs2:1-113";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/tb.py exec bash transfer/setup7.sh $1 $P
