#!/bin/bash
# lots_rd.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  rd-a01) A=1; P="ra1:1-54 ra2:1-37 rb1:1-18";;
  rd-a02) A=1; P="rb1:19-52 rb2:1-40 rc1:1-51";;
  rd-a03) A=1; P="rc1:52-53 rc2:1-28 rd1:1-46 rd2:1-27";;
  rd-a04) A=1; P="rd2:28-33 rd3:1-54 re1:1-42";;
  rd-a05) A=1; P="re1:43-82 re2:1-51 rf1:1-16";;
  rd-a06) A=1; P="rf1:17-52 rf2:1-70 rg1:1-1";;
  rd-a07) A=1; P="rg1:2-68 rh1:1-39";;
  rd-a08) A=1; P="rh1:40-58 rh2:1-48 rh3:1-29";;
  rd-a09) A=1; P="rh3:30-44 ri1:1-60";;
  rd-a10) A=1; P="ri1:61-66 rj1:1-43 rj2:1-45 rk1:1-4";;
  rd-a11) A=1; P="rk1:5-59 rk2:1-32";;
  rd-a12) A=1; P="rk2:33-39 rk3:1-42 rl1:1-47";;
  rd-a13) A=1; P="rl1:48-72 rl2:1-38 rm1:1-37";;
  rd-a14) A=1; P="rm1:38-78 rn1:1-43";;
  rd-a15) A=1; P="rn1:44-60 ro1:1-65";;
  rd-a16) A=1; P="ro1:66-71 rp1:1-30 rp2:1-53 rq1:1-10";;
  rd-a17) A=1; P="rq1:11-50 rq2:1-34 rq3:1-21";;
  rd-a19) A=1; P="rq3:22-117";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/rd.py exec bash transfer/setup7.sh $1 $P
