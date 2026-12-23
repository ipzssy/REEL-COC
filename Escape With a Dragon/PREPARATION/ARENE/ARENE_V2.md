# Arène — conception v2 (après la validation conditionnelle du 2026-12-16)

> **Statut : PRÉPARATION SEULEMENT, tout est PROVISOIRE.** Rien n'est intégré au jeu : aucun fichier de `src/`, `tests/`,
> des catalogues ou de Roblox Studio n'a été touché ; l'arène ne se construit pas maintenant et **ne ralentit pas la
> phase 3**. Les images sont des **maquettes** (rendus Blender hors jeu), **jamais des captures du jeu**.
> Les chiffres d'équilibrage sortent du script `simulation/experiences_v2.py` (fichier généré
> `resultats/v2/RESULTATS_V2.md`) ; aucun n'est estimé à la main.
> Ce document complète `README.md` (préparation v1), qui reste la référence pour tout ce qui n'est pas modifié ici.

**Conservé tel quel (validé)** : équipes de 3 dragons · 2 manches gagnantes · 3 actions manuelles (Esquive, Capacité,
Ultime) + attaque automatique · aucune perte en cas de défaite · aucun pari · dégâts déterministes.
**Extensions notées pour plus tard (rien n'est préparé ici)** : 2 contre 2 · boss coopératifs · courses aériennes.

## Fichiers de la v2

| Fichier | Contenu |
|---|---|
| `ARENE_V2.md` | ce document |
| `v2/colisee_aerienne.png` | vue aérienne d'ensemble, 1600 × 900 (rendu 3D Blender EEVEE, bandeau « MAQUETTE PROVISOIRE ») |
| `v2/colisee_entree.png` | l'entrée-gueule vue depuis l'allée |
| `v2/colisee_piste.png` | depuis la piste vers les gradins (ultime Feu, télégraphe, marque de Reflet) |
| `v2/colisee_loge.png` | la loge des Champions (tribune nord) |
| `v2/colisee_depuis_loge.png` | depuis la loge vers la piste et la gueule (caméra « tribune » du mode spectateur) |
| `v2/colisee_planche_vues.png` | planche des 4 premières vues |
| `v2/emblemes_8_rangs.png` | planche des 8 emblèmes de rang (rendus 3D) |
| `v2/brut/*.png` | rendus Blender non annotés (5 vues + 8 emblèmes sur fond transparent, 900 × 900) |
| `v2/composer_planches.py` | annotation des vues et assemblage des planches (PIL, polices Windows) |
| `blender/scripts/arene_colisee.py` | maquette 3D du Colisée, procédurale (Blender en arrière-plan, 1 unité = 1 stud) |
| `blender/scripts/arene_emblemes.py` | les 8 emblèmes 3D |
| `simulation/combat_arene.py` | + réglage v2 (`ROUE_V2`, `FAMILLES_V2`, `ULTIMES_V2`, mode `classe=True`) ; la v1 est inchangée par défaut |
| `simulation/experiences_v2.py` | mesures de la v2 (kits purs, classé normalisé, amical) |
| `simulation/reference_deterministe_v2.py` | 20 duels de référence v2 (mode classé) → `resultats/v2/reference_duels_deterministes_v2_classe.csv` |
| `resultats/v2/` | `RESULTATS_V2.md` (généré), CSV, journal d'exécution |

Relancer (depuis la racine du projet) :
```
"C:/Program Files/Blender Foundation/Blender 4.5/blender.exe" -b --factory-startup -P blender/scripts/arene_colisee.py -- --sortie PREPARATION/ARENE/v2/brut --res 1600x900 --echantillons 48
"C:/Program Files/Blender Foundation/Blender 4.5/blender.exe" -b --factory-startup -P blender/scripts/arene_emblemes.py -- --sortie PREPARATION/ARENE/v2/brut --res 900 --echantillons 48
python PREPARATION/ARENE/v2/composer_planches.py
cd PREPARATION/ARENE/simulation && python experiences_v2.py && python reference_deterministe_v2.py     # ~5 min
```
Les modèles de dragons de la phase 3 (`blender/dragons_v3/…/*.blend`) sont **lus**, jamais modifiés.

---

## 1. Maquette artistique 3D du Colisée des Blasons

### 1.1 Ce que montre la maquette
- **Identité draconique** : le Colisée est « porté » par un dragon de pierre. Au sud, une **tête monumentale gueule
  ouverte** sert de porte d'Honneur ; ses **ailes sculptées** (os d'ivoire, membranes rouges) s'ouvrent le long de la
  façade jusqu'aux tours ; sa **langue est le tapis rouge** qui descend l'allée. Yeux et naseaux de braise, crocs
  d'ivoire, cornes en couronne, crête de bronze, crinière de pointes et médaillon runique à l'arrière du crâne (côté
  gradins).
