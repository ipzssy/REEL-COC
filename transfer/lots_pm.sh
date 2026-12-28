#!/bin/bash
# lots_pm.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  pm-a01) A=1; P="ua1:1-41 ua2:1-13";;
  pm-a02) A=1; P="ua2:14-46 ub1:1-26";;
  pm-a03) A=1; P="ub1:27-51 ub2:1-40 uc1:1-17";;
  pm-a04) A=1; P="uc1:18-42 uc2:1-37 ud1:1-48";;
  pm-a05) A=1; P="ud1:49-50 ud2:1-48 ue1:1-22";;
  pm-a06) A=1; P="ue1:23-59 ue2:1-33 uf1:1-27";;
  pm-a07) A=1; P="uf1:28-47 uf2:1-33 ug1:1-41 ug2:1-13";;
  pm-a08) A=1; P="ug2:14-40 uh1:1-33 uh2:1-8";;
  pm-a09) A=1; P="uh2:9-35 ui1:1-37";;
  pm-a10) A=1; P="ui1:38-47 ui2:1-24 ui3:1-13";;
  pm-a11) A=1; P="ui3:14-38 uj1:1-41 uk1:1-16";;
  pm-a12) A=1; P="uk1:17-45 uk2:1-42 uk3:1-19";;
  pm-a13) A=1; P="uk3:20-39 ul1:1-41 ul2:1-35 ul3:1-16";;
  pm-a14) A=1; P="ul3:17-50 um1:1-1";;
  pm-a15) A=1; P="um1:2-37 um2:1-40 un1:1-43 un2:1-3";;
  pm-a16) A=1; P="un2:4-41 un3:1-61";;
  pm-a17) A=1; P="un3:62-122";;
  pm-a19) A=1; P="un3:123-140";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/pm.py exec bash transfer/setup7.sh $1 $P
