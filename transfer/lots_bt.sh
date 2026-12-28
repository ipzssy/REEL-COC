#!/bin/bash
# lots_bt.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  bt-a01) A=1; P="ra1:1-65 ra2:1-36";;
  bt-a02) A=1; P="ra2:37-39 rb1:1-89 rc1:1-25";;
  bt-a03) A=1; P="rc1:26-56 rc2:1-67 rc3:1-12";;
  bt-a04) A=1; P="rc3:13-53 rd1:1-54";;
  bt-a05) A=1; P="rd1:55-57 re1:1-78 rf1:1-32 rf2:1-1";;
  bt-a06) A=1; P="rf2:2-78 rg1:1-55 rh1:1-4";;
  bt-a07) A=1; P="rh1:5-53";;
  bt-a08) A=1; P="rh1:54-66 rh2:1-25 rh3:1-26 rh4:1-40 ri1:1-10";;
  bt-a09) A=1; P="ri1:11-87 rj1:1-18";;
  bt-a10) A=1; P="rj1:19-85 rk1:1-63";;
  bt-a11) A=1; P="rk1:64-91 rk2:1-46";;
  bt-a12) A=1; P="rk2:47-51 rl1:1-64 rl2:1-1";;
  bt-a13) A=1; P="rl2:2-57 rm1:1-33";;
  bt-a14) A=1; P="rm1:34-62 rn1:1-9";;
  bt-a15) A=1; P="rn1:10-61 ro1:1-50";;
  bt-a16) A=1; P="ro1:51-63 rp1:1-56 rp2:1-25";;
  bt-a17) A=1; P="rp2:26-81 rq1:1-70";;
  bt-a19) A=1; P="rq1:71-90 rr1:1-110";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/bt.py exec bash transfer/setup7.sh $1 $P
