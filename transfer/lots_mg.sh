#!/bin/bash
# lots_mg.sh <lot> : liste fixe d'images de chaque machine (SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
# aperçus serrés des six histoires suivantes (petites images, déjà faits = sautés)
ap() { JOB=7 SCRIPT=r2bl/$1.py bash transfer/setup7.sh $2 "${@:3}" || echo "FAIL aperçu $2"; }
case "$1-$SUB" in
  mg-a01) ap cv cvv xa1 xi2; ap cr crv ya1 yj2 yr2; ap pk pkv zj1; ap jt jtv cb2 ck1; ap ml mlv da2 dj1 ds2; ap bi biv gi1 gr2;;
  mg-a02) ap cv cvv xa2 xj1; ap cr crv ya2 yk1; ap pk pkv za1 zk1; ap jt jtv cb3 ck2; ap ml mlv db1 dj2; ap bi biv ga1 gj1 gs1;;
  mg-a03) ap cv cvv xa3 xj2; ap cr crv yb1 yk2; ap pk pkv za2 zk2; ap jt jtv cc1 ck3; ap ml mlv db2 dk1; ap bi biv ga2 gj2 gs2;;
  mg-a04) ap cv cvv xb1 xk1; ap cr crv yc1 yl1; ap pk pkv zb1 zl1; ap jt jtv cc2 cl1; ap ml mlv dc1 dk2; ap bi biv gb1 gk1;;
  mg-a05) ap cv cvv xb2 xk2; ap cr crv yc2 yl2; ap pk pkv zb2 zl2; ap jt jtv cc3 cl2; ap ml mlv dc2 dk3; ap bi biv gb2 gk2;;
  mg-a06) ap cv cvv xc1 xl1; ap cr crv yd1 ym1; ap pk pkv zc1 zm1; ap jt jtv cd1 cm1; ap ml mlv dd1 dk4; ap bi biv gb3 gl1;;
  mg-a07) ap cv cvv xc2 xl2; ap cr crv yd2 ym2; ap pk pkv zc2 zn1; ap jt jtv cd2 cn1; ap ml mlv dd2 dl1; ap bi biv gc1 gl2;;
  mg-a08) ap cv cvv xd1 xm1; ap cr crv ye1 yn1; ap pk pkv zd1 zn2; ap jt jtv ce1 cn2; ap ml mlv de1 dm1; ap bi biv gc2 gm1;;
  mg-a09) ap cv cvv xe1 xm2; ap cr crv ye2 yn2; ap pk pkv zd2 zo1; ap jt jtv cf1 co1; ap ml mlv de2 dn1; ap bi biv gd1 gn1;;
  mg-a10) ap cv cvv xe2 xn1; ap cr crv yf1 yo1; ap pk pkv ze1 zp1; ap jt jtv cf2 co2; ap ml mlv df1 dn2; ap bi biv ge1 gn2;;
  mg-a11) ap cv cvv xf1 xn2; ap cr crv yf2 yo2; ap pk pkv ze2 zp2; ap jt jtv cg1 cp1; ap ml mlv df2 do1; ap bi biv ge2 go1;;
  mg-a12) ap cv cvv xf2 xo1; ap cr crv yg1 yp1; ap pk pkv zf1 zq1; ap jt jtv cg2 cq1; ap ml mlv dg1 do2; ap bi biv gf1 go2;;
  mg-a13) ap cv cvv xg1 xo2; ap cr crv yg2 yp2; ap pk pkv zf2 zq2; ap jt jtv ch1 cq2; ap ml mlv dh1 dp1; ap bi biv gf2 go3;;
  mg-a14) ap cv cvv xg2 xp1; ap cr crv yh1 yp3; ap pk pkv zg1 zr1; ap jt jtv ch2 cq3; ap ml mlv dh2 dq1; ap bi biv gf3 gp1;;
  mg-a15) ap cv cvv xg3 xp2; ap cr crv yh2 yq1; ap pk pkv zh1 zr2; ap jt jtv ci1 cr1; ap ml mlv dh3 dq2; ap bi biv gg1 gp2;;
  mg-a16) ap cv cvv xh1 xq1; ap cr crv yi1 yq2; ap pk pkv zh2; ap jt jtv ca1 ci2 cr2; ap ml mlv di1 dr1; ap bi biv gg2 gq1;;
  mg-a17) ap cv cvv xh2 xr1; ap cr crv yi2 yq3; ap pk pkv zi1; ap jt jtv ca2 cj1 cr3; ap ml mlv di2 dr2; ap bi biv gh1 gq2;;
  mg-a19) ap cv cvv xi1 xr2; ap cr crv yj1 yr1; ap pk pkv zi2; ap jt jtv cb1 cj2; ap ml mlv da1 di3 ds1; ap bi biv gh2 gr1;;
esac # dn2
case "$1-$SUB" in
  mg-a01) A=1; P="ra1:1-21";;
  mg-a02) A=1; P="ra1:22-47 ra2:1-66";;
  mg-a03) A=1; P="ra2:67-67 rb1:1-93 rc1:1-7";;
  mg-a04) A=1; P="rc1:8-46 rc2:1-49 rd1:1-45";;
  mg-a05) A=1; P="rd1:46-77 re1:1-38 re2:1-36";;
  mg-a06) A=1; P="re2:37-43 rf1:1-54 rf2:1-57 rg1:1-34 rg2:1-13";;
  mg-a07) A=1; P="rg2:14-55 rh1:1-38 rh2:1-40";;
  mg-a08) A=1; P="rh2:41-45 ri1:1-46 ri2:1-37 ri3:1-44";;
  mg-a09) A=1; P="ri3:45-54 rj1:1-69 rk1:1-28";;
  mg-a10) A=1; P="rk1:29-68 rl1:1-43 rl2:1-36";;
  mg-a11) A=1; P="rl2:37-76 rm1:1-53 rn1:1-33";;
  mg-a12) A=1; P="rn1:34-54 rn2:1-40 rn3:1-18";;
  mg-a13) A=1; P="rn3:19-45 ro1:1-70";;
  mg-a14) A=1; P="ro1:71-79 ro2:1-87 rp1:1-25";;
  mg-a15) A=1; P="rp1:26-60 rp2:1-15";;
  mg-a16) A=1; P="rp2:16-61 rq1:1-59";;
  mg-a17) A=1; P="rq1:60-66 rr1:1-44 rr2:1-61";;
  mg-a19) A=1; P="rr2:62-122";;
  *) echo "rien pour $1-$SUB"; exit 1;;
esac
[ $A -gt 1 ] && export APER=$A
JOB=6 SCRIPT=r2bl/mg.py exec bash transfer/setup7.sh $1 $P
