#!/bin/bash
# lots_df.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  df-a01) A=1; P="oa1:1-40 oa2:1-61";;
  df-a02) A=1; P="oa2:62-64 ob1:1-42 ob2:1-43";;
  df-a03) A=1; P="ob2:44-45 oc1:1-56 oc2:1-37";;
  df-a04) A=1; P="oc2:38-46 od1:1-44 od2:1-28 od3:1-22";;
  df-a05) A=1; P="od3:23-29 oe1:1-35 oe2:1-40 of1:1-36 of2:1-19";;
  df-a06) A=1; P="of2:20-33 og1:1-64 og2:1-26";;
  df-a07) A=1; P="og2:27-33 og3:1-42 og4:1-12";;
  df-a08) A=1; P="og4:13-49 oh1:1-43 oh2:1-30 oh3:1-3";;
  df-a09) A=1; P="oh3:4-38 oi1:1-19";;
  df-a10) A=1; P="oi1:20-75 oj1:1-31";;
  df-a11) A=1; P="oj1:32-64 oj2:1-47 ok1:1-30";;
  df-a12) A=1; P="ok1:31-42 ok2:1-49 ol1:1-26";;
  df-a13) A=1; P="ol1:27-50 om1:1-44";;
  df-a14) A=1; P="om1:45-46 om2:1-54 om3:1-38 on1:1-2";;
  df-a15) A=1; P="on1:3-38 on2:1-42";;
  df-a16) A=1; P="on2:43-61 oo1:1-81 op1:1-11";;
  df-a17) A=1; P="op1:12-48 oq1:1-89";;
  df-a19) A=1; P="oq1:90-114";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/df.py exec bash transfer/setup7.sh $1 $P
