#!/bin/bash
# lots_k.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$1-$SUB" in
  mr-a01) A=1; P="ea1:1-44 ea2:1-32 eb1:1-35 eb2:1-25 eb3:1-21";;
  mr-a02) A=1; P="eb3:22-29 ec1:1-66 ec2:1-35 ec3:1-27";;
  mr-a03) A=1; P="ec3:28-38 ed1:1-62 ed2:1-45";;
  mr-a04) A=1; P="ed2:46-47 ed3:1-45 ee1:1-60 ef1:1-5";;
  mr-a05) A=1; P="ef1:6-50 ef2:1-32 ef3:1-28 eg1:1-11";;
  mr-a06) A=1; P="eg1:12-40 eg2:1-42 eh1:1-41 eh2:1-4";;
  mr-a07) A=1; P="eh2:5-45 ei1:1-48 ei2:1-25";;
  mr-a08) A=1; P="ei2:26-42 ej1:1-50 ej2:1-38";;
  mr-a09) A=1; P="ej2:39-65 ej3:1-47 ek1:1-8";;
  mr-a10) A=1; P="ek1:9-72 el1:1-43";;
  mr-a11) A=1; P="el1:44-74 el2:1-35 em1:1-34";;
  mr-a12) A=1; P="em1:35-49 em2:1-47 en1:1-44";;
  mr-a13) A=1; P="en1:45-66 en2:1-40 eo1:1-50";;
  mr-a14) A=1; P="eo1:51-66 eo2:1-65 ep1:1-14";;
  mr-a15) A=1; P="ep1:15-32 ep2:1-33 ep3:1-25 ep4:1-14";;
  mr-a16) A=1; P="ep4:15-32 eq1:1-61 eq2:1-29";;
  mr-a17) A=1; P="eq2:30-71 er1:1-57 er2:1-11";;
  mr-a19) A=1; P="er2:12-52 er3:1-80";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/mr.py exec bash transfer/setup7.sh $1 $P
