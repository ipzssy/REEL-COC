#!/bin/bash
# lots_ds.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  ds-a01) A=1; P="ma1:1-57 ma2:1-13";;
  ds-a02) A=1; P="ma2:14-39 ma3:1-35 mb1:1-24";;
  ds-a03) A=1; P="mb1:25-28 mb2:1-48 mc1:1-43 mc2:1-27";;
  ds-a04) A=1; P="mc2:28-52 md1:1-26 md2:1-32";;
  ds-a05) A=1; P="md2:33-35 me1:1-51 me2:1-48 mf1:1-54";;
  ds-a06) A=1; P="mf1:55-60 mf2:1-42 mg1:1-47";;
  ds-a07) A=1; P="mg1:48-51 mg2:1-49 mh3:1-44";;
  ds-a08) A=1; P="mh3:45-47 mh1:1-46 mh2:1-55 mi1:1-51";;
  ds-a09) A=1; P="mi1:52-56 mj1:1-51 mj2:1-32";;
  ds-a10) A=1; P="mj3:1-39 mk1:1-62";;
  ds-a11) A=1; P="mk1:63-81 ml1:1-42 ml2:1-41";;
  ds-a12) A=1; P="ml2:42-47 ml3:1-54 mm1:1-23";;
  ds-a13) A=1; P="mm1:24-33 mm2:1-62 mn1:1-34";;
  ds-a14) A=1; P="mn1:35-61 mn2:1-36 mo1:1-3";;
  ds-a15) A=1; P="mo1:4-36 mo2:1-38 mp1:1-27";;
  ds-a16) A=1; P="mp1:28-74 mq1:1-61 mr1:1-14";;
  ds-a17) A=1; P="mr1:15-95";;
  ds-a19) A=1; P="ms1:1-47 ms2:1-125";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/ds.py exec bash transfer/setup7.sh $1 $P
