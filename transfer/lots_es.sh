#!/bin/bash
# lots_es.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  es-a01) A=1; P="ua1:1-71 ua2:1-29 ua3:1-42 ub1:1-31";;
  es-a02) A=1; P="ub1:32-32 ub2:1-44 uc1:1-49 uc2:1-29";;
  es-a03) A=1; P="uc2:30-30 ud1:1-62 ue1:1-39";;
  es-a04) A=1; P="ue1:40-41 ue2:1-51 uf1:1-44";;
  es-a05) A=1; P="uf1:45-60 uf2:1-49 ug1:1-42";;
  es-a06) A=1; P="ug1:43-64 ug2:1-45 uh1:1-41";;
  es-a07) A=1; P="uh1:42-77 uh2:1-34 uh3:1-37";;
  es-a08) A=1; P="uh3:38-56 ui1:1-42 uj1:1-31";;
  es-a09) A=1; P="uj1:32-84 uj2:1-24";;
  es-a10) A=1; P="uj2:25-35 uj3:1-43 uk1:1-43";;
  es-a11) A=1; P="uk1:44-93 ul1:1-38";;
  es-a12) A=1; P="ul1:39-60 um1:1-51 un1:1-46";;
  es-a13) A=1; P="un1:47-57 un2:1-56 uo1:1-57";;
  es-a14) A=1; P="uo1:58-83 uo2:1-51 up1:1-6";;
  es-a15) A=1; P="up1:7-53 up2:1-35 up3:1-2";;
  es-a16) A=1; P="up3:3-27 uq1:1-42 uq2:1-28";;
  es-a17) A=1; P="uq2:29-65 ur1:1-53 ur2:1-5";;
  es-a19) A=1; P="ur2:6-129";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/es.py exec bash transfer/setup7.sh $1 $P
