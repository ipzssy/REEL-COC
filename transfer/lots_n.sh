#!/bin/bash
# lots_n.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case $1-$SUB in
  na-a01) A=1; P="na1:1-45 na2:1-31 nb1:1-7";;
  na-a02) A=1; P="nb1:8-30 nb2:1-29 nb3:1-32";;
  na-a03) A=1; P="nb3:33-42 nc1:1-33 nc2:1-28 nd1:1-12";;
  na-a04) A=1; P="nd1:13-41 nd2:1-30 ne1:1-25";;
  na-a05) A=1; P="ne1:26-30 ne2:1-55 nf1:1-24";;
  na-a06) A=1; P="nf1:25-40 nf2:1-37 ng1:1-30";;
  na-a07) A=1; P="ng1:31-41 ng2:1-37 nh1:1-36";;
  na-a08) A=1; P="nh1:37-72 nh2:1-26 ni1:1-22";;
  na-a09) A=1; P="ni1:23-24 ni2:1-44 ni3:1-37";;
  na-a10) A=1; P="ni3:38-60 nj1:1-57 nj2:1-4";;
  na-a11) A=1; P="nj2:5-41 nk1:1-40 nk2:1-6";;
  na-a12) A=1; P="nk2:7-76 nl1:1-14";;
  na-a13) A=1; P="nl1:15-43 nl2:1-55";;
  na-a14) A=1; P="nl2:56-57 nm1:1-35 nm2:1-31 nm3:1-15";;
  na-a15) A=1; P="nm3:16-52 nn1:1-47";;
  na-a16) A=1; P="nn1:48-75 no1:1-48 no2:1-8";;
  na-a17) A=1; P="no2:9-39 np1:1-52";;
  na-a18) A=1; P="np1:53-74 np2:1-31 np3:1-31";;
  na-a19) A=1; P="np3:32-115";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/mm.py exec bash transfer/setup7.sh $1 $P
