#!/bin/bash
# usage: XKEY=... job.sh <anim_script> <subdir> <regex des dossiers à envoyer> <scene1,scene2,...>
SP=/tmp/claude-0/s/047975074569/scratchpad; REPO=${REPO_DIR:-/home/user/REEL-COC}
SCRIPT=$1; SUB=$2; RX=$3; LIST=$4
cd $SP; find r2bl/out/anim -name "*.png" -size -2k -delete 2>/dev/null
mkdir -p $REPO/transfer/$SUB $SP/xfer
for sc in ${LIST//,/ }; do
  [ -f $REPO/transfer/$SUB/.done_$sc ] && continue
  (cd $REPO; git pull -q --rebase origin claude/intelligent-maxwell-d0arqd) >/dev/null 2>&1
  ls $REPO/transfer/${SUB%?}*/.done_$sc >/dev/null 2>&1 && { echo "SKIP $sc (fait ailleurs)"; continue; }
  echo "RENDER $sc $(date +%T)"
  bvenv/bin/python runb.py r2bl/$SCRIPT $sc 12 > $SP/xfer/last.log 2>&1 || { echo "FAIL $sc"; tail -20 $SP/xfer/last.log; exit 1; }
  for d in r2bl/out/anim/*/; do
    n=$(basename $d); [[ $n =~ $RX ]] || continue
    [ -f $REPO/transfer/$SUB/$n.mkv.enc ] && continue
    ffmpeg -loglevel error -y -framerate 30 -i $d/f_%04d.png -c:v libx264 -preset slow -crf 8 -pix_fmt yuv444p $SP/xfer/$n.mkv || exit 1
    ls $d | wc -l > $REPO/transfer/$SUB/$n.count
    openssl enc -aes-256-cbc -pbkdf2 -salt -in $SP/xfer/$n.mkv -out $REPO/transfer/$SUB/$n.mkv.enc -pass env:XKEY || exit 1
    rm -f $SP/xfer/$n.mkv
  done
  touch $REPO/transfer/$SUB/.done_$sc
  cd $REPO; git add transfer/$SUB
  git commit -qm "Transfert rendu $SUB $sc

Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
Claude-Session: https://claude.ai/code/session_01WayH7uriN6F4nWoN8PoYWD"
  for t in 1 2 3 4 5 6; do git pull -q --rebase origin claude/intelligent-maxwell-d0arqd && git push -q origin HEAD:claude/intelligent-maxwell-d0arqd && break; sleep $((t*10)); done
  cd $SP
done
echo JOB_ALL_DONE
