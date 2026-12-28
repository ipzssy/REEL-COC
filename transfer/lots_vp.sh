#!/bin/bash
# lots_vp.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  vp-a01) A=1; P="qa1:1-57 qa2:1-52 qb1:1-12";;
  vp-a02) A=1; P="qb1:13-29 qb2:1-32 qc1:1-36";;
  vp-a03) A=1; P="qc1:37-47 qc2:1-64";;
  vp-a04) A=1; P="qc2:65-67 qd1:1-38 qd2:1-26";;
  vp-a05) A=1; P="qd2:27-29 qd3:1-29 qe1:1-39";;
  vp-a06) A=1; P="qe1:40-68 qf1:1-30 qf2:1-15";;
  vp-a07) A=1; P="qf2:16-31 qg1:1-58 qg2:1-19";;
  vp-a08) A=1; P="qg2:20-47 qh1:1-50";;
  vp-a09) A=1; P="qh1:51-73 qh2:1-25";;
  vp-a10) A=1; P="qh2:26-32 qh3:1-36 qi1:1-23";;
  vp-a11) A=1; P="qi1:24-67 qj1:1-15";;
  vp-a12) A=1; P="qj1:16-75 qk1:1-8";;
  vp-a13) A=1; P="qk1:9-35 qk2:1-60 ql1:1-4";;
  vp-a14) A=1; P="ql1:5-59";;
  vp-a15) A=1; P="ql1:60-82 qm1:1-28 qm2:1-7";;
  vp-a16) A=1; P="qm2:8-52 qn1:1-21";;
  vp-a17) A=1; P="qn1:22-38 qn2:1-44";;
  vp-a19) A=1; P="qn2:45-106";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/vp.py exec bash transfer/setup7.sh $1 $P
