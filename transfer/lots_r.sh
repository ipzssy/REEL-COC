#!/bin/bash
# lots_r.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case $1-$SUB in
  ra-a01) A=18; P="sn3:1-74 si2:1-46 sj4:1-46 sm2:1-46 sa2:1-46 sh3:1-46 sd1:1-44 sk1:1-44 sl2:1-44 sh1:1-44 sb2:1-44 sn2:1-42 se3:1-42 se2:1-42 sk2:1-42 sj3:1-40 sb1:1-40 sk4:1-38 sk5:1-38 sg2:1-36 sk3:1-34";;
  ra-a02) A=18; P="sc2:1-48 sf1:1-46 si1:1-46 sn1:1-46 sa1:1-46 sg3:1-46 sm1:1-46 sh2:1-44 sc1:1-44 se1:1-44 sj5:1-44 sf2:1-44 sc3:1-42 sl1:1-42 sd2:1-42 sg1:1-42 sl3:1-40 sj1:1-40 sd3:1-38 sa3:1-36 sb3:1-36 sj2:1-28";;
  rc-a01) A=1; P="sa1:1-42 sa2:1-32 sa3:1-25 sb1:1-2";;
  rc-a02) A=1; P="sb1:3-28 sb2:1-29 sb3:1-29 sc1:1-17";;
  rc-a03) A=1; P="sc1:18-39 sc2:1-32 sc3:1-47";;
  rc-a04) A=1; P="sc3:48-59 sd1:1-41 sd2:1-44 sd3:1-4";;
  rc-a05) A=1; P="sd3:5-26 se1:1-47 se2:1-26 se3:1-6";;
  rc-a06) A=1; P="se3:7-48 sf1:1-57 sf2:1-2";;
  rc-a07) A=1; P="sf2:3-63 sg1:1-41";;
  rc-a08) A=1; P="sg1:42-74 sg2:1-39 sg3:1-29";;
  rc-a09) A=1; P="sg3:30-43 sh1:1-44 sh2:1-33 sh3:1-10";;
  rc-a10) A=1; P="sh3:11-66 si1:1-36 si2:1-9";;
  rc-a11) A=1; P="si2:10-40 sj1:1-56 sj2:1-14";;
  rc-a12) A=1; P="sj2:15-44 sj3:1-35 sj4:1-36";;
  rc-a13) A=1; P="sj4:37-41 sj5:1-40 sk1:1-52 sk2:1-5";;
  rc-a14) A=1; P="sk2:6-45 sk3:1-35 sk4:1-26";;
  rc-a15) A=1; P="sk4:27-39 sk5:1-55 sl1:1-26 sl2:1-7";;
  rc-a16) A=1; P="sl2:8-56 sl3:1-46 sm1:1-6";;
  rc-a17) A=1; P="sm1:7-80 sm2:1-27";;
  rc-a18) A=1; P="sm2:28-49 sn1:1-63 sn2:1-16";;
  rc-a19) A=1; P="sn2:17-34 sn3:1-84";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/rv.py exec bash transfer/setup7.sh $1 $P
