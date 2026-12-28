#!/bin/bash
# lots_ft.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  ft-a01) A=1; P="oa1:1-39 oa2:1-7";;
  ft-a02) A=1; P="oa2:8-61 ob1:1-28";;
  ft-a03) A=1; P="ob1:29-42 ob2:1-49 oc1:1-11";;
  ft-a04) A=1; P="oc1:12-68 oc2:1-47 oc3:1-3";;
  ft-a05) A=1; P="oc3:4-43 oc4:1-44 od1:1-19";;
  ft-a06) A=1; P="od1:20-86 oe1:1-29";;
  ft-a07) A=1; P="oe1:30-55 of1:1-26 of2:1-32";;
  ft-a08) A=1; P="of2:33-46 of3:1-41 og1:1-67";;
  ft-a09) A=1; P="og1:68-83 oh1:1-52 oh2:1-11";;
  ft-a10) A=1; P="oh2:12-40 oh3:1-43";;
  ft-a11) A=1; P="oh3:44-54 oi1:1-32 oi2:1-42";;
  ft-a12) A=1; P="oi2:43-47 oj1:1-84 ok1:1-13";;
  ft-a13) A=1; P="ok1:14-50 ok2:1-66 ol1:1-9";;
  ft-a14) A=1; P="ol1:10-84 om1:1-12";;
  ft-a15) A=1; P="om1:13-55";;
  ft-a16) A=1; P="om1:56-70 on1:1-35 on2:1-34";;
  ft-a17) A=1; P="on2:35-46 on3:1-88";;
  ft-a19) A=1; P="on3:89-96";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/ft.py exec bash transfer/setup7.sh $1 $P
