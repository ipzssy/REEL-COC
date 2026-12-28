#!/bin/bash
# lots_cf.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  cf-a01) A=1; P="ha1:1-67 ha2:1-43 hb1:1-33 hb2:1-16";;
  cf-a02) A=1; P="hb2:17-39 hb3:1-49 hc1:1-32 hc2:1-36";;
  cf-a03) A=1; P="hc2:37-41 hd1:1-43 hd2:1-68";;
  cf-a04) A=1; P="hd2:69-70 he1:1-42 he2:1-53 hf1:1-16";;
  cf-a05) A=1; P="hf1:17-62 hf2:1-39 hg1:1-32";;
  cf-a06) A=1; P="hg1:33-82 hg2:1-42 hh1:1-28";;
  cf-a07) A=1; P="hh1:29-46 hh2:1-50 hh3:1-43 hi1:1-5";;
  cf-a08) A=1; P="hi1:6-41 hi2:1-44 hj1:1-31";;
  cf-a09) A=1; P="hj1:32-38 hj2:1-36 hk1:1-40";;
  cf-a10) A=1; P="hk1:41-44 hk2:1-38 hl1:1-45 hl2:1-24";;
  cf-a11) A=1; P="hl2:25-34 hl3:1-40 hm1:1-39 hm2:1-10";;
  cf-a12) A=1; P="hm2:11-42 hn1:1-68 hn2:1-6";;
  cf-a13) A=1; P="hn2:7-53 ho1:1-31 ho2:1-30 ho3:1-2";;
  cf-a14) A=1; P="ho3:3-35 hp1:1-63";;
  cf-a15) A=1; P="hp1:64-73 hp2:1-48 hq1:1-26 hq2:1-13";;
  cf-a16) A=1; P="hq2:14-76 hr1:1-48";;
  cf-a17) A=1; P="hr1:49-59 hr2:1-59 hs1:1-40 hs2:1-4";;
  cf-a19) A=1; P="hs2:5-109";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/cf.py exec bash transfer/setup7.sh $1 $P
