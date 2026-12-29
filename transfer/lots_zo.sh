#!/bin/bash
# lots_zo.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  zo-a01) A=1; P="ua1:1-46 ua2:1-30 ub1:1-19";;
  zo-a02) A=1; P="ub1:20-33 ub2:1-35 uc1:1-31";;
  zo-a03) A=1; P="uc1:32-64 uc2:1-39 uc3:1-14";;
  zo-a04) A=1; P="uc3:15-32 ud1:1-32 ud2:1-9";;
  zo-a05) A=1; P="ud2:10-34 ue1:1-53 ue2:1-8";;
  zo-a06) A=1; P="ue2:9-35 uf1:1-60";;
  zo-a07) A=1; P="uf1:61-67 uf2:1-49 ug1:1-62 ug2:1-19";;
  zo-a08) A=1; P="ug2:20-53 uh1:1-46 uh2:1-33 ui1:1-13";;
  zo-a09) A=1; P="ui1:14-60 uj1:1-51";;
  zo-a10) A=1; P="uj1:52-73 uj3:1-52 uj2:1-39 uk1:1-15";;
  zo-a11) A=1; P="uk1:16-32 uk2:1-35 ul1:1-36 ul2:1-25";;
  zo-a12) A=1; P="ul2:26-29 um1:1-58 um2:1-38 un1:1-26";;
  zo-a13) A=1; P="un1:27-71 un2:1-19";;
  zo-a14) A=1; P="un2:20-33 uo1:1-53 uo2:1-26";;
  zo-a15) A=1; P="uo2:27-66 up1:1-45 up2:1-23";;
  zo-a16) A=1; P="up2:24-28 uq1:1-41 uq2:1-46 uq3:1-35 ur1:1-2";;
  zo-a17) A=1; P="ur1:3-48 ur2:1-78";;
  zo-a19) A=1; P="ur2:79-113";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/zo.py exec bash transfer/setup7.sh $1 $P
