#!/bin/bash
# lots_dj.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  dj-a01) A=1; P="ya1:1-33 ya2:1-13";;
  dj-a02) A=1; P="ya2:14-21";;
  dj-a03) A=1; P="ya2:22-49 yb1:1-37 yb2:1-37 yc1:1-60 yd1:1-59";;
  dj-a04) A=1; P="yd1:60-75 yd2:1-46";;
  dj-a05) A=1; P="yd2:47-74 ye1:1-10";;
  dj-a06) A=1; P="ye1:11-55 ye2:1-50";;
  dj-a07) A=1; P="ye2:51-53 yf1:1-54";;
  dj-a08) A=1; P="yf1:55-70 yf2:1-57 yg1:1-63 yh1:1-37 yh2:1-50 yi1:1-35 yi2:1-37 yj1:1-32";;
  dj-a09) A=1; P="yj1:33-42 yj2:1-56 yk1:1-49 yk2:1-48 yl1:1-66";;
  dj-a10) A=1; P="yl1:67-74";;
  dj-a11) A=1; P="yl1:75-83 yl2:1-66 ym1:1-41 ym2:1-27";;
  dj-a12) A=1; P="ym2:28-29 ym3:1-35 yn1:1-43";;
  dj-a13) A=1; P="yn1:44-51";;
  dj-a14) A=1; P="yn1:52-53 yo1:1-63 yp1:1-63 yq1:1-48 yr1:1-13";;
  dj-a15) A=1; P="yr1:14-57 yr2:1-31 ys1:1-43 ys2:1-53";;
  dj-a16) A=1; P="yt1:1-8";;
  dj-a17) A=1; P="yt1:9-38";;
  dj-a19) A=1; P="yt1:39-64 yt2:1-111";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/dj.py exec bash transfer/setup7.sh $1 $P
