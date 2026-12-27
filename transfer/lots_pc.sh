#!/bin/bash
# lots_pc.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  pc-a01) A=1; P="qa1:1-45 qa2:1-34 qa3:1-52 qb1:1-36";;
  pc-a02) A=1; P="qb1:37-65 qb2:1-35 qc1:1-54";;
  pc-a03) A=1; P="qc1:55-67 qc2:1-54 qd1:1-40";;
  pc-a04) A=1; P="qd1:41-53 qd2:1-49 qe1:1-2";;
  pc-a05) A=1; P="qe1:3-68 qf1:1-37";;
  pc-a06) A=1; P="qf1:38-53 qf2:1-26 qf3:1-40 qg1:1-23";;
  pc-a07) A=1; P="qg1:24-58 qg2:1-64 qh1:1-17";;
  pc-a08) A=1; P="qh1:18-27 qh2:1-53 qi1:1-66 qi2:1-33";;
  pc-a09) A=1; P="qi2:34-84 qj1:1-28 qj2:1-38 qk1:1-3";;
  pc-a10) A=1; P="qk1:4-42 qk2:1-32";;
  pc-a11) A=1; P="qk2:33-42 qk3:1-44 qk4:1-34";;
  pc-a12) A=1; P="qk4:35-94 ql1:1-24 ql2:1-52 qm1:1-22";;
  pc-a13) A=1; P="qm1:23-45 qm2:1-25 qm3:1-18";;
  pc-a14) A=1; P="qm3:19-67 qn1:1-30 qn2:1-52 qo1:1-2";;
  pc-a15) A=1; P="qo1:3-44 qo2:1-73";;
  pc-a16) A=1; P="qo2:74-77 qp1:1-41";;
  pc-a17) A=1; P="qp1:42-69 qq1:1-55 qr1:1-16";;
  pc-a19) A=1; P="qr1:17-45 qr2:1-52 qr3:1-75";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/pc.py exec bash transfer/setup7.sh $1 $P
