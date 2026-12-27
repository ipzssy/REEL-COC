#!/bin/bash
# lots_mg.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  mg-a01) A=1; P="ra1:1-21";;
  mg-a02) A=1; P="ra1:22-47 ra2:1-66";;
  mg-a03) A=1; P="ra2:67-67 rb1:1-93 rc1:1-7";;
  mg-a04) A=1; P="rc1:8-46 rc2:1-49 rd1:1-45";;
  mg-a05) A=1; P="rd1:46-77 re1:1-38 re2:1-36";;
  mg-a06) A=1; P="re2:37-43 rf1:1-54 rf2:1-57 rg1:1-34 rg2:1-13";;
  mg-a07) A=1; P="rg2:14-55 rh1:1-38 rh2:1-40";;
  mg-a08) A=1; P="rh2:41-45 ri1:1-46 ri2:1-37 ri3:1-44";;
  mg-a09) A=1; P="ri3:45-54 rj1:1-69 rk1:1-28";;
  mg-a10) A=1; P="rk1:29-68 rl1:1-43 rl2:1-36";;
  mg-a11) A=1; P="rl2:37-76 rm1:1-53 rn1:1-33";;
  mg-a12) A=1; P="rn1:34-54 rn2:1-40 rn3:1-18";;
  mg-a13) A=1; P="rn3:19-45 ro1:1-70";;
  mg-a14) A=1; P="ro1:71-79 ro2:1-87 rp1:1-25";;
  mg-a15) A=1; P="rp1:26-60 rp2:1-15";;
  mg-a16) A=1; P="rp2:16-61 rq1:1-59";;
  mg-a17) A=1; P="rq1:60-66 rr1:1-44 rr2:1-61";;
  mg-a19) A=1; P="rr2:62-122";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/mg.py exec bash transfer/setup7.sh $1 $P
