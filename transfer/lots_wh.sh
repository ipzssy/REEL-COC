#!/bin/bash
# lots_wh.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  wh-a01) A=1; P="ta1:1-46 ta2:1-47 tb1:1-55";;
  wh-a02) A=1; P="tb1:56-63 tb2:1-30 tc1:1-81 tc2:1-9";;
  wh-a03) A=1; P="tc2:10-61 td1:1-53";;
  wh-a04) A=1; P="td1:54-78 td2:1-29 te1:1-51";;
  wh-a05) A=1; P="te1:52-63 te2:1-39 tf1:1-58";;
  wh-a06) A=1; P="tf1:59-68 tf2:1-42 tg1:1-58";;
  wh-a07) A=1; P="tg1:59-68 tg2:1-41 th1:1-30 th2:1-27";;
  wh-a08) A=1; P="th2:28-37 th3:1-38 ti1:1-51";;
  wh-a09) A=1; P="ti1:52-81 ti2:1-40 tj1:1-7";;
  wh-a10) A=1; P="tj1:8-84 tj2:1-23";;
  wh-a11) A=1; P="tj2:24-59 tj3:1-45 tk1:1-8";;
  wh-a12) A=1; P="tk1:9-53 tk2:1-36 tl1:1-18";;
  wh-a13) A=1; P="tl1:19-48 tl2:1-40 tl3:1-32";;
  wh-a14) A=1; P="tl3:33-34 tm1:1-66 tn1:1-18";;
  wh-a15) A=1; P="tn1:19-39 tn2:1-48 to1:1-15";;
  wh-a16) A=1; P="to1:16-55 to2:1-41 to3:1-20";;
  wh-a17) A=1; P="to3:21-41 tp1:1-59 tp2:1-18";;
  wh-a19) A=1; P="tp2:19-116";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/wh.py exec bash transfer/setup7.sh $1 $P
