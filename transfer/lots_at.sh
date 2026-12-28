#!/bin/bash
# lots_at.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  at-a01) A=1; P="fa1:1-8";;
  at-a02) A=1; P="fa1:9-56 fa2:1-39 fb1:1-11";;
  at-a03) A=1; P="fb1:12-37 fb2:1-49 fc1:1-14";;
  at-a04) A=1; P="fc1:15-69 fc2:1-22";;
  at-a05) A=1; P="fc2:23-57 fd1:1-56 fd2:1-37";;
  at-a06) A=1; P="fd2:38-45 fe1:1-68 ff1:1-33";;
  at-a07) A=1; P="ff1:34-54 ff2:1-47 fg1:1-24";;
  at-a08) A=1; P="fg1:25-61 fh1:1-47 fi1:1-41";;
  at-a09) A=1; P="fi1:42-49 fi2:1-55 fj1:1-36 fj2:1-18";;
  at-a10) A=1; P="fj2:19-66 fk1:1-6";;
  at-a11) A=1; P="fk1:7-46 fk2:1-43";;
  at-a12) A=1; P="fk2:44-54 fl1:1-72 fm1:1-3";;
  at-a13) A=1; P="fm1:4-64 fm2:1-21";;
  at-a14) A=1; P="fm2:22-31 fm3:1-44";;
  at-a15) A=1; P="fm3:45-58 fn1:1-39 fo1:1-35 fo2:1-38 fp1:1-1";;
  at-a16) A=1; P="fp1:2-46 fp2:1-34";;
  at-a17) A=1; P="fp2:35-46 fq1:1-45";;
  at-a19) A=1; P="fq1:46-128";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/at.py exec bash transfer/setup7.sh $1 $P
