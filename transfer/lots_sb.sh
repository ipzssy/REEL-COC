#!/bin/bash
# lots_sb.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  sb-a01) A=1; P="pa1:1-47 pa2:1-48 pb1:1-27";;
  sb-a02) A=1; P="pb2:1-45 pb3:1-44 pc1:1-47";;
  sb-a03) A=1; P="pc1:48-71 pd1:1-46 pd2:1-6";;
  sb-a04) A=1; P="pd2:7-76 pe1:1-35";;
  sb-a05) A=1; P="pe1:36-90 pe2:1-22";;
  sb-a06) A=1; P="pe2:23-42 pf1:1-55";;
  sb-a07) A=1; P="pf1:56-65 pg1:1-26 pg2:1-36 pg3:1-5";;
  sb-a08) A=1; P="pg3:6-35 ph1:1-42";;
  sb-a09) A=1; P="ph1:43-60 ph2:1-34 pi1:1-3";;
  sb-a10) A=1; P="pi1:4-43 pi2:1-32";;
  sb-a11) A=1; P="pi2:33-57 pj1:1-42";;
  sb-a12) A=1; P="pj1:43-82 pk1:1-30";;
  sb-a13) A=1; P="pk1:31-31 pk2:1-45 pl1:1-54 pl2:1-16";;
  sb-a14) A=1; P="pl2:17-49 pm1:1-35";;
  sb-a15) A=1; P="pm1:36-57 pn1:1-38";;
  sb-a16) A=1; P="pn1:39-40 pn2:1-63 po1:1-4";;
  sb-a17) A=1; P="po1:5-72";;
  sb-a19) A=1; P="po1:73-144";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/sb.py exec bash transfer/setup7.sh $1 $P
