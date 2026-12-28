#!/bin/bash
# lots_nt.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  nt-a01) A=1; P="ea1:1-8";;
  nt-a02) A=1; P="ea1:9-38 ea2:1-28";;
  nt-a03) A=1; P="ea2:29-31 eb1:1-50 eb2:1-39";;
  nt-a04) A=1; P="eb2:40-40 ec1:1-48 ec2:1-49";;
  nt-a05) A=1; P="ec2:50-51 ed1:1-80 ed2:1-16";;
  nt-a06) A=1; P="ed2:17-34 ee1:1-72 ef1:1-21";;
  nt-a07) A=1; P="ef1:22-46 ef2:1-29 ef3:1-31 ef4:1-4";;
  nt-a08) A=1; P="ef4:5-47 eg1:1-31";;
  nt-a09) A=1; P="eg1:32-60 eh1:1-46";;
  nt-a10) A=1; P="eh1:47-96 ei1:1-42 ej1:1-4";;
  nt-a11) A=1; P="ej1:5-73 ej2:1-51 ek1:1-1";;
  nt-a12) A=1; P="ek1:2-86 ek2:1-37 ek3:1-10";;
  nt-a13) A=1; P="ek3:11-33 el1:1-45 em1:1-47 en1:1-7";;
  nt-a14) A=1; P="en1:8-80 eo1:1-83 ep1:1-25";;
  nt-a15) A=1; P="ep1:26-50 ep2:1-26 ep3:1-43 eq1:1-32";;
  nt-a16) A=1; P="eq1:33-68 er1:1-29";;
  nt-a17) A=1; P="er1:30-69";;
  nt-a19) A=1; P="er1:70-148";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/nt.py exec bash transfer/setup7.sh $1 $P
