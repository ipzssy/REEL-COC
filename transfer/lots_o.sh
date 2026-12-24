#!/bin/bash
# lots_o.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  oa-a01) A=1; P="oa1:1-48 oa2:1-34 ob1:1-39 ob2:1-32 oc1:1-31 oc2:1-34 od1:1-30 od2:1-26 oe1:1-58";;
  oa-a02) A=1; P="oe1:59-67 oe2:1-62 of1:1-67";;
  oa-a03) A=1; P="of1:68-80 of2:1-4 ok1:6-7";;
  oa-a04) A=1; P="of2:5-32 og1:1-41 og2:1-12 oj1:8-13";;
  oa-a05) A=1; P="og2:13-58 oh1:1-37 oh2:1-24 oi2:43-54 oj1:1-7";;
  oa-a06) A=1; P="oh2:25-51 oi1:1-78 oi2:1-42";;
  oa-a07) A=1; P="oj1:14-38 oj2:1-30 oj3:1-33";;
  oa-a08) A=1; P="oj3:34-46 ok1:1-5";;
  oa-a09) A=1; P="ok1:8-15";;
  oa-a10) A=1; P="ok1:17-28";;
  oa-a11) A=1; P="ok1:29-38 ok2:1-22";;
  oa-a12) A=1; P="ok2:23-47 ol1:1-30";;
  oa-a13) A=1; P="ol1:31-48 ol2:1-31 om1:1-30 op2:25-43";;
  oa-a14) A=1; P="ok1:16-16 op2:44-59";;
  oa-a15) A=1; P="op2:60-60 oq1:1-8";;
  oa-a16) A=1; P="om2:1-48 on1:1-44 on2:1-8";;
  oa-a17) A=1; P="oo2:5-94 op1:1-42 op2:1-24";;
  oa-a18) A=1; P="on2:9-67 oo1:1-30 oo2:1-4";;
  oa-a19) A=1; P="oq1:9-94";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/jo.py exec bash transfer/setup7.sh $1 $P
