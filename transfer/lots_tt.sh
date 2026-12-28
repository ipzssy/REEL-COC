#!/bin/bash
# lots_tt.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  tt-a01) A=1; P="ka1:1-40 ka2:1-18";;
  tt-a02) A=1; P="ka2:19-39 kb1:1-14";;
  tt-a03) A=1; P="kb1:15-44 kb2:1-39 kc1:1-45";;
  tt-a04) A=1; P="kc1:46-82 kc2:1-26";;
  tt-a05) A=1; P="kc2:27-85 kd1:1-39 kd2:1-8";;
  tt-a06) A=1; P="kd2:9-51 ke1:1-39";;
  tt-a07) A=1; P="ke1:40-91 kf1:1-32 kf2:1-28";;
  tt-a08) A=1; P="kf2:29-43 kg1:1-56 kg2:1-38";;
  tt-a09) A=1; P="kg2:39-42 kh1:1-30 kh2:1-45 ki1:1-19";;
  tt-a10) A=1; P="ki1:20-74 ki2:1-29 kj1:1-26";;
  tt-a11) A=1; P="kj1:27-35 kj2:1-48 kk1:1-76";;
  tt-a12) A=1; P="kk1:77-85 kk2:1-55 kl1:1-36";;
  tt-a13) A=1; P="kl1:37-82 km1:1-13";;
  tt-a14) A=1; P="km1:14-45 km2:1-53";;
  tt-a15) A=1; P="km2:54-64 kn1:1-36 kn2:1-47 ko1:1-2";;
  tt-a16) A=1; P="ko1:3-40 ko2:1-29";;
  tt-a17) A=1; P="ko2:30-57 kp1:1-46";;
  tt-a19) A=1; P="kp1:47-66 kp2:1-117";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/tt.py exec bash transfer/setup7.sh $1 $P
