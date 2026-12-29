#!/bin/bash
# lots_yo.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  yo-a01) A=1; P="va1:1-42 va2:1-31 vb1:1-15";;
  yo-a02) A=1; P="vb1:16-39 vb2:1-25 vb3:1-24 vc1:1-3";;
  yo-a03) A=1; P="vc1:4-47 vc2:1-20";;
  yo-a04) A=1; P="vc2:21-47 vd1:1-36";;
  yo-a05) A=1; P="vd1:37-69 vd2:1-46 ve1:1-45 ve2:1-18";;
  yo-a06) A=1; P="ve2:19-39 vf1:1-36 vf2:1-10";;
  yo-a07) A=1; P="vf2:11-45 vg1:1-30 vg2:1-37 vh1:1-20";;
  yo-a08) A=1; P="vh1:21-50 vh2:1-26 vh3:1-32 vi1:1-7";;
  yo-a09) A=1; P="vi1:8-60 vi2:1-39 vj1:1-1";;
  yo-a10) A=1; P="vj1:2-40 vj2:1-42 vk1:1-3";;
  yo-a11) A=1; P="vk1:4-33 vk2:1-33 vk3:1-43";;
  yo-a12) A=1; P="vk3:44-46 vl1:1-64 vl2:1-46 vm1:1-8";;
  yo-a13) A=1; P="vm1:9-57 vm2:1-33 vm3:1-29 vn1:1-16";;
  yo-a14) A=1; P="vn1:17-39 vn2:1-31";;
  yo-a15) A=1; P="vn2:32-37 vo1:1-39 vo2:1-46";;
  yo-a16) A=1; P="vo2:47-50 vp1:1-57 vp2:1-45 vq1:1-2";;
  yo-a17) A=1; P="vq1:3-60 vq2:1-48";;
  yo-a19) A=1; P="vq2:49-104";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/yo.py exec bash transfer/setup7.sh $1 $P
