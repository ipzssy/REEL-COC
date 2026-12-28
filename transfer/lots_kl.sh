#!/bin/bash
# lots_kl.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  kl-a01) A=1; P="ha1:1-36 ha2:1-28 hb1:1-33 hb2:1-27 hb3:1-30 hc1:1-36 hc2:1-28";;
  kl-a02) A=1; P="hc2:29-55";;
  kl-a03) A=1; P="hc2:56-61 hd1:1-47 hd2:1-16";;
  kl-a04) A=1; P="hd2:17-48 he1:1-5";;
  kl-a05) A=1; P="he1:6-46";;
  kl-a06) A=1; P="he1:47-47 he2:1-7";;
  kl-a07) A=1; P="he2:8-15";;
  kl-a08) A=1; P="he2:16-53 hf1:1-66 hg1:1-24";;
  kl-a09) A=1; P="hg1:25-58 hg2:1-35 hh1:1-41";;
  kl-a10) A=1; P="hh1:42-63 hi1:1-42 hi2:1-29 hj1:1-34";;
  kl-a11) A=1; P="hj1:35-43 hj2:1-42 hk1:1-59 hk2:1-22";;
  kl-a12) A=1; P="hk2:23-56 hl1:1-64";;
  kl-a13) A=1; P="hl1:65-73";;
  kl-a14) A=1; P="hl1:74-80";;
  kl-a15) A=1; P="hl1:81-84 hm1:1-55";;
  kl-a16) A=1; P="hm1:56-77 hn1:1-39";;
  kl-a17) A=1; P="hn1:40-51 ho1:1-6";;
  kl-a19) A=1; P="ho1:7-141";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/kl.py exec bash transfer/setup7.sh $1 $P
