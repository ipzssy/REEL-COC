#!/bin/bash
# lots_q.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case $1-$SUB in
  qa-a01) A=1; P="qa1:1-45 qa2:1-25 qb1:1-47 qb2:1-51";;
  qa-a02) A=1; P="qb2:52-68 qc1:1-74 qc2:1-61 qd1:1-17";;
  qa-a03) A=1; P="qd1:18-37 qd2:1-68 qe1:1-57 qe2:1-24";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/ro.py exec bash transfer/setup7.sh $1 $P
