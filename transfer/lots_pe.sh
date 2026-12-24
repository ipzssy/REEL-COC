#!/bin/bash
# lots_pe.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  pe-a01) A=1; P="pa1:1-42 pa2:1-27 pb1:1-43 pb2:1-31 pb3:1-19";;
  pe-a02) A=1; P="pb3:20-32 pc1:1-72 pc2:1-46 pd1:1-15";;
  pe-a03) A=1; P="pd1:16-76 pe1:1-49 pe2:1-17";;
  pe-a04) A=1; P="pe2:18-58 pf1:1-40 pf2:1-36";;
  pe-a05) A=1; P="pf2:37-64 pg1:1-91 pg2:1-4";;
  pe-a06) A=1; P="pg2:5-33 pg3:1-34 pg4:1-31 ph1:1-26";;
  pe-a07) A=1; P="ph1:27-79 pi1:1-64";;
  pe-a08) A=1; P="pi1:65-68 pi2:1-38 pi3:1-61";;
  pe-a09) A=1; P="pi3:62-65 pj1:1-54 pj2:1-24";;
  pe-a10) A=1; P="pj2:25-48 pk1:1-65 pk2:1-14";;
  pe-a11) A=1; P="pk2:15-29 pk3:1-50 pl1:1-31";;
  pe-a12) A=1; P="pl1:32-71 pm1:1-44 pm2:1-19";;
  pe-a13) A=1; P="pm2:20-25 pm3:1-63 pn1:1-26 pn2:1-17";;
  pe-a14) A=1; P="pn2:18-67 po1:1-26 po2:1-15";;
  pe-a15) A=1; P="po2:16-30 po3:1-64 pp1:1-9";;
  pe-a16) A=1; P="pp1:10-30 pp2:1-40 pq1:1-48";;
  pe-a17) A=1; P="pq1:49-93 pq2:1-42 pr1:1-21";;
  pe-a19) A=1; P="pr1:22-35 pr2:1-106";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/pe.py exec bash transfer/setup7.sh $1 $P
