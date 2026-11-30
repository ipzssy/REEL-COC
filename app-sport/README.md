# FitBeat

PWA de sport : programme hebdomadaire, chrono de séance avec calories brûlées, musique intégrée, repas et calories estimés par IA, coach IA.

## Lancer

```bash
cd app-sport
ANTHROPIC_API_KEY=sk-ant-... node server.js   # MODEL=claude-sonnet-5-5 pour changer de modèle
```

Ouvrir http://localhost:3000. Sans clé, tout fonctionne sauf l'analyse de repas et le coach.

## Calculs

- Calories brûlées = MET × poids (kg) × durée (h). Les MET du programme sont des valeurs approchées du Compendium of Physical Activities.
- Cible quotidienne = métabolisme de base (Mifflin-St Jeor) × facteur d'activité ± ajustement d'objectif.
- Calories des repas : estimation IA à partir du texte, erreur typique de 20 % ou plus.

## Musique

Le beat WebAudio fonctionne sans fichier. Pour de vrais morceaux, ajouter des mp3 libres de droits dans `public/music/` et les déclarer dans `public/music/playlist.json`.

## Déploiement sur serveur OVH (Debian/Ubuntu)

Prérequis : un domaine ou sous-domaine dont l'enregistrement DNS A pointe vers l'IP du serveur (HTTPS obligatoire pour le service worker et l'installation sur l'écran d'accueil), des ports 80/443 libres et ouverts (pare-feu OVH compris).

```bash
# depuis ta machine
tar czf fitbeat.tar.gz server.js README.md public deploy          # dans app-sport/
scp fitbeat.tar.gz root@IP_DU_SERVEUR:/tmp/

# sur le serveur
mkdir -p /opt/fitbeat && tar xzf /tmp/fitbeat.tar.gz -C /opt/fitbeat
cd /opt/fitbeat/deploy && ./install.sh fit.mondomaine.fr
```

Le script installe Node et Caddy, crée l'utilisateur système `fitbeat`, demande la clé API (stockée dans `/etc/fitbeat.env`, droits 600) et un mot de passe d'accès (identifiant `moi`), puis active le service systemd. Node n'écoute que sur 127.0.0.1 ; Caddy est le seul point d'entrée public.

Mise à jour : renvoyer l'archive, l'extraire dans `/opt/fitbeat`, puis `systemctl restart fitbeat`. Les données (séances, repas, photo) vivent sur le téléphone, rien à migrer.

Si nginx ou Apache occupe déjà 80/443 : ne pas lancer `install.sh` ; faire un `proxy_pass http://127.0.0.1:3000` vers le service (installer `fitbeat.service` et `/etc/fitbeat.env` à la main) et protéger l'accès (auth basique) puisque les routes IA consomment la clé API.
