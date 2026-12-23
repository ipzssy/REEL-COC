#!/bin/bash
# lots_a.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case $1-$SUB in
  aa-a01) A=5; P="xa1:1-39 xe3:1-38 xi2:1-38";;
  aa-a02) A=5; P="xa2:1-43 xe4:1-43 xi3:1-50";;
  aa-a03) A=5; P="xa3:1-45 xe5:1-44 xi4:1-31";;
  aa-a04) A=5; P="xa4:1-41 xe6:1-46 xi5:1-71";;
  aa-a05) A=5; P="xa5:1-46 xe7:1-41 xi6:1-34";;
  aa-a06) A=5; P="xa6:1-36 xe8:1-33 xj1:1-64";;
  aa-a07) A=5; P="xa7:1-34 xe9:1-33 xj2:1-38";;
  aa-a08) A=5; P="xa8:1-36 xe10:1-34 xj3:1-75";;
  aa-a09) A=5; P="xa9:1-31 xe11:1-33 xj4:1-44";;
  aa-a10) A=5; P="xa10:1-29 xe12:1-29 xj5:1-51";;
  aa-a11) A=5; P="xa11:1-55 xe13:1-36 xj6:1-59";;
  aa-a12) A=5; P="xa12:1-35 xe14:1-40 xj7:1-39";;
  aa-a13) A=5; P="xa13:1-32 xf1:1-41 xj8:1-115";;
  aa-a14) A=5; P="xb1:1-31 xf5:1-60";;
  aa-a15) A=5; P="xb2:1-33 xf2:1-37";;
  aa-a16) A=5; P="xb3:1-48 xf3:1-28";;
  aa-a17) A=5; P="xb4:1-29 xf4:1-30";;
  aa-a18) A=5; P="xb5:1-37 xg1:1-52";;
  aa-a19) A=5; P="xb6:1-28 xg2:1-87";;
  aa-a20) A=5; P="xb7:1-42 xg3:1-30";;
  aa-a21) A=5; P="xb8:1-38 xg4:1-51";;
  aa-a22) A=5; P="xb9:1-46 xg5:1-41";;
  aa-a23) A=5; P="xb10:1-34 xg6:1-35";;
  aa-a24) A=5; P="xb11:1-27 xh1:1-30";;
  aa-a25) A=5; P="xb12:1-43 xh2:1-45";;
  aa-a26) A=5; P="xd1:1-43 xh3:1-38";;
  aa-a27) A=5; P="xd2:1-43 xh4:1-63";;
  aa-a28) A=5; P="xd3:1-32 xh5:1-39";;
  aa-a29) A=5; P="xd4:1-42 xh6:1-44";;
  aa-a30) A=5; P="xd5:1-44 xh7:1-39";;
  aa-a31) A=5; P="xd6:1-42 xh8:1-33";;
  aa-a32) A=5; P="xd7:1-37 xh9:1-33";;
  aa-a33) A=5; P="xd8:1-60 xh10:1-33";;
  aa-a34) A=5; P="xd9:1-29 xh11:1-47";;
  aa-a35) A=5; P="xe1:1-27 xh12:1-39";;
  aa-a36) A=5; P="xe2:1-39 xi1:1-45";;
  aa2-a01) A=5; P="xb7:1-42 xg5:1-41";;
  aa2-a02) A=5; P="xb8:1-38 xg6:1-35";;
  aa2-a03) A=5; P="xb9:1-46 xh1:1-30";;
  aa2-a04) A=5; P="xb10:1-34 xh2:1-45";;
  aa2-a05) A=5; P="xb11:1-27 xh3:1-38";;
  aa2-a06) A=5; P="xb12:1-43 xh4:1-63";;
  aa2-a07) A=5; P="xd1:1-43 xh5:1-39";;
  aa2-a08) A=5; P="xd2:1-43 xh6:1-44";;
  aa2-a09) A=5; P="xd3:1-32 xh7:1-39";;
  aa2-a10) A=5; P="xd4:1-42 xh8:1-33";;
  aa2-a11) A=5; P="xd5:1-44 xh9:1-33";;
  aa2-a12) A=5; P="xd6:1-42 xh10:1-33";;
  aa2-a13) A=5; P="xd7:1-37 xh11:1-47";;
  aa2-a14) A=5; P="xd8:1-60 xh12:1-39";;
  aa2-a15) A=5; P="xd9:1-29 xi1:1-45";;
  aa2-a16) A=5; P="xe1:1-27";;
  aa2-a17) A=5; P="xe2:1-39";;
  aa2-a18) A=5; P="xg3:1-30";;
  aa2-a19) A=5; P="xg4:1-51";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/a.py exec bash transfer/setup7.sh $1 $P
