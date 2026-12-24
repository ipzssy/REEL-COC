#!/bin/bash
# lots_d.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  da-a01) A=1; P="da1:1-46 da2:1-31 db1:1-27 db2:1-25 db3:1-33 dc1:1-45 dc2:1-12";;
  da-a02) A=1; P="dc2:13-48 dd1:1-49";;
  da-a03) A=1; P="dd1:50-78 dd2:1-36 de1:1-9";;
  da-a04) A=1; P="de1:10-53 de2:1-25";;
  da-a05) A=1; P="de2:26-40 df1:1-38 df2:1-13";;
  da-a06) A=1; P="df2:14-30 df3:1-35 dg1:1-54";;
  da-a07) A=1; P="dg2:1-44 dh1:1-22";;
  da-a08) A=1; P="dh1:23-78 di1:1-5";;
  da-a09) A=1; P="di1:6-62 di2:1-10";;
  da-a10) A=1; P="di2:11-43 dj1:1-31";;
  da-a11) A=1; P="dj1:32-57 dj2:1-40";;
  da-a12) A=1; P="dj2:41-45 dk1:1-39 dk2:1-16";;
  da-a13) A=1; P="dk2:17-41 dk3:1-36";;
  da-a14) A=1; P="dk3:37-53 dl1:1-47";;
  da-a15) A=1; P="dl1:48-48 dl2:1-39 dl3:1-13";;
  da-a16) A=1; P="dl3:14-27 dm1:1-36 dm2:1-9";;
  da-a17) A=1; P="dm2:32-46 dn1:1-78 dn2:1-44 do1:1-18";;
  da-a18) A=1; P="dm2:10-31 do1:19-61 do2:1-11";;
  da-a19) A=1; P="do2:12-48 dp1:1-59 dp2:1-41 dq1:1-120";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/po.py exec bash transfer/setup7.sh $1 $P
