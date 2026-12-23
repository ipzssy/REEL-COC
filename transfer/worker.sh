#!/bin/bash
# Machine de rendu en continu : se prépare (clé, Blender), puis prend une à une les tranches libres de transfer/queue.txt
# jusqu'à la ligne STOP. Chaque ligne : <version> <script> <plan:deb-fin>. Ne pousse que des fichiers chiffrés.
# usage : SUB=w01 SID=session_... bash transfer/worker.sh
SP=/tmp/claude-0/s/047975074569/scratchpad; REPO=$(cd "$(dirname "$0")/.." && pwd); BR=claude/intelligent-maxwell-d0arqd
[ "$WCOPY" ] || { mkdir -p ~/.wk; chmod 700 ~/.wk; cp "$0" ~/.wk/worker.sh; WCOPY=1 REPO=$REPO exec bash ~/.wk/worker.sh; }
REPO=$(git rev-parse --show-toplevel 2>/dev/null || echo $REPO); cd $REPO; mkdir -p $SP/xfer
TR="

Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
Claude-Session: https://claude.ai/code/session_01WayH7uriN6F4nWoN8PoYWD"
git config user.name >/dev/null || git config user.name Claude; git config user.email >/dev/null || git config user.email noreply@anthropic.com
pull() { git pull -q --rebase origin $BR 2>/dev/null || { git rebase --abort 2>/dev/null; return 1; }; }
push() { for t in 1 2 3 4 5 6 7 8 9 10; do pull && git push -q origin HEAD:$BR 2>/dev/null && return 0; sleep $((RANDOM % 6 + t)); done; return 1; }
if [ ! -s ~/.wk/k ] && [ ! -s ~/.wk/priv.pem ]; then
  openssl genpkey -algorithm RSA -pkeyopt rsa_keygen_bits:3072 -out ~/.wk/priv.pem 2>/dev/null; chmod 600 ~/.wk/priv.pem
  pull; mkdir -p transfer/$SUB; openssl pkey -in ~/.wk/priv.pem -pubout -out transfer/$SUB/pub.pem; git rm -q --ignore-unmatch transfer/$SUB/bkey.enc; git add transfer/$SUB
  git commit -qm "Transfert : clé publique $SUB

Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
Claude-Session: https://claude.ai/code/$SID"; push || { echo "FAIL push clé"; exit 1; }
fi
( [ -x $SP/bvenv/bin/python ] || /usr/local/bin/python3.13 -m venv $SP/bvenv || uv venv --seed -p 3.13 $SP/bvenv
  $SP/bvenv/bin/python -c "import bpy" 2>/dev/null || { $SP/bvenv/bin/pip install -q bpy==5.3.1 numpy pillow scipy 2>&1 | tail -2
  L="libxi6 libxxf86vm1 libsm6 libgl1 libxkbcommon0 libxrender1 libxfixes3 libegl1 ffmpeg"; apt-get install -y -q $L >/dev/null 2>&1 || { apt-get update -q >/dev/null 2>&1; apt-get install -y -q $L >/dev/null 2>&1; }; } ) &
if [ ! -s ~/.wk/k ]; then
  for i in $(seq 90); do pull; [ -f transfer/$SUB/bkey.enc ] && break; sleep 10; done
  openssl pkeyutl -decrypt -inkey ~/.wk/priv.pem -pkeyopt rsa_padding_mode:oaep -in transfer/$SUB/bkey.enc -out ~/.wk/k && chmod 600 ~/.wk/k || { rm -f ~/.wk/k; echo "FAIL clé"; exit 1; }
