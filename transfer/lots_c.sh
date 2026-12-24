#!/bin/bash
# lots_c.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  gl-a01) A=1; P="ca1:1-40 ca2:1-40 cb1:1-44 cb2:1-17";;
  gl-a02) A=1; P="cb2:18-56 cb3:1-32 cc1:1-45 cc2:1-16";;
  gl-a03) A=1; P="cc2:17-42 cc3:1-32 cd1:1-58";;
  gl-a04) A=1; P="cd1:59-69 cd2:1-57 ce1:1-37";;
  gl-a05) A=1; P="ce1:38-42 ce2:1-48 cf1:1-44 cf2:1-7";;
  gl-a06) A=1; P="cf2:8-47 cf3:1-51 cg1:1-14";;
  gl-a07) A=1; P="cg1:15-30 cg2:1-68 ch1:1-18";;
  gl-a08) A=1; P="ch1:19-39 ch2:1-50 ci1:1-24";;
  gl-a09) A=1; P="ci1:25-66 ci2:1-41 cj1:1-21";;
  gl-a10) A=1; P="cj1:22-43 cj2:1-59 ck1:1-19";;
  gl-a11) A=1; P="ck1:20-66 cl1:1-54 cl2:1-2";;
  gl-a12) A=1; P="cl2:3-55 cl3:1-41";;
  gl-a13) A=1; P="cl3:42-59 cm1:1-53 cn1:1-24";;
  gl-a14) A=1; P="cn1:25-61 cn2:1-45 co1:1-15";;
  gl-a15) A=1; P="co1:16-65 co2:1-33";;
  gl-a16) A=1; P="co2:34-44 cp1:1-72 cp2:1-9";;
  gl-a17) A=1; P="cp2:10-92";;
  gl-a18) A=1; P="cp2:93-109 cq1:1-55";;
  gl-a19) A=1; P="cq1:56-87 cq2:1-63";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/gl.py exec bash transfer/setup7.sh $1 $P
