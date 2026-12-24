#!/bin/bash
# lots_d.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case $1-$SUB in
  da-a01) A=1; P="da1:1-46 da2:1-31 db1:1-13";;
  da-a02) A=1; P="db1:14-27 db2:1-25 db3:1-33 dc1:1-19";;
  da-a03) A=1; P="dc1:20-45 dc2:1-48 dd1:1-17";;
  da-a04) A=1; P="dd1:18-78 dd2:1-30";;
  da-a05) A=1; P="dd2:31-36 de1:1-53 de2:1-32";;
  da-a06) A=1; P="de2:33-40 df1:1-38 df2:1-30 df3:1-15";;
  da-a07) A=1; P="df3:16-35 dg1:1-54 dg2:1-17";;
  da-a08) A=1; P="dg2:18-44 dh1:1-64";;
  da-a09) A=1; P="dh1:65-78 di1:1-62 di2:1-15";;
  da-a10) A=1; P="di2:16-43 dj1:1-57 dj2:1-6";;
  da-a11) A=1; P="dj2:7-45 dk1:1-39 dk2:1-13";;
  da-a12) A=1; P="dk2:14-41 dk3:1-53 dl1:1-10";;
  da-a13) A=1; P="dl1:11-48 dl2:1-39 dl3:1-14";;
  da-a14) A=1; P="dl3:15-27 dm1:1-36 dm2:1-42";;
  da-a15) A=1; P="dm2:43-46 dn1:1-78 dn2:1-9";;
  da-a16) A=1; P="dn2:10-44 do1:1-56";;
  da-a17) A=1; P="do1:57-61 do2:1-48 dp1:1-38";;
  da-a18) A=1; P="dp1:39-59 dp2:1-41 dq1:1-29";;
  da-a19) A=1; P="dq1:30-120";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/po.py exec bash transfer/setup7.sh $1 $P
