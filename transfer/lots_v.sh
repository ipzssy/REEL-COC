#!/bin/bash
# lots_v.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  va-a01) A=1; P="va1:1-39 va2:1-27 vb1:1-35 vb2:1-38 vb3:1-3";;
  va-a02) A=1; P="vb3:4-38 vc1:1-73 vc2:1-22";;
  va-a03) A=1; P="vc2:23-25 vd1:1-39 vd2:1-38 ve1:1-38";;
  va-a04) A=1; P="ve1:39-52 ve2:1-25 vf1:1-66";;
  va-a05) A=1; P="vf1:67-74 vf2:1-48 vf3:1-46 vg1:1-2";;
  va-a06) A=1; P="vg1:3-31 vg2:1-36 vg3:1-40";;
  va-a07) A=1; P="vg3:41-61 vh1:1-65 vh2:1-16";;
  va-a08) A=1; P="vh2:17-39 vh3:1-56 vi1:1-16";;
  va-a09) A=1; P="vi1:17-54 vi2:1-66";;
  va-a10) A=1; P="vi2:67-73 vj1:1-66 vk1:1-28";;
  va-a11) A=1; P="vk1:29-36 vk2:1-64 vl1:1-30";;
  va-a12) A=1; P="vl1:31-86 vm1:1-37";;
  va-a13) A=1; P="vm1:38-57 vm2:1-42 vn1:1-26 vn2:1-8";;
  va-a14) A=1; P="vn2:9-32 vn3:1-25 vo1:1-48";;
  va-a15) A=1; P="vo1:49-65 vo2:1-49 vo3:1-19";;
  va-a16) A=1; P="vo3:20-52 vp1:1-48 vp2:1-10";;
  va-a17) A=1; P="vp2:11-57 vq1:1-36";;
  va-a18) A=1; P="vq1:37-50 vq2:1-45 vq3:1-13";;
  va-a19) A=1; P="vq3:14-108";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/oi.py exec bash transfer/setup7.sh $1 $P
