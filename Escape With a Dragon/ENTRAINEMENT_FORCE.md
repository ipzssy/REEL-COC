# Entraînement de FORCE du personnage

> **REMPLACÉ le 2026-12-18 par la Piste draconique (`PISTE_DRACONIQUE.md`).** Document conservé comme historique.

Correction prioritaire du propriétaire (2026-12-16, GAME_DESIGN.md §0.1) : c'est le **personnage** qui s'entraîne
pour gagner de la Force, pas son dragon. Une station devant chaque base. **Gratuit et illimité**, sans limite
quotidienne. Progression équilibrée, animations et effets satisfaisants.

État : **écrit, NON TESTÉ EN JEU.** Toutes les valeurs sont **PROVISOIRES**.

## 1. Principe retenu

- Le niveau de Force reste **le même niveau qu'avant** : `profile.upgrades.Strength` (0 à 50). Les niveaux déjà
  achetés sont **conservés tels quels** ; aucune formule ne change (portage des œufs `Economy.carrySpeedFactor`,
  plancher F4 `Economy.carryFloor`, `Session.strength`, indicateur de risque, simulateurs).
- La Force **ne s'achète plus** au panneau : `GameConfig.Upgrades.Strength.Entrainement = true`. Le serveur refuse
  `BuyUpgrade("Strength")` avec un message ; la carte « Force » du panneau affiche « Station x / y » (bouton bleu,
  sans prix) et rappelle où s'entraîner. Mettre `Entrainement = false` rétablit l'achat en pièces (retour arrière).
- Une **répétition** = un mouvement complet à la station (flexion, poussée au-dessus de la tête, retour).
  Passer du niveau L−1 au niveau L demande `arrondi(10 + 0,22 × L^2,5)` répétitions.
- La progression vers le niveau suivant (`profile.forceTraining = { reps, total }`) est sauvegardée : une
  interruption ne perd rien. Champ créé à la demande par le service : **aucune migration de schéma nécessaire**
  (choix délibéré : d'autres chantiers touchent `ProfileSchema` en ce moment ; rien n'est supprimé ni converti).

### Courbe (cadence maximale : 1 répétition / 0,8 s)

| Niveau | Répétitions cumulées | Temps minimal cumulé | Prix cumulé de l'ancien achat |
|---|---|---|---|
| 5 | 73 | 1 min | 3,61 K |
| 10 | 334 | 4 min | 35,9 K |
| 15 | 1 069 | 14 min | 325 K |
| 20 | 2 648 | 35 min | 2,91 M |
| 25 | 5 509 | 73 min | 26,0 M |
| 30 | 10 143 | 135 min | 233 M |
| 35 | 17 097 | 228 min | 2,08 B |
| 40 | 26 964 | 360 min | 18,6 B |
| 50 | 58 016 | 774 min (12,9 h) | 1,49 T |

Par niveau : 10 répétitions (niv. 1), 22 (niv. 5), 80 (niv. 10, ≈ 1 min), 404 (niv. 20, ≈ 5 min), 1 094 (niv. 30,
≈ 15 min), 2 236 (niv. 40, ≈ 30 min), 3 899 (niv. 50, ≈ 52 min).

## 2. Vérification par simulation (chiffres mesurés, jamais inventés)

Outil : `tools/sim_force.luau` (s'appuie sur `tests/progression_sim`, modèle « v10 », règle « porte ×1,2 »,
valeurs actuelles = configuration M0 de `tools/analyse_cq_eco.luau`, profils gratuits base / prudent / explorateur,
12 graines chacun, 50 h de jeu). Hypothèse « entraînement » : la Force est gratuite, mais le niveau L n'est disponible
qu'après son temps minimal cumulé divisé par la **part du temps de jeu passée à la station** (5 % = 3 min par heure,
10 % = 6 min par heure). Résultats bruts : `CAPTURES/entrainement_force/sim_*.txt`.

Limite connue : le temps passé à la station n'est pas retiré du temps de vol d'œufs du simulateur (5 à 10 % du temps
de jeu). NB : la ligne « Entraînement cumulé » des fichiers `sim_*_achat.txt` correspond à un premier réglage
(pente 0,27) ; les résultats « ACHAT » n'en dépendent pas.

