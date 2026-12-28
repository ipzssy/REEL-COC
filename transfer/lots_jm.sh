#!/bin/bash
# lots_jm.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  jm-a01) A=1; P="ya1:1-41 ya2:1-53 yb1:1-38 yb2:1-32";;
  jm-a02) A=1; P="yb2:33-36 yc1:1-40";;
  jm-a03) A=1; P="yc1:41-78 yd1:1-25 yd2:1-22";;
  jm-a04) A=1; P="yd2:23-42 ye1:1-43 ye2:1-8";;
  jm-a05) A=1; P="ye2:9-39 yf1:1-36 yf2:1-31";;
  jm-a06) A=1; P="yf2:32-36 yf3:1-34 yf4:1-34 yg1:1-52 yg2:1-10";;
  jm-a07) A=1; P="yg2:11-64 yh1:1-37";;
  jm-a08) A=1; P="yh1:38-52 yh2:1-62 yi1:1-68 yj1:1-13";;
  jm-a09) A=1; P="yj1:14-69 yj2:1-56 yk1:1-9";;
  jm-a10) A=1; P="yk1:10-53 yl1:1-23";;
  jm-a11) A=1; P="yl1:24-49 yl2:1-41 ym1:1-12";;
  jm-a12) A=1; P="ym1:13-35 ym2:1-35 ym3:1-7";;
  jm-a13) A=1; P="ym3:8-41 yn1:1-53 yn2:1-12";;
  jm-a14) A=1; P="yn2:13-41";;
  jm-a15) A=1; P="yn2:42-52 yo1:1-46 yo2:1-18";;
  jm-a16) A=1; P="yo2:19-37 yp1:1-54 yp2:1-22";;
  jm-a17) A=1; P="yp2:23-98";;
  jm-a19) A=1; P="yp2:99-110";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/jm.py exec bash transfer/setup7.sh $1 $P
