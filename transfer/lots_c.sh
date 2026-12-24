#!/bin/bash
# lots_c.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  gl-a01) A=1; P="ca1:1-40 ca2:1-40 cb1:1-44 cb2:1-29";;
  gl-a02) A=1; P="cb2:30-56 cb3:1-32 cc1:1-45 cc2:1-33";;
  gl-a03) A=1; P="cc2:34-42 cc3:1-32 cd1:1-69 cd2:1-9";;
  gl-a04) A=1; P="cd2:10-57 ce1:1-42 ce2:1-19";;
  gl-a05) A=1; P="ce2:20-48 cf1:1-44 cf2:1-43";;
  gl-a06) A=1; P="cf2:44-47 cf3:1-51 cg1:1-30 cg2:1-29";;
  gl-a07) A=1; P="cg2:30-68 ch1:1-39 ch2:1-31";;
  gl-a08) A=1; P="ch2:32-50 ci1:1-66 ci2:1-13";;
  gl-a09) A=1; P="ci2:14-41 cj1:1-43 cj2:1-7";;
  gl-a10) A=1; P="cj2:8-59 ck1:1-47";;
  gl-a11) A=1; P="ck1:48-66 cl1:1-54 cl2:1-18";;
  gl-a12) A=1; P="cl2:19-55 cl3:1-59 cm1:1-1";;
  gl-a13) A=1; P="cm1:2-53 cn1:1-56";;
  gl-a14) A=1; P="cn1:57-61 cn2:1-45 co1:1-37";;
  gl-a15) A=1; P="co1:38-65 co2:1-44 cp1:1-10";;
  gl-a16) A=1; P="cp1:11-72 cp2:1-43";;
  gl-a17) A=1; P="cp2:44-109 cq1:1-35";;
  gl-a19) A=1; P="cq1:36-87 cq2:1-63";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/gl.py exec bash transfer/setup7.sh $1 $P
