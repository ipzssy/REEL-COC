#!/bin/bash
# lots_q.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case $1-$SUB in
  qa-a20) A=1; P="qa1:1-45 qa2:1-25 qb1:1-45";;
  qa-a21) A=1; P="qb1:46-47 qb2:1-68 qc1:1-45";;
  qa-a22) A=1; P="qc1:46-74 qc2:1-61 qd1:1-26";;
  qa-a23) A=1; P="qd1:27-37 qd2:1-68 qe1:1-36";;
  qa-a24) A=1; P="qe1:37-57 qe2:1-24 qf1:1-41 qf2:1-25 qf3:1-4";;
  qa-a25) A=1; P="qf3:5-50 qg1:1-37 qg2:1-33";;
  qa-a26) A=1; P="qg2:34-44 qh1:1-61 qh2:1-43";;
  qa-a27) A=1; P="qh2:44-64 qi1:1-48 qi2:1-46";;
  qa-a28) A=1; P="qi2:47-49 qj1:1-93 qk1:1-20";;
  qa-a29) A=1; P="qk1:21-36 qk2:1-63 qk3:1-35 ql1:1-1";;
  qa-a30) A=1; P="ql1:2-76 ql2:1-40";;
  qa-a31) A=1; P="ql2:41-42 qm1:1-33 qm2:1-75 qn1:1-6";;
  qa-a32) A=1; P="qn1:7-29 qn2:1-87 qn3:1-5";;
  qa-a33) A=1; P="qn3:6-59 qo2:1-62";;
  qb-a01) A=1; P="qm3:1-36 qn4:1-24 qo1:1-62 qo3:1-66";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/ro.py exec bash transfer/setup7.sh $1 $P
