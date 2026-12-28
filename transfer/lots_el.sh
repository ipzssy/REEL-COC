#!/bin/bash
# lots_el.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  el-a01) A=1; P="ca1:1-40 ca2:1-12";;
  el-a02) A=1; P="ca2:13-44 cb1:1-74 cc1:1-17";;
  el-a03) A=1; P="cc1:18-60 cc2:1-45 cd1:1-20";;
  el-a04) A=1; P="cd1:21-84";;
  el-a05) A=1; P="cd1:85-88 cd2:1-53 ce1:1-33";;
  el-a06) A=1; P="ce1:34-54 ce2:1-66 cf1:1-10";;
  el-a07) A=1; P="cf1:11-50 cf2:1-41";;
  el-a08) A=1; P="cf2:42-64 cg1:1-71";;
  el-a09) A=1; P="ch1:1-81 ch2:1-35";;
  el-a10) A=1; P="ch2:36-55 ci1:1-44 ci2:1-24";;
  el-a11) A=1; P="ci2:25-40 cj1:1-48";;
  el-a12) A=1; P="cj2:1-30 cj3:1-31 cj4:1-25";;
  el-a13) A=1; P="cj4:26-38 ck1:1-88 cl1:1-21";;
  el-a14) A=1; P="cl1:22-75 cm1:1-35";;
  el-a15) A=1; P="cm1:36-59 cm2:1-47";;
  el-a16) A=1; P="cm2:48-78 cm3:1-45";;
  el-a17) A=1; P="cm3:46-71";;
  el-a19) A=1; P="cm3:72-85";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/el.py exec bash transfer/setup7.sh $1 $P
