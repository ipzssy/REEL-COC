#!/bin/bash
# lots_w.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case $1-$SUB in
  wa-a01) A=1; P="za1:1-48 za2:1-28 zb1:1-15";;
  wa-a02) A=1; P="zb1:16-30 zb2:1-34 zb3:1-29 zb4:1-14";;
  wa-a03) A=1; P="zb4:15-30 zc1:1-76";;
  wa-a04) A=1; P="zc1:77-89 zc2:1-43 zd1:1-35";;
  wa-a05) A=1; P="zd1:36-48 zd2:1-38 ze1:1-41";;
  wa-a06) A=1; P="ze1:42-80 ze2:1-53";;
  wa-a07) A=1; P="ze2:54-71 zf1:1-74";;
  wa-a08) A=1; P="zf1:75-77 zg1:1-88";;
  wa-a09) A=1; P="zg1:89-99 zg2:1-34 zg3:1-39 zh1:1-8";;
  wa-a10) A=1; P="zh1:9-65 zh2:1-35";;
  wa-a11) A=1; P="zh2:36-76 zh3:1-44 zi1:1-7";;
  wa-a12) A=1; P="zi1:8-40 zi2:1-47 zj1:1-11";;
  wa-a13) A=1; P="zj1:12-37 zj2:1-66";;
  wa-a14) A=1; P="zj2:67-82 zk1:1-49 zk2:1-27";;
  wa-a15) A=1; P="zk2:28-47 zl1:1-70 zl2:1-2";;
  wa-a16) A=1; P="zl2:3-63 zm1:1-30";;
  wa-a17) A=1; P="zm1:31-75 zm2:1-44 zm3:1-3";;
  wa-a18) A=1; P="zm3:4-31 zn1:1-64";;
  wa-a19) A=1; P="zn1:65-71 zn2:1-85";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/pp.py exec bash transfer/setup7.sh $1 $P
