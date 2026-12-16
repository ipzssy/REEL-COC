# Arène — préparation de la phase 6 (Refonte V2)

> **Statut (2026-12-16) : PRÉPARATION SEULEMENT.** Rien n'est intégré au jeu, aucun fichier de `src/`, `tests/` ni
> des catalogues n'a été modifié, rien n'a été testé dans Roblox Studio. **Toutes les valeurs sont PROVISOIRES.**
> Les chiffres d'équilibrage ci-dessous sortent du script `simulation/experiences.py` (fichier généré :
> `resultats/RESULTATS.md`) ; aucun n'a été estimé à la main.

Sources relues : `CLAUDE.md`, `DECISIONS.md`, `GAME_DESIGN.md`, `AUDIT_REFONTE_V2.md` (§5 dépendances, §7 phase 6),
`REFONTE_V2_INSTRUCTIONS.md` §23-24 (le brief original `CAHIER_DES_CHARGES_ORIGINAL.md` ne contient ni « arène », ni
« duel », ni « combat » : la source de l'arène est la consigne V2), `REFERENCES/DIRECTION_ARTISTIQUE_V2.md`,
`DRAGON_DATABASE.json`, `MUTATIONS.json`, `MONETIZATION.md`, `SHOP_DESIGN.md`, la maquette future
`CAPTURES/phase2_preparation/maquettes_v2/complementaires/RC_10_arene_PC.png`, `ProfileSchema.luau`, `Guard.luau`,
`Net.luau`, `Layout.luau`, `MutationStats.luau`, `GameConfig.DragonUpgrades`.

## Fichiers de ce dossier

| Fichier | Contenu |
|---|---|
| `README.md` | ce document (règles, équilibrage, Colisée, architecture, décisions) |
| `simulation/combat_arene.py` | formule de combat de référence et duel simulé au pas de 0,1 s (réglages v0 et v1) |
| `simulation/experiences.py` | expériences E0 à E5 sur les 93 dragons réels (graines fixes, ~11 min ; `rapide` ≈ 3 min) |
| `simulation/reference_deterministe.py` | 20 duels sans aucun hasard → fichier d'or pour le futur test Lune |
| `resultats/RESULTATS.md` | tous les tableaux, GÉNÉRÉ par le script |
| `resultats/*.csv` | données brutes (par dragon, famille, élément, mutation, saison simulée…) |
| `resultats/reference_duels_deterministes.csv` | 20 duels de référence (vainqueur, durée, PV restants) |
| `maquettes/dessiner_maquettes.py` | dessin PIL des maquettes (formes et emblèmes originaux, aucune ressource externe) |
| `maquettes/01_colisee_vue_ensemble.png` | plan de principe du Colisée, cotes en studs, coupe, légende |
| `maquettes/02_combat_ordinateur.png` | écran de combat, ordinateur 1600 × 900 |
| `maquettes/03_combat_telephone.png` | écran de combat, téléphone paysage 844 × 390 (rendu ×2) |
| `maquettes/04_rangs_et_classement.png` | 8 rangs, profil, récompenses déterminées, classement |
| `maquettes/05_roue_elements_capacites.png` | roue des 14 éléments, 12 capacités de famille, 14 ultimes |

Relancer : `cd PREPARATION/ARENE/simulation && python experiences.py` puis `python reference_deterministe.py` ;
`cd ../maquettes && python dessiner_maquettes.py`.

---

## 1. Règles du duel

### 1.1 Principe
- **Duel 1 contre 1 uniquement** (2c2, tournois, boss, courses : seulement après validation, consigne V2 §23).
- Chaque joueur choisit une **équipe de 3 dragons** (structure `combat.team` déjà prévue dans `ProfileSchema.defaultsV2`).
- Match en **2 manches gagnantes** (3 au maximum). Avant chaque manche, sélection simultanée et cachée (10 s) d'un
  dragon de l'équipe non encore utilisé ; à défaut, le serveur prend le premier disponible.
- Manche : 75 s au maximum (durée simulée moyenne **24,6 s**, médiane 23,3 s, max 57,7 s → un match dure 1 à 2 min).
  Au temps écoulé : victoire au pourcentage de PV restants ; égalité stricte = manche nulle.
- **Aucune perte en cas de défaite** : ni dragon, ni pièce, ni objet, ni médaille déjà gagnée. Les dragons engagés
  restent sur leurs perchoirs et **continuent de produire** (le combat utilise une copie de leurs statistiques).
- **Aucun pari, aucune mise**, aucune récompense aléatoire (pas de coffre, pas de tirage).
- Quitter en cours de match : défaite enregistrée en duel classé (sans perte matérielle), rien en duel amical.
  Déconnexion : 20 s de reconnexion, sinon même règle.

### 1.2 Déroulé d'une manche (ce que voit le joueur)
1. Les deux dragons entrent par les portes de l'Aube et du Crépuscule et se posent sur leurs plots.
2. **L'attaque de base est automatique** (cadence = vitesse de combat) : un débutant n'est jamais immobile.
3. Le joueur dispose de **3 actions** :
   - **Esquive** : 0,5 s d'invulnérabilité ; recharge 4 s ÷ vitesse.
   - **Capacité** (propre à la **famille**) : recharge 7 s, **préparation visible 0,6 s** (cercle rouge au sol + son).
   - **Ultime** (propre à l'**élément**) : jauge remplie par les coups donnés (+7, +10 pour une capacité) et reçus
     (+5) ; préparation visible 1 s.
4. Toute capacité ou ultime adverse est **annoncée** (télégraphe) : esquiver au bon moment est la compétence centrale.
   Placer sa capacité quand l'esquive adverse est en recharge est la compétence avancée.
5. Aucun coup critique, aucun tirage : **les dégâts sont déterministes** (seules les décisions des joueurs varient).

### 1.3 Commandes identiques sur tous les appareils
| Action | Ordinateur | Manette | Téléphone / tablette |
|---|---|---|---|
| Esquive | Espace | B | gros bouton bleu (≥ 88 px réels) |
| Capacité | Q ou clic gauche | X | gros bouton orange |
| Ultime | E ou clic droit | Y | gros bouton violet (le plus grand) |
| Choisir le dragon de la manche | 1 / 2 / 3 ou clic | croix directionnelle + A | toucher la carte |
| Quitter | Échap → confirmer | Menu → confirmer | bouton « Quitter (sans perte) » à gauche |

Même ordre et mêmes couleurs partout. Pas de déplacement libre dans l'arène (choix volontaire : simplicité, équité
tactile, pas de problème de collision avec les grandes ailes). À implémenter avec l'**Input Action System** de Roblox
(conseil du MCP Studio : utiliser les systèmes intégrés) ; repli `ContextActionService` si nécessaire.
Accessibilité : option « réduire les effets » (pas de plan rapproché, flashs atténués), télégraphes doublés d'un son
et d'une forme (pas seulement la couleur), esquive « assistée » facultative en duel amical uniquement.

### 1.4 Modes
| Mode | Adversaire | Points de rang | Médailles | Proposition |
|---|---|---|---|---|
| **Duel amical** | un joueur présent sur le serveur (invitation) | non | participation seulement, plafonnée | phase 6a |
| **Duel classé contre un Reflet** | copie asynchrone de l'équipe d'un vrai joueur de cote proche, pilotée par l'IA à la compétence correspondant à sa cote | oui | oui | **phase 6a (recommandé)** |
| **Duel classé en direct** | joueur d'un autre serveur (file MemoryStore + téléportation vers une place « Colisée ») | oui | oui | phase 6b, si validé |
| **Entraînement** | mannequin IA réglable | non | non | phase 6a |

Pourquoi les Reflets d'abord : un serveur ne compte que **4 joueurs** ; un classement en direct demande une file
inter-serveurs et une téléportation (le joueur quitte sa base ; sa production passe au régime hors ligne de 60 %).
Les Reflets donnent un adversaire **instantané**, sans attente, sans quitter sa base, et le joueur copié **ne perd
rien** (il gagne seulement une petite part de médailles si son Reflet gagne, plafonnée).

### 1.5 Matchmaking
- **Cote cachée** (Elo, K = 32, départ 1 000) distincte des **points de rang** affichés.
- Recherche dans une fenêtre de ±50 points de cote, élargie de +25 toutes les 5 s (plafond ±300) ; même adversaire
  interdit plus de 2 fois par heure (anti-arrangement). Simulation E5 : écart moyen de cote entre adversaires 17 points.
- Contrainte secondaire : écart d'**indice de combat** moyen d'équipe ≤ 15 % quand c'est possible (l'indice est
  affiché sur chaque carte, voir §2).

