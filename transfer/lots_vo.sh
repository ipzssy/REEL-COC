#!/bin/bash
# lots_vo.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  vo-a01) A=1; P="sa1:1-41 sa2:1-25";;
  vo-a02) A=1; P="sa2:26-37 sb1:1-37 sb2:1-14";;
  vo-a03) A=1; P="sb2:15-46 sc1:1-37 sc2:1-5";;
  vo-a04) A=1; P="sc2:6-33 sc3:1-49 sd1:1-19";;
  vo-a05) A=1; P="sd1:20-33 sd2:1-58 se1:1-51 se2:1-1";;
  vo-a06) A=1; P="se2:2-55 sf1:1-47";;
  vo-a07) A=1; P="sf1:48-62 sf2:1-36 sg1:1-31 sg2:1-26";;
  vo-a08) A=1; P="sg2:27-41 sg3:1-56 sh1:1-34";;
  vo-a09) A=1; P="sh1:35-39 sh2:1-30 sh3:1-23";;
  vo-a10) A=1; P="sh3:24-44 si1:1-38";;
  vo-a11) A=1; P="si1:39-62 sj1:1-36 sj2:1-8";;
  vo-a12) A=1; P="sj2:9-45 sk1:1-48 sl1:1-1";;
  vo-a13) A=1; P="sl1:2-51 sl2:1-44";;
  vo-a14) A=1; P="sl2:45-87 sm1:1-57 sm2:1-10";;
  vo-a15) A=1; P="sm2:11-48 sn1:1-60";;
  vo-a16) A=1; P="sn1:61-84 so1:1-55";;
  vo-a17) A=1; P="so1:56-78 sp1:1-25 sp2:1-20";;
  vo-a19) A=1; P="sp2:21-68 sq1:1-122";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/vo.py exec bash transfer/setup7.sh $1 $P
