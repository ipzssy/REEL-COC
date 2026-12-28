#!/bin/bash
# lots_mt.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  mt-a01) A=1; P="ta1:1-51 ta2:1-39 tb1:1-32";;
  mt-a02) A=1; P="tb1:33-53 tc1:1-69 tc2:1-4";;
  mt-a03) A=1; P="tc2:5-35 td1:1-52";;
  mt-a04) A=1; P="td1:53-73 td2:1-62 te1:1-26";;
  mt-a05) A=1; P="te1:27-54 te2:1-37 tf1:1-23";;
  mt-a06) A=1; P="tf1:24-59 tf2:1-39";;
  mt-a07) A=1; P="tf2:40-54 tg1:1-62";;
  mt-a08) A=1; P="tg1:63-79 th1:1-58 ti1:1-17";;
  mt-a09) A=1; P="ti1:18-71 ti2:1-33";;
  mt-a10) A=1; P="ti2:34-72 tj1:1-37 tj2:1-22";;
  mt-a11) A=1; P="tj2:23-41 tk1:1-57 tk2:1-31";;
  mt-a12) A=1; P="tk2:32-43 tl1:1-62 tl2:1-10";;
  mt-a13) A=1; P="tl2:11-44 tm1:1-32";;
  mt-a14) A=1; P="tm1:33-52 tm2:1-53";;
  mt-a15) A=1; P="tm2:54-66 tn1:1-59 to1:1-5";;
  mt-a16) A=1; P="to1:6-57 to2:1-28";;
  mt-a17) A=1; P="to2:29-63 tp1:1-54";;
  mt-a19) A=1; P="tp1:55-66 tq1:1-62";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/mt.py exec bash transfer/setup7.sh $1 $P