### 1.6 Rangs, médailles, récompenses, classements
- 8 rangs : **Bronze → Argent → Or → Émeraude → Saphir → Rubis → Champion draconique → Maître primordial**.
  Seuils provisoires (points = cote) : 0 / 1 025 / 1 075 / 1 125 / 1 175 / 1 225 / 1 290 / 1 360.
- **Option A (recommandée)** : une défaite retire des points, mais **jamais sous le palier déjà atteint** (on ne
  redescend pas de rang). **Option B** : une défaite ne retire jamais rien. La simulation tranche nettement :
  avec B, 64 % des joueurs finissent Maître primordial et le rang suit le temps de jeu (corrélation 0,95 avec le
  nombre de matchs) au lieu de la maîtrise (0,14). Avec A : 0,56 avec la compétence, 0,38 avec le nombre de matchs.
  ⚠ Les seuils doivent encore être recalibrés : avec A, 8 % des joueurs simulés finissent Maître primordial
  (objectif proposé : ~1 %) et 29 % restent Bronze.
- **Médailles draconiques** (monnaie d'arène, jamais vendue) : victoire 12, défaite 5 (la participation compte),
  première victoire du jour +25, Reflet victorieux +2 pour son propriétaire ; **plafond 600 par semaine** (récompenser
  la maîtrise, pas le temps excessif).
- **Récompenses déterminées** : catalogue fixe et visible (bannières, titres, traînées, socle de perchoir en blason,
  selle de parade, statue au Colisée pour les Maîtres primordiaux de fin de saison). Cosmétiques/honorifiques
  uniquement ; aucun avantage de combat ; rien n'est vendu en Robux. Un emplacement de bonus économique « arène » existe
  déjà à 0 % (`econBonuses`) : il le reste tant que l'économie ne l'a pas simulé.
- **Saisons** de 6 semaines (proposition) : remise à zéro douce (cote ramenée à mi-chemin de 1 000) ; récompense de fin
  de saison selon le plus haut rang atteint (déterminée).
- **Classements globaux** : combattants (points de rang de la saison) et rang le plus haut ; `OrderedDataStore` par
  saison (`Arene_S1_Points`), rafraîchi toutes les 5 min (`GetSortedAsync`, page de 100), plus le classement des
  présents déjà existant. **Aucun classement de dépenses ni de temps de jeu.** Comptes de test et mode propriétaire
  exclus (règle admin existante).

---

## 2. Statistiques, capacités et formule (PROVISOIRE, réglage v1)

### 2.1 Formule
```
P_eff  = puissance de l'espèce (baseStats.power, 9 à 152 dans le catalogue) × (1 + powerBonus de la mutation / 500)
R      = (P_eff / 10) ^ alpha × (1 + 0,001 × (niveau individuel − 1))        alpha = 0,02 (harmonisation)
PV     = 1 200 × R × famille.pv
ATQ    =    60 × R × famille.atq
DEF    =    40 × R × famille.def × (1 + (force de l'espèce − force moyenne de sa rareté) / 40)
VIT    = famille.vit × (1 + (vitesse de l'espèce − 16,5) / 60)
Dégâts = ATQ × multiplicateur × affinité × 100 / (100 + DEF)  × (1 − bouclier)
Indice de combat affiché = 100 × R × (pv × atq × def × VIT)^(1/4)
```
Correspondance avec la consigne V2 §23 : PV, puissance (ATQ), défense, vitesse, capacité spéciale (famille),
ultime (élément), affinité (roue).

**Pourquoi alpha si petit ?** Le duel est une course aux dégâts : un avantage de quelques % sur PV et ATQ à la fois se
transforme en victoire quasi certaine. Balayage E1 (Primordial contre Commun, compétence égale) : alpha = 1 (stats
brutes, écart de PV ×14,6) → 100 % ; 0,05 → 95 % ; 0,03 → 82 % ; **0,02 → 73,2 %** ; 0 → 47,2 %. Alpha = 0,02 est la
plus grande valeur qui respecte le critère fixé (Primordial 60-75 % à compétence égale, ET un Commun piloté par un
expert bat un Primordial piloté par un débutant au moins une fois sur deux : 66,8 %).
Conséquence : la rareté donne ~7 % de statistiques en plus ; l'identité des raretés hautes passe par la
silhouette, les effets et l'indice affiché, pas par une domination chiffrée.

### 2.2 Roue des éléments (14 éléments du catalogue)
Eau → Feu → Glace → Nature → Terre → Foudre → Métal → Cristal → Poison → Vent → Lumière → Ténèbres → Cosmos → Néant →
(Eau). Chaque élément domine le **suivant** : ×1,15 donnés, ×0,90 subis. Une force, une faiblesse : lisible par un
enfant, montrée avant chaque manche (« Glace bat Nature · ta faiblesse : Feu »).

### 2.3 Capacités de famille (12 archétypes) et ultimes d'élément (14) — v1
Tableau complet et lisible : `maquettes/05_roue_elements_capacites.png` ; valeurs dans `combat_arene.py`
(`FAMILLES_V1`, `ULTIMES_V1`). Exemples : Hydre « Triple morsure » ×2,3 ; Serpentin « Étreinte céleste » ×1,4 +
étourdit 0,7 s ; Behemoth « Charge cuirassée » ×1,6 + bouclier 25 % 4 s ; Raie « Vol plané » ×1,3 + évite la prochaine
attaque (2,5 s) ; Feu « Brasier royal » ×3 + brûlure ; Vent/Néant ×4 avec zone large (esquive deux fois plus dure).
Chaque capacité s'appuie sur une animation de la phase 3 (piqué, étreinte, charge, plané…).

---

## 3. Équilibrage : résultats de la simulation (tous PROVISOIRES)

Méthode : duel complet au pas de 0,1 s, mêmes règles que §1-2 ; joueurs simulés par une **compétence** (0 à 1 :
réaction aux télégraphes, esquives non gaspillées, capacités placées quand l'esquive adverse recharge). Graines fixes.
Contrôle E0 : même dragon contre lui-même → 51,1 % pour le premier joueur (4 000 manches, attendu 50 %).

### 3.1 Taux de victoire par rareté (tournoi complet des 93 dragons, compétence égale, v1, alpha 0,02)
Commun 34,2 % · Peu commun 43,1 · Rare 47,5 · Épique 51,6 · Légendaire 48,0 · Mythique 61,9 · Divin 57,0 ·
Cosmique 61,5 · Céleste 65,2 · Transcendant 60,1 · Secret 55,8 · Primordial 56,2 %.
→ La rareté compte sans écraser ; **non monotone** au-dessus de Mythique (effet des familles et des vitesses
d'espèce, cf. 3.3).

### 3.2 Compétence contre rareté (E4, contre un Légendaire de compétence 0,5)
Commun : 13 % (compétence 0,1) → 59 % (0,9) · Légendaire : 33 % → 76 % · Primordial : 36 % → 89 %.
→ La compétence pèse plus que la rareté : un expert avec un Commun bat un joueur moyen avec un Légendaire.

### 3.3 Familles et éléments
- **Kits purs** (E2c, 12 familles × 14 éléments à statistiques identiques) : v0 très déséquilibré (Raie 76,0 %,
  Astral 35,1 %, Eau 67,0 %, Néant 33,5 %) ; **v1 : toutes les familles entre 45,5 et 54,8 %**, éléments entre
  42,1 et 56,4 % (restent un peu hors de 44-56 % : Néant 42,1, Ténèbres 43,4, Cosmos 56,4).
- **Catalogue réel** (E2b, duels entre dragons de même rareté) : déséquilibres restants **Hydre 37,8 %**,
  **Astral 62,5 %**, **Raie 60,3 %**, Serpentin 56,3 %, Behemoth 43,5 % ; éléments **Néant 32,5 %**, Cosmos 59,8 %,
  Lumière 59,7 %, Eau 58,9 %. Ces écarts n'existent pas dans les kits purs : ils viennent des **variations d'espèce**
  (vitesse ±9 %, force) et des petits effectifs (Astral : 6 dragons, Néant : 6). Correction proposée pour le prochain
  passage : diviser par deux l'effet de la vitesse d'espèce (`/60` → `/120`), puis re-simuler.
- Réglages v0 → v1 (justifiés par E2c v0) : Raie (l'esquive automatique durait jusqu'au coup suivant → 2,5 s),
  Plume (soin 10 → 8 %), Serpentin (étourdissement 1 → 0,7 s), Hydre, Spectral, Cristallin, Draconet, Quadrupède,
  Astral, Amphiptère ; ultimes de soin 12 → 6 %, étourdissements 1,5 → 0,9 s, Vent/Néant ×3,2 → ×4, Glace ×3,5.

### 3.4 Mutations (E3) — déséquilibre de la règle actuelle
La règle actuelle `MutationStats.power` ajoute un bonus **plat** (+5 à +50). Le même dragon muté contre lui-même
non muté : Or 50,8 % … Galactique 59,2 %, Spectral 61,0 %, **Astral 62,7 %**. Pour un Commun (puissance 9), +50 le
porte à 59, le niveau d'un **Légendaire**. Règle proposée pour l'arène : multiplicative `P × (1 + bonus/500)` →
effet quasi nul (49,4 à 50,0 %). Les mutations deviennent en arène une **signature visuelle** (aura, traînée,
couleur de l'ultime), pas un avantage — cohérent avec « pas d'avantage payant décisif » (fioles vendues prévues).

### 3.5 Niveau individuel (amélioration existante, +12 %/niv. en production)
Même dragon niveau 30 contre niveau 1 : +0,4 %/niv. → 90,1 % ; +0,2 % → 80,2 % ; **+0,1 % (retenu) → 68,8 %**.
Commun niveau 30 contre Primordial niveau 1 : 23,8 % avec +0,1 %/niv. Même à +0,1 %, le niveau reste sensible :
⚠ à arbitrer (le niveau s'achète en pièces, pas en Robux).

### 3.6 Saison simulée, avantage payant (E5, 400 joueurs, 15 % de « payeurs » avec +2 raretés)
- Cote cachée : corrélation 0,70 avec la compétence, 0,49 avec l'indice de l'équipe, −0,02 avec le temps de jeu.
- Payeurs : 53,6 % de victoires contre 49,4 % ; régression : +2 raretés ≈ **+56 points de cote ≈ +0,11 de
  compétence**. Avantage mesurable, **non décisif** (le matchmaking le compense en partie). Pour le supprimer
  totalement : alpha = 0 en classé (les raretés ne différeraient plus que par leur kit) — décision à prendre.

### 3.7 Limites honnêtes de la simulation
- Le joueur est un modèle (probabilités de réaction), pas un humain ; la latence réseau n'est pas simulée.
- Les animations réelles (durées de préparation, lisibilité des télégraphes) peuvent changer l'équilibre : tests
  avec de vrais joueurs indispensables.
- L'ordre des manches et le choix des dragons sont aléatoires dans E5 (pas de stratégie de sélection).
- Les seuils de rangs sont calibrés sur une population simulée de 400 joueurs.

---

## 4. Le Colisée des Blasons

Maquette : `maquettes/01_colisee_vue_ensemble.png` (plan de principe, coupe, légende).

### 4.1 Emplacement
- **Au nord du village**, centre proposé `(0, 0, 380)`, accès par une allée monumentale entre les bases 3 et 4
  (bases à x = ±170, z = 180, emprise 110 × 110 → couloir libre de x = −115 à +115). Le village actuel s'arrête vers
  z = 260 : **le terrain doit être étendu** (à vérifier dans Studio : relief, cascades `VFALLS`, streaming).
- Alternative si la zone nord est refusée : à l'ouest de l'entrée sauvage, symétrique de la station d'entraînement
  (x = −80, z = −120), mais l'emprise y est trop petite (Colisée réduit à Ø 100).
- Prévu dans la dépendance de l'audit : « Village refait → Grotte du Dragon oublié, colisée de l'arène ».

### 4.2 Architecture (fantasy médiévale draconique, originale)
| Élément | Dimensions (studs) | Description |
|---|---|---|
| Emprise totale | 150 × 190 | avec le parvis sud |
| Mur extérieur | Ø 140, hauteur 30 | pierre ocre à assises irrégulières, arcades, écailles de bronze en frise |
| Tours | 4 × Ø 18, hauteur 44 | aux diagonales, toits coniques en tuiles écailles, bannières rouges et or, braseros |
| Gradins | anneau de 28, 7 rangs | spectateurs PNJ à bas coût (silhouettes animées par lots), sièges des 4 joueurs du serveur |
| Piste | Ø 72 | sable damé, cercles de runes Ø 56 et Ø 24 qui s'allument pendant un ultime, blason central |
| Portes | Honneur (sud, 20 de large) ; Aube (est) et Crépuscule (ouest) | herses en fer forgé en forme de mâchoires |
| Statues | 8 × 18 de haut | un dragon gardien par famille principale, yeux de braise (Neon + PointLight) |
| Loge des Champions | 28 × 14, nord | trophées de saison, blasons des Maîtres primordiaux, statues des champions |
| Parvis | 60 × 30 | 2 stèles de classement, pupitre « Entrer dans l'arène » (ProximityPrompt), fontaine de feu |

Barrière runique translucide autour de la piste pendant un duel (personne n'entre) ; les spectateurs regardent
depuis les gradins. Aucun bâtiment ne sert de menu obligatoire (règle du projet) : le pupitre ouvre le menu Arène,
qui reste accessible depuis le HUD.

### 4.3 Caméra de combat
- Plan latéral trois-quarts fixe, côté du joueur : hauteur 22 studs, distance 55, FOV 55 (60 sur téléphone).
- Léger suivi (lissage 0,15 s) pour garder les deux dragons à l'écran ; plan rapproché de 0,8 s sur un ultime
  (désactivé par « réduire les effets ») ; **aucune secousse forte** ; caméra libre interdite pendant la manche.
- Spectateurs : caméra des gradins ou plan large, au choix.

### 4.4 Effets élémentaires et budget de performances
- Un **ultime** : ≤ 2 ParticleEmitter (≤ 60 particules/s chacun), ≤ 1 Beam, ≤ 1 PointLight, durée ≤ 1,5 s.
- Une **capacité** : ≤ 1 ParticleEmitter (≤ 30/s) + Trail ; attaques de base : Trail court seulement.
- Plafond : **300 particules simultanées** dans l'arène ; profils Téléphone ×0,4 du débit, Tablette ×0,7.
- Gradins : LOD (lointain = mesh unique), PNJ en lots ; effets coupés au-delà de 250 studs de la caméra ;
  le Colisée vide n'anime que les braseros.
- Les textures de particules sont à produire (champ `TEXTURES` déjà signalé dans la DA). Mesures réelles dans Studio
  obligatoires avant validation (2 dragons Primordial + ultimes simultanés + 4 bases pleines).

### 4.5 Interface de combat (maquettes 02 et 03)
Haut : cartes des deux combattants (nom, rareté, famille, élément, PV, jauge d'ultime), chrono, manches ; bandeau
d'affinité ; alerte de télégraphe. Bas droit : 3 boutons d'action (même ordre partout). Téléphone : boutons en arc
sous le pouce droit, encoche évitée, « Quitter (sans perte) » à gauche, loin des actions. Écran des rangs : maquette 04.
Le style suit la direction « Royaume draconique » (rouge et or, blasons) déjà retenue pour l'écran Arène (RC_10).

---

## 5. Architecture technique (à écrire en phase 6 — rien n'est créé dans `src/`)

### 5.1 Logique pure (`src/ReplicatedStorage/Shared/Logic/`) + tests Lune (`tests/`)
| Module | Rôle | Test à écrire |
|---|---|---|
| `ArenaStats.luau` | fiche de combat (formule §2.1), indice affiché | `arenastats.spec.luau` : bornes, alpha 0/1, mutation multiplicative, niveau, valeurs d'une dizaine de dragons comparées au CSV `e2b_v1_dragons.csv` |
| `ArenaAffinity.luau` | roue des éléments | `arenaaffinity.spec.luau` : 1 force + 1 faiblesse par élément, symétrie, élément inconnu → 1 |
| `ArenaCombat.luau` | état de manche + `step(etat, intentions, dt)` déterministe au pas de 0,1 s | `arenacombat.spec.luau` : **20 duels de `reference_duels_deterministes.csv`** retrouvés (vainqueur, durée ±0,1 s, PV ±0,5), télégraphe esquivable, étourdissement annule une préparation, durée max, nul |
| `ArenaMatch.luau` | 2 manches gagnantes, sélection cachée, abandon, déconnexion | `arenamatch.spec.luau` : dragon non réutilisable, choix par défaut, abandon = défaite classée / rien en amical |
| `ArenaRating.luau` | Elo (K 32), points de rang, plancher de palier, remise de saison | `arenarating.spec.luau` : somme nulle, plancher jamais franchi vers le bas, remise à mi-chemin |
| `ArenaRanks.luau` | paliers et libellés | `arenaranks.spec.luau` : seuils croissants, 8 rangs, bornes |
| `ArenaMatchmaking.luau` | fenêtre de cote qui s'élargit, anti-répétition, contrainte d'indice | `arenamatchmaking.spec.luau` : appariement, élargissement, refus du même adversaire > 2/h |
| `ArenaRewards.luau` | médailles (gains, plafond hebdo, première victoire du jour), catalogue fixe | `arenarewards.spec.luau` : plafond, changement de semaine, pas de double réclamation |
| `ArenaGhost.luau` | IA des Reflets et de l'entraînement (compétence → décisions) | `arenaghost.spec.luau` : compétence 1 → esquive tout télégraphe esquivable ; 0 → jamais |
Constantes : nouveau bloc `GameConfig.Arena` (ou `Shared/Config/ArenaConfig.luau`), tout marqué PROVISOIRE.
Le hasard des Reflets utilise `Random.new(graine)` côté serveur ; le combat lui-même n'en utilise pas.

### 5.2 Services serveur (`src/ServerScriptService/Server/Services/`)
- `ArenaService` : sessions de duel, boucle serveur à 10 Hz (`ArenaCombat.step`), barrière du Colisée, caméra
  demandée au client, fin de match, écriture du profil.
- `ArenaQueueService` : invitations amicales intra-serveur, file des Reflets ; (6b) file MemoryStore inter-serveurs +
  `TeleportService:ReserveServer`.
- `ArenaGhostService` : instantanés d'équipes (dragon id, rareté, famille, élément, mutation, niveau — **jamais** de
  données personnelles) rangés par tranche de cote dans un DataStore saisonnier.
- `ArenaRatingService` : cote, points, médailles, récompenses ; `OrderedDataStore` saisonnier ; appelle
  `LeaderboardService` existant pour les panneaux du Colisée.
- Données du profil : étendre `combat = { team, wins, losses, rating, lastFightAt }` (déjà présent) avec
  `points, floorTier, season, bestTier, medalBalance, weeklyMedals, weekId, lastDailyWin, rewards`.
  ⚠ Ne pas confondre avec `medals` du profil (succès id → horodatage) : la monnaie d'arène va dans `combat`.
  Migration schéma v3 versionnée et testée (`profileschema.spec.luau`).

### 5.3 Remotes (à déclarer dans `Net.luau`, toutes C→S via `Guard.on`)
| Remote | Sens | Arguments (intentions seulement) | Limite proposée |
|---|---|---|---|
| `ArenaSetTeam` | C→S | `(slot: number 1-3, dragonUid: string)` | 5 / 10 s |
| `ArenaQueue` | C→S | `(mode: "amical" \| "reflet" \| "entrainement", cibleUserId: number?)` | 3 / 10 s |
| `ArenaCancel` | C→S | `()` | 3 / 10 s |
| `ArenaInviteReply` | C→S | `(inviteId: string, accepte: boolean)` | 5 / 10 s |
| `ArenaPick` | C→S | `(dragonUid: string)` — dragon de la manche | 3 / 5 s |
| `ArenaAction` | C→S | `(action: "esquive" \| "capacite" \| "ultime")` | 10 / 1 s |
| `ArenaForfeit` | C→S | `()` | 2 / 10 s |
| `ArenaClaimReward` | C→S | `(rewardId: string)` | 5 / 10 s |
| `ArenaState` | S→C | instantané 10 Hz (PV, jauges, recharges, préparations) | — |
| `ArenaEvent` | S→C | télégraphes, coups, esquives réussies (pour les effets) | — |
| `ArenaResult` | S→C | résultat, points, médailles (déjà actés côté serveur) | — |
Le serveur revalide tout : propriété du dragon, dragon dans l'équipe, non réutilisé, action disponible (recharge,
jauge), joueur bien dans un duel. Le client n'envoie jamais de dégâts, de PV, de résultat ni de cote.
Latence : une esquive reçue jusqu'à 0,1 s après la résolution d'un télégraphe est acceptée (fenêtre de tolérance à
mesurer sur de vrais appareils).

### 5.4 Dépendances (audit §5)
Statistiques de combat (phase 1, déjà prévues dans le schéma) · animations par famille (phase 3) · village refait
(phase 5) · interfaces médiévales (phase 2) · sauvegarde versionnée. L'arène ne doit commencer qu'après eux.

---

## 6. Décisions à valider
1. **Alpha = 0,02** (rareté ≈ +7 % de statistiques) — ou alpha = 0 en classé pour supprimer tout avantage de
   collection (et de dragons achetés).
2. **Mutations en arène** : règle multiplicative (effet quasi nul) au lieu du bonus plat actuel (Astral : 62,7 %).
3. **Niveau individuel** : +0,1 %/niveau (niveau 30 contre 1 : 68,8 %) ou aucun effet en arène.
4. **Option A** (défaite retire des points, jamais sous le palier atteint) plutôt que B (aucun retrait).
5. **Reflets asynchrones** pour le classé en phase 6a ; classé en direct multi-serveurs repoussé en 6b.
6. Pas de déplacement libre : 3 actions + attaque automatique.
7. Emplacement nord du village (extension du terrain) et dimensions du Colisée.
8. Noms : « Arène des blasons » / « Colisée des Blasons » ; rangs Bronze → Maître primordial (la maquette RC_10
   utilisait Écuyer / Chevalier / Baron / Duc / Roi-dragon et des « points d'honneur » : à harmoniser).
9. Récompenses : cosmétiques et honorifiques seulement (aucune pièce, aucun œuf) tant que l'économie ne les a pas simulées.

## 7. Points incertains
- Déséquilibres restants du catalogue réel (Hydre, Astral, Raie, Néant) : un second réglage est nécessaire après la
  réduction de l'effet de vitesse d'espèce.
- Seuils de rang à recalibrer (8 % de Maîtres primordiaux simulés au lieu de ~1 %).
- Sensibilité du duel aux petits écarts (course aux dégâts) : un avantage de 3 % se voit nettement ; à confirmer
  avec de vrais joueurs, la compétence humaine variant plus que le modèle.
- Latence mobile face à une préparation de 0,6 s : à mesurer (peut imposer 0,8 s).
- Extension du terrain au nord et coût en mémoire du Colisée sur PC de 8 Go et téléphones : à mesurer dans Studio.
- MemoryStore / téléportation (6b) : quotas et coût de la sortie de base non évalués.
- Les maquettes sont des dessins 2D de principe : ce ne sont pas des captures du jeu.