### Temps de jeu médian pour atteindre un niveau de Force

| Niveau | Achat — base | Achat — explorateur | Achat — prudent | Entraînement 5 % | Entraînement 10 % |
|---|---|---|---|---|---|
| F10 | 6,8 h | 5,7 h | 3,5 h | 1,5 h | 0,8 h |
| F15 | 10,4 h | 8,2 h | 5,5 h | 4,8 h | 2,4 h |
| F20 | 13,8 h | 11,7 h | 6,9 h | 11,8 h | 5,9 h |
| F25 | 27,0 h (8/12) | 26,8 h (6/12) | 12,1 h (11/12) | 24,5 h (12/12) | 12,3 h (12/12) |
| F30 | 34,8 h (1/12) | 48,9 h (1/12) | 23,5 h (9/12) | 45,1 h (12/12) | 22,6 h (12/12) |
| F35 | jamais en 50 h | jamais | 44,5 h (4/12) | jamais | 38,0 h (12/12) |

(Les temps d'entraînement sont identiques pour les trois profils : le niveau gratuit est pris dès qu'il est disponible.)

Lecture :
- **6 min par heure à la station (10 %)** : la Force progresse au moins aussi vite qu'avant pour les trois profils
  (F25 : 12,3 h contre 12,1 h pour le profil prudent, égalité à 0,2 h près ; tout le reste est plus rapide).
- **3 min par heure (5 %)** : plus rapide que l'achat pour les profils base et explorateur jusqu'à F25 ; plus lent que
  le profil prudent au-delà de F15 (le prudent achetait beaucoup de Force).

### Progression globale (médianes)

| Profil, à 50 h | Achat | Entraînement 5 % | Entraînement 10 % |
|---|---|---|---|
| base : Renaissances / gagné / Force | 46 / 10,3 T / 26 | 47 / 9,97 T / 30 | 44 / 9,26 T / 37 |
| explorateur | 46 / 9,36 T / 25 | 48 / 12,9 T / 30 | 49 / 13,5 T / 37 |
| prudent | 48 / 16,8 T / 34 | 48 / 16,2 T / 30 | 48 / 16,4 T / 37 |

Biome volé médian : 12 à 10 h dans tous les cas (inchangé). Écarts de Renaissances et de gains : de l'ordre du bruit
entre graines (12 graines). Aucune simulation n'atteint la Force 50 en 50 h de jeu : le plancher F4 (au plus −50 %
grâce à la Force) reste un objectif de fin de partie, comme avant.

**Portage des œufs lourds** : la formule est inchangée ; seule la date d'obtention des niveaux change. À 10 % de temps
à la station, un joueur a médianement 37 niveaux à 50 h (contre 25 à 34 avant). Un joueur qui ne fait **que** s'entraîner
peut atteindre la Force 50 en 12,9 h de répétitions continues (avant : 1,49 T pièces). Si c'est trop rapide, il suffit
d'augmenter `RepsPente` (Config/EntrainementForce) : la simulation se relance en une commande.

Commande : `SANS_ACHAT=1 lune run tools/sim_force.luau base 1 12 0.05,0.1` (sans `SANS_ACHAT` : référence « achat » en plus).

## 3. Serveur (`Services/ForceService`)

- 4 stations construites au démarrage, `workspace.Monde.StationsForce.StationForce1..4`, à
  `Layout.Bases[i] * CFrame.new(Layout.Local.Entrainement)` (aucune coordonnée en dur : suit la compaction du village).
  Modèle original en pièces Roblox : estrade ronde posée au sol (y = 0), tapis, anneau de braise, râtelier en bois
  avec quatre poids de pierre, monolithe runique (rune qui s'allume), panneau « Force / Gratuit ».
- Démarrage : invite de proximité « S'entraîner (gratuit) » (clavier E, manette, toucher), ou remote `ForceTraining("start")`.
- Remote unique `ForceTraining("start" | "rep" | "stop")` via `Guard.on` (6 messages/s max).
- Chaque répétition est validée par le serveur : séance ouverte, distance horizontale ≤ 12 + 3 studs, pas d'œuf porté,
  pas de monture, pas d'entraînement de vol, **cadence** par seau de jetons (1 répétition / 0,8 s, crédit max 2 pour la
  gigue réseau). Un message = **une** répétition au plus : aucun rattrapage, **aucun gain hors ligne**.
