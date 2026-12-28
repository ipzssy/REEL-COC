#!/bin/bash
# lots_dj.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  dj-a01) A=1; P="ya1:1-33 ya2:1-49 yb1:1-37 yb2:1-37 yc1:1-60 yd1:1-75 yd2:1-74 ye1:1-55 ye2:1-53 yf1:1-37";;
  dj-a02) A=1; P="yf1:38-70 yf2:1-57 yg1:1-63 yh1:1-37 yh2:1-44";;
  dj-a03) A=1; P="yh2:45-50 yi1:1-31";;
  dj-a04) A=1; P="yi1:32-35 yi2:1-37 yj1:1-42 yj2:1-56 yk1:1-10";;
  dj-a05) A=1; P="yk1:11-17";;
  dj-a06) A=1; P="yk1:18-49 yk2:1-48 yl1:1-49";;
  dj-a07) A=1; P="yl1:50-83 yl2:1-46";;
  dj-a08) A=1; P="yl2:47-66 ym1:1-41 ym2:1-13";;
  dj-a09) A=1; P="ym2:14-29 ym3:1-35 yn1:1-10";;
  dj-a10) A=1; P="yn1:11-18";;
  dj-a11) A=1; P="yn1:19-53 yo1:1-55";;
  dj-a12) A=1; P="yo1:56-63";;
  dj-a13) A=1; P="yp1:1-39";;
  dj-a14) A=1; P="yp1:40-63 yq1:1-48 yr1:1-15";;
  dj-a15) A=1; P="yr1:16-57 yr2:1-31 ys1:1-43 ys2:1-1";;
  dj-a16) A=1; P="ys2:2-9";;
  dj-a17) A=1; P="ys2:10-53 yt1:1-64 yt2:1-59";;
  dj-a19) A=1; P="yt2:60-111";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/dj.py exec bash transfer/setup7.sh $1 $P
