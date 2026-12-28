#!/bin/bash
# lots_md.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  md-a01) A=1; P="ca1:1-8";;
  md-a02) A=1; P="ca1:9-38 ca2:1-9";;
  md-a03) A=1; P="ca2:10-45 cb1:1-47 cc1:1-51";;
  md-a04) A=1; P="cc1:52-63 cc2:1-53 cd1:1-26";;
  md-a05) A=1; P="cd1:27-53 cd2:1-27 cd3:1-26 cd4:1-34 ce1:1-38 ce2:1-34";;
  md-a06) A=1; P="ce2:35-78 cf1:1-70 cg1:1-14";;
  md-a07) A=1; P="cg1:15-72 ch1:1-51 ci1:1-25";;
  md-a08) A=1; P="ci1:26-46 ci2:1-38 cj4:1-12";;
  md-a09) A=1; P="cj4:13-77 cj1:1-15";;
  md-a10) A=1; P="cj1:16-32 cj2:1-30 cj3:1-32 ck1:1-28";;
  md-a11) A=1; P="ck1:29-77 ck2:1-59 cl1:1-26";;
  md-a12) A=1; P="cl1:27-63 cm1:1-41 cm2:1-38 cn1:1-1";;
  md-a13) A=1; P="cn1:2-54 co1:1-12";;
  md-a14) A=1; P="co1:13-53 co2:1-48 cp1:1-3";;
  md-a15) A=1; P="cp1:4-24";;
  md-a16) A=1; P="cp1:25-33 cp2:1-30 cq1:1-45";;
  md-a17) A=1; P="cq1:46-59 cq2:1-128";;
  md-a19) A=1; P="cq2:129-141";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/md.py exec bash transfer/setup7.sh $1 $P
