#!/bin/bash
# Machine de voix : se prépare (clé, VoxCPM2) puis lit les textes demandés avec la voix du narrateur ; ne pousse que des fichiers chiffrés.
# usage : SUB=x01 SID=session_... bash transfer/voix.sh v23 v24 ...
SP=/tmp/claude-0/s/047975074569/scratchpad; REPO=$(cd "$(dirname "$0")/.." && pwd); BR=claude/intelligent-maxwell-d0arqd; cd $REPO; mkdir -p $SP ~/.wk; chmod 700 ~/.wk
git config user.name >/dev/null || git config user.name Claude; git config user.email >/dev/null || git config user.email noreply@anthropic.com
pull() { git pull -q --rebase origin $BR 2>/dev/null || { git rebase --abort 2>/dev/null; return 1; }; }
push() { for t in 1 2 3 4 5 6 7 8 9 10; do pull && git push -q origin HEAD:$BR 2>/dev/null && return 0; sleep $((RANDOM % 6 + t)); done; return 1; }
if [ ! -s ~/.wk/k ] && [ ! -s ~/.wk/priv.pem ]; then
  openssl genpkey -algorithm RSA -pkeyopt rsa_keygen_bits:3072 -out ~/.wk/priv.pem 2>/dev/null; chmod 600 ~/.wk/priv.pem
  pull; mkdir -p transfer/$SUB; openssl pkey -in ~/.wk/priv.pem -pubout -out transfer/$SUB/pub.pem; git add transfer/$SUB
  git commit -qm "Transfert : clé publique $SUB

Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
Claude-Session: https://claude.ai/code/$SID"; push || { echo "FAIL push clé"; exit 1; }
fi
( [ -x $SP/tvenv/bin/python ] || /usr/local/bin/python3.13 -m venv $SP/tvenv || uv venv --seed -p 3.13 $SP/tvenv; $SP/tvenv/bin/python -c "import voxcpm, soundfile" 2>/dev/null || { $SP/tvenv/bin/pip install -q torch==2.6.0 torchaudio==2.6.0 voxcpm==2.0.3 soundfile==0.14.0 transformers==5.2.0 numpy==2.5.5 torchcodec==1.0.0 2>&1 | tail -3; }; which ffmpeg >/dev/null || { apt-get update -q; apt-get install -y -q ffmpeg libsndfile1; } >/dev/null 2>&1 ) &
if [ ! -s ~/.wk/k ]; then
  for i in $(seq 90); do pull; [ -f transfer/$SUB/bkey.enc ] && break; sleep 10; done
  openssl pkeyutl -decrypt -inkey ~/.wk/priv.pem -pkeyopt rsa_padding_mode:oaep -in transfer/$SUB/bkey.enc -out ~/.wk/k && chmod 600 ~/.wk/k || { rm -f ~/.wk/k; echo "FAIL clé"; exit 1; }
fi
wait; $SP/tvenv/bin/python -c "import voxcpm, soundfile" || { echo "FAIL voxcpm"; exit 1; }
openssl enc -d -aes-256-cbc -pbkdf2 -in transfer/bundle_voix.tgz.enc -pass file:$HOME/.wk/k | tar xzf - -P || { echo "FAIL paquet"; exit 1; }
cd $SP
for v in "$@"; do
  mkdir -p $v/narr/raw; echo "VOIX $v $(date +%T)"; tvenv/bin/python tts/narrate.py $v/narr/script.json $v/narr/raw > $v/narr/gen.log 2>&1 || { echo "FAIL $v"; tail -c 1500 $v/narr/gen.log; exit 1; }
  tar czf - -C $SP $v/narr/raw | openssl enc -aes-256-cbc -pbkdf2 -salt -out $REPO/transfer/voix_$v.tgz.enc -pass file:$HOME/.wk/k; (cd $REPO; git add transfer/voix_$v.tgz.enc; git commit -qm "Voix $v chiffrée

Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
Claude-Session: https://claude.ai/code/session_01WayH7uriN6F4nWoN8PoYWD"; push)
done
echo VOIX_ALL_DONE
