#!/bin/bash
# lots_rb.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  rb-a01) A=1; P="ma1:1-59 ma2:1-50 mb1:1-10";;
  rb-a02) A=1; P="mb1:11-63 mb2:1-28 mc1:1-19";;
  rb-a03) A=1; P="mc1:20-36 mc2:1-62 md1:1-8";;
  rb-a04) A=1; P="md1:9-45 me1:1-50";;
  rb-a05) A=1; P="me1:51-84 mf1:1-31 mf2:1-26";;
  rb-a06) A=1; P="mf2:27-51 mf3:1-40 mg1:1-26";;
  rb-a07) A=1; P="mg1:27-57 mg2:1-27 mg3:1-30";;
  rb-a08) A=1; P="mg3:31-44 mg4:1-37 mh1:1-31";;
  rb-a09) A=1; P="mh1:32-63 mi1:1-34";;
  rb-a10) A=1; P="mi1:35-71 mi2:1-42 mj1:1-4";;
  rb-a11) A=1; P="mj1:5-48 mj2:1-30";;
  rb-a12) A=1; P="mj2:31-37 mj3:1-66 mk1:1-8";;
  rb-a13) A=1; P="mk1:9-41 mk2:1-45 ml1:1-6";;
  rb-a14) A=1; P="ml1:7-65 ml2:1-12";;
  rb-a15) A=1; P="ml2:13-36 ml3:1-37 mm1:1-10";;
  rb-a16) A=1; P="mm1:11-81 mm2:1-13";;
  rb-a17) A=1; P="mm2:14-51 mn1:1-45";;
  rb-a19) A=1; P="mn1:46-133";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/rb.py exec bash transfer/setup7.sh $1 $P
