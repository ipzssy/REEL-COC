#!/bin/bash
# Production de nuit : reprend là où elle s'est arrêtée (marqueurs dans r2bl/done/).
cd /tmp/claude-0/s/047975074569/scratchpad; D=r2bl/done; mkdir -p $D
while pgrep -f "r2bl/full3c.sh" >/dev/null; do sleep 30; done
step() { [ -f $D/$1 ] && { echo "SKIP $1"; return 0; }; echo "START $1 $(date +%T)"; shift_name=$1; shift; "$@" && touch $D/$shift_name && echo "DONE $shift_name $(date +%T)"; }
find r2bl/out/anim -name "*.png" -size -2k -delete
step ref2_render bvenv/bin/python runb.py r2bl/anim3.py all 12 || exit 1
step ref2_asm tvenv/bin/python r2bl/assemble.py 100 || exit 1
step tts_ref3 tvenv/bin/python tts/narrate.py ref3/narr/script.json ref3/narr/raw || exit 1
step tts_v3 tvenv/bin/python tts/narrate.py v3/narr/script.json v3/narr/raw || exit 1
step v3_timing tvenv/bin/python r2bl/v3timing.py || exit 1
step ref3_render bvenv/bin/python runb.py r2bl/anim_r3.py all 12 || exit 1
step ref3_asm tvenv/bin/python r2bl/assemble3.py 96 || exit 1
step v3_render bvenv/bin/python runb.py r2bl/anim_v3.py all 12 || exit 1
step v3_asm tvenv/bin/python r2bl/assemble_v3.py || exit 1
echo CHAIN_ALL_DONE
