#!/bin/bash
# lots_v.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  va-a01) A=1; P="va1:1-39 va2:1-27 vb1:1-35 vb2:1-38 vb3:1-1";;
  va-a02) A=1; P="vb3:2-38 vc1:1-73 vc2:1-21";;
  va-a03) A=1; P="vc2:22-25 vd1:1-39 vd2:1-38 ve1:1-36";;
  va-a04) A=1; P="ve1:37-52 ve2:1-25 vf1:1-62";;
  va-a05) A=1; P="vf1:63-74 vf2:1-48 vf3:1-44";;
  va-a06) A=1; P="vf3:45-46 vg1:1-31 vg2:1-36 vg3:1-35";;
  va-a07) A=1; P="vg3:36-61 vh1:1-65 vh2:1-8";;
  va-a08) A=1; P="vh2:9-39 vh3:1-56 vi1:1-19";;
  va-a09) A=1; P="vi1:20-54 vi2:1-69";;
  va-a10) A=1; P="vi2:70-73 vj1:1-66 vk1:1-29";;
  va-a11) A=1; P="vk1:30-36 vk2:1-64 vl1:1-32";;
  va-a12) A=1; P="vl1:33-86 vm1:1-49";;
  va-a13) A=1; P="vm1:50-57 vm2:1-42 vn1:1-26 vn2:1-22";;
  va-a14) A=1; P="vn2:23-32 vn3:1-25 vo1:1-62";;
  va-a15) A=1; P="vo1:63-65 vo2:1-49 vo3:1-31";;
  va-a16) A=1; P="vo3:32-52 vp1:1-48 vp2:1-22";;
  va-a17) A=1; P="vp2:23-57 vq1:1-45";;
  va-a18) A=1; P="vq1:46-50 vq2:1-45 vq3:1-17";;
  va-a19) A=1; P="vq3:18-108";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/oi.py exec bash transfer/setup7.sh $1 $P
