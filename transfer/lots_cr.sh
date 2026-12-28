#!/bin/bash
# lots_cr.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  cr-a01) A=1; P="ya1:1-70 ya2:1-51 yb1:1-70 yc1:1-14";;
  cr-a02) A=1; P="yc1:15-38 yc2:1-66 yd1:1-34";;
  cr-a03) A=1; P="yd1:35-50 yd2:1-58 ye1:1-31 ye2:1-9";;
  cr-a04) A=1; P="ye2:10-37 yf1:1-47";;
  cr-a05) A=1; P="yf1:48-79 yf2:1-32 yg1:1-24";;
  cr-a06) A=1; P="yg1:25-60 yg2:1-50";;
  cr-a07) A=1; P="yg2:51-54 yh1:1-45 yh2:1-40";;
  cr-a08) A=1; P="yh2:41-43 yi1:1-68 yi2:1-48 yj1:1-39 yj2:1-13";;
  cr-a09) A=1; P="yj2:14-21";;
  cr-a10) A=1; P="yj2:22-59 yk1:1-59 yk2:1-44 yl1:1-19";;
  cr-a11) A=1; P="yl1:20-33 yl2:1-62 ym1:1-56 ym2:1-18";;
  cr-a12) A=1; P="ym2:19-51 yn1:1-29 yn2:1-84 yo1:1-33";;
  cr-a13) A=1; P="yo1:34-41";;
  cr-a14) A=1; P="yo1:42-60 yo2:1-60 yp1:1-10";;
  cr-a15) A=1; P="yp1:11-38 yp2:1-35 yp3:1-21";;
  cr-a16) A=1; P="yp3:22-25 yq1:1-27 yq2:1-43 yq3:1-41";;
  cr-a17) A=1; P="yq3:42-56 yr1:1-38";;
  cr-a19) A=1; P="yr1:39-86 yr2:1-124";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/cr.py exec bash transfer/setup7.sh $1 $P
