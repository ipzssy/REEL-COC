#!/bin/bash
# lots_o.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case $1-$SUB in
  oa-a01) A=1; P="oa1:1-48 oa2:1-34 ob1:1-3";;
  oa-a02) A=1; P="ob1:4-39 ob2:1-32 oc1:1-17";;
  oa-a03) A=1; P="oc1:18-31 oc2:1-34 od1:1-30 od2:1-7";;
  oa-a04) A=1; P="od2:8-26 oe1:1-67";;
  oa-a05) A=1; P="oe2:1-62 of1:1-23";;
  oa-a06) A=1; P="of1:24-80 of2:1-28";;
  oa-a07) A=1; P="of2:29-32 og1:1-41 og2:1-41";;
  oa-a08) A=1; P="og2:42-58 oh1:1-37 oh2:1-31";;
  oa-a09) A=1; P="oh2:32-51 oi1:1-65";;
  oa-a10) A=1; P="oi1:66-78 oi2:1-54 oj1:1-19";;
  oa-a11) A=1; P="oj1:20-38 oj2:1-30 oj3:1-36";;
  oa-a12) A=1; P="oj3:37-46 ok1:1-38 ok2:1-37";;
  oa-a13) A=1; P="ok2:38-47 ol1:1-48 ol2:1-28";;
  oa-a14) A=1; P="ol2:29-31 om1:1-30 om2:1-48 on1:1-4";;
  oa-a15) A=1; P="on1:5-44 on2:1-45";;
  oa-a16) A=1; P="on2:46-67 oo1:1-30 oo2:1-34";;
  oa-a17) A=1; P="oo2:35-94 op1:1-25";;
  oa-a18) A=1; P="op1:26-42 op2:1-60 oq1:1-8";;
  oa-a19) A=1; P="oq1:9-94";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/jo.py exec bash transfer/setup7.sh $1 $P
