#!/bin/bash
# lots_gd.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  gd-a01) A=1; P="ta1:1-10";;
  gd-a02) A=1; P="ta1:11-44 ta2:1-35";;
  gd-a03) A=1; P="ta2:36-37 tb1:1-52 tb2:1-38 tc1:1-2";;
  gd-a04) A=1; P="tc1:3-37";;
  gd-a05) A=1; P="tc1:38-53 td1:1-58 td2:1-39";;
  gd-a06) A=1; P="td2:40-56 te1:1-51";;
  gd-a07) A=1; P="te2:1-46 tf1:1-21";;
  gd-a08) A=1; P="tf1:22-54 tg1:1-31 tg2:1-55 th1:1-2";;
  gd-a09) A=1; P="th1:3-46 th2:1-45";;
  gd-a10) A=1; P="th2:46-56 ti1:1-67 tj1:1-19";;
  gd-a11) A=1; P="tj1:20-33 tj2:1-37 tk1:1-27";;
  gd-a12) A=1; P="tk1:28-39 tk2:1-45 tl1:1-35";;
  gd-a13) A=1; P="tl1:36-64 tm1:1-21";;
  gd-a14) A=1; P="tm1:22-38 tm2:1-49 tn1:1-16";;
  gd-a15) A=1; P="tn1:17-40 tn2:1-13";;
  gd-a16) A=1; P="tn2:14-39 to1:1-21";;
  gd-a17) A=1; P="to1:22-42 to2:1-37";;
  gd-a19) A=1; P="to2:38-144";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/gd.py exec bash transfer/setup7.sh $1 $P
