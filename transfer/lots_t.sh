#!/bin/bash
# lots_t.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  ta-a01) A=1; P="ta1:1-46 ta2:1-35 tb1:1-52 tb2:1-14";;
  ta-a02) A=1; P="tb2:15-40 tc1:1-46 tc2:1-37 td1:1-24";;
  ta-a03) A=1; P="td1:25-44 td2:1-42 td3:1-53";;
  ta-a04) A=1; P="td3:54-57 te1:1-82 te2:1-20";;
  ta-a05) A=1; P="te2:21-60 tf1:1-38 tf2:1-34";;
  ta-a06) A=1; P="tf2:35-48 tg1:1-42 tg2:1-54";;
  ta-a07) A=1; P="tg2:55-60 th1:1-42 th2:1-56";;
  ta-a08) A=1; P="th2:57-77 ti1:1-51 ti2:1-22";;
  ta-a09) A=1; P="ti2:23-31 ti3:1-65";;
  ta-a10) A=1; P="ti3:66-76 tj1:1-72 tj2:1-21";;
  ta-a11) A=1; P="tj2:22-42 tk1:1-47 tk2:1-19";;
  ta-a12) A=1; P="tk2:20-66 tl1:1-42 tl2:1-4";;
  ta-a13) A=1; P="tl2:5-69 tm1:1-37";;
  ta-a14) A=1; P="tm1:38-94 tm2:1-25";;
  ta-a15) A=1; P="tm2:26-50 tm3:1-50 tm4:1-5";;
  ta-a16) A=1; P="tm4:6-59 tn1:1-45";;
  ta-a17) A=1; P="tn1:46-50 tn2:1-50 to1:1-66";;
  ta-a19) A=1; P="to1:67-68 tp1:1-28 tp2:1-95";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/tr.py exec bash transfer/setup7.sh $1 $P
