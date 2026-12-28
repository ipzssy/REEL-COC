#!/bin/bash
# lots_ml.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  ml-a01) A=1; P="da1:1-34 da2:1-63 db1:1-37";;
  ml-a02) A=1; P="db1:38-77 db2:1-56 dc1:1-44 dc2:1-1";;
  ml-a03) A=1; P="dc2:2-48 dd1:1-66 dd2:1-22";;
  ml-a04) A=1; P="dd2:23-77 de1:1-38";;
  ml-a05) A=1; P="de1:39-57 de2:1-37 df1:1-44";;
  ml-a06) A=1; P="df1:45-56 df2:1-52 dg1:1-50 dh1:1-1";;
  ml-a07) A=1; P="dh1:2-44 dh2:1-36 dh3:1-20";;
  ml-a08) A=1; P="dh3:21-41 di1:1-28 di2:1-43 di3:1-51 dj1:1-11";;
  ml-a09) A=1; P="dj1:12-44 dj2:1-36";;
  ml-a10) A=1; P="dj2:37-68 dk1:1-47 dk2:1-39 dk3:1-9";;
  ml-a11) A=1; P="dk3:10-36 dk4:1-37 dl1:1-64 dl2:1-5";;
  ml-a12) A=1; P="dl2:6-35 dm1:1-59";;
  ml-a13) A=1; P="dm1:60-69 dn1:1-53 dn2:1-32";;
  ml-a14) A=1; P="dn2:33-39 do1:1-30 do2:1-66 dp1:1-5";;
  ml-a15) A=1; P="dp1:6-67 dq1:1-57 dq2:1-33";;
  ml-a16) A=1; P="dq2:34-67 dr1:1-35 dr2:1-33 ds1:1-24";;
  ml-a17) A=1; P="ds1:25-122 ds2:1-38";;
  ml-a19) A=1; P="ds2:39-126";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/ml.py exec bash transfer/setup7.sh $1 $P
