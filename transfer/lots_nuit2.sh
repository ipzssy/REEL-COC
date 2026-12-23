#!/bin/bash
# lots_nuit2.sh <j1|i1|h1> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case $1-$SUB in
  j1-z01) SC=j; P="j10:1-26 j14:22-42 j11:18-35 j4:1-16 j31:1-14";;
  j1-z02) SC=j; P="j18:1-26 j17:1-21 j19:1-18 j6:1-16 j36:1-14";;
  j1-z03) SC=j; P="j20:26-51 j21:1-21 j19:19-36 j6:17-32 j36:15-28";;
  j1-z04) SC=j; P="j5:1-25 j44:22-43 j35:1-18 j13:1-16 j38:1-14";;
  j1-z05) SC=j; P="j9:25-49 j2:1-21 j37:1-21 j7:14-27 j7:1-13";;
  j1-z06) SC=j; P="j20:1-25 j2:22-42 j37:22-42 j8:1-14 j25:1-13";;
  j1-z07) SC=j; P="j34:49-73 j14:1-21 j41:21-41 j8:15-28 j32:1-13";;
  j1-z08) SC=j; P="j9:1-24 j43:46-68 j4:17-33 j26:1-17";;
  j1-z09) SC=j; P="j15:24-47 j46:1-23 j11:1-17 j29:1-17";;
  j1-z10) SC=j; P="j33:1-24 j46:24-46 j13:17-33 j29:18-34";;
  j1-z11) SC=j; P="j34:1-24 j46:47-69 j22:1-17 j0:16-31 j30:1-14";;
  j1-z12) SC=j; P="j34:25-48 j21:22-43 j42:1-21 j23:1-14";;
  j1-z13) SC=j; P="j39:24-47 j28:1-22 j44:1-21 j25:14-27";;
  j1-z14) SC=j; P="j40:1-24 j42:22-43 j3:1-20 j0:1-15";;
  j1-z15) SC=j; P="j40:25-48 j43:1-22 j16:1-20 j23:15-29";;
  j1-z16) SC=j; P="j1:1-23 j28:23-45 j24:1-20 j27:1-15";;
  j1-x03) SC=j; P="j12:1-23 j39:1-23 j41:1-20 j38:15-29";;
  j1-y01) SC=j; P="j15:1-23 j43:23-45 j45:1-19 j27:16-31";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
SCRIPT=r2bl/$SC.py exec bash transfer/setup6.sh $1 $P
