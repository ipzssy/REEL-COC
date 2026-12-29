#!/bin/bash
# lots_lb.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  lb-a01) A=1; P="ea1:1-38";;
  lb-a02) A=1; P="ea1:39-39 ea2:1-40 eb1:1-24";;
  lb-a03) A=1; P="eb1:25-37 eb2:1-48 eb3:1-36";;
  lb-a04) A=1; P="eb3:37-57 ec1:1-29 ec2:1-1";;
  lb-a05) A=1; P="ec2:2-48 ed1:1-35 ed2:1-3";;
  lb-a06) A=1; P="ed2:4-26 ed3:1-25 ed4:1-36 ee1:1-6";;
  lb-a07) A=1; P="ee1:7-48 ee2:1-44 ef1:1-4";;
  lb-a08) A=1; P="ef1:5-49";;
  lb-a09) A=1; P="ef1:50-57 eg1:1-45 eg2:1-17";;
  lb-a10) A=1; P="eg2:18-31 eg3:1-36 eh1:1-33";;
  lb-a11) A=1; P="eh1:34-36 eh2:1-35 eh3:1-30 ei1:1-18";;
  lb-a12) A=1; P="ei1:19-59 ei2:1-30 ei3:1-13";;
  lb-a13) A=1; P="ei3:14-42 ej1:1-48";;
  lb-a14) A=1; P="ej1:49-60 ej2:1-40";;
  lb-a15) A=1; P="ej2:41-54 ek1:1-45 ek2:1-23";;
  lb-a16) A=1; P="ek2:24-63";;
  lb-a17) A=1; P="ek2:64-72 el1:1-51 el2:1-33";;
  lb-a19) A=1; P="el2:34-135";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/lb.py exec bash transfer/setup7.sh $1 $P
