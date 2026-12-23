#!/bin/bash
# lots_f.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case $1-$SUB in
  fa-n01) A=5; P="f0:1-39";;
  fa-n02) A=5; P="f1:1-43";;
  fa-n03) A=5; P="f2:1-45";;
  fa-n04) A=5; P="f3:1-41";;
  fa-n05) A=5; P="f4:1-45";;
  fa-n06) A=5; P="f5:1-37";;
  fa-n07) A=5; P="f6:1-33";;
  fa-n08) A=5; P="f7:1-35";;
  fa-n09) A=5; P="f8:1-30";;
  fa-n10) A=5; P="f9:1-29";;
  fa-n11) A=5; P="f10:1-55";;
  fa-n12) A=5; P="f11:1-33";;
  fa-n13) A=5; P="f12:1-42";;
  fa-n14) A=5; P="f13:1-34";;
  fa-n15) A=5; P="f14:1-32";;
  fa-n16) A=5; P="f15:1-48";;
  fa-n17) A=5; P="f16:1-35";;
  fa-n18) A=5; P="f17:1-75";;
  fa-n19) A=5; P="f18:1-45";;
  fa-n20) A=5; P="f19:1-33";;
  fa-n21) A=5; P="f20:1-90";;
  fb-n01) A=1; P="f0:1-26";;
  fb-n02) A=1; P="f0:27-39 f3:1-13";;
  fb-n03) A=1; P="f3:14-39";;
  fb-n04) A=1; P="f3:40-41 f4:1-24";;
  fb-n05) A=1; P="f4:25-45 f5:1-6";;
  fb-n06) A=1; P="f5:7-32";;
  fb-n07) A=1; P="f5:33-37 f8:1-21";;
  fb-n08) A=1; P="f8:22-30 f9:1-17";;
  fb-n09) A=1; P="f9:18-29 f11:1-14";;
  fb-n10) A=1; P="f11:15-33 f13:1-8";;
  fb-n11) A=1; P="f13:9-34";;
  fb-n12) A=1; P="f14:1-26";;
  fb-n13) A=1; P="f14:27-32 f15:1-20";;
  fb-n14) A=1; P="f15:21-46";;
  fb-n15) A=1; P="f15:47-48 f16:1-25";;
  fb-n16) A=1; P="f16:26-35 f17:1-16";;
  fb-n17) A=1; P="f17:17-42";;
  fb-n18) A=1; P="f17:43-63 f19:1-5";;
  fb-n19) A=1; P="f19:6-32";;
  fc-n01) A=1; P="f1:1-20";;
  fc-n02) A=1; P="f1:21-41";;
  fc-n03) A=1; P="f1:42-43 f2:1-19";;
  fc-n04) A=1; P="f2:20-39";;
  fc-n05) A=1; P="f2:40-45 f6:1-15";;
  fc-n06) A=1; P="f6:16-33 f7:1-3";;
  fc-n07) A=1; P="f7:4-23";;
  fc-n08) A=1; P="f7:24-35 f10:1-9";;
  fc-n09) A=1; P="f10:10-30";;
  fc-n10) A=1; P="f10:31-50";;
  fc-n11) A=1; P="f10:51-55 f12:1-16";;
  fc-n12) A=1; P="f12:17-37";;
  fc-n13) A=1; P="f12:38-42 f18:1-15";;
  fc-n14) A=1; P="f18:16-36";;
  fc-n15) A=1; P="f18:37-50 f20:1-7";;
  fc-n16) A=1; P="f20:8-27";;
  fc-n17) A=1; P="f20:28-48";;
  fc-n18) A=1; P="f20:49-69";;
  fc-n19) A=1; P="f20:70-90";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/f.py exec bash transfer/setup7.sh $1 $P
