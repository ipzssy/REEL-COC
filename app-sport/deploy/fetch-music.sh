#!/usr/bin/env bash
# Télécharge sur le serveur les morceaux libres de droits listés dans public/music/playlist.json
# (Kevin MacLeod, incompetech.com, licence CC BY 4.0 : l'attribution s'affiche dans l'appli).
# Ignore les fichiers déjà présents et ne bloque jamais la mise à jour.
D="${1:-/opt/fitbeat/public/music}"; mkdir -p "$D"
node -e 'for (const t of require(process.argv[1])) if (t.src) console.log(t.file.replace(/^music\//, "") + "\t" + t.src)' "$D/playlist.json" | while IFS=$'\t' read -r f u; do
  [ -s "$D/$f" ] && continue
  if curl -fsSL --max-time 120 -o "$D/$f.part" "$u" && [ -s "$D/$f.part" ]; then mv "$D/$f.part" "$D/$f"; echo "OK  $f"; else rm -f "$D/$f.part"; echo "ECHEC $f"; fi
done
exit 0
