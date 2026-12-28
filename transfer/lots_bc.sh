#!/bin/bash
# lots_bc.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  bc-a01) A=1; P="va1:1-42 va2:1-39 vb1:1-7";;
  bc-a02) A=1; P="vb1:8-75 vb2:1-22";;
  bc-a03) A=1; P="vb2:23-30";;
  bc-a04) A=1; P="vb2:31-65 vc1:1-31";;
  bc-a05) A=1; P="vc1:32-39";;
  bc-a06) A=1; P="vc1:40-44 vc2:1-32 vc3:1-42 ve1:1-11";;
  bc-a07) A=1; P="ve1:12-63 ve2:1-4";;
  bc-a08) A=1; P="ve2:5-38 vf1:1-30 vg1:1-52";;
  bc-a09) A=1; P="vg1:53-65 vg2:1-39 vh1:1-27";;
  bc-a10) A=1; P="vh1:28-60 vi1:1-36 vi2:1-7";;
  bc-a11) A=1; P="vi2:8-15";;
  bc-a12) A=1; P="vi2:16-51 vj1:1-32 vj2:1-16";;
  bc-a13) A=1; P="vj2:17-55 vk1:1-18";;
  bc-a14) A=1; P="vk1:19-41 vk2:1-53 vl1:1-12";;
  bc-a15) A=1; P="vl1:13-34 vl2:1-33 vm1:1-22";;
  bc-a16) A=1; P="vm1:23-29 vm2:1-41 vn1:1-38";;
  bc-a17) A=1; P="vn2:1-26 vn3:1-49 vn4:1-5";;
  bc-a19) A=1; P="vn4:6-94";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/bc.py exec bash transfer/setup7.sh $1 $P
