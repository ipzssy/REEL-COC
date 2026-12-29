#!/bin/bash
# lots_kv.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  kv-a01) A=1; P="ka1:1-39 ka2:1-35 kb1:1-19";;
  kv-a02) A=1; P="kb1:20-32 kb2:1-38 kc1:1-55 kc2:1-3";;
  kv-a03) A=1; P="kc2:4-47 kd1:1-46";;
  kv-a04) A=1; P="kd1:47-57 ke1:1-27 ke2:1-47 kf1:1-4";;
  kv-a05) A=1; P="kf1:5-33 kf2:1-44 kf3:1-20";;
  kv-a06) A=1; P="kf3:21-43 kg1:1-55 kg2:1-16";;
  kv-a07) A=1; P="kg2:17-30 kg3:1-30 kh1:1-47";;
  kv-a08) A=1; P="kh1:48-48 kh2:1-40 kh3:1-36 ki1:1-8";;
  kv-a09) A=1; P="ki1:9-50 ki2:1-23";;
  kv-a10) A=1; P="ki2:24-41 kj1:1-31 kj2:1-36";;
  kv-a11) A=1; P="kj2:37-45 kj3:1-66 kk1:1-1";;
  kv-a12) A=1; P="kk1:2-54 kk2:1-31";;
  kv-a13) A=1; P="kk2:32-73 kl1:1-41 kl2:1-5";;
  kv-a14) A=1; P="kl2:6-57 kl3:1-21";;
  kv-a15) A=1; P="kl3:22-27 km1:1-44 km2:1-21";;
  kv-a16) A=1; P="km2:22-26 kn1:1-73 kn2:1-9";;
  kv-a17) A=1; P="kn2:10-92";;
  kv-a19) A=1; P="kn2:93-100";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/kv.py exec bash transfer/setup7.sh $1 $P
