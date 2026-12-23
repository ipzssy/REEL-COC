#!/bin/bash
# lots_c.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case $1-$SUB in
  ca-a01) A=5; P="za1:1-40 zh1:1-27 zn2:1-70 zt2:1-81";;
  ca-a02) A=5; P="za2:1-26 zh2:1-49 zo1:1-38";;
  ca-a03) A=5; P="za3:1-26 zh3:1-33 zo2:1-27";;
  ca-a04) A=5; P="zb1:1-40 zi1:1-38 zo3:1-36";;
  ca-a05) A=5; P="zb2:1-33 zi2:1-57 zp1:1-59";;
  ca-a06) A=5; P="zb3:1-29 zi3:1-37 zp2:1-71";;
  ca-a07) A=5; P="zc1:1-55 zj1:1-34 zp3:1-33";;
  ca-a08) A=5; P="zc2:1-40 zj2:1-36 zq1:1-79";;
  ca-a09) A=5; P="zc3:1-27 zj3:1-45 zq2:1-41";;
  ca-a10) A=5; P="zd1:1-25 zk1:1-42 zr1:1-37";;
  ca-a11) A=5; P="zd2:1-27 zl1:1-43 zr5:1-26";;
  ca-a12) A=5; P="zd3:1-32 zl2:1-46 zr2:1-35";;
  ca-a13) A=5; P="ze1:1-27 zm1:1-44 zr3:1-45";;
  ca-a14) A=5; P="ze2:1-33 zm2:1-41 zr4:1-42";;
  ca-a15) A=5; P="zf1:1-45 zm3:1-32 zs0:1-42";;
  ca-a16) A=5; P="zf2:1-34 zm4:1-40 zs1:1-40";;
  ca-a17) A=5; P="zg1:1-30 zm5:1-41 zs2:1-43";;
  ca-a18) A=5; P="zg2:1-26 zm6:1-40 zs3:1-44";;
  ca-a19) A=5; P="zg3:1-66 zn1:1-43 zt1:1-45";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/c.py exec bash transfer/setup7.sh $1 $P
