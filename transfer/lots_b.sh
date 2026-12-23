#!/bin/bash
# lots_b.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case $1-$SUB in
  ba-a01) A=5; P="ya1:1-42 ye3:1-31 yi3:1-43 yl6:1-42";;
  ba-a02) A=5; P="ya2:1-30 ye4:1-43 yi4:1-35 ym1:1-57";;
  ba-a03) A=5; P="ya3:1-48 ye5:1-31 yi5:1-44 ym2:1-36";;
  ba-a04) A=5; P="ya4:1-40 ye6:1-51 yi6:1-41 ym3:1-40";;
  ba-a05) A=5; P="ya5:1-28 yf1:1-42 yj1:1-43 ym4:1-53";;
  ba-a06) A=5; P="yb1:1-26 yf2:1-28 yj2:1-43 ym5:1-53";;
  ba-a07) A=5; P="yb2:1-41 yf3:1-27 yj3:1-48";;
  ba-a08) A=5; P="yb3:1-55 yf4:1-30 yj4:1-54";;
  ba-a09) A=5; P="yb4:1-32 yf5:1-38 yk1:1-56";;
  ba-a10) A=5; P="yc1:1-26 yg1:1-42 yk2:1-33";;
  ba-a11) A=5; P="yc2:1-41 yg2:1-36 yk3:1-46";;
  ba-a12) A=5; P="yc3:1-39 yg3:1-34 yk4:1-52";;
  ba-a13) A=5; P="yc4:1-50 yg4:1-47 yk5:1-39";;
  ba-a14) A=5; P="yc5:1-28 yg5:1-31 yk6:1-57";;
  ba-a15) A=5; P="yd1:1-36 yh1:1-36 yl1:1-45";;
  ba-a16) A=5; P="yd2:1-48 yh2:1-43 yl2:1-47";;
  ba-a17) A=5; P="yd3:1-62 yh3:1-48 yl3:1-84";;
  ba-a18) A=5; P="ye1:1-59 yi1:1-47 yl4:1-31";;
  ba-a19) A=5; P="ye2:1-30 yi2:1-65 yl5:1-63";;
  ba2-a01) A=5; P="yi4:1-35 yi6:1-41 yj2:1-43 yk1:1-56";;
  ba2-a02) A=5; P="yi5:1-44 yj1:1-43 yj3:1-48 yl4:1-31";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/b.py exec bash transfer/setup7.sh $1 $P
