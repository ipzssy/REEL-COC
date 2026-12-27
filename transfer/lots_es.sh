#!/bin/bash
# lots_es.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
# aperçus serrés des histoires suivantes (petites images, déjà faits = sautés), puis coup de main aux machines en retard (tranches déjà poussées = sautées)
ap() { JOB=8 bash transfer/setup7.sh "$@" || echo "FAIL aperçu $1"; }
ai() { JOB=6 SCRIPT=r2bl/$1.py bash transfer/setup7.sh "$@" || echo "FAIL aide $1"; }
case "$1-$SUB" in
  es-a03) ap apw ml/da1 ml/dd2 ml/dh2 ml/dk1 ml/dn1 ml/dr1 bi/ge2 bi/gm1 cf/ha2 cf/hh2 cf/ho1;;
  es-a04) ap apw ml/db1 ml/de2 ml/di1 ml/dk3 ml/do1 ml/ds1 bi/gf2 bi/gn2 cf/hb2 cf/hi1 cf/ho3;;
  es-a05) ap apw ml/da2 ml/de1 ml/dh3 ml/dk2 ml/dn2 ml/dr2 bi/gf1 bi/gn1 cf/hb1 cf/hh3 cf/ho2;;
  es-a06) ap apw cv/xm2 cv/xr3 cr/yp2 pk/zd2 pk/zl1 jt/cq2 jt/cb3 bi/gi1 bi/gq1 cf/he1 cf/hl1 cf/hr2; ai ln sc1:1-34; ai pd ta2:1-38;;
  es-a07) ap apw ml/db2 ml/df1 ml/di2 ml/dk4 ml/do2 ml/ds2 bi/gf3 bi/go1 cf/hb3 cf/hi2 cf/hp1;;
  es-a08) ap apw cv/xf1 cv/xa1 cr/yb1 pk/zo1 pk/zi2 jt/ci2 bi/gb2 bi/gj1 bi/gq2 cf/he2 cf/hl2 cf/hs1; ai ln sb1:1-25; ai pd tb2:1-47;;
  es-a10) ap apw cv/xd1 cr/yo2 cr/yj2 pk/zb1 jt/cp1 jt/cb2 bi/ge1 bi/gl2 cf/ha1 cf/hh1 cf/hn2;;
  es-a11) ap apw cv/xe1 cv/xr1 cr/yg2 cr/yr2 pk/zm1 jt/ch1 jt/ck1 bi/gh2 bi/gp2 cf/hd2 cf/hk2 cf/hr1; ai ln sa2:1-79;;
  es-a12) ap apw cv/xo2 cr/yn2 cr/yq3 pk/zf2 jt/co1 jt/cr2 bi/gc2 bi/gk2 bi/gs1 cf/hg1 cf/hm2;;
  es-a13) ap apw cv/xc2 cr/yf2 cr/ya1 pk/zq2 jt/cg1 jt/cr3 bi/gd1 bi/gl1 bi/gs2 cf/hg2 cf/hn1;;
  es-a14) ap apw cv/xg1 cr/ye2 cr/yo1 pk/zp2 jt/cf1 jt/cc3 bi/gc1 bi/gk1 bi/gr2 cf/hf2 cf/hm1; ai pd tb1:1-45;;
  es-a15) ap apw cv/xn2 cv/xi2 cr/yh1 pk/ze2 pk/zj1 jt/cg2 bi/gb3 bi/gj2 bi/gr1 cf/hf1 cf/hl3 cf/hs2; ai pd ta1:1-66;;
  es-a16) ap apw ml/dc1 ml/df2 ml/di3 ml/dl1 ml/dp1 bi/ga1 bi/gg1 bi/go2 cf/hc1 cf/hj1 cf/hp2;;
  es-a17) ap apw ml/dc2 ml/dg1 ml/dj1 ml/dl2 ml/dq1 bi/ga2 bi/gg2 bi/go3 cf/hc2 cf/hj2 cf/hq1;;
  es-a19) ap apw ml/dd1 ml/dh1 ml/dj2 ml/dm1 ml/dq2 bi/gb1 bi/gh1 bi/gp1 cf/hd1 cf/hk1 cf/hq2;;
esac # apw
case "$1-$SUB" in
  es-a01) A=1; P="ua1:1-71 ua2:1-29 ua3:1-42 ub1:1-31";;
  es-a02) A=1; P="ub1:32-32 ub2:1-44 uc1:1-49 uc2:1-29";;
  es-a03) A=1; P="uc2:30-30 ud1:1-62 ue1:1-39";;
  es-a04) A=1; P="ue1:40-41 ue2:1-51 uf1:1-44";;
  es-a05) A=1; P="uf1:45-60 uf2:1-49 ug1:1-42";;
  es-a06) A=1; P="ug1:43-64 ug2:1-45 uh1:1-41";;
  es-a07) A=1; P="uh1:42-77 uh2:1-34 uh3:1-37";;
  es-a08) A=1; P="uh3:38-56 ui1:1-42 uj1:1-31";;
  es-a09) A=1; P="uj1:32-84 uj2:1-24";;
  es-a10) A=1; P="uj2:25-35 uj3:1-43 uk1:1-43";;
  es-a11) A=1; P="uk1:44-93 ul1:1-38";;
  es-a12) A=1; P="ul1:39-60 um1:1-51 un1:1-46";;
  es-a13) A=1; P="un1:47-57 un2:1-56 uo1:1-57";;
  es-a14) A=1; P="uo1:58-83 uo2:1-51 up1:1-6";;
  es-a15) A=1; P="up1:7-53 up2:1-35 up3:1-2";;
  es-a16) A=1; P="up3:3-27 uq1:1-42 uq2:1-28";;
  es-a17) A=1; P="uq2:29-65 ur1:1-53 ur2:1-5";;
  es-a19) A=1; P="ur2:6-129";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/es.py exec bash transfer/setup7.sh $1 $P
