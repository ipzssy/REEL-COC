#!/bin/bash
# lots_e.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case $1-$SUB in
  ea-a01) A=5; P="eq3:1-72 ep1:1-48 ed2:1-46 el2:1-44 em2:1-42 ej2:1-40 eb1:1-38 eg4:1-36 eg2:1-34";;
  ea-a02) A=5; P="eg5:1-58 eo1:1-54 ek1:1-46 ej1:1-46 eb2:1-44 ee2:1-40 eg3:1-40 en3:1-38";;
  ea-a03) A=5; P="eo2:1-58 eh2:1-52 en1:1-48 ei1:1-46 em3:1-44 en2:1-40 ek2:1-40 ef1:1-38";;
  ea-a04) A=5; P="ei2:1-58 eh1:1-52 eg1:1-48 ep2:1-46 eq2:1-44 ec1:1-40 ea2:1-40 em1:1-38";;
  ea-a05) A=5; P="eq1:1-58 el1:1-52 ed1:1-48 ee1:1-44 ea1:1-44 ec2:1-42 ej3:1-40 ea3:1-36 ef2:1-34";;
  eb-a01) A=5; P="eg5:1-58 eo1:1-54 ei1:1-46 ej1:1-46 eq2:1-44 ea2:1-40 ec1:1-40 eg3:1-40";;
  eb-a02) A=5; P="eq1:1-58 eh2:1-52 eg1:1-48 ek1:1-46 em3:1-44 ee2:1-40 ej2:1-40 em1:1-38 ea3:1-36";;
  eb-a03) A=5; P="ei2:1-58 eh1:1-52 en1:1-48 ep2:1-46 eb2:1-44 ej3:1-40 ek2:1-40 en3:1-38 ef2:1-34";;
  eb-a04) A=5; P="eo2:1-58 el1:1-52 ed1:1-48 ee1:1-44 ea1:1-44 ec2:1-42 en2:1-40 ef1:1-38 eg2:1-34";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/ep.py exec bash transfer/setup7.sh $1 $P
