#!/bin/bash
# lots_s.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  sa-a01) A=1; P="ka1:1-55 ka2:1-39";;
  sa-a02) A=1; P="ka2:40-49 kb1:1-25 kb2:1-25 kb3:1-34";;
  sa-a03) A=1; P="kb3:35-47 kc1:1-40 kc2:1-41 kd1:1-1";;
  sa-a04) A=1; P="kd1:2-74 ke1:1-21";;
  sa-a05) A=1; P="ke1:22-38 ke2:1-65 kf1:1-13";;
  sa-a06) A=1; P="kf1:14-72 kf2:1-35";;
  sa-a07) A=1; P="kf2:36-41 kg1:1-28 kg2:1-26 kg3:1-34";;
  sa-a08) A=1; P="kg3:35-52 kh1:1-53 kh2:1-24";;
  sa-a09) A=1; P="kh2:25-27 kh3:1-52 ki1:1-39";;
  sa-a10) A=1; P="ki1:40-49 ki2:1-63 ki3:1-22";;
  sa-a11) A=1; P="ki3:23-29 kj1:1-87";;
  sa-a12) A=1; P="kj1:88-88 kj2:1-44 kk1:1-50";;
  sa-a13) A=1; P="kk1:51-71 kk2:1-46 kl1:1-27";;
  sa-a14) A=1; P="kl1:28-57 kl2:1-50 kl3:1-14";;
  sa-a15) A=1; P="kl3:15-47 km1:1-35 km2:1-25 kn1:1-2";;
  sa-a16) A=1; P="kn1:3-37 kn2:1-38 kn3:1-21";;
  sa-a17) A=1; P="kn3:22-24 ko1:1-77 ko2:1-15";;
  sa-a18) A=1; P="ko2:16-28 kp1:1-63 kp2:1-18";;
  sa-a19) A=1; P="kp2:19-113";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/lu.py exec bash transfer/setup7.sh $1 $P
