#!/bin/bash
# lots_ln.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  ln-a01) A=1; P="sa1:1-57 sa2:1-79 sb1:1-25";;
  ln-a02) A=1; P="sb1:26-54 sb2:1-46 sc1:1-34";;
  ln-a03) A=1; P="sc1:35-55 sc2:1-70 sd1:1-38 sd2:1-20";;
  ln-a04) A=1; P="sd2:21-56 se1:1-51 se2:1-49";;
  ln-a05) A=1; P="se2:50-67 sf1:1-55 sf2:1-59";;
  ln-a06) A=1; P="sf2:60-60 sg1:1-50 sg2:1-51";;
  ln-a07) A=1; P="sg2:52-75 sh1:1-71";;
  ln-a08) A=1; P="sh1:72-95 si1:1-66";;
  ln-a09) A=1; P="si1:67-77 sj1:1-52 sj2:1-8";;
  ln-a10) A=1; P="sj2:9-28 sj3:1-28 sk1:1-30 sk2:1-11";;
  ln-a11) A=1; P="sk2:12-33 sk3:1-49 sl1:1-10";;
  ln-a12) A=1; P="sl1:11-38 sl2:1-48 sm1:1-67";;
  ln-a13) A=1; P="sm1:68-71 sn1:1-36 sn2:1-51 so1:1-33";;
  ln-a14) A=1; P="so1:34-45 sp1:1-23 sp2:1-24 sp3:1-19";;
  ln-a15) A=1; P="sp3:20-31 sp4:1-63 sq1:1-30";;
  ln-a16) A=1; P="sq1:31-74 sq2:1-54 sr1:1-18";;
  ln-a17) A=1; P="sr1:19-67 sr2:1-38";;
  ln-a19) A=1; P="sr2:39-121";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/ln.py exec bash transfer/setup7.sh $1 $P
