#!/bin/bash
# lots_pd.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  pd-a01) A=1; P="ta1:1-66 ta2:1-38";;
  pd-a02) A=1; P="ta2:39-53 tb1:1-45 tb2:1-47";;
  pd-a03) A=1; P="tb2:48-50 tc1:1-101";;
  pd-a04) A=1; P="tc1:102-105 td1:1-54";;
  pd-a05) A=1; P="td1:55-59 td2:1-57 te1:1-54";;
  pd-a06) A=1; P="te1:55-63 tf1:1-58 tf2:1-56";;
  pd-a07) A=1; P="tf2:57-68 tg1:1-65 tg2:1-53 th1:1-7";;
  pd-a08) A=1; P="th1:8-59";;
  pd-a09) A=1; P="th1:60-61 th2:1-44 ti1:1-62 ti2:1-5";;
  pd-a10) A=1; P="ti2:6-48 tj1:1-52";;
  pd-a11) A=1; P="tj1:53-66 tj2:1-33 tj3:1-40 tk1:1-15";;
  pd-a12) A=1; P="tk1:16-37 tk2:1-50 tl1:1-36 tl2:1-3";;
  pd-a13) A=1; P="tl2:4-54 tm1:1-51 tm2:1-51 tn1:1-2";;
  pd-a14) A=1; P="tn1:3-37 tn2:1-56";;
  pd-a15) A=1; P="tn2:57-57 to1:1-72 tp1:1-24";;
  pd-a16) A=1; P="tp1:25-36 tp2:1-41 tq1:1-17";;
  pd-a17) A=1; P="tq1:18-47 tq2:1-32 tr1:1-41";;
  pd-a19) A=1; P="tr1:42-50 tr2:1-116";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/pd.py exec bash transfer/setup7.sh $1 $P
