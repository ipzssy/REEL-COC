#!/bin/bash
# Prépare une machine de rendu neuve (clé, fichiers, Blender) puis lance job5.sh. Attend le paquet des scènes s'il n'est pas encore arrivé.
# usage : SUB=q10d SID=session_... bash setup6.sh <version> <plan:deb-fin> ...
SP=/tmp/claude-0/s/047975074569/scratchpad; REPO=$(cd "$(dirname "$0")/.." && pwd); BR=claude/intelligent-maxwell-d0arqd; V=$1
mkdir -p $SP ~/.wk; chmod 700 ~/.wk; cd $REPO
git config user.name >/dev/null || git config user.name Claude; git config user.email >/dev/null || git config user.email noreply@anthropic.com
push() { for t in 1 2 3 4 5 6 7 8; do git pull -q --rebase origin $BR && git push -q origin HEAD:$BR && return 0; sleep $((RANDOM % 8 + t * 2)); done; return 1; }
if [ ! -s ~/.wk/k ]; then
  if [ ! -s ~/.wk/priv.pem ]; then
    openssl genpkey -algorithm RSA -pkeyopt rsa_keygen_bits:3072 -out ~/.wk/priv.pem 2>/dev/null; chmod 600 ~/.wk/priv.pem
    git pull -q --rebase origin $BR; mkdir -p transfer/$SUB; openssl pkey -in ~/.wk/priv.pem -pubout -out transfer/$SUB/pub.pem; git rm -q --ignore-unmatch transfer/$SUB/bkey.enc; git add transfer/$SUB
    git commit -qm "Transfert : nouvelle clé publique $SUB (conteneur remplacé)

Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
Claude-Session: https://claude.ai/code/$SID"; push || { echo "FAIL push clé"; exit 1; }
  fi
fi
( [ -x $SP/bvenv/bin/python ] || /usr/local/bin/python3.13 -m venv $SP/bvenv || uv venv --seed -p 3.13 $SP/bvenv
  $SP/bvenv/bin/python -c "import bpy" 2>/dev/null || { $SP/bvenv/bin/pip install -q bpy==5.3.1 numpy pillow scipy 2>&1 | tail -2
  L="libxi6 libxxf86vm1 libsm6 libgl1 libxkbcommon0 libxrender1 libxfixes3 libegl1 ffmpeg"; apt-get install -y -q $L >/dev/null 2>&1 || { apt-get update -q >/dev/null 2>&1; apt-get install -y -q $L >/dev/null 2>&1; }; } ) &
if [ ! -s ~/.wk/k ]; then
  for i in $(seq 80); do git pull -q --rebase origin $BR 2>/dev/null; [ -f transfer/$SUB/bkey.enc ] && break; sleep 10; done
  openssl pkeyutl -decrypt -inkey ~/.wk/priv.pem -pkeyopt rsa_padding_mode:oaep -in transfer/$SUB/bkey.enc -out ~/.wk/k && chmod 600 ~/.wk/k || { rm -f ~/.wk/k; echo "FAIL clé"; exit 1; }
fi
wait; $SP/bvenv/bin/python -c "import bpy" || { echo "FAIL bpy"; exit 1; }
for i in $(seq 120); do git pull -q --rebase origin $BR 2>/dev/null; [ -f transfer/bundle_$V.tgz.enc ] && break; sleep 10; done
for b in base5 $V; do openssl enc -d -aes-256-cbc -pbkdf2 -in transfer/bundle_$b.tgz.enc -pass file:$HOME/.wk/k | tar xzf - -P || { echo "FAIL paquet $b"; exit 1; }; done
echo "PRET $(date +%T)"; REPO_DIR=$REPO exec bash $REPO/transfer/job${JOB:-5}.sh "$@"
