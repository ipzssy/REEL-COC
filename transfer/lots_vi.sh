#!/bin/bash
# lots_vi.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  vi-a01) A=1; P="na1:1-64 na2:1-34 na3:1-38 nb1:1-35";;
  vi-a02) A=1; P="nb1:36-36 nb2:1-42 nc1:1-70 nc2:1-1";;
  vi-a03) A=1; P="nc2:2-24 nc3:1-32 nd1:1-66 nd2:1-10";;
  vi-a04) A=1; P="nd2:11-36 ne1:1-71";;
  vi-a05) A=1; P="ne1:72-81 nf1:1-55 nf2:1-44";;
  vi-a06) A=1; P="nf2:45-46 nf3:1-48 ng1:1-37 ng2:1-13";;
  vi-a07) A=1; P="ng2:14-52 nh1:1-29 nh2:1-35 ni1:1-28";;
  vi-a08) A=1; P="ni1:29-44 ni2:1-54 ni3:1-15";;
  vi-a09) A=1; P="ni3:16-46 nj1:1-42 nj2:1-34";;
  vi-a10) A=1; P="nj2:35-60 nk1:1-59 nl1:1-14";;
  vi-a11) A=1; P="nl1:15-58 nl2:1-26 nl3:1-3";;
  vi-a12) A=1; P="nl3:4-60 nm1:1-27 nm2:1-20";;
  vi-a13) A=1; P="nm2:21-70 nn1:1-28";;
  vi-a14) A=1; P="nn1:29-34 nn2:1-55 no1:1-46 no2:1-21";;
  vi-a15) A=1; P="no2:22-60 np1:1-68";;
  vi-a16) A=1; P="np1:69-70 nq1:1-81 nr1:1-2";;
  vi-a17) A=1; P="nr1:3-35 nr2:1-46";;
  vi-a19) A=1; P="nr2:47-70 ns1:1-105";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/vi.py exec bash transfer/setup7.sh $1 $P
