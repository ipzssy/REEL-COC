#!/bin/bash
# lots_k.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
# d'abord ce qui reste de « La vague » (les tranches déjà poussées sont sautées)
case "$1-$SUB" in
  mr-a08) G="ic3:1-22 ic2:1-29";;
  mr-a14) G="ia1:1-46";;
  mr-a12) G="ic1:1-34";;
  mr-a09) G="ia2:1-45";;
  mr-a15) G="ib1:1-47";;
  mr-a19) G="ib2:11-53 ib2:1-10";;
esac # ia2
[ -n "$G" ] && { JOB=6 SCRIPT=r2bl/vg.py bash transfer/setup7.sh ia $G || exit 1; }
case "$1-$SUB" in
  mr-a01) A=1; P="ea1:1-44 ea2:1-32 eb1:1-35 eb2:1-25 eb3:1-24";;
  mr-a02) A=1; P="eb3:25-29 ec1:1-66 ec2:1-35 ec3:1-33";;
  mr-a03) A=1; P="ec3:34-38 ed1:1-62 ed2:1-47 ed3:1-1";;
  mr-a04) A=1; P="ed3:2-45 ee1:1-60 ef1:1-10";;
  mr-a05) A=1; P="ef1:11-50 ef2:1-32 ef3:1-28 eg1:1-18";;
  mr-a06) A=1; P="eg1:19-40 eg2:1-42 eh1:1-41 eh2:1-15";;
  mr-a07) A=1; P="eh2:16-45 ei1:1-48 ei2:1-39";;
  mr-a08) A=1; P="ei2:40-42 ej1:1-50 ej2:1-54";;
  mr-a09) A=1; P="ej2:55-65 ej3:1-47 ek1:1-26";;
  mr-a10) A=1; P="ek1:27-72 el1:1-63";;
  mr-a11) A=1; P="el1:64-74 el2:1-35 em1:1-49 em2:1-1";;
  mr-a12) A=1; P="em2:2-47 en1:1-62";;
  mr-a13) A=1; P="en1:63-66 en2:1-40 eo1:1-66 eo2:1-1";;
  mr-a14) A=1; P="eo2:2-65 ep1:1-29";;
  mr-a15) A=1; P="ep1:30-32 ep2:1-33 ep3:1-25 ep4:1-31";;
  mr-a16) A=1; P="ep4:32-32 eq1:1-61 eq2:1-48";;
  mr-a17) A=1; P="eq2:49-71 er1:1-57 er2:1-25";;
  mr-a19) A=1; P="er2:26-52 er3:1-80";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/mr.py exec bash transfer/setup7.sh $1 $P
