#!/bin/bash
# lots_c.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case $1-$SUB in
  ca-a01) A=5; P="za1:1-40 zh1:1-27 zn2:1-70 zt2:1-81";;
  ca-a02) A=5; P="za2:1-26 zh2:1-49 zo1:1-38";;
  ca-a03) A=5; P="za3:1-26 zh3:1-33 zo2:1-27";;
  ca-a04) A=5; P="zb1:1-40 zi1:1-38 zo3:1-36";;
  ca-a05) A=5; P="zb2:1-33 zi2:1-57 zp1:1-59";;
  ca-a06) A=5; P="zb3:1-29 zi3:1-37 zp2:1-71";;
  ca-a07) A=5; P="zc1:1-55 zj1:1-34 zp3:1-33";;
  ca-a08) A=5; P="zc2:1-40 zj2:1-36 zq1:1-79";;
  ca-a09) A=5; P="zc3:1-27 zj3:1-45 zq2:1-41";;
  ca-a10) A=5; P="zd1:1-25 zk1:1-42 zr1:1-37";;
  ca-a11) A=5; P="zd2:1-27 zl1:1-43 zr5:1-26";;
  ca-a12) A=5; P="zd3:1-32 zl2:1-46 zr2:1-35";;
  ca-a13) A=5; P="ze1:1-27 zm1:1-44 zr3:1-45";;
  ca-a14) A=5; P="ze2:1-33 zm2:1-41 zr4:1-42";;
  ca-a15) A=5; P="zf1:1-45 zm3:1-32 zs0:1-42";;
  ca-a16) A=5; P="zf2:1-34 zm4:1-40 zs1:1-40";;
  ca-a17) A=5; P="zg1:1-30 zm5:1-41 zs2:1-43";;
  ca-a18) A=5; P="zg2:1-26 zm6:1-40 zs3:1-44";;
  ca-a19) A=5; P="zg3:1-66 zn1:1-43 zt1:1-45";;
  cb-a01) A=1; P="za1:1-40 za2:1-26 za3:1-26 zb1:1-32";;
  cb-a02) A=1; P="zb1:33-40 zb2:1-33 zb3:1-29 zc1:1-54";;
  cb-a03) A=1; P="zc1:55-55 zc2:1-40 zc3:1-27 zd1:1-25 zd2:1-27 zd3:1-5";;
  cb-a04) A=1; P="zd3:6-32 ze1:1-27 ze2:1-33 zf1:1-37";;
  cb-a05) A=1; P="zf1:38-45 zf2:1-34 zg1:1-30 zg2:1-26 zg3:1-26";;
  cb-a06) A=1; P="zg3:27-66 zh1:1-27 zh2:1-49 zh3:1-9";;
  cb-a07) A=1; P="zh3:10-33 zi1:1-38 zi2:1-57 zi3:1-5";;
  cb-a08) A=1; P="zi3:6-37 zj1:1-34 zj2:1-36 zj3:1-22";;
  cb-a09) A=1; P="zj3:23-45 zk1:1-42 zl1:1-43 zl2:1-17";;
  cb-a10) A=1; P="zl2:18-46 zm1:1-44 zm2:1-41 zm3:1-10";;
  cb-a11) A=1; P="zm3:11-32 zm4:1-40 zm5:1-41 zm6:1-22";;
  cb-a12) A=1; P="zm6:23-40 zn1:1-43 zn2:1-63";;
  cb-a13) A=1; P="zn2:64-70 zo1:1-38 zo2:1-27 zo3:1-36 zp1:1-16";;
  cb-a14) A=1; P="zp1:17-59 zp2:1-71 zp3:1-11";;
  cb-b01) A=1; P="zp3:12-33 zq1:1-38";;
  cb-b02) A=1; P="zq1:39-79 zq2:1-19";;
  cb-b03) A=1; P="zq2:20-41 zr1:1-37 zr5:1-1";;
  cb-b04) A=1; P="zr5:2-26 zr2:1-35";;
  cb-b05) A=1; P="zr3:1-45 zr4:1-15";;
  cb-b06) A=1; P="zr4:16-38";;
  cb-b07) A=1; P="zr4:39-42 zs0:1-19";;
  cb-b08) A=1; P="zs0:20-42";;
  cb-b09) A=1; P="zs1:1-23";;
  cb-b10) A=1; P="zs1:24-40 zs2:1-6";;
  cb-b11) A=1; P="zs2:7-29";;
  cb-b12) A=1; P="zs2:30-43 zs3:1-9";;
  cb-b13) A=1; P="zs3:10-32";;
  cb-b14) A=1; P="zs3:33-44 zt1:1-11";;
  cb-b15) A=1; P="zt1:12-34";;
  cb-b16) A=1; P="zt1:35-45 zt2:1-12";;
  cb-b17) A=1; P="zt2:13-35";;
  cb-b18) A=1; P="zt2:36-58";;
  cb-b19) A=1; P="zt2:59-81";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/c.py exec bash transfer/setup7.sh $1 $P
