#!/bin/bash
# lots_se.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  se-a01) A=1; P="sa1:1-57 sa2:1-31";;
  se-a02) A=1; P="sa2:32-33 sb1:1-62 sb2:1-9";;
  se-a03) A=1; P="sb2:10-47 sc1:1-37 sc2:1-24";;
  se-a04) A=1; P="sc2:25-49 sd1:1-35";;
  se-a05) A=1; P="sd1:36-50 sd2:1-46 se1:1-39 se2:1-2";;
  se-a06) A=1; P="se2:3-48 sf1:1-36 sf2:1-21";;
  se-a07) A=1; P="sf2:22-52 sf3:1-25 sf4:1-46";;
  se-a08) A=1; P="sf4:47-58 sg1:1-60 sh1:1-21";;
  se-a09) A=1; P="sh1:22-57 sh2:1-36";;
  se-a10) A=1; P="sh2:37-51 si1:1-42 si2:1-36";;
  se-a11) A=1; P="si2:37-40 sj1:1-38 sj2:1-35 sk1:1-7";;
  se-a12) A=1; P="sk1:8-30 sk2:1-27 sk3:1-43";;
  se-a13) A=1; P="sk3:44-48 sl1:1-55 sm1:1-36";;
  se-a14) A=1; P="sm1:37-50 sm2:1-50 sn1:1-16";;
  se-a15) A=1; P="sn1:17-51 sn2:1-44";;
  se-a16) A=1; P="sn2:45-52 so1:1-55 sp1:1-32";;
  se-a17) A=1; P="sp1:33-80 sp2:1-44";;
  se-a19) A=1; P="sp2:45-45 sp3:1-91";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/se.py exec bash transfer/setup7.sh $1 $P
