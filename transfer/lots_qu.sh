#!/bin/bash
# lots_qu.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  qu-a01) A=1; P="ua1:1-43 ua2:1-27 ub1:1-86 uc1:1-50 uc2:1-30 uc3:1-45 ud1:1-41";;
  qu-a02) A=1; P="ud1:42-60 ue1:1-67 ue2:1-56 uf1:1-29 uf2:1-32 ug1:1-16";;
  qu-a03) A=1; P="ug1:17-42 ug2:1-35 ug3:1-18";;
  qu-a04) A=1; P="ug3:19-29 uh1:1-41 uh2:1-25 ui1:1-12";;
  qu-a05) A=1; P="ui1:13-24 ui2:1-44 ui3:1-50 ui4:1-7";;
  qu-a06) A=1; P="ui4:8-52 uj1:1-29";;
  qu-a07) A=1; P="uj1:30-42 uj2:1-36 uk1:1-39 uk2:1-46";;
  qu-a08) A=1; P="uk2:47-54";;
  qu-a09) A=1; P="uk2:55-60 ul1:1-1";;
  qu-a10) A=1; P="ul1:2-46 ul2:1-9";;
  qu-a11) A=1; P="ul2:10-17";;
  qu-a12) A=1; P="ul2:18-25";;
  qu-a13) A=1; P="ul2:26-43 um1:1-49 um2:1-51 un1:1-45 un2:1-51 uo1:1-44";;
  qu-a14) A=1; P="uo1:45-58 up1:1-34 up2:1-2";;
  qu-a15) A=1; P="up2:3-46 uq1:1-59 uq2:1-11";;
  qu-a16) A=1; P="uq2:12-69 ur1:1-33 ur2:1-27 ur3:1-42 us1:1-19";;
  qu-a17) A=1; P="us1:20-45 us2:1-48 ut1:1-66 ut2:1-62";;
  qu-a19) A=1; P="ut2:63-70";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/qu.py exec bash transfer/setup7.sh $1 $P