- Séance close : éloignement, œuf ramassé, monture, 6 s sans répétition, personnage réinitialisé, départ.
- Niveau gagné : `upgrades.Strength + 1`, notification « Force niveau N ! Tu portes X kg sans ralentir. », synchronisation.
- Attributs du joueur : `ForceStation`, `ForceRep`, `ForceNiveau`, `ForceReps`, `ForceBesoin`, `ForceProgres`,
  `ForceNiveauGagne`.

**Choix : toutes les stations sont ouvertes à tous** (`AnyBase = true`). Raisons : l'entraînement est gratuit et le gain
est personnel (rien n'est pris au propriétaire de la base) ; aucun joueur ne bloque un autre (pas de place unique, chacun
s'entraîne sur l'estrade) ; un joueur qui revient d'un biome peut s'arrêter à la station la plus proche ; plus de vie
dans le village. `AnyBase = false` réserve chaque station à sa base (réglage prêt).

## 4. Client (`Controllers/ForceFx`)

- **Animation procédurale** (Motor6D.Transform, R15 et repli R6), jouée par chaque client pour tous les joueurs à
  l'entraînement : garde à la poitrine avec respiration, flexion, poussée explosive au-dessus de la tête, tenue, retour
  (0,72 s). Une barre de pierre runique (disques de basalte, runes de braise) suit les mains. Aucun fichier d'animation
  à téléverser.
- **Chaque répétition validée** : gerbe d'étincelles à la barre, onde de braise sur l'estrade, « +1 » flottant, rune du
  monolithe qui pulse, petite secousse de caméra (joueur local), son. Aura de braises aux pieds, plus dense quand la
  jauge se remplit.
- **Niveau gagné** : colonne de lumière qui jaillit, triple onde, 60 étincelles, grand « FORCE NIV. N ! », gong.
- **Panneau** (joueur local) : niveau actuel → suivant, jauge « reps / besoin », aide selon l'appareil, bouton
  SOULEVER (maintien = enchaîner), bouton Arrêter.
- **Commandes** : PC clic gauche ou E (maintien), Q pour arrêter ; tactile bouton SOULEVER ; manette R2 ou X, B pour
  arrêter. Marcher arrête la séance. Le client est cadencé comme le serveur.
- Sons originaux : `tools/synth_force_sounds.py` → `blender/force/force_repetition.wav`, `force_niveau.wav`
  (à téléverser, puis coller les identifiants dans `Config/EntrainementForce.SonRepetition / SonNiveau` ; vides = silence).

## 5. Fichiers

Nouveaux : `Shared/Config/EntrainementForce.luau`, `Shared/Logic/EntrainementForce.luau`,
`tests/entrainementforce.spec.luau`, `Services/ForceService.luau`, `Controllers/ForceFx.luau`, `tools/sim_force.luau`,
`tools/synth_force_sounds.py`, `blender/force/*.wav`, ce document.
Modifiés : `GameConfig.Upgrades.Strength` (champ `Entrainement`), `UpgradeService` (refus d'achat), `Net.luau`
(remote `ForceTraining`), `UI/Ecrans/Ameliorations.luau` (carte Force), `tests/run.luau` (nouvelle suite).

## 6. À valider par le propriétaire

1. La Force ne s'achète plus du tout en pièces (proposé) — ou achat ET entraînement ?
2. Courbe : 12,9 h de répétitions pour la Force 50 ; 35 min pour la Force 20. Plus lent / plus rapide ?
3. Stations ouvertes à tous (proposé) ou chacun la sienne ?
4. Confusion possible avec l'ancienne « station d'entraînement de vol » (vitesse, payante, à dos de dragon, au
   village) : la garder telle quelle, la renommer, ou la transformer ?
