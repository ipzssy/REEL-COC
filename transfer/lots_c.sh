#!/bin/bash
# lots_c.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  gl-a01) A=1; P="cb1:4-44 cb2:1-30";;
  gl-a02) A=1; P="cc2:20-42 cc3:1-32 cd1:1-6 cb2:31-31";;
  gl-a03) A=1; P="cc1:1-5 cd1:7-56";;
  gl-a04) A=1; P="cc1:6-45 cc2:1-19 cd1:57-69 cd2:1-38";;
  gl-a05) A=1; P="cd2:39-57 ce1:1-3 ce2:1-30";;
  gl-a06) A=1; P="ce2:31-48 cf1:1-35";;
  gl-a07) A=1; P="cf1:36-44 cf2:1-18 cg1:1-25";;
  gl-a08) A=1; P="ce1:4-42 cg1:26-30 cg2:1-42";;
  gl-a09) A=1; P="ci2:14-41 cg2:43-68 ch1:1-5 ci1:1-6";;
  gl-a10) A=1; P="cf2:19-47 cf3:1-51 ci1:7-54";;
  gl-a11) A=1; P="ci1:55-66 ci2:1-13 cj2:8-8 ck1:1-17";;
  gl-a12) A=1; P="ck1:18-64";;
  gl-a13) A=1; P="ck1:65-66 cl1:1-48";;
  gl-a14) A=1; P="cm1:1-53 cl1:49-54 cl2:1-20 cn2:1-7 co1:1-8";;
  gl-a15) A=1; P="co1:9-48";;
  gl-a16) A=1; P="cp1:1-53 co1:49-65 co2:1-32";;
  gl-a17) A=1; P="cp1:54-72 co2:33-40 cq1:1-39";;
  gl-a19) A=1; P="cq1:87-87 cq2:1-63 cq1:40-86";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
# reprise : si le paquet de cette machine a encore l'ancienne glace (traits en escalier), on arrête son calcul et on efface les images des plans où elle se voit ; les autres sont gardées
W=/tmp/claude-0/s/047975074569/scratchpad/r2bl
if [ -f $W/gl.py ]; then pkill -f transfer/job6.sh; pkill -f transfer/runs.py; sleep 2; grep -q givre55b $W/gl.py || for p in ca1 ca2 cb1 cb2 cb3 cd1 cd2 cf1 cg1 cg2 ch1 ch2 ci1 cj1 cj2 cl1 cl2 cl3 cn1 cn2 co1 co2 cp2 cq1; do rm -rf $W/out/nk2/$p; done; fi
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/gl.py exec bash transfer/setup7.sh $1 $P
