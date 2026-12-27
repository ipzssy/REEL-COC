#!/bin/bash
# usage: REPO_DIR=... [APER=5] job6.sh <version> <plan:debut-fin> ...   (trois calculs en parallèle par tranche, résultat chiffré ; APER=n : aperçu, une image sur n en petit)
# Relancé après un arrêt, il garde les images déjà calculées de la tranche en cours.
SP=/tmp/claude-0/s/047975074569/scratchpad; REPO=${REPO_DIR:-/home/user/REEL-COC}; V=$1; shift; BR=claude/intelligent-maxwell-d0arqd; Q=${APER:-1}; SA=24; [ $Q -gt 1 ] && SA=6
RUN=$REPO/transfer/runs.py; cd $SP; mkdir -p xfer $REPO/transfer/$V
miss() { M=(); local j k g; for j in $(seq 0 $((w - 1))); do k=$((a + j * Q)); g=$D/f_$(printf %04d $k).png; if [ -s $g ] && tail -c 8 $g | head -c 4 | grep -q IEND; then :; else rm -f $g; M+=($k); fi; done; }
# un lancement par image : dans un même lancement, chaque image après la première demande près de deux fois plus de calcul (mesuré ; images identiques)
work() { local lg=$1 k; shift; for k in "$@"; do FR=$k-$k bvenv/bin/python $RUN ${SCRIPT:-r2bl/f.py} $sc $SA > $lg 2>&1; done; }
for it in "$@"; do
  sc=${it%%:*}; fr=${it##*:}; a=${fr%%-*}; b=${fr##*-}; id=${sc}_$fr; out=$REPO/transfer/$V/$id.mkv.enc; [ -f $out ] && continue
  D=r2bl/out/nk2/$sc; mk="$V $id $Q ${SCRIPT:-r2bl/f.py}"; [ "$(cat xfer/lot_$sc 2>/dev/null)" = "$mk" ] || rm -rf $D; mkdir -p $D; echo "$mk" > xfer/lot_$sc
  w=$(( (b - a) / Q + 1 )); miss; echo "RENDER $id $(date +%T) (${#M[@]} images à faire)"
  # deux passes à trois calculs, puis deux passes à un seul calcul si des images manquent encore (calcul tué)
  for c in 3 3 1 1; do
    n=${#M[@]}; [ $n -eq 0 ] && break; p=$(( (n + c - 1) / c )); i=0
    while [ $i -lt $n ]; do work xfer/lg_$((i / p)).log "${M[@]:$i:$p}" & i=$((i + p)); done; wait
    miss; [ ${#M[@]} -gt 0 ] && echo "REFAIT $id ${M[*]}"
  done
  n=$(find $D -name 'f_*.png' -size +0 2>/dev/null | wc -l); [ $n -eq $w ] || { echo "FAIL $id $n/$w"; tail -4 xfer/lg_[012].log; exit 1; }
  ffmpeg -loglevel error -y -framerate 30 -pattern_type glob -i "$D/f_*.png" -c:v libx264 -preset slow -crf 6 -pix_fmt yuv444p xfer/$id.mkv || exit 1
  openssl enc -aes-256-cbc -pbkdf2 -salt -in xfer/$id.mkv -out xfer/$id.enc -pass file:$HOME/.wk/k || exit 1; rm -f xfer/$id.mkv
  # une autre machine a pu rendre cette tranche entre-temps
  cd $REPO; git pull -q --rebase origin $BR 2>/dev/null; if [ -f $out ]; then rm -f $SP/xfer/$id.enc; cd $SP; continue; fi; mv $SP/xfer/$id.enc $out; git add transfer/$V; git commit -qm "Rendu $V $id

Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
Claude-Session: https://claude.ai/code/session_01WayH7uriN6F4nWoN8PoYWD"
  for t in 1 2 3 4 5 6 7 8; do git pull -q --rebase -X theirs origin $BR && git push -q origin HEAD:$BR && break; sleep $((RANDOM % 8 + t * 2)); done; cd $SP
done
echo "JOB_ALL_DONE $(date +%T)"
