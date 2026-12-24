#!/bin/bash
# lots_v.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  va-a01) A=1; P="va1:1-39 va2:1-27 vb1:1-35 vb2:1-38 vb3:1-10";;
  va-a02) A=1; P="vb3:11-38 vc1:1-73 vc2:1-25 vd1:1-11";;
  va-a03) A=1; P="vd1:12-39 vd2:1-38 ve1:1-49";;
  va-a04) A=1; P="ve1:50-52 ve2:1-25 vf1:1-74 vf2:1-10";;
  va-a05) A=1; P="vf2:11-48 vf3:1-46 vg1:1-26";;
  va-a06) A=1; P="vg1:27-31 vg2:1-36 vg3:1-61 vh1:1-9";;
  va-a07) A=1; P="vh1:10-65 vh2:1-39 vh3:1-12";;
  va-a08) A=1; P="vh3:13-56 vi1:1-54 vi2:1-2";;
  va-a09) A=1; P="vi2:3-73 vj1:1-33";;
  va-a10) A=1; P="vj1:34-66 vk1:1-36 vk2:1-27";;
  va-a11) A=1; P="vk2:28-64 vl1:1-54";;
  va-a12) A=1; P="vl1:55-86 vm1:1-57 vm2:1-7";;
  va-a13) A=1; P="vm2:8-42 vn1:1-26 vn2:1-32 vn3:1-11";;
  va-a14) A=1; P="vn3:12-25 vo1:1-65 vo2:1-9";;
  va-a15) A=1; P="vo2:10-49 vo3:1-44";;
  va-a16) A=1; P="vo3:45-52 vp1:1-48 vp2:1-47";;
  va-a17) A=1; P="vp2:48-57 vq1:1-50 vq2:1-39";;
  va-a19) A=1; P="vq2:40-45 vq3:1-108";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/oi.py exec bash transfer/setup7.sh $1 $P
