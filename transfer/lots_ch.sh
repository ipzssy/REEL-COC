#!/bin/bash
# lots_ch.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  ch-a01) A=1; P="sa1:1-33";;
  ch-a02) A=1; P="sa1:34-50 sa2:1-38 sb1:1-13";;
  ch-a03) A=1; P="sb1:14-45 sb2:1-44 sc1:1-35";;
  ch-a04) A=1; P="sc1:36-57 sc2:1-41";;
  ch-a05) A=1; P="sc2:42-43 sd1:1-60 se1:1-14";;
  ch-a06) A=1; P="se1:15-50 se2:1-41 sf1:1-22";;
  ch-a07) A=1; P="sf1:23-79 sg1:1-25";;
  ch-a08) A=1; P="sg1:26-33 sg2:1-40 sh1:1-48 sh2:1-26";;
  ch-a09) A=1; P="sh2:27-47 si1:1-25 si2:1-45 sj1:1-5";;
  ch-a10) A=1; P="sj1:6-39 sj2:1-16";;
  ch-a11) A=1; P="sj2:17-44 sk1:1-31 sk2:1-30";;
  ch-a12) A=1; P="sk2:31-35 sl1:1-56 sl2:1-49 sl3:1-4";;
  ch-a13) A=1; P="sl3:5-38 sm1:1-24";;
  ch-a14) A=1; P="sm1:25-61 sm2:1-54 sn1:1-39";;
  ch-a15) A=1; P="sn1:40-46 sn2:1-51 so1:1-31";;
  ch-a16) A=1; P="so1:32-83 so2:1-46 so3:1-4";;
  ch-a17) A=1; P="so3:5-50";;
  ch-a19) A=1; P="so3:51-93";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/ch.py exec bash transfer/setup7.sh $1 $P
