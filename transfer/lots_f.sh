#!/bin/bash
# lots_f.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case $1-$SUB in
  fc-a01) A=1; P="ta1:1-42 ta2:1-34 tb1:1-18";;
  fc-a02) A=1; P="tb1:19-24 tb2:1-46 tc1:1-27 tc2:1-16";;
  fc-a03) A=1; P="tc2:17-34 td1:1-47 td2:1-30";;
  fc-a04) A=1; P="td2:31-60 te1:1-50 te2:1-15";;
  fc-a05) A=1; P="te2:16-32 te3:1-39 te4:1-29 tf1:1-10";;
  fc-a06) A=1; P="tf1:11-37 tf2:1-28 tf3:1-38 tf4:1-2";;
  fc-a07) A=1; P="tf4:3-47 tg1:1-49";;
  fc-a08) A=1; P="tg1:50-70 tg2:1-33 th1:1-30 th2:1-11";;
  fc-a09) A=1; P="th2:12-51 ti1:1-55";;
  fc-a10) A=1; P="ti1:56-58 ti2:1-92";;
  fc-a11) A=1; P="tj1:1-60 tj2:1-35";;
  fc-a12) A=1; P="tj2:36-39 tk1:1-49 tk2:1-42";;
  fc-a13) A=1; P="tk2:43-50 tk3:1-39 tl1:1-41 tl2:1-6";;
  fc-a14) A=1; P="tl2:7-27 tl3:1-42 tl4:1-32";;
  fc-a15) A=1; P="tl4:33-52 tl5:1-53 tm1:1-22";;
  fc-a16) A=1; P="tm1:23-32 tm2:1-34 tm3:1-31 tm4:1-20";;
  fc-a17) A=1; P="tm4:21-35 tn1:1-79 tn2:1-1";;
  fc-a18) A=1; P="tn2:2-41 to1:1-55";;
  fc-a19) A=1; P="to1:56-92 to2:1-58";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/fi.py exec bash transfer/setup7.sh $1 $P
