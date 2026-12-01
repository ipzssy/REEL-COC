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

## Déploiement sur un VPS OVH Ubuntu

Deux scripts selon le serveur :

- **VPS vide** (rien sur les ports 80/443) : `deploy/install.sh <domaine>` installe Node et Caddy (HTTPS automatique).
- **VPS qui héberge déjà nginx + certbot** : `deploy/install-nginx.sh <domaine>` ajoute un seul site nginx, validé par `nginx -t`, sans toucher aux autres. FitBeat écoute sur 127.0.0.1:3187.

Sans nom de domaine, un sous-domaine `fit.<IP-avec-des-tirets>.sslip.io` pointe automatiquement vers le serveur (ex. `fit.159-173-138-176.sslip.io`) et accepte un certificat Let's Encrypt.

```bash
# sur ton ordinateur (dans app-sport/)
tar czf fitbeat.tar.gz server.js README.md public deploy
scp fitbeat.tar.gz ubuntu@IP_DU_SERVEUR:/tmp/

# sur le serveur
sudo mkdir -p /opt/fitbeat && sudo tar xzf /tmp/fitbeat.tar.gz -C /opt/fitbeat
cd /opt/fitbeat/deploy && ./install-nginx.sh fit.IP-AVEC-DES-TIRETS.sslip.io
```

Le script demande la clé API (stockée dans `/etc/fitbeat.env`, droits 600) et un mot de passe d'accès (identifiant `moi`). Les données (séances, repas, photo) vivent sur le téléphone.

Mise à jour : renvoyer l'archive, l'extraire dans `/opt/fitbeat`, puis `sudo systemctl restart fitbeat`.

## IA gratuite (Gemini)

Sans coût à l'usage : une clé gratuite Google AI Studio (aistudio.google.com, « Get API key »). Elle a des quotas par minute et par jour, et les données envoyées sur l'offre gratuite peuvent être réutilisées par Google : la photo du corps n'est donc jamais envoyée à cette IA.

```bash
sudo bash /opt/fitbeat/deploy/set-gemini-key.sh      # enregistre la clé et redémarre
```

Variables : `GEMINI_API_KEY`, `GEMINI_MODEL` (défaut `gemini-flash-latest`, à remplacer par un nom listé dans AI Studio si Google le renomme), `LLM_PROVIDER=anthropic` pour forcer Claude. L'état est visible dans l'onglet Profil et sur `/api/status`.

Garde-fou « jamais rien payer » : l'IA payante (Anthropic) est **désactivée par défaut**, même si une clé `ANTHROPIC_API_KEY` traîne dans `/etc/fitbeat.env`. Elle ne s'active que si `ALLOW_PAID=1` y est ajouté explicitement. Pour qu'aucune facture ne soit possible côté Google non plus, ne jamais activer la facturation sur le projet de la clé Gemini.

## Synchronisation, rappels, voix

- **Synchronisation** : Profil, « Créer ma synchronisation » donne un code de 24 caractères à saisir sur les autres appareils (« Rejoindre »). Les données sont stockées sur ce serveur (`/var/lib/fitbeat`, un fichier par code). Séances et repas sont fusionnés, le reste suit la modification la plus récente. Le code tient lieu de mot de passe. La photo et les vidéos ne sont pas synchronisées.
- **Rappels** : notifications Web Push (module `web-push`, clés VAPID générées au premier démarrage dans `/var/lib/fitbeat/vapid.json`). Le serveur lit les données synchronisées : rappel les jours de séance non faite à l'heure choisie, et message quand le bilan du lundi est prêt. Sur iPhone, l'appli doit être ajoutée à l'écran d'accueil.
- **Voix** : synthèse et reconnaissance vocales du navigateur, sans service externe ni coût. Pas de mot d'activation (« Jarvis ») : le micro s'active au toucher.
- **Adaptation automatique** : en début de semaine, charges ajustées selon les séances, et au plus un exercice ajouté si la durée maximale le permet ; tout est annulable depuis Suivi, Bilan. Option désactivable dans Profil.

## Playlist Deezer

Profil, section Musique : la playlist se relie avec son lien de partage (`link.deezer.com/…` ou `deezer.com/…/playlist/…`) ; le serveur résout le lien et vérifie la playlist via l'API publique de Deezer (sans clé, playlists publiques uniquement, liste blanche de domaines). Le lecteur est le widget officiel Deezer, chargé au premier usage et conservé pour que la musique continue en changeant d'onglet. Sans session Deezer dans le navigateur, il ne joue que des extraits de 30 secondes ; « Ouvrir dans Deezer » lance la playlist complète dans l'appli Deezer. `DEEZER_API_BASE` permet de changer l'adresse de l'API (tests).

## Apple Santé (via un raccourci iPhone)

Une appli web ne peut pas lire HealthKit. Un raccourci de l'appli Raccourcis (gratuite) lit Santé et envoie ses valeurs par `POST /api/health/ingest`, avec un corps JSON : `code` (code de synchronisation, seule authentification), puis facultativement `sommeil` (7.5, "7,5", "7:30", "7 h 12 min"), `pas`, `poids`, `fcRepos`, `kcalActives`, `minExercice`, `heuresDebout`, `distanceKm` (anneaux Fitness), `date` (AAAA-MM-JJ, par défaut aujourd'hui), `test` (si présent : vérifie le code sans rien enregistrer). Les valeurs aberrantes sont ignorées et signalées. Le sommeil renseigne la tuile « Dernière nuit », le poids met à jour le profil (calculs de calories), pas et fréquence cardiaque au repos sont transmis au coach.

## Anatomie 3D
Suivi, « Anatomie 3D » : corps stylisé construit en three.js (`public/vendor/three.module.min.js`, licence MIT, chargé à la demande) à partir de formes simples, une par muscle (`public/anatomy.js`). Glisser pour tourner à 360°, pincer pour zoomer, toucher un muscle pour son rôle, ses exercices et ton travail de la semaine. Ce n'est pas un modèle médical réaliste.

### Séances FitBeat vers Santé / Fitness
`GET /api/health/workouts?code=…` renvoie les séances des 3 derniers jours pas encore livrées (`debut`, `fin`, `minutes`, `kcal`, `titre`) ; chacune n'est renvoyée qu'une fois (`&marquer=non` pour simplement lire). Un raccourci les enregistre dans Santé avec « Enregistrer un entraînement », elles comptent alors dans les anneaux Fitness.
