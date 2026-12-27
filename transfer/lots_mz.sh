#!/bin/bash
# lots_mz.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
# d'abord ce qui reste de « Toutes les statues ont mon visage » (les tranches déjà poussées sont sautées)
case "$1-$SUB" in
  mz-a15) G="ac3:1-21 ac2:1-35";;
  mz-a06) G="aa1:1-40";;
  mz-a05) G="ab1:1-31";;
  mz-a03) G="aa2:1-48";;
  mz-a13) G="ab2:1-29";;
esac # ms2
[ -n "$G" ] && { JOB=6 SCRIPT=r2bl/ms.py bash transfer/setup7.sh ms $G || exit 1; }
case "$1-$SUB" in
  mz-a01) A=1; P="ma1:1-44 ma2:1-27 ma3:1-36 mb1:1-51";;
  mz-a02) A=1; P="mb1:52-71 mb2:1-38 mb3:1-32 mc1:1-35 mc2:1-11";;
  mz-a03) A=1; P="mc2:12-56 md1:1-60 md2:1-7";;
  mz-a04) A=1; P="md2:8-53 md3:1-31 me1:1-35";;
  mz-a05) A=1; P="me1:36-39 me2:1-34 mf1:1-35 mf2:1-25 mf3:1-18";;
  mz-a06) A=1; P="mf3:19-58 mg1:1-76";;
  mz-a07) A=1; P="mg1:77-81 mh1:1-48 mh2:1-26 mh3:1-36";;
  mz-a08) A=1; P="mi1:1-25 mi2:1-42 mj1:1-39";;
  mz-a09) A=1; P="mj1:40-43 mj2:1-56 mk1:1-21";;
  mz-a10) A=1; P="mk1:22-31 mk2:1-47 mk3:1-33 mk4:1-17";;
  mz-a11) A=1; P="mk4:18-24 mk5:1-28 ml1:1-59";;
  mz-a12) A=1; P="ml1:60-77 mm1:1-37 mm2:1-51";;
  mz-a13) A=1; P="mm2:52-54 mn1:1-40 mn2:1-33 mn3:1-33";;
  mz-a14) A=1; P="mn3:34-41 mo1:1-35 mo2:1-48";;
  mz-a15) A=1; P="mo2:49-57 mp1:1-59 mp2:1-22";;
  mz-a16) A=1; P="mp2:23-86 mq1:1-29 mq2:1-14";;
  mz-a17) A=1; P="mq2:15-55 mr1:1-64";;
  mz-a19) A=1; P="mr1:65-90 mr2:1-78";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/mz.py exec bash transfer/setup7.sh $1 $P
