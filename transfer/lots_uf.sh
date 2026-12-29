#!/bin/bash
# lots_uf.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  uf-a01) A=1; P="da1:1-8";;
  uf-a02) A=1; P="da1:9-45";;
  uf-a03) A=1; P="da1:46-46 da2:1-35 db1:1-25 db2:1-17";;
  uf-a04) A=1; P="db2:18-34 db3:1-31 dc1:1-33";;
  uf-a05) A=1; P="dc1:34-42 dc2:1-53 dd1:1-16";;
  uf-a06) A=1; P="dd1:17-58 dd2:1-43";;
  uf-a07) A=1; P="dd2:44-52 de1:1-31 de2:1-24 df1:1-12";;
  uf-a08) A=1; P="df1:13-43 df2:1-68 dg1:1-14";;
  uf-a09) A=1; P="dg1:15-46 dh1:1-37";;
  uf-a10) A=1; P="dh1:38-41 dh2:1-42 dh3:1-32";;
  uf-a11) A=1; P="dh3:33-34 di1:1-39 di2:1-54 dj1:1-23";;
  uf-a12) A=1; P="dj1:24-40 dj2:1-39";;
  uf-a13) A=1; P="dj2:40-61 dj3:1-26";;
  uf-a14) A=1; P="dj3:27-34 dk1:1-34 dk2:1-14";;
  uf-a15) A=1; P="dk2:15-32 dk3:1-21";;
  uf-a16) A=1; P="dk3:22-29";;
  uf-a17) A=1; P="dk3:30-73 dl1:1-39 dl2:1-20";;
  uf-a19) A=1; P="dl2:21-140";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/uf.py exec bash transfer/setup7.sh $1 $P
