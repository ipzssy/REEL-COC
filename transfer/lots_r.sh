#!/bin/bash
# lots_r.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case $1-$SUB in
  ra-a01) A=18; P="sn3:1-74 si2:1-46 sj4:1-46 sm2:1-46 sa2:1-46 sh3:1-46 sd1:1-44 sk1:1-44 sl2:1-44 sh1:1-44 sb2:1-44 sn2:1-42 se3:1-42 se2:1-42 sk2:1-42 sj3:1-40 sb1:1-40 sk4:1-38 sk5:1-38 sg2:1-36 sk3:1-34";;
  ra-a02) A=18; P="sc2:1-48 sf1:1-46 si1:1-46 sn1:1-46 sa1:1-46 sg3:1-46 sm1:1-46 sh2:1-44 sc1:1-44 se1:1-44 sj5:1-44 sf2:1-44 sc3:1-42 sl1:1-42 sd2:1-42 sg1:1-42 sl3:1-40 sj1:1-40 sd3:1-38 sa3:1-36 sb3:1-36 sj2:1-28";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/rv.py exec bash transfer/setup7.sh $1 $P
