#!/bin/bash
# lots_cn.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  cn-a01) A=1; P="ga1:1-44 ga2:1-48 gb1:1-44 gb2:1-34";;
  cn-a02) A=1; P="gb2:35-48 gc1:1-57 gd1:1-16";;
  cn-a03) A=1; P="gd1:17-70";;
  cn-a04) A=1; P="gd1:71-86 ge1:1-48";;
  cn-a05) A=1; P="ge1:49-65 gf1:1-14";;
  cn-a06) A=1; P="gf1:15-31 gf2:1-30 gf3:1-47";;
  cn-a07) A=1; P="gf3:48-57 gg1:1-70 gh1:1-36";;
  cn-a08) A=1; P="gh1:37-44 gh2:1-53 gi1:1-46 gj1:1-3";;
  cn-a09) A=1; P="gj1:4-27";;
  cn-a10) A=1; P="gj1:28-31 gj2:1-33 gj3:1-33 gk1:1-34";;
  cn-a11) A=1; P="gk1:35-58";;
  cn-a12) A=1; P="gk1:59-89 gl1:1-42 gm1:1-25";;
  cn-a13) A=1; P="gm1:26-51 gm2:1-33 gn1:1-14";;
  cn-a14) A=1; P="gn1:15-35";;
  cn-a15) A=1; P="gn1:36-69 gn2:1-32";;
  cn-a16) A=1; P="gn2:33-48 go1:1-44 gp1:1-31";;
  cn-a17) A=1; P="gp1:32-122";;
  cn-a19) A=1; P="gp1:123-147";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/cn.py exec bash transfer/setup7.sh $1 $P
