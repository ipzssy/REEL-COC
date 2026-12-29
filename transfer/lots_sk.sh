#!/bin/bash
# lots_sk.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  sk-a01) A=1; P="oa1:1-69 oa2:1-47 ob1:1-51";;
  sk-a02) A=1; P="ob1:52-64 ob2:1-51 ob3:1-43 ob4:1-38";;
  sk-a03) A=1; P="oc1:1-80 oc2:1-39";;
  sk-a04) A=1; P="oc2:40-57 oc3:1-37 od1:1-43 od2:1-20";;
  sk-a05) A=1; P="od2:21-51 oe1:1-57 oe2:1-35";;
  sk-a06) A=1; P="oe2:36-39 oe3:1-52 oe4:1-46 of1:1-23";;
  sk-a07) A=1; P="of1:24-31 of2:1-59 og1:1-45 og2:1-9";;
  sk-a08) A=1; P="og2:10-32 og3:1-24 og4:1-32 oh1:1-33";;
  sk-a09) A=1; P="oh1:34-67 oi1:1-47 oi2:1-6";;
  sk-a10) A=1; P="oi2:7-42 oj1:1-35 oj2:1-42";;
  sk-a11) A=1; P="oj2:43-44 oj3:1-61 ok1:1-38";;
  sk-a12) A=1; P="ok1:39-60 ok2:1-41";;
  sk-a13) A=1; P="ok2:42-42 ol1:1-59 ol2:1-39 ol3:1-16";;
  sk-a14) A=1; P="ol3:17-28 ol4:1-35 om0:1-44 om1:1-6";;
  sk-a15) A=1; P="om1:7-49 om2:1-34 om3:1-19";;
  sk-a16) A=1; P="om3:20-46 on1:1-87";;
  sk-a17) A=1; P="on1:88-92 on2:1-38 oo1:1-61 oo2:1-6";;
  sk-a19) A=1; P="oo2:7-117";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/sk.py exec bash transfer/setup7.sh $1 $P
