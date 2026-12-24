#!/bin/bash
# lots_v.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  va-a01) A=1; P="va1:1-39 va2:1-27 vb1:1-35 vb2:1-38 vb3:1-15";;
  va-a02) A=1; P="vb3:16-38 vc1:1-73 vc2:1-25 vd1:1-17";;
  va-a03) A=1; P="vd1:18-39 vd2:1-38 ve1:1-52 ve2:1-8";;
  va-a04) A=1; P="ve2:9-25 vf1:1-74 vf2:1-20";;
  va-a05) A=1; P="vf2:21-48 vf3:1-46 vg1:1-31 vg2:1-11";;
  va-a06) A=1; P="vg2:12-36 vg3:1-61 vh1:1-28";;
  va-a07) A=1; P="vh1:29-65 vh2:1-39 vh3:1-35";;
  va-a08) A=1; P="vh3:36-56 vi1:1-54 vi2:1-22";;
  va-a09) A=1; P="vi2:23-73 vj1:1-27";;
  va-a10) A=1; P="vj1:28-66 vk1:1-36 vk2:1-24";;
  va-a11) A=1; P="vk2:25-64 vl1:1-50";;
  va-a12) A=1; P="vl1:51-86 vm1:1-57 vm2:1-4";;
  va-a13) A=1; P="vm2:5-42 vn1:1-26 vn2:1-32 vn3:1-10";;
  va-a14) A=1; P="vn3:11-25 vo1:1-65 vo2:1-7";;
  va-a15) A=1; P="vo2:8-49 vo3:1-40";;
  va-a16) A=1; P="vo3:41-52 vp1:1-48 vp2:1-45";;
  va-a17) A=1; P="vp2:46-57 vq1:1-50 vq2:1-39";;
  va-a19) A=1; P="vq2:40-45 vq3:1-108";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/oi.py exec bash transfer/setup7.sh $1 $P
