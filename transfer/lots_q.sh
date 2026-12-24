#!/bin/bash
# lots_q.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case $1-$SUB in
  qa-a01) A=1; P="qa1:1-45 qa2:1-25 qb1:1-47 qb2:1-51";;
  qa-a02) A=1; P="qb2:52-68 qc1:1-74 qc2:1-61 qd1:1-17";;
  qa-a03) A=1; P="qd1:18-37 qd2:1-68 qe1:1-57 qe2:1-24";;
  qb-a01) A=1; P="qf1:1-41 qf2:1-25 qf3:1-15";;
  qb-a02) A=1; P="qf3:16-50 qg1:1-37 qg2:1-9";;
  qb-a03) A=1; P="qg2:10-44 qh1:1-46";;
  qb-a04) A=1; P="qh1:47-61 qh2:1-64 qi1:1-2";;
  qb-a05) A=1; P="qi1:3-48 qi2:1-35";;
  qb-a06) A=1; P="qi2:36-49 qj1:1-67";;
  qb-a07) A=1; P="qj1:68-93 qk1:1-36 qk2:1-19";;
  qb-a08) A=1; P="qk2:20-63 qk3:1-35 ql1:1-2";;
  qb-a09) A=1; P="ql1:3-76 ql2:1-7";;
  qb-a10) A=1; P="ql2:8-42 qm1:1-33 qm2:1-13";;
  qb-a11) A=1; P="qm2:14-75 qm3:1-19";;
  qb-a12) A=1; P="qm3:20-36 qn1:1-29 qn2:1-35";;
  qb-a13) A=1; P="qn2:36-87 qn3:1-29";;
  qb-a14) A=1; P="qn3:30-59 qn4:1-24 qo1:1-27";;
  qb-a15) A=1; P="qo1:28-62 qo2:1-46";;
  qb-a16) A=1; P="qo2:47-62 qo3:1-66";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/ro.py exec bash transfer/setup7.sh $1 $P
