#!/bin/bash
# lots_y.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case $1-$SUB in
  ya-a01) A=1; P="ya1:1-48 ya2:1-34 yb1:1-3";;
  ya-a02) A=1; P="yb1:4-40 yb2:1-49";;
  ya-a03) A=1; P="yb2:50-55 yc1:1-37 yc2:1-42";;
  ya-a04) A=1; P="yc2:43-46 yd1:1-31 yd2:1-33 ye1:1-18";;
  ya-a05) A=1; P="ye1:19-36 ye2:1-29 yf1:1-38";;
  ya-a06) A=1; P="yf1:39-69 yf2:1-52 yf3:1-3";;
  ya-a07) A=1; P="yf3:4-45 yg1:1-43";;
  ya-a08) A=1; P="yg1:44-56 yg2:1-73";;
  ya-a09) A=1; P="yg2:74-79 yh1:1-45 yh2:1-34";;
  ya-a10) A=1; P="yh2:35-48 yi1:1-72";;
  ya-a11) A=1; P="yi1:73-78 yi2:1-43 yj1:1-34 yj2:1-2";;
  ya-a12) A=1; P="yj2:3-30 yk1:1-58";;
  ya-a13) A=1; P="yk1:59-62 yk2:1-59 yk3:1-22";;
  ya-a14) A=1; P="yk3:23-29 yl1:1-42 yl2:1-28 ym1:1-9";;
  ya-a15) A=1; P="ym1:10-47 ym2:1-47";;
  ya-a16) A=1; P="ym2:48-50 ym3:1-42 yn1:1-41";;
  ya-a17) A=1; P="yn1:42-51 yn2:1-75";;
  ya-a18) A=1; P="yn2:76-84 yo1:1-47 yo2:1-30";;
  ya-a19) A=1; P="yo2:31-32 yp1:1-84";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/ph.py exec bash transfer/setup7.sh $1 $P
