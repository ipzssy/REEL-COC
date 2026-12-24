#!/bin/bash
# lots_t.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  ta-a01) A=1; P="ta1:1-46 ta2:1-35 tb1:1-52 tb2:1-8";;
  ta-a02) A=1; P="tb2:9-40 tc1:1-46 tc2:1-37 td1:1-14";;
  ta-a03) A=1; P="td1:15-44 td2:1-42 td3:1-38";;
  ta-a04) A=1; P="td3:39-57 te1:1-82 te2:1-3";;
  ta-a05) A=1; P="te2:4-60 tf1:1-38 tf2:1-10";;
  ta-a06) A=1; P="tf2:11-48 tg1:1-42 tg2:1-26";;
  ta-a07) A=1; P="tg2:27-60 th1:1-42 th2:1-25";;
  ta-a08) A=1; P="th2:26-77 ti1:1-41";;
  ta-a09) A=1; P="ti1:42-51 ti2:1-31 ti3:1-58";;
  ta-a10) A=1; P="ti3:59-76 tj1:1-72 tj2:1-2";;
  ta-a11) A=1; P="tj2:3-42 tk1:1-44";;
  ta-a12) A=1; P="tk1:45-47 tk2:1-66 tl1:1-22";;
  ta-a13) A=1; P="tl1:23-42 tl2:1-69 tm1:1-9";;
  ta-a14) A=1; P="tm1:10-94";;
  ta-a15) A=1; P="tm2:1-50 tm3:1-28";;
  ta-a16) A=1; P="tm3:29-50 tm4:1-59 tn1:1-16";;
  ta-a17) A=1; P="tn1:17-50 tn2:1-50 to1:1-11";;
  ta-a19) A=1; P="to1:12-68 tp1:1-28 tp2:1-95";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/tr.py exec bash transfer/setup7.sh $1 $P