fi
wait; $SP/bvenv/bin/python -c "import bpy" || { echo "FAIL bpy"; exit 1; }
paquet() { [ -f ~/.wk/ok_$1 ] && return 0; [ -f transfer/bundle_$1.tgz.enc ] || return 1; openssl enc -d -aes-256-cbc -pbkdf2 -in transfer/bundle_$1.tgz.enc -pass file:$HOME/.wk/k | tar xzf - -P && touch ~/.wk/ok_$1; }
paquet base5 || { echo "FAIL paquet base5"; exit 1; }
echo "PRET $SUB $(date +%T)"; ech=0; vide=0
while true; do
  pull; grep -q '^STOP' transfer/queue.txt 2>/dev/null && { echo JOB_ALL_DONE; exit 0; }
  mien=""; libre=()
  while read -r v s it; do
    [ -n "$it" ] || continue; id=${it%%:*}_${it##*:}; [ -f transfer/$v/$id.mkv.enc ] && continue
    c=(transfer/claims/$v.$id.*); if [ -e "${c[0]}" ]; then [ -e transfer/claims/$v.$id.$SUB ] && { mien="$v $s $it"; break; }; continue; fi
    libre+=("$v $s $it")
  done < <(cat transfer/queue.txt 2>/dev/null)
  if [ -z "$mien" ]; then
    k=${#libre[@]}; [ $k -eq 0 ] && { sleep 25; continue; }
    [ $k -gt 24 ] && k=24; j="${libre[$((RANDOM % k))]}"; read -r v s it <<< "$j"; id=${it%%:*}_${it##*:}
    mkdir -p transfer/claims; echo "$SUB $(date -u +%T)" > transfer/claims/$v.$id.$SUB; git add transfer/claims/$v.$id.$SUB; git commit -qm "Réservation $v $id $SUB$TR"; push || { sleep 5; continue; }
    if [ $(ls transfer/claims/$v.$id.* | wc -l) -gt 1 ] || [ -f transfer/$v/$id.mkv.enc ]; then git rm -q -f transfer/claims/$v.$id.$SUB; git commit -qm "Réservation rendue $v $id $SUB$TR"; push; continue; fi
  else read -r v s it <<< "$mien"; id=${it%%:*}_${it##*:}; fi
  paquet $v || { echo "attente paquet $v"; sleep 15; continue; }
  sc=${it%%:*}; fr=${it##*:}; w=$(( ${fr##*-} - ${fr%%-*} + 1 )); D=$SP/r2bl/out/nk2/$sc; [ -f ~/.wk/en_cours_$v.$id ] || rm -rf $D; touch ~/.wk/en_cours_$v.$id; find $D -name '*.png' -size -5k -delete 2>/dev/null
  echo "RENDER $v $id $(date +%T)"; t0=$(date +%s)
  (cd $SP; FR=$fr bvenv/bin/python runb.py $s $sc 24 > xfer/lg.log 2>&1); n=$(ls $D 2>/dev/null | wc -l)
  if [ $n -ne $w ]; then echo "ECHEC $v $id $n/$w"; tail -15 $SP/xfer/lg.log; ech=$((ech+1)); mkdir -p transfer/$v; tail -30 $SP/xfer/lg.log | openssl enc -aes-256-cbc -pbkdf2 -salt -out transfer/$v/$id.log.enc -pass file:$HOME/.wk/k; git add transfer/$v; git commit -qm "Echec $v $id $SUB$TR"; push; rm -f ~/.wk/en_cours_$v.$id; [ $ech -ge 3 ] && { echo "FAIL trois échecs"; exit 1; }; sleep 20; continue; fi
  mkdir -p transfer/$v; m=$SP/xfer/$id.mkv; ffmpeg -loglevel error -y -framerate 30 -start_number ${fr%%-*} -i $D/f_%04d.png -c:v libx264 -preset slow -crf 6 -pix_fmt yuv444p $m && openssl enc -aes-256-cbc -pbkdf2 -salt -in $m -out transfer/$v/$id.mkv.enc -pass file:$HOME/.wk/k || { echo "FAIL encodage"; exit 1; }
  rm -f $m ~/.wk/en_cours_$v.$id; rm -rf $D; e=$(( $(date +%s) - t0 )); git add transfer/$v/$id.mkv.enc; git commit -qm "Rendu $v $id $SUB $((e / w))s/image$TR"; push || push; ech=0
done
