#!/bin/bash
cd /tmp/claude-0/s/047975074569/scratchpad
mkdir -p r2bl/out/r3test
for s in "$@"; do
  rm -rf r2bl/out/anim/$s
  TEST=1 TESTPCT=50 nice -n 15 bvenv/bin/python runb.py r2bl/anim_r3.py $s 12 2>&1 | grep -E "ANIM|Error" 
  f=$(ls r2bl/out/anim/$s/f_*.png 2>/dev/null | tail -1); [ -n "$f" ] && cp "$f" r2bl/out/r3test/$s.png
  rm -rf r2bl/out/anim/$s
done
echo R3TEST_DONE
