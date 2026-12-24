#!/bin/bash
# lots_u.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case $1-$SUB in
  ua-a01) A=1; P="ua1:1-45 ua2:1-38";;
  ua-a02) A=1; P="ua2:39-42 ub1:1-32 ub2:1-47";;
  ua-a03) A=1; P="ub2:48-52 uc1:1-47 uc2:1-31";;
  ua-a04) A=1; P="uc2:32-53 ud1:1-61";;
  ua-a05) A=1; P="ud1:62-65 ue1:1-46 ue2:1-33";;
  ua-a06) A=1; P="ue2:34-65 uf1:1-29 uf2:1-22";;
  ua-a07) A=1; P="uf2:23-100 ug1:1-5";;
  ua-a08) A=1; P="ug1:6-30 ug2:1-38 ug3:1-20";;
  ua-a09) A=1; P="ug3:21-41 uh1:1-62";;
  ua-a10) A=1; P="uh1:63-68 ui1:1-59 uj1:1-18";;
  ua-a11) A=1; P="uj1:19-63 uk1:1-38";;
  ua-a12) A=1; P="uk1:39-46 uk2:1-54 ul1:1-21";;
  ua-a13) A=1; P="ul1:22-50 ul2:1-31 ul3:1-23";;
  ua-a14) A=1; P="ul3:24-36 um1:1-26 um2:1-25 un1:1-19";;
  ua-a15) A=1; P="un1:20-44 un2:1-58";;
  ua-a16) A=1; P="un2:59-83 uo1:1-30 uo2:1-21 up1:1-7";;
  ua-a17) A=1; P="up1:8-36 up2:1-32 uq1:1-22";;
  ua-a18) A=1; P="uq1:23-85 ur1:1-20";;
  ua-a19) A=1; P="ur1:21-58 ur2:1-46";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/ci.py exec bash transfer/setup7.sh $1 $P
