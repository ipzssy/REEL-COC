#!/bin/bash
# usage: REPO_DIR=... [APER=5] job6.sh <version> <plan:debut-fin> ...   (trois calculs en parallèle par tranche, résultat chiffré ; APER=n : aperçu, une image sur n en petit)
SP=/tmp/claude-0/s/047975074569/scratchpad; REPO=${REPO_DIR:-/home/user/REEL-COC}; V=$1; shift; BR=claude/intelligent-maxwell-d0arqd; Q=${APER:-1}; SA=24; [ $Q -gt 1 ] && SA=6
cd $SP; mkdir -p xfer $REPO/transfer/$V
for it in "$@"; do
  sc=${it%%:*}; fr=${it##*:}; a=${fr%%-*}; b=${fr##*-}; id=${sc}_$fr; out=$REPO/transfer/$V/$id.mkv.enc; [ -f $out ] && continue
  rm -rf r2bl/out/nk2/$sc; echo "RENDER $id $(date +%T)"; w=$(( (b - a) / Q + 1 )); p=$(( (w + 2) / 3 )); i=0
  while [ $i -lt $w ]; do d=$((a + i * Q)); e=$((a + (i + p) * Q - 1)); [ $e -gt $b ] && e=$b; FR=$d-$e bvenv/bin/python runb.py ${SCRIPT:-r2bl/f.py} $sc $SA > xfer/lg_$i.log 2>&1 & i=$((i + p)); done; wait
  # une image absente ou vide (calcul tué) est refaite, un seul calcul à la fois, trois essais au plus
  for es in 1 2 3; do
    R=(); s=""; l=""; for j in $(seq 0 $((w - 1))); do k=$((a + j * Q)); g=r2bl/out/nk2/$sc/f_$(printf %04d $k).png; if [ ! -s $g ]; then rm -f $g; [ -z "$s" ] && s=$k; l=$k; elif [ -n "$s" ]; then R+=($s-$l); s=""; fi; done; [ -n "$s" ] && R+=($s-$l)
    [ ${#R[@]} -eq 0 ] && break; echo "REFAIT $id ${R[*]}"; for z in "${R[@]}"; do FR=$z bvenv/bin/python runb.py ${SCRIPT:-r2bl/f.py} $sc $SA > xfer/lg_r.log 2>&1; done
  done
  n=$(find r2bl/out/nk2/$sc -name 'f_*.png' -size +0 2>/dev/null | wc -l); [ $n -eq $w ] || { echo "FAIL $id $n/$w"; tail -4 xfer/lg_*.log; exit 1; }
  ffmpeg -loglevel error -y -framerate 30 -pattern_type glob -i "r2bl/out/nk2/$sc/f_*.png" -c:v libx264 -preset slow -crf 6 -pix_fmt yuv444p xfer/$id.mkv || exit 1
  openssl enc -aes-256-cbc -pbkdf2 -salt -in xfer/$id.mkv -out $out -pass file:$HOME/.wk/k || exit 1; rm -f xfer/$id.mkv
  cd $REPO; git add transfer/$V; git commit -qm "Rendu $V $id

Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
Claude-Session: https://claude.ai/code/session_01WayH7uriN6F4nWoN8PoYWD"
  for t in 1 2 3 4 5 6 7 8; do git pull -q --rebase origin $BR && git push -q origin HEAD:$BR && break; sleep $((RANDOM % 8 + t * 2)); done; cd $SP
done
echo "JOB_ALL_DONE $(date +%T)"