- **Statues imposantes** : 2 colosses (Hydre de la phase 3 en pierre, ≈ 19 studs de haut et 40 de long, sur un socle de 7) gardent l'entrée ;
  2 Wyvernes de bronze sur les portes de l'Aube et du Crépuscule, 2 Hydres à la loge, 2 Wyvernes sur la crête nord.
  Ce sont les **vrais modèles de la phase 3** figés et recolorés : la cohérence de style est garantie.
- **Bannières** : rouges et bleu nuit sur la façade (une travée sur quatre), rouges et or au-dessus des gradins,
  grandes bannières des tours, fanions, mâts de l'allée. Emblème doré (losange et crocs) original.
- **Gradins animés** : 7 rangs, **817 silhouettes** stylisées (corps à facettes, tête, 8 couleurs de tissu) dont ~35 %
  bras levés et ~7 % agitant un fanion. Escaliers rayonnants tous les 30°.
- **Runes magiques** sur la piste : cercles lumineux Ø 56 (cyan, 36 glyphes originaux) et Ø 24 (or), blason central,
  plots de départ **Aube** (soleil d'or, est) et **Crépuscule** (lune bleue, ouest).
- **Braseros** : 8 autour de la piste, 4 au sommet des tours, 2 à la loge, 12 le long de l'allée.
- Portes latérales à **herses en mâchoires**, loge à dais pointu, trône, trophées, 4 tours à toits d'écailles.
- Vue de la piste : **Braisillon** (Draconet, Feu) lance l'ultime « Brasier royal » sur **Orageante** (Wyverne) ;
  cercle **rouge** au sol = télégraphe ; **couronne de cristal cyan + anneau au sol** = marque d'un **Reflet** (IA).

### 1.2 Dimensions (studs) — compatibles avec l'emprise 150 × 190 et le centre (0, 0, 380)
| Élément | Dimensions |
|---|---|
| Mur extérieur | Ø 140 (rayon 66 → 70), hauteur 30 + merlons ; 56 travées d'arcades en arc brisé sur 2 niveaux, frise d'écailles de bronze |
| Tours | 4 × Ø 19 (octogonales), hauteur 44, toit d'écailles jusqu'à 63, flèche à 68 |
| Piste | Ø 72, podium de 4 de haut ; runes Ø 56 et Ø 24 |
| Gradins | anneau de 28 (r 38 → 66), 7 rangs de 4 × 2,4 ; sommet à 20,8 |
| Porte d'Honneur (gueule) | passage 20 de large × 13 de haut (mâchoire à 5, palais à 18) ; tête de y −68 à −98, sommet du crâne ≈ 47, cornes ≈ 73 ; ailes de x ±19 à ±47, jusqu'à 67 de haut |
| Portes Aube / Crépuscule | passage 16 de large, herse 14 de haut |
| Loge des Champions | 30 × 16, plancher à 14, dais à 29-38 |
| Parvis | 64 × 34 (stèles de classement 7 × 2 × 18, pupitre d'entrée) ; allée 26 de large |
| Emprise réelle de la maquette | x −70 → +70 (ailes ±47, tours ±59) ; y −98 → +70 (+ parvis jusqu'à −127, hors emprise : il prolonge l'allée) |

⚠ La gueule dépasse de 3 studs la limite sud de 95 prévue : à raccourcir (museau) ou à décaler le Colisée de 3 studs
vers le nord lors de la construction.

### 1.3 Limites honnêtes
- C'est une **maquette de validation de l'apparence**, procédurale, **non optimisée** pour Roblox (bilan de triangles
  affiché par le script : **148 531 triangles** au total, dont les 817 spectateurs et 10 modèles de dragons). Elle devra être découpée en pièces
  modulaires (LOD, atlas, collisions simples) comme les bases (`PREPARATION/BASES_MONDE/README.md` §1.3).
- Rendu EEVEE (lumière de fin d'après-midi, halo léger). Les effets réels (ParticleEmitter, Beam, Neon) seront
  différents ; **un rendu Blender n'est pas une preuve de fonctionnement dans Roblox** (DA v2 §7).
- La barrière runique translucide autour de la piste n'est pas rendue (elle voilait toute l'image).
- Le terrain au nord du village doit toujours être étendu (README §4.1).

---

## 2. Présentation cinématique des deux dragons (avant chaque combat)

Durée **6,0 s** avant la manche 1, **2,5 s** avant les manches 2 et 3. Chronologie **fixée par le serveur**
(événement `ArenaEvent { type = "intro", t0 }`) : la manche commence au même instant pour les deux joueurs ;
« Passer » (visible après 1 s) ne fait que placer **sa propre** caméra en position de combat.

| Plan | Temps | Caméra | Contenu | Son |
|---|---|---|---|---|
| P1 | 0,0 → 1,2 s | grue descendante, de la gueule vers la piste | les runes s'allument en cascade, braseros qui montent, bannières aux couleurs des deux joueurs | cor + clameur |
| P2 | 1,2 → 2,6 s | travelling latéral, porte de l'**Aube** | dragon A sort en vol, se pose sur son plot, **animation de présentation de sa famille** (phase 3) ; carte : nom, rareté, famille, élément, indice | rugissement A |
| P3 | 2,6 → 4,0 s | miroir, porte du **Crépuscule** | dragon B, même chose ; **si c'est un Reflet : bandeau cyan « REFLET · IA » et couronne de cristal** | rugissement B |
| P4 | 4,0 → 5,2 s | écran partagé en diagonale, face-à-face | rappel d'affinité (« Glace bat Terre · ta faiblesse : Feu ») | battement |
| P5 | 5,2 → 6,0 s | retour en douceur à la caméra de combat (README §4.3) | « 3 · 2 · 1 » puis « Combattez ! » | gong |

Manches 2 et 3 : P2 et P3 fusionnés (écran partagé, 1,5 s) + P5 (1 s). « Réduire les effets » : pas d'écran partagé ni
de grue, fondu simple. Téléphone : même plan, particules ×0,4. Implémentation : client seulement (`TweenService` sur
la caméra, images clés dans la config), rien de répliqué en plus.

---

## 3. Animations et effets propres aux capacités (par famille)

Règle commune : **préparation visible 0,6 s** = forme au sol propre à la famille (pas seulement une couleur) + son
signature ; impact ≤ 1 ParticleEmitter (≤ 30 particules/s) + Trail (budget README §4.4). Chaque capacité s'appuie sur
une animation de la phase 3.

| Famille | Capacité (effet v2) | Animation de base | Télégraphe au sol | Effet d'impact |
|---|---|---|---|---|
| Draconet | Bond ardent (×2,0, +15 jauge) | bond + morsure | flèche courte | gerbe d'étincelles, jauge qui pulse |
| Wyverne | Piqué foudroyant (×2,2) | envol + piqué | losange étroit | onde de choc au sol, poussière |
| Quadrupède | Griffes croisées (×2,1) | double coup de patte | croix (X) | deux traînées de griffes en X |
| Serpentin | Étreinte céleste (×1,7, étourdit 0,7 s) | enroulement | anneau | anneau d'écailles lumineuses qui se resserre, étoiles d'étourdissement |
| Amphiptère | Tourbillon (×1,9, esquive rechargée) | vrille | spirale | cyclone de plumes, icône d'esquive qui se recharge |
| Behemoth | Charge cuirassée (×1,6, bouclier 25 % 4 s) | charge tête baissée | rectangle long | plaques de pierre qui l'entourent (bouclier visible) |
| Raie | Vol plané (×1,3, évite la prochaine attaque 2,5 s) | glissade large | ellipse | traînée d'eau ; silhouette « miroitante » tant que l'évitement dure |
| Hydre | Triple morsure (×2,3) | 3 têtes en séquence | 3 cercles décalés | 3 impacts successifs (0,1 s d'écart) |
| Plume | Plumes de renouveau (×1,0, soin 9 %) | battement d'ailes | cercle pointillé | pluie de plumes dorées, chiffres de soin verts |
| Cristallin | Miroir de cristal (×1,5, renvoie 40 % 4 s) | dressement | hexagone | éclats de cristal en bouclier ; renvoi = flash prismatique |
| Spectral | Traversée spectrale (×1,65, ignore la défense) | dissolution / réapparition | double silhouette | traînée fantôme violette |
| Astral | Pluie d'étoiles (×2,6) | ailes levées | 5 petits cercles | étoiles filantes (Beam courts) |

## 4. Effets des ultimes (par élément)

Préparation visible 1 s (grand cercle runique de la couleur de l'élément + son montant), plan rapproché 0,8 s
(désactivable), ≤ 2 ParticleEmitter + 1 Beam + 1 PointLight, ≤ 1,5 s. **La mutation du dragon colore l'ultime**
(Or : reflets dorés, Galactique : particules étoilées…) : c'est sa signature visuelle, jamais un bonus.

| Élément | Ultime (v2) | Mise en scène |
|---|---|---|
| Feu | Brasier royal (×3,0 + brûlure) | jet de flammes en cône, sol qui reste rougeoyant 4 s (montré dans `colisee_piste.png`) |
| Poison | Brume venimeuse (×3,0 + brûlure) | nappe verte qui monte, bulles |
| Glace | Hiver éternel (×3,7, ralentit 5 s) | pics de glace qui jaillissent, givre sur l'adversaire |
| Foudre | Orage captif (×3,0, étourdit 0,9 s) | 3 éclairs (Beam) en cage autour de la cible |
| Lumière | Aube aveuglante (×3,0, étourdit 0,9 s) | soleil qui se lève derrière le lanceur, flash doux (atténué en « réduire les effets ») |
| Nature | Sève ancestrale (×3,2, soin 7 %) | racines qui enserrent la cible, fleurs sur le lanceur |
| Eau | Marée montante (×2,8, soin 6 %) | vague circulaire qui balaie la piste |
| Terre | Rempart de roche (×2,7, bouclier 33 % 5 s) | colonnes de roche qui jaillissent puis entourent le lanceur |
| Cristal | Prisme (×3,1, bouclier) | prisme géant qui découpe un arc-en-ciel |
| Métal | Armure forgée (×3,3, bouclier) | enclume d'énergie, étincelles de forge, plaques dorées |
| Ténèbres | Éclipse (×3,5, ignore la défense) | lune noire qui avale la lumière de la piste 1 s |
| Cosmos | Supernova (×3,1, ignore la défense) | étoile qui s'effondre puis explose en anneau |
| Vent | Ouragan (×4,0, zone large) | tornade qui traverse la piste (zone affichée plus grande) |
| Néant | Gouffre du néant (×4,0, zone large) | trou noir au sol, particules aspirées |

---

## 5. Réactions des spectateurs

| Déclencheur | Réaction (silhouettes) | Son |
|---|---|---|
| Attente / sélection | balancement lent, fanions | brouhaha bas |
| Télégraphe d'ultime | se lèvent à moitié | « ooooh » montant |
| **Esquive parfaite** (esquive dans les 0,2 s avant l'impact) | « vague » sur le secteur le plus proche | « OOOH ! » |
| Ultime réussi | bras levés, fanions agités | clameur |
| Retour (PV < 15 % puis manche gagnée) | ovation debout | tambours |
| Fin de manche | applaudissements | — |
| Défaite d'un joueur | applaudissements polis (jamais de huées) | — |

Mise en œuvre : silhouettes regroupées par **lots de ~30** animés d'un seul coup (CFrame d'un modèle par lot,
3 poses : assis, debout, bras levés), lots éloignés figés ; **les 4 joueurs du serveur** ont une place réservée et
leurs vraies émotes. Budget : ≤ 40 lots animés à la fois ; téléphone ≤ 15 (les autres figés).

## 6. Animation de victoire

- **Manche gagnée** (2 s) : le vainqueur rugit sur son plot, les runes de sa couleur pulsent ; le perdant se pose, ailes
  repliées (aucune animation humiliante).
- **Match gagné** (6 s, « Passer » après 1,5 s) : ralenti 0,5 s sur le coup final (désactivé en « réduire les effets »)
  → envol en spirale au-dessus de la piste → les bannières se déroulent à ses couleurs → pluie d'écailles dorées
  (≤ 60 particules/s) → braseros qui s'embrasent → écran de résultat : points, médailles, progression vers le palier,
  **animation de l'emblème** s'il change de rang (l'emblème se forge : la matière coule, l'ornement du palier apparaît).
- Boutons : « Revanche » (amical) · « Nouveau duel » · « Quitter ».

## 7. Mode spectateur : regarder les combats des autres joueurs

1. **Sur le même serveur (phase 6a)** : les duels ont lieu physiquement au Colisée. Tout joueur peut s'asseoir dans les
   gradins (ProximityPrompt « S'asseoir ») ou utiliser **« Regarder »** dans le menu Arène (liste des duels en cours).
   Caméras au choix : **tribune** (vue `colisee_depuis_loge.png`), plan large, suivre le dragon A ou B.
   HUD réduit : cartes des deux combattants, PV, jauges, manches ; aucun bouton d'action. 4 réactions rapides
   (applaudir, « ooh », flamme, drapeau ; 1 toutes les 2 s, sans texte libre). État reçu à 5 Hz (au lieu de 10).
2. **Combats remarquables (rediffusions, phase 6b)** : le combat étant **déterministe**, une rediffusion = fiches des
   dragons + graine + liste horodatée des intentions (quelques Ko) ; le client la rejoue avec `ArenaCombat.step` et
   obtient exactement le même combat. Proposition : 50 rediffusions par jour (meilleurs rangs, retournements), rangées
   dans un DataStore saisonnier. Pas de diffusion en direct entre serveurs (coûteuse, inutile).
3. **Respect des joueurs** : option « Ne pas rediffuser mes combats » ; pseudonymes Roblox seulement ; aucun chat ajouté ;
   les spectateurs n'ont aucune influence sur le combat.

## 8. Catalogue de récompenses exclusives et DÉTERMINÉES

Principe : **chaque récompense a une condition fixe et visible à l'avance** ; aucun coffre, aucun tirage, aucune
vente (ni Robux, ni pièces) ; uniquement cosmétique ou honorifique ; jamais d'avantage de combat. Médailles
draconiques : plafond 600 par semaine (README §1.6) → les prix ci-dessous se comptent en semaines de jeu régulier.

| Récompense | Type | Condition (déterminée) |
|---|---|---|
| Titre « Recrue du Colisée » | titre | 1er duel classé terminé |
| Bannière de perchoir « Écaille de bronze » | décor de base | atteindre Bronze… (chaque palier débloque sa bannière : 8 bannières) |
| Cadre de carte de dragon au métal du palier | interface | atteindre le palier (8 cadres) |
| Traînée de vol « Braise » | traînée | 300 médailles |
| Traînée de vol « Givre » / « Orage » / « Sève » | traînées | 300 médailles chacune |
| Émote « Salut du dragonnier » | émote | 150 médailles |
| Socle de perchoir en blason | décor de base | 900 médailles |
| Selle de parade (monture, phase 7) | cosmétique | 1 500 médailles |
| Écho d'ultime (couleur d'ultime au métal de son rang) | effet | atteindre Saphir |
| Bannière de la Porte du Dragon (base) à son emblème | décor de base | atteindre Rubis |
| Titre « Roi-dragon de la saison N » | titre | finir la saison Champion draconique |
| Statue au Colisée (son dragon, sur la crête) | honneur | finir la saison Maître primordial (top 10 du classement) |
| Hauts faits : 10 / 100 / 500 victoires, 50 esquives parfaites, gagner avec les 12 familles | titres + médailles d'honneur | compteurs fixes |
| Récompense de fin de saison | selon le **plus haut palier atteint** | barème fixe publié avant la saison |

Le joueur dont le **Reflet** gagne reçoit +2 médailles (plafond 30/semaine) : rien n'est perdu quand son Reflet perd.

## 9. Identification claire des adversaires contrôlés par l'IA (« Reflets »)

Un Reflet n'est **jamais** présenté comme un joueur en direct :
- **Choix explicite** dans le menu : « Duel contre un Reflet (IA) » et « Duel en direct » sont deux boutons distincts.
- **Carte** de l'adversaire : pastille cyan « REFLET · IA », icône de miroir, sous-titre « Reflet de *pseudo* — piloté
  par l'IA ».
- **En 3D** : couronne de cristal cyan au-dessus du dragon + anneau cyan au sol + contour `Highlight` cyan léger
  (visibles dans `colisee_piste.png`).
- **Cinématique** (P3) et **écran de résultat** répètent la mention. Le mannequin d'entraînement s'appelle
  « Mannequin d'entraînement (IA) ».
- Accessibilité : la mention est écrite (pas seulement la couleur).

## 10. Normalisation des statistiques en mode classé (aucun avantage lié aux achats)

**Formule proposée (classé)** — seul le **kit** (famille + élément) compte :
```
PV  = 1 200 × famille.pv      ATQ = 60 × famille.atq      DEF = 40 × famille.def      VIT = famille.vit
(R = 1 : ni rareté, ni mutation, ni niveau individuel, ni variation d'espèce, ni objet, ni boost)
Dégâts = ATQ × multiplicateur × affinité × 100 / (100 + DEF) × (1 − bouclier)        (inchangé)
```
Écran : « Statistiques d'arène classée normalisées — seule ta maîtrise compte ». La rareté, la mutation et le niveau
restent visibles (aura, couleur d'ultime, silhouette) sans effet chiffré.

**Mode amical** : alpha = 0,02 (rareté ≈ +7 %) conservé pour le plaisir de la collection, **sans variation d'espèce**,
mutation multiplicative (effet ≈ nul), niveau +0,1 %/niv. (à arbitrer, README §3.5). Aucun point de rang en amical.

**Mesures (classé normalisé, catalogue réel, toutes les paires, 8 556 manches, `RESULTATS_V2.md` §3)** :
- Dragons Commun / Peu commun / Rare : **50,1 %** ; Mythique et au-dessus : **49,2 %** → l'écart rareté (donc achats
  d'œufs ou de boosts) disparaît.
- Par rareté : de 45,7 % (Primordial, 368 manches) à 52,4 % (Épique) — seulement la répartition des familles et des éléments.
- Compétence (un Commun contre un Primordial piloté à 0,5) : 0,1 → **23,5 %** · 0,3 → 34,3 % · 0,5 → 47,3 % ·
  0,7 → 60,5 % · 0,9 → **73,5 %**.
- Reste à décider : certaines familles n'existent qu'aux raretés hautes (Astral : Cosmique et plus). En classé elles
  ne sont pas plus fortes (Astral 46,7 %) mais donnent de la **variété**. Option : « kits d'arène de prêt » pour les
  familles non possédées (en classé seulement).

## 11. Correction des déséquilibres (réglage v2)

### 11.1 Changements (tous dans `combat_arene.py`, v1 intacte)
1. **Variations d'espèce supprimées** (vitesse ±9 %, force) : cause principale d'Hydre 37,8 % (espèces lentes) et de
   Raie 60,3 % (espèces rapides). Essai intermédiaire « effet divisé par deux » mesuré et **écarté** (Raie 53,2 %,
   Astral 56,8 %, Plume 56,8 %, Néant 35,7 % : `RESULTATS_V2.md` §6).
2. **Roue v2** : un seul déplacement, **Nature passe entre Néant et Eau**. Néant avait 4 proies (Eau) pour
   9 prédateurs (Cosmos) dans le catalogue ; il a maintenant 11 proies (Nature). Nouvelle roue :
   Eau → Feu → Glace → Terre → Foudre → Métal → Cristal → Poison → Vent → Lumière → Ténèbres → Cosmos → Néant →
   Nature → (Eau). Lecture : « le Néant flétrit la Nature », « la Nature boit l'Eau », « la Glace fend la Terre ».
   Déséquilibre proies/prédateurs du catalogue : somme des carrés 120 → 78.
3. **Familles** : Serpentin ×1,4 → ×1,7 ; Behemoth PV 1,25 → 1,23 (1,20 essayé : 43,6 %, trop) ; Amphiptère ×1,8 →
   ×1,9 ; Plume soin 8 → 9 %.
4. **Ultimes** : Nature ×2,8 → ×3,2 (soin 6 → 7 %) ; Métal ×3,1 → ×3,3 ; Ténèbres ×3,3 → ×3,5 ; Terre ×3,1 → ×2,7 ;
   Cosmos ×3,3 → ×3,1 ; Glace ×3,5 → ×3,7.

### 11.2 Résultats mesurés (v1 → v2)
Contrôle : `experiences_v2.py` recalcule d'abord la v1 et retrouve exactement les chiffres signalés (Hydre 37,8 %,
Astral 62,5 %, Raie 60,3 %, Néant 32,5 %).

| | v1 (même rareté) | v2 classé (toutes paires) | v2 amical (même rareté, même mesure que v1) | v2 kits purs |
|---|---|---|---|---|
| Hydre | 37,8 % | **52,0 %** | 52,5 % | 49,5 % |
| Astral | 62,5 % | **46,7 %** | 51,9 % | 48,0 % |
| Raie | 60,3 % | **51,1 %** | 47,2 % | 49,2 % |
| Élément Néant | 32,5 % | **50,7 %** | 34,9 % (126 manches) ⚠ | 47,3 % |
| Familles (min-max) | 37,8 - 62,5 % | 46,7 - 53,9 % | 45,2 - 55,6 % | 48,0 - 53,1 % |
| Éléments (min-max) | 32,5 - 59,8 % | 43,1 (Terre) - 54,1 % | 34,9 - 56,1 % | 45,0 - 54,8 % |
| Manches | 2 430 | 8 556 | 2 430 | 13 944 |

Alertes restantes (seuils de la v1 : familles 44-56 %, éléments 42-58 % ; kits purs 45-55 %) : **aucune** en classé,
**aucune** en kits purs, **Néant seul** entre dragons de même rareté.

Les valeurs exactes de la dernière exécution sont dans `resultats/v2/RESULTATS_V2.md` (en cas d'écart, c'est ce
fichier qui fait foi).

⚠ **Néant entre dragons de même rareté (amical)** reste bas : 6 dragons seulement, et à leurs raretés les rivaux sont
surtout Cosmos (Cosmique : 4 Cosmos pour 1 Néant ; Primordial : Alpha Draconis Cosmos contre Omega Draconis Néant).
C'est une propriété du catalogue, pas du kit (kits purs 47,3 %, classé 50,7 %). Comme le classé apparie par cote et
non par rareté, cette mesure ne concerne que des duels amicaux choisis entre ces dragons. Options : (a) accepter ;
(b) roue alternative Lumière → Cosmos → Ténèbres → Néant (corrige la même-rareté mais dégrade l'équilibre global :
somme des carrés 150) — non recommandée.

⚠ **Mode amical, toutes paires** : les écarts viennent de la rareté (alpha 0,02 : Commun 36,7 %, Secret 60,0 %), donc
des éléments et familles des dragons rares (Néant 59,5 %, Vent 38,0 %). C'est le prix d'alpha 0,02 ; il n'existe pas
en classé.

### 11.3 Point technique relevé
Le fichier d'or v1 (`resultats/reference_duels_deterministes.csv`) contient 6 duels avec un dragon Vent ou Néant :
leur « zone large » garde **une part de hasard même à compétence 1** (esquive réussie une fois sur deux). Le contrôle
« graine sans effet » est passé par chance ; un portage Luau ne pourrait pas reproduire le générateur de Python.
Le fichier d'or v2 (`reference_duels_deterministes_v2_classe.csv`) exclut ces dragons ; proposition pour le portage :
rendre la zone large déterministe (par exemple « esquive réussie seulement dans la seconde moitié de la préparation »).

---

## 12. Plan de tests futurs avec de vrais joueurs (PC, téléphone, console)

Préalables : arène écrite et testée (tests Lune verts, `ArenaCombat` conforme au fichier d'or), **place de test
privée**, jamais le jeu publié, comptes de test exclus des classements ; accord des parents pour les testeurs mineurs.

| Étape | Qui | Appareils | Objectif | Mesures |
|---|---|---|---|---|
| T1 lisibilité | 4-6 joueurs, dont 2 enfants de 8-12 ans | PC, téléphone | comprendre les 3 actions sans explication | temps avant la 1re esquive réussie, erreurs de bouton, questionnaire (5 questions) |
| T2 latence | 4 joueurs | téléphone 4G et Wi-Fi, PC, manette Xbox | régler la fenêtre de tolérance de l'esquive (0,1 s proposée) et la préparation (0,6 s ou 0,8 s) | ping, % d'esquives perçues comme « justes » |
| T3 équité multi-appareils | 8-12 joueurs | PC ↔ téléphone ↔ console croisés | aucun appareil avantagé | taux de victoire par appareil à compétence comparable (écart visé < 5 points), taux d'esquives réussies par appareil |
| T4 performances | testeur + MCP Studio | PC 8 Go, téléphone milieu de gamme, tablette, console | budget du Colisée plein (2 Primordial, ultimes simultanés, gradins, 4 bases) | FPS (≥ 30 téléphone, ≥ 60 PC), mémoire, particules simultanées (≤ 300) |
| T5 équilibrage réel | 12-20 joueurs, 1 semaine | tous | comparer avec la simulation | taux par famille / élément / appareil, durée des manches, abandons, rang atteint |
| T6 confort | mêmes joueurs | tous | « réduire les effets », sons, cinématique (trop longue ?) | taux de « Passer », retours écrits |

Critères pour passer à l'intégration : familles et éléments entre 44 et 56 % en classé réel ; aucun appareil à plus de
5 points d'écart ; aucune plainte majoritaire de « coup injuste » ; FPS cibles tenus. Captures et vidéos des tests
seulement avec l'accord de l'utilisateur (il filme lui-même les contrôles qualité).

## 13. Décisions à valider
1. **Apparence du Colisée** : tête-gueule + ailes sculptées + langue-tapis ; statues = vrais modèles phase 3 figés ;
   gueule à raccourcir de 3 studs ou Colisée à décaler de 3 studs vers le nord.
2. **Noms des rangs** : (A) matières Bronze → Maître primordial (README) ; (B) titres nobles de la maquette RC_10
   complétés (Écuyer, Chevalier, Baron, **Comte**, Duc, **Prince**, Roi-dragon, **Empereur primordial**) ;
   **(C, recommandé) les deux** : la matière = le palier affiché, le titre = le nom honorifique (« Baron d'or »).
   Les « points d'honneur » de RC_10 deviennent les points de rang.
3. **Normalisation du classé** (formule §10) et maintien d'alpha 0,02 en amical seulement.
4. **Suppression des variations d'espèce** en arène (les deux modes).
5. **Roue v2** (Nature entre Néant et Eau) et réglages v2 des familles et ultimes.
6. Cinématique 6 s / 2,5 s, horloge serveur, « Passer » local.
7. Mode spectateur : gradins + « Regarder » en 6a ; rediffusions déterministes en 6b.
8. Catalogue §8 (prix en médailles, statue de fin de saison au top 10).
9. Marquage des Reflets (§9).
10. Zone large déterministe pour Vent et Néant (§11.3).

## 14. Points incertains
- La simulation modélise un joueur (probabilités de réaction) : les vrais réflexes, la latence et les appareils
  (§12) peuvent déplacer l'équilibre de plusieurs points.
- Néant entre dragons de même rareté (§11.2) ; en classé, Terre (43,1 %) et Cosmos (44,4 %) sont les plus bas : dans la plage, mais à surveiller.
- Les kits sont très sensibles (Behemoth : −0,05 de PV = −9 points) : tout réglage futur doit repasser par la simulation.
- Le Colisée n'est pas optimisé : nombre de pièces, triangles, collisions et coût mémoire sur téléphone à mesurer
  dans Studio après modélisation modulaire.
- Les effets décrits (§3-6) ne sont pas encore produits (textures de particules à créer, champ `TEXTURES` de la DA).
- Seuils de rang toujours à recalibrer (README §7) ; récompenses à confronter à la simulation économique.
- Rediffusions : taille réelle des données et quotas DataStore non mesurés.
