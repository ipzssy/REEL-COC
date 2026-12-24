#!/bin/bash
# lots_p.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case $1-$SUB in
  pa-a01) A=1; P="pa1:1-42 pa2:1-42";;
  pa-a02) A=1; P="pa2:43-51 pb1:1-47 pb2:1-28";;
  pa-a03) A=1; P="pb2:29-55 pc1:1-33 pc2:1-25";;
  pb-a01) A=1; P="pd1:1-74 pd2:1-16";;
  pb-a02) A=1; P="pd2:17-45 pe1:1-46 pf1:1-15";;
  pb-a03) A=1; P="pf1:16-77 pf2:1-28";;
  pb-a04) A=1; P="pf2:29-44 pg1:1-49 pg2:1-26";;
  pb-a05) A=1; P="pg2:27-42 ph1:1-43 ph2:1-31";;
  pb-a06) A=1; P="ph2:32-49 pi1:1-70 pi2:1-2";;
  pb-a07) A=1; P="pi2:3-53 pj1:1-37 pj2:1-3";;
  pb-a08) A=1; P="pj2:4-46 pk1:1-47";;
  pb-a09) A=1; P="pk1:48-65 pl1:1-36 pl2:1-36";;
  pb-a10) A=1; P="pl2:37-69 pl3:1-38 pl4:1-20";;
  pb-a11) A=1; P="pl4:21-40 pm1:1-30 pm2:1-40";;
  pb-a12) A=1; P="pm2:41-65 pm3:1-28 pm4:1-28 pm5:1-9";;
  pb-a13) A=1; P="pm5:10-26 pn1:1-43 pn2:1-31";;
  pb-a14) A=1; P="pn2:32-48 pn3:1-39 po1:1-34";;
  pb-a15) A=1; P="po1:35-52 po2:1-52 pp1:1-20";;
  pb-a16) A=1; P="pp1:21-60 pp2:1-51";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/me.py exec bash transfer/setup7.sh $1 $P
