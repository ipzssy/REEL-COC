#!/usr/bin/env bash
# Installation de FitBeat sur un serveur Debian/Ubuntu (OVH). À lancer en root, depuis /opt/fitbeat/deploy :
#   ./install.sh fit.mondomaine.fr
# Étapes : Node 18+, Caddy (HTTPS automatique), utilisateur système, service systemd, mot de passe d'accès, clé API.
set -euo pipefail
DOMAIN="${1:?Usage: $0 <domaine>   (ex. fit.mondomaine.fr)}"
[ "$(id -u)" = 0 ] || { echo "Lance ce script en root (sudo)."; exit 1; }
APP=/opt/fitbeat
[ -f "$APP/server.js" ] || { echo "Extrais d'abord l'archive dans $APP (server.js introuvable)."; exit 1; }

# Les ports 80/443 doivent être libres (ou déjà tenus par Caddy), sinon Caddy ne peut pas obtenir le certificat.
if ss -ltn 2>/dev/null | grep -qE ':(80|443)\s' && ! systemctl is-active --quiet caddy; then
  echo "Les ports 80/443 sont déjà utilisés (nginx ou Apache ?). Arrêt : voir la section nginx du README."; exit 1
fi
getent hosts "$DOMAIN" >/dev/null || echo "ATTENTION : $DOMAIN ne résout pas encore vers ce serveur ; le certificat HTTPS échouera tant que le DNS n'est pas en place."

export DEBIAN_FRONTEND=noninteractive
apt-get update -qq
apt-get install -y -qq curl ca-certificates gnupg apt-transport-https debian-keyring debian-archive-keyring

if ! command -v node >/dev/null || [ "$(node -p 'process.versions.node.split(".")[0]')" -lt 18 ]; then
  curl -fsSL https://deb.nodesource.com/setup_22.x | bash -
  apt-get install -y -qq nodejs
fi
if ! command -v caddy >/dev/null; then
  curl -1sLf 'https://dl.cloudsmith.io/public/caddy/stable/gpg.key' | gpg --dearmor --yes -o /usr/share/keyrings/caddy-stable-archive-keyring.gpg
  curl -1sLf 'https://dl.cloudsmith.io/public/caddy/stable/debian.deb.txt' > /etc/apt/sources.list.d/caddy-stable.list
  apt-get update -qq && apt-get install -y -qq caddy
fi

id fitbeat &>/dev/null || useradd --system --no-create-home --shell /usr/sbin/nologin fitbeat

# Clé API (jamais écrite dans le dépôt ni dans l'historique du shell)
if ! grep -q '^ANTHROPIC_API_KEY=sk-' /etc/fitbeat.env 2>/dev/null; then
  read -rsp "Clé API Anthropic (sk-ant-..., Entrée pour passer : l'IA sera désactivée) : " KEY; echo
  install -m 600 -o root -g root /dev/null /etc/fitbeat.env
  printf 'ANTHROPIC_API_KEY=%s\nPORT=3000\nHOST=127.0.0.1\n' "$KEY" > /etc/fitbeat.env
fi

# Mot de passe d'accès à l'appli (les routes IA dépensent ta clé)
read -rsp "Mot de passe d'accès à FitBeat (identifiant : moi) : " PW; echo
[ -n "$PW" ] || { echo "Mot de passe vide refusé."; exit 1; }
HASH="$(caddy hash-password --plaintext "$PW")"
[ -f /etc/caddy/Caddyfile ] && cp /etc/caddy/Caddyfile "/etc/caddy/Caddyfile.bak.$(date +%s)"
sed -e "s|DOMAINE|$DOMAIN|" -e "s|HASH|$HASH|" "$APP/deploy/Caddyfile" > /etc/caddy/Caddyfile

cp "$APP/deploy/fitbeat.service" /etc/systemd/system/fitbeat.service
systemctl daemon-reload
systemctl enable --now fitbeat
systemctl reload caddy 2>/dev/null || systemctl restart caddy
command -v ufw >/dev/null && ufw status | grep -q active && { ufw allow 80/tcp; ufw allow 443/tcp; } || true

sleep 2
systemctl is-active --quiet fitbeat && echo "Service fitbeat : actif" || { echo "Service en échec : journalctl -u fitbeat -n 50"; exit 1; }
curl -fsS http://127.0.0.1:3000/ >/dev/null && echo "Appli locale : OK"
echo "Termine. Ouvre https://$DOMAIN (identifiant : moi). Si le certificat échoue : journalctl -u caddy -n 50"
