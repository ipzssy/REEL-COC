#!/bin/bash
# lots_pe.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  pe-a01) A=1; P="pa1:1-42 pa2:1-27 pb1:1-43 pb2:1-31 pb3:1-18";;
  pe-a02) A=1; P="pb3:19-32 pc1:1-72 pc2:1-46 pd1:1-13";;
  pe-a03) A=1; P="pd1:14-76 pe1:1-49 pe2:1-14";;
  pe-a04) A=1; P="pe2:15-58 pf1:1-40 pf2:1-32";;
  pe-a05) A=1; P="pf2:33-64 pg1:1-90";;
  pe-a06) A=1; P="pg1:91-91 pg2:1-33 pg3:1-34 pg4:1-31 ph1:1-22";;
  pe-a07) A=1; P="ph1:23-79 pi1:1-57";;
  pe-a08) A=1; P="pi1:58-68 pi2:1-38 pi3:1-56";;
  pe-a09) A=1; P="pi3:57-65 pj1:1-54 pj2:1-18";;
  pe-a10) A=1; P="pj2:19-48 pk1:1-65 pk2:1-10";;
  pe-a11) A=1; P="pk2:11-29 pk3:1-50 pl1:1-27";;
  pe-a12) A=1; P="pl1:28-71 pm1:1-44 pm2:1-15";;
  pe-a13) A=1; P="pm2:16-25 pm3:1-63 pn1:1-26 pn2:1-15";;
  pe-a14) A=1; P="pn2:16-67 po1:1-26 po2:1-14";;
  pe-a15) A=1; P="po2:15-30 po3:1-64 pp1:1-7";;
  pe-a16) A=1; P="pp1:8-30 pp2:1-40 pq1:1-48";;
  pe-a17) A=1; P="pq1:49-93 pq2:1-42 pr1:1-19";;
  pe-a19) A=1; P="pr1:20-35 pr2:1-106";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/pe.py exec bash transfer/setup7.sh $1 $P
