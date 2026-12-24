#!/bin/bash
# lots_n.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  na-a01) A=1; P="na1:1-45 na2:1-31 nb1:1-7";;
  na-a02) A=1; P="nb1:8-30 nb2:1-29 nb3:1-42 nc1:1-33 nc2:1-28 nd1:1-41 nd2:1-27";;
  na-a03) A=1; P="nd2:28-30 ne1:1-30";;
  na-a04) A=1; P="ne2:26-55 nf1:1-40 nf2:1-37 ng1:1-41 ng2:1-7";;
  na-a05) A=1; P="ng2:8-25 nh1:62-72 nh2:1-26 ni1:1-24 ni2:1-31";;
  na-a06) A=1; P="ng2:26-37 nh1:1-61";;
  na-a07) A=1; P="ni2:32-44 ni3:1-60 nj1:1-41";;
  na-a08) A=1; P="ne2:10-25 nj1:42-57 nj2:1-29";;
  na-a09) A=1; P="ne2:1-9 nj2:30-30";;
  na-a10) A=1; P="nj2:40-41 nk1:1-4 nm3:40-44";;
  na-a11) A=1; P="nk1:5-40 nk2:1-30 nm3:29-39";;
  na-a12) A=1; P="nk2:31-76 nl1:1-43 nl2:1-20";;
  na-a13) A=1; P="nl2:21-57 nm1:1-35 nm2:1-31 nm3:1-28";;
  na-a14) A=1; P="nm3:45-52 nn1:1-29";;
  na-a15) A=1; P="nj2:31-39 nn1:30-40";;
  na-a16) A=1; P="nn1:41-75 no1:1-48 no2:1-8 np1:53-74 np2:1-15";;
  na-a17) A=1; P="no2:9-39 np1:1-52";;
  na-a18) A=1; P="np2:16-31 np3:1-31";;
  na-a19) A=1; P="np3:32-115";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/mm.py exec bash transfer/setup7.sh $1 $P
