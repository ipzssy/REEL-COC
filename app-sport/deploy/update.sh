#!/usr/bin/env bash
# Met à jour FitBeat depuis le clone GitHub, retire le mot de passe nginx et active le code d'accès IA.
# Usage (sur le serveur) :  cd /tmp/fitbeat-src && git pull && sudo bash app-sport/deploy/update.sh
set -euo pipefail
if [ "$(id -u)" != 0 ]; then exec sudo bash "$0" "$@"; fi
SRC=/tmp/fitbeat-src; APP=/opt/fitbeat; CONF=/etc/nginx/sites-available/fitbeat
[ -d "$SRC/.git" ] || { echo "Clone introuvable ($SRC). Refais le git clone."; exit 1; }
git -c safe.directory="$SRC" -C "$SRC" pull --ff-only
cp -a "$SRC/app-sport/." "$APP/"
chmod +x "$APP"/deploy/*.sh
bash "$APP/deploy/fetch-music.sh" "$APP/public/music" || true # musique libre de droits (CC BY)

# nginx : l'appli s'ouvre sans identifiant ni mot de passe
if grep -q auth_basic "$CONF"; then
  cp "$CONF" "$CONF.bak"
  sed -i '/auth_basic/d' "$CONF"
  if ! nginx -t; then cp "$CONF.bak" "$CONF"; echo "Config nginx invalide : ancienne version restaurée."; exit 1; fi
  systemctl reload nginx
fi
rm -f /etc/nginx/.fitbeat.htpasswd

# Code d'accès IA : protège la clé API (les routes /api/* le réclament, la page reste ouverte)
grep -q '^APP_TOKEN=' /etc/fitbeat.env || echo "APP_TOKEN=$(openssl rand -hex 12)" >> /etc/fitbeat.env
# dépendances (web-push, pour les rappels) et service systemd (dossier de données /var/lib/fitbeat pour la synchro)
if command -v npm >/dev/null; then (cd "$APP" && npm install --omit=dev --no-audit --no-fund >/tmp/fitbeat-npm.log 2>&1) && echo "Dépendances : OK" || echo "ATTENTION : npm install a échoué (voir /tmp/fitbeat-npm.log) : les rappels seront indisponibles."; else echo "ATTENTION : npm absent : les rappels seront indisponibles (apt-get install -y npm)."; fi
cp "$APP/deploy/fitbeat.service" /etc/systemd/system/fitbeat.service && systemctl daemon-reload
systemctl restart fitbeat
sleep 2
curl -fsS http://127.0.0.1:3187/ >/dev/null && echo "Appli : OK"
echo "Code d'accès IA (à saisir une fois dans Profil sur chaque appareil) : $(grep '^APP_TOKEN=' /etc/fitbeat.env | cut -d= -f2)"
