# OUTILS_EXTERNES.md — environnement de production (mis en place le 2026-12-17)

À relire au début de chaque conversation qui touche aux interfaces, aux sons, aux modèles ou aux tests.
**Aucune clé, aucun jeton, aucun mot de passe dans ce dépôt (public).**

## Rôle de chaque outil
| Outil | Rôle | État au 2026-12-17 |
|---|---|---|
| Claude Code | Programmation, coordination, documentation | en service |
| Figma (MCP officiel) | Lecture de maquettes (offre gratuite : pas d'écriture) | installé, **connexion du compte à faire par le propriétaire** |
| Blender (`-b` uniquement) | Modèles et animations, voir `TRIPO_BLENDER_PIPELINE.md` | en service |
| SFXMint (MCP) | Effets sonores CC0 | installé, recherche **testée et fonctionnelle** ; téléchargement bloqué sans clé |
| Roblox Studio (MCP) | Intégration et tests, place privée 106636963352161 seulement | en service |
| GitHub (REEL-COC) | Sauvegardes et documentation | en service |
| SVG / HTML → PNG (Edge sans fenêtre) | Création des interfaces par Claude, chaîne principale proposée | **testée** le 2026-12-17 |
| Penpot (MCP officiel) | Canevas des écrans (chaîne validée le 2026-12-17) | **installé**, connexion du compte à faire par le propriétaire |
| ChatGPT | Game design, stratégie, contrôle qualité (via le propriétaire) | consulte GitHub par `POUR_CHATGPT/` |

## Figma
- Installation faite : `claude plugin install figma@claude-plugins-official` → plugin `figma` v2.2.211, portée utilisateur
  (tous les projets). Il apporte le serveur `https://mcp.figma.com/mcp` et les skills Figma (figma-use, etc.).
- État vérifié (`claude mcp list`) : `plugin:figma:figma … ! Needs authentication`.
- **Connexion (à faire une seule fois par le propriétaire)** : dans un terminal, lancer `claude`, taper `/mcp`, choisir
  `plugin:figma:figma`, « Authenticate », puis cliquer « Allow access » sur la page Figma qui s'ouvre. Message attendu :
  « Authentication successful ». Rien d'autre à autoriser ; ne rien payer.
- Les outils Figma n'apparaissent que dans une **nouvelle conversation** après la connexion.
- **Limites de l'offre gratuite (Starter), doc officielle lue le 2026-12-17** :
  - 20 appels d'outils **par mois** (siège View ou Collab) ;
  - l'écriture dans le canevas (`use_figma`, création de maquettes) est réservée aux plans Professional, Education,
    Organization et Enterprise, avec un siège Full pour écrire hors des brouillons ;
  - exports Starter limités (vidéo 30 i/s, 1920 × 1080).
  → En gratuit, Figma MCP sert surtout à **lire** des maquettes faites à la main par le propriétaire dans Figma
  (contexte, captures, export d'images). Créer les maquettes par Claude exige un abonnement : **décision du propriétaire**.
- Export vers Roblox : `download_assets` (PNG/SVG, URL temporaires) puis l'outil Studio `upload_image`, qui accepte
  directement les URL d'images Figma (`https://www.figma.com/api/mcp/asset/...`) et renvoie des `rbxassetid`.
  Puis noter chaque id dans `blender/ASSET_IDS.md`. Non testé tant que Figma n'est pas connecté.
- Espace de travail prévu (PROVISOIRE, à créer après connexion et accord ; la refonte artistique n'est pas lancée) :
  fichier « Escape With a Dragon — Interfaces », pages : 00 Fondations (couleurs, typographies, icônes) · 01 Composants ·
  02 HUD · 03 Inventaire · 04 Boutique · 05 Index · 06 Rebirth · 07 Échanges · 08 Incubateurs · 09 Améliorations ·
  10 Classements · 11 Prototypes et transitions. Cadres par écran : PC 1920 × 1080, téléphone paysage 844 × 390,
  tablette 1180 × 820, console 1920 × 1080 (zone sûre 5 %). Références : `UI_DESIGN.md`, `REFERENCES/maquettes/`.

## SFXMint
- Installation faite : `claude mcp add --scope user --transport http sfxmint "https://sfxmint.com/mcp?ref=claude-code"`.
  État vérifié : `√ Connected`.
- Test réel du 2026-12-17 (requêtes directes au serveur) : `initialize` OK (sfxmint 1.13.0), 18 outils listés,
  16 recherches `search_sounds` réussies → `SFXMINT_BIBLIOTHEQUE.md`. Téléchargement sans clé : **refusé (429,
  download_limit)**, comme prévu par la doc.
- **Clé gratuite (à faire par le propriétaire)** : créer un compte gratuit sur https://sfxmint.com/key (sans carte),
  créer une clé, puis la mettre dans une variable d'environnement Windows, jamais dans un fichier du dépôt :
  `setx SFXMINT_API_KEY "<la clé>"`. Ensuite Claude remplace le serveur par la version avec en-tête
  `Authorization: Bearer ${SFXMINT_API_KEY}` (la clé reste dans la variable, Claude ne la recopie nulle part).
- Limites gratuites : sans clé 20 appels par jour ; avec clé gratuite 100 appels par jour, 3 téléchargements par jour
  (site et API ensemble), 10 par mois via MCP. Génération de sons par IA : **payante uniquement** → interdite sans accord.
- Licence : bibliothèque en **CC0 1.0** (usage commercial libre, jeux compris, sans attribution), y compris en gratuit.
  Les sons générés par IA ne sont **pas** CC0 (usage dans nos projets, pas de revente des fichiers seuls). Le site
  indique que ses sons de bibliothèque sont générés par IA. Les règles propres à Roblox ne sont pas citées par SFXMint.
- Méthode : chercher → `create_listen_page` (le propriétaire écoute et choisit) → `get_picks` → télécharger → normaliser
  et convertir → envoyer sur Roblox (place privée) → id dans `blender/ASSET_IDS.md` → licence dans `AUDIO.md`.

## Ajouts du 2026-12-17 (après relecture par ChatGPT)
- Alternatives gratuites à Figma, comparatif et recommandation : `OUTILS_DESIGN_ALTERNATIVES.md`.
- Sons : charte `SONS/CHARTE_SONORE.md`, sélection triée `SONS/SELECTION_V1.md`, page d'écoute locale
  `SONS/ecoute_selection_v1.html`, données de la page SFXMint `SONS/payload_listen_page.json`.
  SFXMint : 20 appels par jour sans clé, remise à zéro à minuit UTC ; limite atteinte le 2026-12-17.
- Accès de ChatGPT : `POUR_CHATGPT/LIRE_MOI.md` ; index régénéré par `python tools/index_ressources.py`.

## Penpot (installé le 2026-12-17, chaîne Penpot + HTML/CSS + SVG + Blender validée)
- Commande : `claude mcp add --scope user --transport http penpot https://design.penpot.app/mcp/stream`. La portée
  « utilisateur » rend Penpot disponible dans toutes les conversations. Doc : https://help.penpot.app/mcp/
- État vérifié : `! Needs authentication`. Aucun outil Penpot disponible avant la connexion.
- **À faire une fois par le propriétaire (autorisations personnelles)** :
  1. créer un compte gratuit sur https://design.penpot.app ;
  2. dans Penpot : Your account → Integrations → MCP Server → Status « Enabled » ;
  3. dans un terminal, lancer `claude`, puis `/mcp` → `penpot` → Authenticate → vérifier le nom du client et le compte →
     « Allow access » (aucune clé à copier) ;
  4. ouvrir un fichier Penpot (par exemple « Escape With a Dragon — Interfaces ») → barre d'outils **MCP → Connect**,
     et garder cet onglet ouvert et actif (l'épingler).
- Ensuite, dans une **nouvelle conversation**, Claude teste : création d'une maquette, modification, export PNG.
- Limites du mode distant : pas d'import d'image depuis un fichier local, export limité (pas d'écriture directe sur le
  disque). Les PNG de `UI/*/export/` sont donc insérés par le code (SVG en ligne) ou à la main.
- Le cloud gratuit garde 7 jours d'historique : archive `.penpot` à mettre dans `UI/penpot/` après chaque séance.
- Couleurs à importer dans Penpot : `UI/jetons_v2.json`.
