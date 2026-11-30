#!/usr/bin/env bash
# Enregistre la clé Gemini gratuite (Google AI Studio) sur le serveur, sans la laisser dans l'historique du shell.
# Usage : sudo bash /opt/fitbeat/deploy/set-gemini-key.sh
set -euo pipefail
if [ "$(id -u)" != 0 ]; then exec sudo bash "$0" "$@"; fi
[ -f /etc/fitbeat.env ] || { echo "/etc/fitbeat.env introuvable : FitBeat est-il installé ?"; exit 1; }
read -rsp "Clé Gemini (collée, invisible) : " KEY; echo
[ -n "$KEY" ] || { echo "Clé vide : rien changé."; exit 1; }
sed -i '/^GEMINI_API_KEY=/d' /etc/fitbeat.env
printf 'GEMINI_API_KEY=%s\n' "$KEY" >> /etc/fitbeat.env
chmod 600 /etc/fitbeat.env
systemctl restart fitbeat
sleep 2
curl -fsS http://127.0.0.1:3187/api/status && echo
echo "Si \"provider\" vaut \"gemini\", c'est branché."
