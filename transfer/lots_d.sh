#!/bin/bash
# lots_d.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  da-a01) A=1; P="da1:1-46 da2:1-31 db1:1-27 db2:1-25 db3:1-33 dc1:1-45";;
  da-a02) A=1; P="dc2:1-48 dd1:1-12";;
  da-a03) A=1; P="dd1:13-74";;
  da-a04) A=1; P="dd2:2-36 de1:1-46";;
  da-a05) A=1; P="de1:47-53 de2:1-40 df1:1-13";;
  da-a06) A=1; P="df2:4-30 df3:1-35 dg1:1-52";;
  da-a07) A=1; P="df1:14-38 df2:1-3 dg1:53-54 dg2:1-44 dh1:1-28";;
  da-a08) A=1; P="dh1:42-78 di1:1-62 di2:1-22";;
  da-a09) A=1; P="dd1:75-78 dd2:1-1 dh1:29-34";;
  da-a10) A=1; P="dj1:13-57";;
  da-a11) A=1; P="dh1:40-41 di2:23-43 dj1:1-12 dj2:1-45 dk1:1-11";;
  da-a12) A=1; P="dk1:12-39 dk2:1-39";;
  da-a13) A=1; P="dk2:40-41 dk3:1-53 dl1:1-28";;
  da-a14) A=1; P="dl1:29-48 dl2:1-39 dl3:1-6";;
  da-a15) A=1; P="dh1:35-39 dl3:7-27 dm1:1-29";;
  da-a16) A=1; P="dm1:30-36 dm2:1-31 do1:19-61 do2:1-11";;
  da-a17) A=1; P="dm2:32-46 dn1:1-78 dn2:1-44 do1:1-18";;
  da-a19) A=1; P="do2:12-48 dp1:1-59 dp2:1-41 dq1:1-120";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/po.py exec bash transfer/setup7.sh $1 $P
