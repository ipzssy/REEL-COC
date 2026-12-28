#!/bin/bash
# lots_bl.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  bl-a01) A=1; P="da1:1-8";;
  bl-a02) A=1; P="da1:9-37 da2:1-32";;
  bl-a03) A=1; P="da2:33-42 db1:1-46 db2:1-29";;
  bl-a04) A=1; P="db2:30-48 dc1:1-56 dc2:1-10";;
  bl-a05) A=1; P="dc2:11-33 dc3:1-48 dc4:1-50 dd1:1-43 dd2:1-41";;
  bl-a06) A=1; P="dd2:42-49 de1:1-51 de2:1-33 df1:1-70";;
  bl-a07) A=1; P="df1:71-73 dg1:1-55 dh1:1-70 di1:1-10";;
  bl-a08) A=1; P="di1:11-17";;
  bl-a09) A=1; P="di1:18-25";;
  bl-a10) A=1; P="di1:26-36 di2:1-47 dj1:1-35 dj2:1-18";;
  bl-a11) A=1; P="dj2:19-52 dk1:1-49 dl1:1-26";;
  bl-a12) A=1; P="dl1:27-51 dm1:1-38 dm2:1-14";;
  bl-a13) A=1; P="dm2:15-39 dm3:1-36 dn1:1-27";;
  bl-a14) A=1; P="dn1:28-77";;
  bl-a15) A=1; P="dn1:78-89";;
  bl-a16) A=1; P="dn1:90-90 do1:1-58 do2:1-14";;
  bl-a17) A=1; P="do2:15-60 dp1:1-63 dq1:1-35";;
  bl-a19) A=1; P="dq1:36-45 dr1:1-137";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/bl.py exec bash transfer/setup7.sh $1 $P
