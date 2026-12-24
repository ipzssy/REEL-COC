#!/bin/bash
# lots_g.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  ga-a01) A=1; P="ga1:1-45 ga2:1-34 gb1:1-1";;
  ga-a02) A=1; P="gb1:2-52 gb2:1-29";;
  ga-a03) A=1; P="gb2:30-45 gg1:36-43 gg2:1-40 gh1:1-7 gi2:3-14";;
  ga-a04) A=1; P="gc1:1-27 gc2:1-42 gd1:1-3";;
  ga-a05) A=1; P="gd1:4-40 gd2:1-51";;
  ga-a06) A=1; P="gd2:52-62 ge1:1-77 ge2:1-26 ge3:1-16";;
  ga-a07) A=1; P="ge3:17-30 gf1:1-33 gf2:1-44 gg1:1-35";;
  ga-a08) A=1; P="gh1:8-29 gh2:1-38 gi1:1-39 gi2:1-2";;
  ga-a09) A=1; P="gi2:15-33";;
  ga-a10) A=1; P="gi2:49-90 gj1:1-35 gj2:1-27 gj3:1-5";;
  ga-a11) A=1; P="gj3:6-37 gm2:28-43";;
  ga-a12) A=1; P="gj3:38-38 gk1:1-33 gk2:1-12 gm1:29-36 gm2:1-27";;
  ga-a13) A=1; P="gk2:13-54 gl1:1-25 gl2:1-34 gm1:1-28";;
  ga-a14) A=1; P="gm2:44-51 gn1:1-30 gn2:1-7 gp1:19-37";;
  ga-a15) A=1; P="gi2:34-48 gp1:38-59 gp2:1-26";;
  ga-a16) A=1; P="gn2:8-58 go1:1-29";;
  ga-a17) A=1; P="go1:30-58 go2:1-34 gp1:1-18";;
  ga-a18) A=1; P="gp2:27-34 gp3:1-5";;
  ga-a19) A=1; P="gp3:6-86";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/gt.py exec bash transfer/setup7.sh $1 $P
