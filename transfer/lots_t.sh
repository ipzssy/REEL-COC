#!/bin/bash
# lots_t.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case $1-$SUB in
  ta-a01) A=1; P="ta1:1-46 ta2:1-35 tb1:1-18";;
  ta-a02) A=1; P="tb1:19-52 tb2:1-40 tc1:1-25";;
  ta-a03) A=1; P="tc1:26-46 tc2:1-37 td1:1-42";;
  ta-a04) A=1; P="td1:43-44 td2:1-42 td3:1-55";;
  ta-a05) A=1; P="td3:56-57 te1:1-82 te2:1-15";;
  ta-a06) A=1; P="te2:16-60 tf1:1-38 tf2:1-17";;
  ta-a07) A=1; P="tf2:18-48 tg1:1-42 tg2:1-26";;
  ta-a08) A=1; P="tg2:27-60 th1:1-42 th2:1-23";;
  ta-a09) A=1; P="th2:24-77 ti1:1-46";;
  ta-a10) A=1; P="ti1:47-51 ti2:1-31 ti3:1-63";;
  ta-a11) A=1; P="ti3:64-76 tj1:1-72 tj2:1-15";;
  ta-a12) A=1; P="tj2:16-42 tk1:1-47 tk2:1-25";;
  ta-a13) A=1; P="tk2:26-66 tl1:1-42 tl2:1-16";;
  ta-a14) A=1; P="tl2:17-69 tm1:1-47";;
  ta-a15) A=1; P="tm1:48-94 tm2:1-50 tm3:1-2";;
  ta-a16) A=1; P="tm3:3-50 tm4:1-51";;
  ta-a17) A=1; P="tm4:52-59 tn1:1-50 tn2:1-42";;
  ta-a18) A=1; P="tn2:43-50 to1:1-68 tp1:1-23";;
  ta-a19) A=1; P="tp1:24-28 tp2:1-95";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/tr.py exec bash transfer/setup7.sh $1 $P
