#!/bin/bash
# lots_ku.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  ku-a01) A=1; P="na1:1-44 na2:1-37 nb1:1-25";;
  ku-a02) A=1; P="nb1:26-48 nb2:1-48 nc1:1-38 nc2:1-8";;
  ku-a03) A=1; P="nc2:9-29 nc3:1-40 nd1:1-33 nd2:1-2";;
  ku-a04) A=1; P="nd2:3-28 nd3:1-51 ne1:1-19";;
  ku-a05) A=1; P="ne1:20-65 nf1:1-30 nf2:1-23";;
  ku-a06) A=1; P="nf2:24-37 ng1:1-52 ng2:1-35";;
  ku-a07) A=1; P="ng2:36-66 nh1:1-40 nh2:1-28";;
  ku-a08) A=1; P="nh2:29-44 nh3:1-38 ni1:1-31 ni2:1-5";;
  ku-a09) A=1; P="ni2:6-35 nj1:1-40";;
  ku-a10) A=1; P="nj1:41-47 nj2:1-25 nj3:1-45 nk1:1-15";;
  ku-a11) A=1; P="nk1:16-35 nk2:1-25 nk3:1-35 nl1:1-1";;
  ku-a12) A=1; P="nl1:2-54 nl2:1-38";;
  ku-a13) A=1; P="nl2:39-42 nm1:1-36 nm2:1-37 nm3:1-16";;
  ku-a14) A=1; P="nm3:17-29 nm4:1-49 nn1:1-16";;
  ku-a15) A=1; P="nn1:17-45 nn2:1-42 no1:1-7";;
  ku-a16) A=1; P="no1:8-48 no2:1-41 np1:1-10";;
  ku-a17) A=1; P="np1:11-25 np2:1-61 np3:1-14";;
  ku-a19) A=1; P="np3:15-103";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/ku.py exec bash transfer/setup7.sh $1 $P
