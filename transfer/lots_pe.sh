#!/bin/bash
# lots_pe.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
# d'abord ce qui reste de « Ici, le sol se paie » (les tranches déjà poussées sont sautées)
case "$1-$SUB" in
  pe-a15) G="hb1:1-47";;
  pe-a07) G="ha2:1-34";;
  pe-a11) G="hc1:1-37 hb3:1-20";;
  pe-a05) G="he1:1-19";;
esac # ha2
[ -n "$G" ] && { JOB=6 SCRIPT=r2bl/sl.py bash transfer/setup7.sh ha $G || exit 1; }
case "$1-$SUB" in
  pe-a01) A=1; P="pa1:1-42 pa2:1-27 pb1:1-43 pb2:1-31 pb3:1-19";;
  pe-a02) A=1; P="pb3:20-32 pc1:1-72 pc2:1-46 pd1:1-9";;
  pe-a03) A=1; P="pd1:10-76 pe1:1-49 pe2:1-1";;
  pe-a04) A=1; P="pe2:2-58 pf1:1-40 pf2:1-18";;
  pe-a05) A=1; P="pf2:19-64 pg1:1-74";;
  pe-a06) A=1; P="pg1:75-91 pg2:1-33 pg3:1-34 pg4:1-31 ph1:1-5";;
  pe-a07) A=1; P="ph1:6-79 pi1:1-45";;
  pe-a08) A=1; P="pi1:46-68 pi2:1-38 pi3:1-47";;
  pe-a09) A=1; P="pi3:48-65 pj1:1-54 pj2:1-13";;
  pe-a10) A=1; P="pj2:14-48 pk1:1-65 pk2:1-9";;
  pe-a11) A=1; P="pk2:10-29 pk3:1-50 pl1:1-29";;
  pe-a12) A=1; P="pl1:30-71 pm1:1-44 pm2:1-22";;
  pe-a13) A=1; P="pm2:23-25 pm3:1-63 pn1:1-26 pn2:1-20";;
  pe-a14) A=1; P="pn2:21-67 po1:1-26 po2:1-21";;
  pe-a15) A=1; P="po2:22-30 po3:1-64 pp1:1-20";;
  pe-a16) A=1; P="pp1:21-30 pp2:1-40 pq1:1-61";;
  pe-a17) A=1; P="pq1:62-93 pq2:1-42 pr1:1-34";;
  pe-a19) A=1; P="pr1:35-35 pr2:1-106";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/pe.py exec bash transfer/setup7.sh $1 $P
