#!/bin/bash
# lots_fo.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  fo-a01) A=1; P="ma1:1-59 ma2:1-36 mb1:1-32";;
  fo-a02) A=1; P="mb1:33-60 mb2:1-43 mb3:1-38";;
  fo-a03) A=1; P="mc1:1-52 mc2:1-38";;
  fo-a04) A=1; P="mc2:39-47 md1:1-73 md2:1-8";;
  fo-a05) A=1; P="md2:9-49 md3:1-29 me1:1-23";;
  fo-a06) A=1; P="me1:24-39 me2:1-37 me3:1-41";;
  fo-a07) A=1; P="me3:42-48 mf1:1-30 mf2:1-34 mf3:1-22";;
  fo-a08) A=1; P="mf3:23-23 mg1:1-54 mh1:1-29";;
  fo-a09) A=1; P="mh1:30-42 mh2:1-52 mi1:1-1";;
  fo-a10) A=1; P="mi1:2-48 mi2:1-39";;
  fo-a11) A=1; P="mj1:1-44 mj2:1-32";;
  fo-a12) A=1; P="mj2:33-60 mk1:1-56 mk2:1-1";;
  fo-a13) A=1; P="mk2:2-43 ml1:1-31 ml2:1-14";;
  fo-a14) A=1; P="ml2:15-26 ml3:1-34 mm1:1-28";;
  fo-a15) A=1; P="mm1:29-70 mn1:1-30";;
  fo-a16) A=1; P="mn1:31-41 mn2:1-50 mo1:1-25";;
  fo-a17) A=1; P="mo1:26-56 mo2:1-39 mo3:1-14";;
  fo-a19) A=1; P="mo3:15-98";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/fo.py exec bash transfer/setup7.sh $1 $P
