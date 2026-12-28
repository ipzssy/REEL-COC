#!/bin/bash
# lots_bi.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  bi-a01) A=1; P="ga1:1-78 ga2:1-41 gb1:1-45 gb2:1-20";;
  bi-a02) A=1; P="gb2:21-36 gb3:1-57 gc1:1-43 gc2:1-8";;
  bi-a03) A=1; P="gc2:9-63 gd1:1-49";;
  bi-a04) A=1; P="gd1:50-56 ge1:1-57 ge2:1-49 gf1:1-18";;
  bi-a05) A=1; P="gf1:19-66 gf2:1-28 gf3:1-31";;
  bi-a06) A=1; P="gf3:32-42 gg1:1-38 gg2:1-45 gh1:1-53";;
  bi-a07) A=1; P="gh1:54-92 gh2:1-36 gi1:1-30";;
  bi-a08) A=1; P="gi1:31-37 gj1:1-48 gj2:1-39 gk1:1-3";;
  bi-a09) A=1; P="gk1:4-28 gk2:1-42 gl1:1-8";;
  bi-a10) A=1; P="gl1:9-55 gl2:1-51";;
  bi-a11) A=1; P="gl2:52-56 gm1:1-78 gn1:1-4";;
  bi-a12) A=1; P="gn1:5-55 gn2:1-46";;
  bi-a13) A=1; P="gn2:47-63 go1:1-25 go2:1-30 go3:1-35 gp1:1-4";;
  bi-a14) A=1; P="gp1:5-44 gp2:1-43";;
  bi-a15) A=1; P="gp2:44-67 gq1:1-49 gq2:1-10";;
  bi-a16) A=1; P="gq2:11-44 gr1:1-40 gr2:1-25";;
  bi-a17) A=1; P="gr2:26-67 gs1:1-33 gs2:1-22";;
  bi-a19) A=1; P="gs2:23-117";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/bi.py exec bash transfer/setup7.sh $1 $P
