#!/bin/bash
# lots_pe.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  pe-a01) A=1; P="pa1:1-42 pa2:1-27 pb1:1-43 pb2:1-31 pb3:1-7";;
  pe-a02) A=1; P="pb3:8-32 pc1:1-72 pc2:1-33";;
  pe-a03) A=1; P="pc2:34-46 pd1:1-76 pe1:1-49 pe2:1-58 pf1:1-40 pf2:1-20";;
  pe-a04) A=1; P="pf2:21-64 pg1:1-63";;
  pe-a05) A=1; P="pg1:64-91 pg2:1-33 pg3:1-34 pg4:1-16";;
  pe-a06) A=1; P="pg4:17-31 ph1:1-79 pi1:1-18";;
  pe-a07) A=1; P="pi1:19-68 pi2:1-38 pi3:1-21";;
  pe-a08) A=1; P="pi3:22-65 pj1:1-54 pj2:1-3";;
  pe-a09) A=1; P="pj2:4-48 pk1:1-33";;
  pe-a10) A=1; P="pk1:34-65 pk2:1-29 pk3:1-42";;
  pe-a11) A=1; P="pk3:43-50 pl1:1-71 pm1:1-11";;
  pe-a12) A=1; P="pm1:12-44 pm2:1-25 pm3:1-43";;
  pe-a13) A=1; P="pm3:44-63 pn1:1-26 pn2:1-58";;
  pe-a14) A=1; P="pn2:59-67 po1:1-26 po2:1-30 po3:1-22";;
  pe-a15) A=1; P="po3:23-64 pp1:1-30 pp2:1-14";;
  pe-a16) A=1; P="pp2:15-40 pq1:1-77";;
  pe-a17) A=1; P="pq1:78-93 pq2:1-42 pr1:1-35 pr2:1-6";;
  pe-a19) A=1; P="pr2:7-106";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/pe.py exec bash transfer/setup7.sh $1 $P
