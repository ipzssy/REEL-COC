#!/usr/bin/env bash
# Diagnostic de l'IA de FitBeat. Usage : sudo bash /opt/fitbeat/deploy/diagnostic.sh   (n'affiche jamais les clés)
[ "$(id -u)" = 0 ] || exec sudo bash "$0" "$@"
echo "== 1. Etat de l'IA vu par l'appli =="; curl -s -m 5 localhost:3187/api/status || echo "(l'appli ne répond pas : systemctl status fitbeat)"; echo
echo "== 2. Clés présentes (nombre de lignes) =="
echo "Gemini : $(grep -c '^GEMINI_API_KEY=.' /etc/fitbeat.env)   Anthropic : $(grep -c '^ANTHROPIC_API_KEY=sk-' /etc/fitbeat.env)"
echo "== 3. Le serveur joint-il Google ? (200/403/404 = oui, 000 = non) =="
curl -s -m 15 -o /dev/null -w "code %{http_code} en %{time_total}s\n" https://generativelanguage.googleapis.com/ || true
echo "== 4. Question réelle au coach =="
curl -s -m 60 -w "\n(code %{http_code}, %{time_total}s)\n" -XPOST localhost:3187/api/coach -H 'content-type: application/json' -d '{"messages":[{"role":"user","content":"Dis bonjour en une phrase."}]}'
echo "== 5. Dernières erreurs du serveur =="
journalctl -u fitbeat -n 60 --no-pager | grep -i -E "gemini|anthropic|erreur|error" | tail -8
