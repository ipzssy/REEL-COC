#!/bin/bash
# lots_si.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  si-a01) A=1; P="pa1:1-39";;
  si-a02) A=1; P="pa1:40-40 pa2:1-67 pb1:1-46 pb2:1-10";;
  si-a03) A=1; P="pb2:11-30 pc1:1-44";;
  si-a04) A=1; P="pc1:45-47 pc2:1-52 pd1:1-37";;
  si-a05) A=1; P="pd1:38-39 pd2:1-35 pe1:1-46 pe2:1-46 pe3:1-11";;
  si-a06) A=1; P="pe3:12-35 pf1:1-56 pg1:1-42";;
  si-a07) A=1; P="pg1:43-57 ph1:1-38 ph2:1-37 ph3:1-14";;
  si-a08) A=1; P="ph3:15-46 pi1:1-46 pi2:1-39";;
  si-a09) A=1; P="pi2:40-56 pj1:1-50";;
  si-a10) A=1; P="pj1:51-81 pk1:1-51 pk2:1-7";;
  si-a11) A=1; P="pk2:8-82 pl1:1-28";;
  si-a12) A=1; P="pl1:29-42 pl4:1-29 pl2:1-28 pl3:1-16";;
  si-a13) A=1; P="pl3:17-39 pm1:1-60 pn1:1-14";;
  si-a14) A=1; P="pn1:15-66";;
  si-a15) A=1; P="pn1:67-67 pn2:1-49 po1:1-20";;
  si-a16) A=1; P="po1:21-68 po2:1-48";;
  si-a17) A=1; P="po2:49-56 pp1:1-53 pq1:1-43";;
  si-a19) A=1; P="pq1:44-138";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/si.py exec bash transfer/setup7.sh $1 $P
