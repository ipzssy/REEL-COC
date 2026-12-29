#!/bin/bash
# lots_bz.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  bz-a01) A=1; P="fa1:1-46 fa2:1-40 fa3:1-34 fb1:1-39 fb2:1-14";;
  bz-a02) A=1; P="fb2:15-46 fb3:1-17";;
  bz-a03) A=1; P="fb3:18-49 fb4:1-33 fc1:1-34";;
  bz-a04) A=1; P="fc1:35-54 fc2:1-27 fc3:1-25 fc4:1-7";;
  bz-a05) A=1; P="fc4:8-37 fd1:1-22";;
  bz-a06) A=1; P="fd1:23-43 fd2:1-46 fd3:1-6";;
  bz-a07) A=1; P="fd3:7-28 fe1:1-45 fe2:1-9";;
  bz-a08) A=1; P="fe2:10-34 ff1:1-42 ff2:1-33 fg1:1-22";;
  bz-a09) A=1; P="fg1:23-67 fg2:1-34";;
  bz-a10) A=1; P="fg2:35-45 fh1:1-22";;
  bz-a11) A=1; P="fh1:23-40 fh2:1-41 fi1:1-23";;
  bz-a12) A=1; P="fi1:24-63 fi2:1-22";;
  bz-a13) A=1; P="fi2:23-24 fi3:1-27 fj1:1-19";;
  bz-a14) A=1; P="fj1:20-63 fk1:1-60";;
  bz-a15) A=1; P="fk1:61-62 fk2:1-28 fk3:1-25";;
  bz-a16) A=1; P="fk3:26-29 fl1:1-52 fl2:1-10";;
  bz-a17) A=1; P="fl2:11-44";;
  bz-a19) A=1; P="fl2:45-124";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/bz.py exec bash transfer/setup7.sh $1 $P
