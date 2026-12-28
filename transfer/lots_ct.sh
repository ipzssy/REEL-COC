#!/bin/bash
# lots_ct.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  ct-a01) A=1; P="qa1:1-65 qa2:1-52 qb1:1-44";;
  ct-a02) A=1; P="qb1:45-52 qc1:1-52 qc2:1-18";;
  ct-a03) A=1; P="qc2:19-67 qd1:1-78 qe1:1-32";;
  ct-a04) A=1; P="qe1:33-79 qe2:1-45 qe3:1-20";;
  ct-a05) A=1; P="qe3:21-36 qf1:1-51 qf2:1-41";;
  ct-a06) A=1; P="qf2:42-42 qg1:1-45 qg2:1-42";;
  ct-a07) A=1; P="qg2:43-57 qh1:1-47 qh2:1-55 qi1:1-28";;
  ct-a08) A=1; P="qi1:29-98";;
  ct-a09) A=1; P="qi1:99-103 qj1:1-82";;
  ct-a10) A=1; P="qj1:83-89 qj2:1-53 qk1:1-4";;
  ct-a11) A=1; P="qk1:5-46 qk2:1-64";;
  ct-a12) A=1; P="ql1:1-31 ql2:1-29 ql3:1-29";;
  ct-a13) A=1; P="ql3:30-48 qm1:1-61";;
  ct-a14) A=1; P="qm1:62-76 qn1:1-66 qo1:1-43";;
  ct-a15) A=1; P="qo1:44-46 qo2:1-56 qp1:1-9";;
  ct-a16) A=1; P="qp1:10-62 qq1:1-46";;
  ct-a17) A=1; P="qq1:47-73 qr1:1-8";;
  ct-a19) A=1; P="qr1:9-61 qr2:1-79";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/ct.py exec bash transfer/setup7.sh $1 $P
