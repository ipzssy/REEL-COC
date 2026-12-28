#!/bin/bash
# lots_jt.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  jt-a01) A=1; P="ca1:1-38 ca2:1-41 cb1:1-40 cb2:1-28 cb3:1-11";;
  jt-a02) A=1; P="cb3:12-42 cc1:1-36 cc2:1-41 cc3:1-32";;
  jt-a03) A=1; P="cc3:33-38 cd1:1-55 cd2:1-36 ce1:1-38";;
  jt-a04) A=1; P="ce1:39-54 cf1:1-44 cf2:1-38";;
  jt-a05) A=1; P="cf2:39-57 cg1:1-50 cg2:1-52";;
  jt-a06) A=1; P="cg2:53-91 ch1:1-54 ch2:1-4";;
  jt-a07) A=1; P="ch2:5-41 ci1:1-49 ci2:1-44";;
  jt-a08) A=1; P="ci2:45-83 cj1:1-50";;
  jt-a09) A=1; P="cj2:1-44 ck1:1-22";;
  jt-a10) A=1; P="ck1:23-39 ck2:1-38 ck3:1-38";;
  jt-a11) A=1; P="ck3:39-54 cl1:1-36 cl2:1-26";;
  jt-a12) A=1; P="cl2:27-69 cm1:1-45";;
  jt-a13) A=1; P="cm1:46-57 cn1:1-50 cn2:1-36 co1:1-33 co2:1-5";;
  jt-a14) A=1; P="co2:6-50 cp1:1-34";;
  jt-a15) A=1; P="cp1:35-57 cq1:1-51";;
  jt-a16) A=1; P="cq1:52-59 cq2:1-29 cq3:1-51 cr1:1-2";;
  jt-a17) A=1; P="cr1:3-29 cr2:1-57 cr3:1-5";;
  jt-a19) A=1; P="cr3:6-92";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/jt.py exec bash transfer/setup7.sh $1 $P
