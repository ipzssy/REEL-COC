#!/bin/bash
# lots_cq.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  cq-a01) A=1; P="ya1:1-8";;
  cq-a02) A=1; P="ya1:9-38 ya2:1-58 yb1:1-11";;
  cq-a03) A=1; P="yb1:12-57 yb2:1-45 yc1:1-13";;
  cq-a04) A=1; P="yc1:14-66 yc2:1-19";;
  cq-a05) A=1; P="yc2:20-32 yd1:1-55 yd2:1-50 ye1:1-50";;
  cq-a06) A=1; P="ye1:51-81 ye2:1-13";;
  cq-a07) A=1; P="ye2:14-56 yf1:1-52 yf2:1-46";;
  cq-a08) A=1; P="yf2:47-49 yg1:1-59 yg2:1-49 yh1:1-41";;
  cq-a09) A=1; P="yh1:42-65 yh2:1-47 yi1:1-47";;
  cq-a10) A=1; P="yi1:48-62 yi2:1-43 yj1:1-51 yj2:1-9";;
  cq-a11) A=1; P="yj2:10-44 yk1:1-33 yk2:1-67 yl1:1-2";;
  cq-a12) A=1; P="yl1:3-40";;
  cq-a13) A=1; P="yl1:41-82 ym1:1-59 ym2:1-48 yn1:1-9";;
  cq-a14) A=1; P="yn1:10-61 yo1:1-48 yo2:1-32";;
  cq-a15) A=1; P="yo2:33-61 yp1:1-37 yp2:1-37 yq1:1-27";;
  cq-a16) A=1; P="yq1:28-50 yq2:1-42 yr1:1-59 yr2:1-4";;
  cq-a17) A=1; P="yr2:5-114";;
  cq-a19) A=1; P="yr2:115-140";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/cq.py exec bash transfer/setup7.sh $1 $P
