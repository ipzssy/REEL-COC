#!/bin/bash
# lots_dr.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  dr-a01) A=1; P="va1:1-43 va2:1-35";;
  dr-a02) A=1; P="va2:36-42 vb1:1-75";;
  dr-a03) A=1; P="vb1:76-108 vc1:1-41 vc2:1-15";;
  dr-a04) A=1; P="vc2:16-34 vd1:1-42 vd2:1-35 vd3:1-28 ve1:1-12";;
  dr-a05) A=1; P="ve1:13-56 ve2:1-41 vf1:1-33 vf2:1-10";;
  dr-a06) A=1; P="vf2:11-33 vf3:1-32 vg1:1-70 vg2:1-52 vh1:1-7";;
  dr-a07) A=1; P="vh1:8-72 vh2:1-35 vi1:1-22";;
  dr-a08) A=1; P="vi1:23-41 vi2:1-29 vi3:1-37 vj1:1-8";;
  dr-a09) A=1; P="vj1:9-29 vj2:1-24";;
  dr-a10) A=1; P="vj2:25-25 vj3:1-37 vk1:1-31 vk2:1-12";;
  dr-a11) A=1; P="vk2:13-25 vk3:1-36 vl1:1-29 vl2:1-24 vl3:1-38 vm1:1-3";;
  dr-a12) A=1; P="vm1:4-36 vm2:1-59";;
  dr-a13) A=1; P="vm2:60-68 vn1:1-28 vn2:1-34";;
  dr-a14) A=1; P="vo1:1-60 vo2:1-32 vo3:1-11";;
  dr-a15) A=1; P="vo3:12-67 vp1:1-28 vp2:1-40 vq1:1-21";;
  dr-a16) A=1; P="vq1:22-27 vq2:1-46 vr1:1-59 vr2:1-26";;
  dr-a17) A=1; P="vr2:27-53 vs1:1-40 vs2:1-45 vt1:1-13";;
  dr-a19) A=1; P="vt1:14-39 vt2:1-81";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/dr.py exec bash transfer/setup7.sh $1 $P
