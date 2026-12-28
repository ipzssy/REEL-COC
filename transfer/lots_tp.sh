#!/bin/bash
# lots_tp.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  tp-a01) A=1; P="na1:1-40 na2:1-32";;
  tp-a02) A=1; P="na2:33-35 nb1:1-38 nb2:1-44 nc1:1-19";;
  tp-a03) A=1; P="nc1:20-57 nc2:1-47 nd1:1-61";;
  tp-a04) A=1; P="nd1:62-62 nd2:1-31 ne1:1-29";;
  tp-a05) A=1; P="ne1:30-44 nf1:1-31 nf2:1-42 nf3:1-6";;
  tp-a06) A=1; P="nf3:7-40 ng1:1-61";;
  tp-a07) A=1; P="ng1:62-74 ng2:1-44 nh1:1-44";;
  tp-a08) A=1; P="nh1:45-47 nh2:1-71 nh3:1-24";;
  tp-a09) A=1; P="nh3:25-54 ni1:1-7";;
  tp-a10) A=1; P="ni1:8-74 nj1:1-5";;
  tp-a11) A=1; P="nj1:6-35 nj2:1-57";;
  tp-a12) A=1; P="nj2:58-72 nk1:1-80 nk2:1-7";;
  tp-a13) A=1; P="nk2:8-43 nl1:1-27";;
  tp-a14) A=1; P="nl1:28-29 nl2:1-36 nm1:1-22";;
  tp-a15) A=1; P="nm1:23-50 nn1:1-63";;
  tp-a16) A=1; P="nn1:64-90 nn2:1-41";;
  tp-a17) A=1; P="nn2:42-47 nn3:1-40";;
  tp-a19) A=1; P="nn3:41-87";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/tp.py exec bash transfer/setup7.sh $1 $P
