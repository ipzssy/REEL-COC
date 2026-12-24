#!/bin/bash
# lots_c.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  gl-a01) A=1; P="ca1:1-40 ca2:1-40 cb1:1-3";;
  gl-a02) A=1; P="cb1:4-44 cb2:1-31";;
  gl-a03) A=1; P="cb2:32-56 cb3:1-32 cc1:1-5";;
  gl-a04) A=1; P="cc1:6-45 cc2:1-19 cc2:20-42 cc3:1-32 cd1:1-4";;
  gl-a05) A=1; P="cd1:5-7 ce2:1-48 cf1:1-11";;
  gl-a06) A=1; P="cd1:8-69";;
  gl-a07) A=1; P="cd2:1-57 ce1:1-3";;
  gl-a08) A=1; P="ce1:4-42 cf1:12-44 cf2:1-18 cg1:1-4";;
  gl-a09) A=1; P="ci2:14-41 cj1:1-43 cj2:1-7 cg1:5-30 cg2:1-18";;
  gl-a10) A=1; P="cf2:19-47 cf3:1-51 cg2:19-68 ch1:1-5 ci1:1-1";;
  gl-a11) A=1; P="ch1:6-39 ch2:1-50 ci1:2-51";;
  gl-a12) A=1; P="cj2:9-59 ci1:52-66 ci2:1-13 cj2:8-8 ck1:1-27";;
  gl-a13) A=1; P="cl2:21-55 cl3:1-24 ck1:28-66 cl1:1-19";;
  gl-a14) A=1; P="cl3:25-59 cm1:1-53 cn1:1-61 cn2:1-7";;
  gl-a15) A=1; P="cn2:8-45 cl1:20-54 cl2:1-13";;
  gl-a16) A=1; P="co2:41-44 cp1:1-53 cl2:14-20 co1:1-50";;
  gl-a17) A=1; P="cp1:54-72 cp2:1-109 cq1:1-86";;
  gl-a19) A=1; P="cq1:87-87 cq2:1-63 co1:51-65 co2:1-40";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/gl.py exec bash transfer/setup7.sh $1 $P
