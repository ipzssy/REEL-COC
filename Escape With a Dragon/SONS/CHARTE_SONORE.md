# CHARTE_SONORE.md — règles d'une bibliothèque sonore cohérente (V1, PROVISOIRE, 2026-12-17)

But : une bibliothèque **professionnelle et cohérente**, pas une accumulation. Chaque son doit répondre à un événement du
jeu, appartenir à la même « famille » que ses voisins et passer les mêmes contrôles. À valider par le propriétaire et
ChatGPT. Ne change ni les biomes ni la direction artistique.

## 1. Identité sonore
- **Palette** : fantasy organique et chaleureuse. Matières : bois, cuir, pierre, souffle, cristal, braises, magie douce et
  scintillante. Les dragons sonnent grands et vivants, jamais horrifiques. Les compagnons sonnent mignons.
- **Exclus** : 8-bit et rétro, science-fiction électronique (lasers, glitchs, ovnis), bruitages cartoon (boing, bonk),
  sons du quotidien moderne (téléphone, talons, caisse de bureau ; la caisse reste une option seulement si rien d'autre ne convient).
- **Hiérarchie** : 1) alertes de danger (gardien, poursuite) ; 2) récompenses (éclosion, Rebirth, niveau) ;
  3) actions du joueur (vol, ramassage, vente) ; 4) interface ; 5) ambiances. Un son de niveau supérieur ne doit jamais
  être masqué par un son de niveau inférieur.
- **Une source principale par famille**, pour garder un même « grain » :

| Famille | Source principale | Complément |
|---|---|---|
| Interface (clic, ouverture, confirmation, erreur) | SFXMint (« ui-click », « ui-pop », « short-ui-confirm ») | Kenney (CC0) pour l'erreur douce |
| Économie (orbes, vente, pièces) | SFXMint (« gem-collect », « coin-purse », « magic-sparkle ») | — |
| Œufs et récompenses | SFXMint (« egg-crack », « feedback-celebration », « level-up ») | — |
| Créatures (rugissements, ailes, souffle) | SFXMint + sons originaux `tools/synth_creature_sounds.py` | Freesound CC0 |
| Vol (vent, élan, décollage) | SFXMint (« wing-flap », « whoosh », « wind ») | Freesound CC0 |
| Ambiances des 12 biomes | Creator Store Roblox (ids seulement) | Freesound CC0, SFXMint (forêt) |
| Musique (jour, nuit, poursuite, arène) | Creator Store Roblox (ids seulement) | — |

## 2. Règles techniques
- **Niveaux** (conventions du métier, Roblox ne publie pas de cible) : crête ≤ −1 dBFS ; effets ponctuels et interface
  −14 à −18 LUFS ; musique −20 à −23 LUFS ; ambiances −24 à −28 LUFS. Normaliser **avant** l'envoi, puis équilibrer par
  les groupes de volume plutôt que son par son.
- **Mono** pour les sons placés dans le monde (créatures, orbes, ailes, feu). **Stéréo** pour l'interface, la musique
  et les ambiances de fond.
- **Durées** : interface ≤ 0,4 s audible ; ramassage ≤ 0,8 s ; récompenses 1 à 3 s ; boucles d'ambiance 30 à 90 s,
  avec raccord propre.
- **Variations** : 2 ou 3 prises pour tout événement répété (clic, ramassage, battement d'ailes, répétition de Force),
  plus une hauteur aléatoire de ±5 % en jeu.
- **Synchronisation** : l'attaque du son tombe sur l'image clé de l'animation. On utilise la version « trimmed » de
  SFXMint (silence de début retiré), ou on coupe le début, avec un attack ≤ 20 ms pour les impacts.
- **Groupes de volume** : le code actuel utilise des SoundGroups (« Effets »…). On garde Musique · Ambiance ·
  Effets · Interface · Créatures. Roblox recommande désormais AudioPlayer, AudioEmitter et AudioFader : migration
  possible plus tard, sur décision.
- **Portée 3D** (valeurs de départ en studs, à régler à l'écoute) : rugissement 20 à 400 · ailes et pas lourds 10 à 120 ·
  orbes 5 à 60 · interface et musique en 2D.
- **Roblox** : MP3, OGG, WAV ou FLAC, moins de 20 Mo et de 7 min, 48 kHz maximum. 100 envois gratuits par 30 jours
  sans vérification d'identité. Chaque envoi passe la modération et reste privé par défaut. Il faut donc privilégier
  les ids du Creator Store, qui ne consomment aucun envoi.

## 3. Licences et dépôt GitHub (public)
- **Fichiers autorisés dans le dépôt** : CC0 (SFXMint, Kenney, Freesound CC0, OpenGameArt CC0) et CC-BY, avec une
  ligne dans `SONS/CREDITS.md`. Les sons originaux de Claude aussi.
- **Jamais de fichier dans le dépôt** pour : Sonniss GDC, Pixabay, Mixkit, Zapsplat, 99Sounds, Soundly. Leurs
  licences interdisent la redistribution du fichier seul. Ils restent en local (dossier ignoré par git), et seul un
  manifeste (source, page, licence, empreinte, id Roblox) est versionné. Ils ne sont pas utilisés sans accord.
- **Creator Store Roblox** : utilisable dans le jeu seulement, sans téléchargement. Une vidéo de gameplay est permise
  si le son est celui du jeu. Le montage marketing avec cette musique n'est **pas** couvert : voir `MARKETING/06_audio/LICENCES.md`.
- **Exclus** : BBC RemArc (non commercial), Freesound CC-BY-NC et Sampling+, OpenGameArt CC-BY-SA et GPL, Uppbeat et
  Zapsplat gratuits (attribution et usage incompatibles), tout ce qui est payant (dont la génération IA de SFXMint)
  sans accord écrit.
- SFXMint indique que ses sons de bibliothèque sont **générés par IA** : à mentionner si une plateforme le demande.
- Fiche de chaque son retenu : `SONS/MANIFESTE.json` (à créer au premier téléchargement), avec événement, fichier, page
  source, licence, SHA256, traitement appliqué, LUFS mesuré, id Roblox, statut (candidat, retenu, intégré, écouté en jeu).

## 4. Processus (une étape à la fois)
1. Sélection candidate par événement : `SELECTION_V1.md` (fait).
2. Écoute par le propriétaire : `ecoute_selection_v1.html` (page locale), ou page d'écoute SFXMint créée à partir de
   `payload_listen_page.json` (demain après minuit UTC, ou dès la clé gratuite).
3. Avis de ChatGPT sur la cohérence (fiches de `POUR_CHATGPT/`).
4. Téléchargement des sons choisis (3 par jour, 10 par mois avec la clé gratuite), normalisation avec ffmpeg
   (`loudnorm`), vérification de l'empreinte, manifeste.
5. Envoi sur Roblox (place privée), test en jeu, écoute filmée sur accord. Le statut ne passe à « intégré » qu'après
   écoute réelle en jeu.
