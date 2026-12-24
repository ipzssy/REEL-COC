#!/bin/bash
# lots_o.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  oa-a01) A=1; P="oa1:1-48 oa2:1-34 ob1:1-39 ob2:1-32 oc1:1-31 oc2:1-34 od1:1-30 od2:1-26 oe1:1-58";;
  oa-a02) A=1; P="oe1:59-67 oe2:1-62 of1:1-65";;
  oa-a03) A=1; P="of1:66-80 of2:1-32 og1:1-5";;
  oa-a04) A=1; P="og1:6-41 og2:1-10";;
  oa-a05) A=1; P="og2:11-56";;
  oa-a06) A=1; P="og2:57-58 oh1:1-37 oh2:1-51 oi1:1-68";;
  oa-a07) A=1; P="oi1:69-78 oi2:1-35";;
  oa-a08) A=1; P="oi2:36-54 oj1:1-22";;
  oa-a09) A=1; P="oj1:23-38 oj2:1-30 oj3:1-1";;
  oa-a10) A=1; P="oj3:2-45";;
  oa-a11) A=1; P="oj3:46-46 ok1:1-38 ok2:1-6";;
  oa-a12) A=1; P="ok2:7-47 ol1:1-1";;
  oa-a13) A=1; P="ol1:2-43";;
  oa-a14) A=1; P="ol1:44-48 ol2:1-31 om1:1-7";;
  oa-a15) A=1; P="om1:8-30 om2:1-14";;
  oa-a16) A=1; P="om2:15-48 on1:1-44 on2:1-8";;
  oa-a17) A=1; P="oo2:5-94 op1:1-42 op2:1-24";;
  oa-a18) A=1; P="on2:9-67 oo1:1-30 oo2:1-4 op2:25-60 oq1:1-8";;
  oa-a19) A=1; P="oq1:9-94";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/jo.py exec bash transfer/setup7.sh $1 $P
