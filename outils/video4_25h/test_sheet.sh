#!/bin/bash
# Rend une image de test (milieu de plan, 50 %) pour chaque plan de la vidéo 4, puis une planche contact.
SP=/tmp/claude-0/s/047975074569/scratchpad; R=${REPO_DIR:-/home/user/REEL-COC}
cp $R/outils/video4_25h/{v4kit.py,v4cuts.py,anim_v4.py} $SP/r2bl/; mkdir -p $SP/v4/narr; cp $R/outils/video4_25h/script.json $SP/v4/narr/
[ -f $R/outils/video4_25h/timing.json ] && cp $R/outils/video4_25h/timing.json $SP/v4/
cd $SP; LIST=${1:-all}; mkdir -p $R/transfer/v4test
[ "$LIST" = all ] && LIST=$(seq -s, -f "w%g" 0 44)
for s in ${LIST//,/ }; do
  rm -rf r2bl/out/anim/v4_$s
  TEST=1 TESTPCT=50 bvenv/bin/python runb.py r2bl/anim_v4.py $s 12 > /tmp/t4.log 2>&1 || { echo "FAIL $s"; tail -5 /tmp/t4.log; }
  f=$(ls r2bl/out/anim/v4_$s/*.png 2>/dev/null | tail -1); [ -n "$f" ] && cp $f $R/transfer/v4test/$s.png; rm -rf r2bl/out/anim/v4_$s
done
echo TEST_DONE
