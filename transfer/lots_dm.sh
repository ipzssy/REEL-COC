#!/bin/bash
# lots_dm.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  dm-a01) A=1; P="pa1:1-39 pa2:1-42 pb1:1-6";;
  dm-a02) A=1; P="pb1:7-62 pb2:1-53 pc1:1-9";;
  dm-a03) A=1; P="pc1:10-70 pc2:1-57 pc3:1-9";;
  dm-a04) A=1; P="pc3:10-61 pd1:1-43 pd2:1-12";;
  dm-a05) A=1; P="pd2:13-40 pe1:1-39 pe2:1-58 pf1:1-6";;
  dm-a06) A=1; P="pf1:7-37 pf2:1-47 pf3:1-50 pg1:1-4";;
  dm-a07) A=1; P="pg1:5-42 pg2:1-32 pg3:1-39 pg4:1-20";;
  dm-a08) A=1; P="pg4:21-38 ph1:1-50 ph2:1-25 pi1:1-25";;
  dm-a09) A=1; P="pi1:26-50 pi2:1-42 pj1:1-25";;
  dm-a10) A=1; P="pj1:26-30 pj2:1-39 pk1:1-70 pk2:1-6";;
  dm-a11) A=1; P="pk2:7-42 pk3:1-39 pk4:1-32";;
  dm-a12) A=1; P="pk4:33-79 pl1:1-45 pl2:1-27";;
  dm-a13) A=1; P="pl2:28-56 pl3:1-56 pm1:1-32 pm2:1-5";;
  dm-a14) A=1; P="pm2:6-76 pm3:1-32";;
  dm-a15) A=1; P="pm3:33-37 pn1:1-77 po1:1-19";;
  dm-a16) A=1; P="po1:20-45 po2:1-15";;
  dm-a17) A=1; P="po2:16-63 pp1:1-62 pp2:1-8";;
  dm-a19) A=1; P="pp2:9-125";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/dm.py exec bash transfer/setup7.sh $1 $P
