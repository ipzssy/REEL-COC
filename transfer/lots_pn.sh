#!/bin/bash
# lots_pn.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  pn-a01) A=1; P="ka1:1-49 ka2:1-36 kb1:1-34 kb2:1-10";;
  pn-a02) A=1; P="kb2:11-62 kc1:1-43 kc2:1-58";;
  pn-a03) A=1; P="kc2:59-68 kd1:1-32 kd2:1-39 ke1:1-43 ke2:1-5";;
  pn-a04) A=1; P="ke2:6-62 kf1:1-36";;
  pn-a05) A=1; P="kf1:37-95 kf2:1-40 kg1:1-43";;
  pn-a06) A=1; P="kg1:44-54 kg2:1-47 kh1:1-33 kh2:1-40";;
  pn-a07) A=1; P="kh2:41-45 ki1:1-78 ki2:1-46 kj1:1-20";;
  pn-a08) A=1; P="kj1:21-44 kj2:1-95 kk1:1-28 kk2:1-3";;
  pn-a09) A=1; P="kk2:4-39 kk3:1-30";;
  pn-a10) A=1; P="kk3:31-54 kl1:1-67 kl2:1-1";;
  pn-a11) A=1; P="kl2:2-80 kl3:1-1";;
  pn-a12) A=1; P="kl3:2-39 km1:1-76 km2:1-9";;
  pn-a13) A=1; P="km2:10-27 km3:1-38 kn1:1-62 kn2:1-26";;
  pn-a14) A=1; P="kn2:27-44 ko1:1-41 ko2:1-46 kp1:1-13";;
  pn-a15) A=1; P="kp1:14-78 kp2:1-40";;
  pn-a16) A=1; P="kp2:41-51 kq1:1-60 kr1:1-20";;
  pn-a17) A=1; P="kr1:21-50 kr2:1-46 ks1:1-11";;
  pn-a19) A=1; P="ks1:12-106";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/pn.py exec bash transfer/setup7.sh $1 $P
