#!/bin/bash
# lots_v.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  va-a01) A=1; P="va1:1-39 va2:1-27 vb1:1-35 vb2:1-38 vb3:1-14";;
  va-a02) A=1; P="vb3:15-38 vc1:1-73 vc2:1-25 vd1:1-15";;
  va-a03) A=1; P="vd1:16-39 vd2:1-38 ve1:1-52 ve2:1-5 vq2:38-45 vq3:1-24";;
  va-a04) A=1; P="ve2:6-25 vf1:1-74 vf2:1-16";;
  va-a05) A=1; P="vf2:17-48 vf3:1-46 vg1:1-31 vg2:1-6";;
  va-a06) A=1; P="vg2:7-36 vg3:1-61 vh1:1-24";;
  va-a07) A=1; P="vh1:25-65 vh2:1-39 vh3:1-29";;
  va-a08) A=1; P="vh3:30-56 vi1:1-54 vi2:1-18";;
  va-a09) A=1; P="vi2:19-73 vj1:1-21";;
  va-a10) A=1; P="vj1:22-66 vk1:1-36 vk2:1-19";;
  va-a11) A=1; P="vk2:20-64 vl1:1-45";;
  va-a12) A=1; P="vl1:46-86 vm1:1-57 vm2:1-1";;
  va-a13) A=1; P="vm2:2-42 vn1:1-26 vn2:1-32 vn3:1-8";;
  va-a14) A=1; P="vn3:9-25 vo1:1-65 vo2:1-5";;
  va-a15) A=1; P="vo2:6-49 vo3:1-39";;
  va-a16) A=1; P="vo3:40-52 vp1:1-48 vp2:1-43";;
  va-a17) A=1; P="vp2:44-57 vq1:1-50 vq2:1-37";;
  va-a19) A=1; P="vq3:25-108";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
# images à refaire (bras corrigés), avant le lot
case "$1-$SUB" in
  va-a01) R=tr2; M=tr; E="tj1:2-17 th2:9-19";;
  va-a02) R=li2; M=li; E="bb3:1-15";;
  va-a03) R=li2; M=li; E="bb3:16-30";;
  va-a04) R=tr2; M=tr; E="tj1:18-28 tm1:35-39";;
  va-a05) R=tr2; M=tr; E="tj1:38-54 tl1:1-14";;
  va-a06) R=tr2; M=tr; E="tj1:55-72 tl1:15-28";;
  va-a07) R=li2; M=li; E="bb3:31-45";;
  va-a08) R=tr2; M=tr; E="tl2:3-11 tl2:45-52";;
  va-a13) R=tr2; M=tr; E="tl2:23-31 tm1:40-42 tl1:29-42";;
  va-a16) R=li2; M=li; E="bb3:46-59";;
esac
[ -n "$E" ] && JOB=6 SCRIPT=r2bl/$M.py bash transfer/setup7.sh $R $E
JOB=6 SCRIPT=r2bl/oi.py exec bash transfer/setup7.sh $1 $P
