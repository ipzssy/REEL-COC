#!/bin/bash
# lots_t.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  ta-a01) A=1; P="ta1:1-46 ta2:1-35 tb1:1-52";;
  ta-a02) A=1; P="tb2:1-40 tc1:1-46 tc2:1-33";;
  ta-a03) A=1; P="tc2:34-37 td1:1-44 td2:1-42 td3:1-12";;
  ta-a04) A=1; P="td3:13-57 te1:1-51";;
  ta-a05) A=1; P="te1:52-82 te2:1-60 tf1:1-8";;
  ta-a06) A=1; P="tf1:9-38 tf2:1-48 tg1:1-29";;
  ta-a07) A=1; P="tg1:30-42 tg2:1-60 th1:1-22";;
  ta-a08) A=1; P="th1:23-42 th2:1-77 ti1:1-32";;
  ta-a09) A=1; P="ti1:33-51 ti2:1-31 ti3:1-8";;
  ta-a10) A=1; P="ti3:9-76 tj1:1-62";;
  ta-a11) A=1; P="tj1:63-72 tj2:1-42 tk1:1-47 tk2:1-11";;
  ta-a12) A=1; P="tk2:12-66 tl1:1-42 tl2:1-21";;
  ta-a13) A=1; P="tl2:22-69 tm1:1-93";;
  ta-a14) A=1; P="tm1:94-94 tm2:1-50 tm3:1-34";;
  ta-a15) A=1; P="tm3:35-50 tm4:1-56";;
  ta-a16) A=1; P="tm4:57-59 tn1:1-50 tn2:1-48";;
  ta-a17) A=1; P="tn2:49-50 to1:1-66";;
  ta-a19) A=1; P="to1:67-68 tp1:1-28 tp2:1-95";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/tr.py exec bash transfer/setup7.sh $1 $P
