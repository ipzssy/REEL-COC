#!/bin/bash
# lots_hg.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  hg-a01) A=1; P="qa1:1-52 qa2:1-38 qb1:1-38";;
  hg-a02) A=1; P="qb1:39-44 qb2:1-34 qb3:1-51";;
  hg-a03) A=1; P="qb3:52-67 qc1:1-47";;
  hg-a04) A=1; P="qc1:48-68 qc2:1-64 qd1:1-36";;
  hg-a05) A=1; P="qd1:37-47 qd2:1-38 qe1:1-58 qe2:1-20";;
  hg-a06) A=1; P="qe2:21-34 qe3:1-46 qf1:1-44 qf2:1-24";;
  hg-a07) A=1; P="qf2:25-40 qg1:1-64 qh1:1-27";;
  hg-a08) A=1; P="qh1:28-40 qh2:1-25 qh3:1-30 qh4:1-47";;
  hg-a09) A=1; P="qh4:48-62 qi1:1-48 qi2:1-26";;
  hg-a10) A=1; P="qi2:27-66 qj1:1-71";;
  hg-a11) A=1; P="qj1:72-81 qk1:1-41 qk2:1-52";;
  hg-a12) A=1; P="qk3:1-55 ql1:1-35";;
  hg-a13) A=1; P="ql1:36-43 ql2:1-60 qm1:1-51";;
  hg-a14) A=1; P="qm1:52-59 qm2:1-47 qn1:1-45";;
  hg-a15) A=1; P="qn1:46-57 qn2:1-62 qo1:1-24";;
  hg-a16) A=1; P="qo1:25-62 qo2:1-57 qp1:1-23";;
  hg-a17) A=1; P="qp1:24-39 qp2:1-33";;
  hg-a19) A=1; P="qp2:34-147";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/hg.py exec bash transfer/setup7.sh $1 $P
