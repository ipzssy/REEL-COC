#!/usr/bin/env bash
# Installe FitBeat derrière un nginx + certbot déjà présents (cas d'un VPS qui héberge déjà d'autres sites).
# Usage, depuis /opt/fitbeat/deploy :   ./install-nginx.sh fit.159-173-138-176.sslip.io
# Ne modifie aucun site existant : ajoute un seul fichier nginx, validé par `nginx -t` avant rechargement.
set -euo pipefail
DOMAIN="${1:?Usage: $0 <domaine>}"
PORT=3187
APP=/opt/fitbeat
if [ "$(id -u)" != 0 ]; then exec sudo bash "$0" "$@"; fi

[ -f "$APP/server.js" ] || { echo "Extrais d'abord l'archive dans $APP (server.js introuvable)."; exit 1; }
for c in nginx certbot openssl node; do command -v "$c" >/dev/null || { echo "Manque : $c"; exit 1; }; done
NODE="$(command -v node)"
case "$NODE" in /usr/bin/node|/usr/local/bin/node|/bin/node) ;; *) echo "Node est installé hors de /usr/bin ($NODE) : le service dédié ne pourra pas le lancer. Préviens-moi."; exit 1;; esac
[ "$(node -p 'process.versions.node.split(".")[0]')" -ge 18 ] || { echo "Node 18+ requis."; exit 1; }
if ss -ltn | grep -q ":$PORT "; then echo "Le port $PORT est déjà utilisé."; exit 1; fi
getent hosts "$DOMAIN" >/dev/null || { echo "$DOMAIN ne résout pas : le certificat HTTPS échouera."; exit 1; }
[ -e "/etc/nginx/sites-enabled/fitbeat" ] && echo "(mise à jour d'une installation existante)"

id fitbeat &>/dev/null || useradd --system --no-create-home --shell /usr/sbin/nologin fitbeat

# Clé API : jamais dans le dépôt ni dans l'historique du shell
if ! grep -q '^ANTHROPIC_API_KEY=sk-' /etc/fitbeat.env 2>/dev/null; then
  read -rsp "Clé API Anthropic (sk-ant-..., Entrée pour passer : l'IA sera désactivée) : " KEY; echo
  install -m 600 -o root -g root /dev/null /etc/fitbeat.env
  printf 'ANTHROPIC_API_KEY=%s\nPORT=%s\nHOST=127.0.0.1\n' "$KEY" "$PORT" > /etc/fitbeat.env
fi

# Mot de passe d'accès (les routes IA dépensent la clé API)
if [ ! -s /etc/nginx/.fitbeat.htpasswd ]; then
  read -rsp "Mot de passe d'accès à FitBeat (identifiant : moi) : " PW; echo
  [ -n "$PW" ] || { echo "Mot de passe vide refusé."; exit 1; }
  printf 'moi:%s\n' "$(openssl passwd -apr1 "$PW")" > /etc/nginx/.fitbeat.htpasswd
  chgrp www-data /etc/nginx/.fitbeat.htpasswd; chmod 640 /etc/nginx/.fitbeat.htpasswd
fi

cp "$APP/deploy/fitbeat.service" /etc/systemd/system/fitbeat.service
systemctl daemon-reload
systemctl enable fitbeat >/dev/null
systemctl restart fitbeat
sleep 2
curl -fsS "http://127.0.0.1:$PORT/" >/dev/null || { echo "L'appli ne répond pas : journalctl -u fitbeat -n 50"; exit 1; }
echo "Appli locale : OK"

cat > /etc/nginx/sites-available/fitbeat <<NGX
server {
    listen 80;
    listen [::]:80;
    server_name $DOMAIN;
    client_max_body_size 4m;
    location / {
        auth_basic "FitBeat";
        auth_basic_user_file /etc/nginx/.fitbeat.htpasswd;
        proxy_pass http://127.0.0.1:$PORT;
        proxy_http_version 1.1;
        proxy_set_header Host \$host;
        proxy_set_header X-Forwarded-For \$remote_addr;
        proxy_set_header X-Forwarded-Proto \$scheme;
        proxy_read_timeout 60s;
    }
}
NGX
ln -sf /etc/nginx/sites-available/fitbeat /etc/nginx/sites-enabled/fitbeat
if ! nginx -t; then rm -f /etc/nginx/sites-enabled/fitbeat; echo "Config nginx invalide : fichier retiré, tes autres sites ne sont pas touchés."; exit 1; fi
systemctl reload nginx

EXTRA=""; ls /etc/letsencrypt/accounts/*/directory/* >/dev/null 2>&1 || EXTRA="--register-unsafely-without-email"
certbot --nginx -d "$DOMAIN" --non-interactive --agree-tos $EXTRA --redirect
nginx -t && systemctl reload nginx
echo "Termine. Ouvre https://$DOMAIN (identifiant : moi)."
