#!/bin/bash
# lots_bn.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  bn-a01) A=1; P="ra1:1-43 ra2:1-32 rb1:1-30";;
  bn-a02) A=1; P="rb1:31-43 rb2:1-47 rc1:1-43 rc2:1-28 rc3:1-1";;
  bn-a03) A=1; P="rc3:2-41 rd1:1-32 rd2:1-21";;
  bn-a04) A=1; P="rd2:22-51 re1:1-50 re2:1-3";;
  bn-a05) A=1; P="re2:4-62 rf1:1-45 rf2:1-9";;
  bn-a06) A=1; P="rf2:10-39 rg1:1-29";;
  bn-a07) A=1; P="rg1:30-53 rh1:1-34";;
  bn-a08) A=1; P="rh1:35-55 ri1:1-32";;
  bn-a09) A=1; P="ri1:33-35 ri2:1-36 rj1:1-3";;
  bn-a10) A=1; P="rj1:4-56 rj2:1-23";;
  bn-a11) A=1; P="rj2:24-51 rk1:1-20";;
  bn-a12) A=1; P="rk1:21-37 rk2:1-36";;
  bn-a13) A=1; P="rk2:37-48 rl1:1-37 rl2:1-38 rl3:1-2";;
  bn-a14) A=1; P="rl3:3-45 rm1:1-3";;
  bn-a15) A=1; P="rm1:4-51 rm2:1-38";;
  bn-a16) A=1; P="rm2:39-44 rn1:1-48";;
  bn-a17) A=1; P="rn1:49-63 rn2:1-67 rn3:1-3";;
  bn-a19) A=1; P="rn3:4-74";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/bn.py exec bash transfer/setup7.sh $1 $P
