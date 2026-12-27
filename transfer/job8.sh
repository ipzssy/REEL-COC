#!/bin/bash
# job8.sh <lot d'aperçu> <module>/<plan> … : comme job7.sh, mais chaque plan nomme son module ; aperçu serré (une image sur 6, 144x256) et contrôle de la caméra, trois plans à la fois ; un seul fichier chiffré par machine
SP=/tmp/claude-0/s/047975074569/scratchpad; REPO=${REPO_DIR:-/home/user/REEL-COC}; V=$1; shift; BR=claude/intelligent-maxwell-d0arqd; out=transfer/$V/$SUB.tgz.enc
cd $SP; mkdir -p xfer dn $REPO/transfer/$V; [ -f $REPO/$out ] && { echo "JOB_ALL_DONE $(date +%T)"; exit 0; }
export REPO; echo "APERCU $V $(date +%T) ($# plans)"
un() { local m=r2bl/${1%%/*}.py p=${1##*/} t; rm -f xfer/$p.jpg; for t in 1 2; do timeout 900 bvenv/bin/python $REPO/transfer/dense.py $m $p 6 > xfer/dn_$p.txt 2>&1; grep -q "^DENSE" xfer/dn_$p.txt && break; done; timeout 400 bvenv/bin/python -u $REPO/transfer/camdans.py $m "${p:0:1}[a-s]\\d" $p 2>&1 | grep -E "^CAM" > xfer/cam_$p.txt; }
export -f un; printf "%s\n" "$@" | xargs -P 3 -I{} bash -c 'un {}'
L=""; for x in "$@"; do p=${x##*/}; [ -f xfer/$p.jpg ] && L="$L $p.jpg" || echo "FAIL aperçu $p: $(tail -1 xfer/dn_$p.txt | cut -c1-200)"; [ -s xfer/cam_$p.txt ] && L="$L cam_$p.txt"; done
[ -n "$L" ] || exit 1
tar czf xfer/dn_$SUB.tgz -C xfer $L && openssl enc -aes-256-cbc -pbkdf2 -salt -in xfer/dn_$SUB.tgz -out $REPO/$out -pass file:$HOME/.wk/k || exit 1
cd $REPO; git add $out; git commit -qm "Aperçu $V $SUB

Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
Claude-Session: https://claude.ai/code/session_01WayH7uriN6F4nWoN8PoYWD"
for t in 1 2 3 4 5 6 7 8; do git pull -q --rebase origin $BR && git push -q origin HEAD:$BR && break; sleep $((RANDOM % 8 + t * 2)); done
echo "JOB_ALL_DONE $(date +%T)"
