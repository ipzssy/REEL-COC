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
  ec-a01) A=1; P="ea2:1-31 ea3:1-34";;
  ec-a02) A=1; P="ea3:35-42 eb1:1-24 eb2:1-28 ec1:1-5";;
  ec-a03) A=1; P="ec1:6-26 ed2:1-45";;
  ec-a04) A=1; P="ed2:46-54 ee2:1-35 eg1:1-21";;
  ec-a05) A=1; P="eg1:22-47 eg2:1-32 eg3:1-8";;
  ec-a06) A=1; P="eg3:9-39 eg4:1-34";;
  ec-a07) A=1; P="eg4:35-35 eg5:1-54 eh1:1-11";;
  ec-a08) A=1; P="eh1:12-34 eh2:1-42";;
  ec-a09) A=1; P="eh2:43-51 ei1:1-35 ei2:1-22";;
  ec-a10) A=1; P="ei2:23-87";;
  ec-a11) A=1; P="ei2:88-95 ek1:1-45 ek2:1-13";;
  ec-a12) A=1; P="ek2:14-42 el2:1-36";;
  ec-a13) A=1; P="el2:37-42 em1:1-32 em2:1-28";;
  ec-a14) A=1; P="em2:29-35 em3:1-37 en1:1-21";;
  ec-a15) A=1; P="en1:22-32 eo1:1-55";;
  ec-a16) A=1; P="eo1:56-56 ep1:1-53 ep2:1-11";;
  ec-a17) A=1; P="ep2:12-54 eq1:1-23";;
  ec-a18) A=1; P="eq1:24-51 eq2:1-25 eq3:1-12";;
  ec-a19) A=1; P="eq3:13-78";;
  ed-a01) A=1; P="ea1:1-40 ec2:1-15";;
  ed-a02) A=1; P="ec2:16-35 ed1:1-36";;
  ed-a03) A=1; P="ed1:37-63 ee1:1-28";;
  ed-a04) A=1; P="ee1:29-65 ef1:1-19";;
  ed-a05) A=1; P="ef1:20-30 ef2:1-34 ej1:1-11";;
  ed-a06) A=1; P="ej1:12-31 ej3:1-24 el1:1-11";;
  ed-a07) A=1; P="el1:12-67";;
  ed-a08) A=1; P="el1:68-73 en2:1-30 en3:1-19";;
  ed-a09) A=1; P="en3:20-44 eo2:1-31";;
  ed-a10) A=1; P="eo2:32-87";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/ep.py exec bash transfer/setup7.sh $1 $P
