# Préparation — Les 12 stades de Renaissance, la cinématique et le vortex magique

**Statut : PRÉPARATION, rien n'est intégré au jeu.** Aucun fichier hors de ce dossier n'a été modifié. Toutes les
valeurs sont **PROPOSÉES et PROVISOIRES** ; aucun prix n'est fixé. Les images sont des **dessins 2D originaux, NON
STUDIO** (aucun rendu du jeu). Décision finale : le propriétaire (puis ChatGPT selon le protocole).

Règle validée respectée partout : **le vortex est l'identité d'un stade de Renaissance uniquement ; identique pour tous
les joueurs du même stade ; jamais vendu ni personnalisable en Robux** (une variante saisonnière globale doit garder
les stades reconnaissables).

Sources lues : CLAUDE.md, DECISIONS.md, GAME_DESIGN.md, AUDIT_REFONTE_V2.md (§ Phase 5), OBSERVATIONS_DA_CHATGPT.md,
REFERENCES/DIRECTION_ARTISTIQUE_V2.md, ECONOMY.md, ECONOMIE_F4_ANALYSE.md, `Config/VortexStages.luau`,
`Config/GameConfig.luau` (Rebirth, Economie.Variantes.C), `Services/RebirthService.luau`, `Controllers/VortexFx.luau`,
`Controllers/Visuals.luau`, `Config/Layout.luau`, `World/WorldBuilder.luau` (entonnoir, goulotte, réceptacle,
évolution de la base), maquette `RD_5_rebirth_PC.jpg` (Autel des stades), `CAPTURES/phase2_preparation/economie/TABLEAU_CAMPAGNE2.md`.

| Fichier | Contenu |
|---|---|
| `planche_1_douze_stades.png` | Les 12 identités (vortex + Calice + palette + bonus) |
| `planche_2_storyboard_rebirth.png` | Story-board de la cinématique (7 plans, frise, signatures par stade) |
| `planche_3_calice_pieces.png` | Vue éclatée du dispositif magique : pièces Blender, budgets |
| `planches.py` | Génère les 3 planches (Pillow) |
| `calcul_stades.py` → `calcul_stades_sortie.txt`, `calcul_stades.json` | Coûts, conditions, multiplicateur et bonus par stade (formules actives F4) |
| `sim_bonus_stades.luau` → `resultats_sim_bonus.txt`, `.json` | Simulation : F4 actuel contre F4 + bonus proposés |

---

## 1. Définition d'un stade (à valider : décision n° 1)

**Constat (mesuré dans le code) — incohérence entre le jeu et la maquette :**
- `VortexStages.forRebirths(r)` donne au joueur qui a fait **r** Renaissances le stade nommé n° r+1 : 0 Renaissance =
  « Améthyste », 4 Renaissances = « Écarlate », 11 = « Cosmique ».
- La maquette de l'Autel des stades (`RD_5_rebirth_PC.jpg`) numérote les stades 1 à 12 avec le biome exigé
  (1 Forêt … 11 Primordial, 12 Maîtrise) et affiche « stade 4 → 5 : Émeraude → Écarlate », donc un décalage d'un cran.

**Proposition :** *stade n = état du joueur après sa n-ième Renaissance* (n = 1 à 12). Le stade n est **thématisé
sur le biome n+1**, celui que la règle simulée de la variante C exige pour cette Renaissance (« la Renaissance n
exige le biome n+1, la 12ᵉ est la 1re étoile de maîtrise ») — exactement la roue de la maquette. Le **stade 0**
(avant toute Renaissance) garde le vortex « Améthyste » actuel. Au-delà du stade 12 : étoiles de maîtrise, même
identité, intensification continue (comme aujourd'hui au-delà du dernier stade).

Conséquence : 10 des 12 noms de vortex validés le 2026-12-09 sont **réutilisés** (Améthyste au stade 0, puis Émeraude,
Solaire, Glacier, Écarlate, Tempête, Céleste, Abysses, Néant, Cosmique) mais **réordonnés** pour suivre les biomes ; « Azur » et
« Aurore » ne sont plus utilisés ; 3 noms sont nouveaux (Feu-follet, Prisme, Couronne). Ce réordonnancement touche
une liste validée : **il faut votre accord**. Alternative sans changement de liste : garder l'ordre actuel et
seulement remplacer le dispositif et les effets (§4) — mais les couleurs ne correspondraient plus aux biomes.

### Les 12 identités (planche 1)

| Stade | Titre du stade | Vortex | Biome conquis (thème) | Cœur / bord / étincelles (RVB) | Forme du vortex | Signature (particules) | Ornement du Calice (pièce F) | Son du stade (motif de P5) |
|---|---|---|---|---|---|---|---|---|
| 0 | Foyer d'améthyste | Améthyste (actuel) | Prairie enchantée | 150,70,255 / 95,55,225 / 215,195,255 | spirale actuelle, 3 filaments | étincelles | aucun | actuel |
| 1 | Sylve-Racine | Émeraude | Forêt ancestrale | 40,230,140 / 20,140,70 / 215,255,190 | lianes tressées, évasement doux | feuilles qui tournoient | couronne de racines dorées | bois creux, carillon de bois |
| 2 | Sable d'Or | Solaire | Désert oublié | 255,190,40 / 255,110,30 / 255,245,200 | anneaux de sable superposés | grains de sable, glyphes solaires | disque solaire gravé | sistre, souffle chaud |
| 3 | Brume-Lune | Feu-follet | Marais mystérieux | 120,255,120 / 150,60,220 / 225,255,205 | spirale basse et large, brume au pied | feux follets en orbite lente | lanternes de jonc | bulles, flûte grave |
| 4 | Couronne de givre | Glacier | Royaume glacé | 170,235,255 / 80,150,255 / 255,255,255 | spirale facettée, nette | éclats de glace, flocons | glaçons pendants | cristal qui tinte |
| 5 | Cœur de forge | Écarlate | Terres volcaniques | 255,70,40 / 255,170,40 / 255,230,160 | colonne de flammes torsadée | braises qui montent, scories | flammes de fer forgé | enclume, grondement |
| 6 | Œil de l'orage | Tempête | Vallée électrique | 255,240,80 / 60,140,255 / 255,255,220 | cyclone serré, nuage plat au sommet | éclairs ramifiés | paratonnerres de cuivre | coup de tonnerre sec |
| 7 | Cathédrale de cristal | Prisme | Grottes de cristal | 120,240,255 / 255,120,230 / 255,255,255 | spirale de prismes, halo | prismes, reflets irisés | flèches de cristal | harmonica de verre |
| 8 | Halo des nues | Céleste | Royaume céleste | 255,185,70 / 255,115,170 / 255,225,160 | spirale aérienne + anneau de lumière | plumes de lumière | ailes d'or déployées | chœur doux (synthétisé) |
| 9 | Spirale corrompue | Abysses | Terres corrompues | 90,60,255 / 255,60,200 / 170,255,70 | rotation **inversée**, vrilles épineuses | épines vert acide | monolithes flottants | grincement, battement lent |
| 10 | Puits du néant | Néant | Royaume du néant | 60,20,110 / 170,60,255 / 255,255,255 | puits **inversé** : lumière aspirée vers un centre noir | fragments de pierre flottants | anneau brisé en éclats | silence puis souffle inversé |
| 11 | Nébuleuse primordiale | Cosmique | Dimension primordiale | 255,90,200 / 90,200,255 / 255,255,255 | galaxie à bras, multicolore | étoiles | orbes-planètes en orbite | nappe cosmique |
| 12 | Couronne du Dragon-Roi | Couronne (nouveau) | Maîtrise (1re étoile) | 255,215,110 / 255,90,200 / 120,210,255 | double spirale (deux dragons de lumière), couronne d'or | poussière d'or, étoile au sommet | couronne + statues de dragons | fanfare complète |

Les couleurs « Céleste » gardent la correction du CQ V5 (pas de blanc qui masque les dragons). Le contraste des
stades 9 et 10 sur fond de nuit reste à vérifier dans Studio (risque connu des biomes sombres).

Évolution de la base : les paliers actuels de `WorldBuilder.buildEvolution` (0, 1, 2, 3, 4, 5, 6, 9) sont conservés ;
la couleur d'accent suit le nouveau tableau. Les « apparences de base » (autre agent) restent indépendantes du
vortex : elles ne le remplacent jamais.

---

## 2. Bonus, coûts et conditions (PROPOSÉS — décision n° 2)

### Principe : rien de nouveau dans l'économie
L'économie active **F4** n'est pas touchée : coût, emplacements exigés et multiplicateur de vente restent ceux du jeu
(`GameConfig.Rebirth`). Les seuls bonus de jeu proposés sont **ceux déjà écrits dans la variante C** (« bonus de
Renaissance réduits », `GameConfig.Economie.Variantes.C.rebirthBonus`, déjà simulés sur 100 graines au CQ phase 2),
répartis sur les stades. Les 5 autres stades donnent des récompenses **sans effet économique** (identité, décor),
jamais vendues.

### Tableau (calculé : `python calcul_stades.py`, contrôlé contre ECONOMY.md)

| Stade | Coût (formule F4) | Palier | Emplacements exigés | Multiplicateur de vente après | Bonus de jeu (PROPOSÉ) | Récompense d'identité (sans effet économique) |
|---|---|---|---|---|---|---|
| 1 | 25 k | — | 6 | ×1,5 | — | titre « Éveillé », vortex Émeraude |
| 2 | 175 k | ×7,00 | 8 | ×2 | — | bannières du stade sur la base |
| 3 | 979 k | ×5,60 | 10 | ×2,5 | **+1 lézard actif** | lanternes de jonc |
| 4 | 4,44 M | ×4,53 | 12 | ×3 | **+1 couveuse** (3 → 4) | glaçons pendants |
| 5 | 16,5 M | ×3,72 | 14 | ×3,5 | **+1 % vitesse de vol** | flammes de forge |
| 6 | 51,1 M | ×3,10 | 16 | ×4 | **+1 lézard actif** (total +2) | paratonnerres |
| 7 | 135 M | ×2,63 | 18 | ×4,5 | — | perchoirs de cristal (habillage des socles) |
| 8 | 307 M | ×2,28 | 20 | ×5 | **+1 couveuse** (total 5) | ailes d'or |
| 9 | 616 M | ×2,01 | 21 (plafond) | ×5,5 | **+1 lézard actif** (total +3) | monolithes |
| 10 | 1,11 B | ×1,80 | 21 | ×6 | **+1 % vitesse de vol** (total +2 %) | anneau brisé |
| 11 | 1,82 B | ×1,64 | 21 | ×6,5 | — | aura de monture aux couleurs du stade |
| 12 | 2,78 B | ×1,53 | 21 | ×7 | — (1re étoile de maîtrise) | couronne du Dragon-Roi, statues |

Ce qui est **calculé** : coûts, paliers, emplacements, multiplicateur (formules du jeu ; 25 000 / 175 000 / ≈ 979 k /
≈ 51,1 M / ≈ 1,82 B identiques à ECONOMY.md, assertions dans le script). Ce qui est **proposé** : la répartition des
bonus et des récompenses d'identité.

Le poids des bonus reste faible devant le multiplicateur : au maximum +2 % de vitesse de vol, +2 couveuses,
+3 lézards actifs, contre un multiplicateur ×7 au stade 12.

### Conditions
1. **Actuelles (F4, inchangées)** : coût en pièces + emplacements `min(21, 6 + 2 r)`.
2. **Option (variante C, simulée, non écrite dans le jeu)** : un œuf volé dans le biome n+1 pour la Renaissance n
   (`biomeGate`). C'est elle qui donne son sens au thème « biome conquis » ; sans elle, le thème reste décoratif.
   La maquette propose aussi « faire éclore 2 dragons d'œufs du biome » (règle M7, simulée, non écrite).

### Vérification par simulation (`sim_bonus_stades.luau`)
SIMULATION seulement (simulateur du projet `tests/progression_sim.luau`, F4 active, règle « porte ×1,2 », coûts
du jeu, graines 1 à 8, 50 h de jeu). Médiane du temps (heures) pour atteindre la Renaissance n ; profil occasionnel
en temps **calendaire** (sessions courtes + hors ligne). Toutes les parties atteignent la 13ᵉ Renaissance et le
biome 12 dans les 4 configurations. Sortie brute : `resultats_sim_bonus.txt` / `.json`.

| Profil · configuration | R3 | R6 | R9 | R11 | R12 |
|---|---|---|---|---|---|
| Actif · F4 actuel | 2,0 | 5,0 | 8,6 | 11,0 | 12,7 |
| Actif · F4 + bonus proposés | 2,0 | 5,1 | 8,4 | 10,8 | **11,6** |
| Actif · F4 + bonus proposés + condition de biome | 2,2 | 5,1 | 8,5 | 11,4 | 11,9 |
| Actif · bonus pleins (référence, déjà écartée) | 2,0 | 4,8 | 8,4 | 10,7 | 11,3 |
| Occasionnel · F4 actuel | 24,4 | 109,7 | 241,5 | 289,4 | 312,8 |
| Occasionnel · F4 + bonus proposés | 24,4 | 217,1 | 265,6 | 301,2 | 312,8 |
| Occasionnel · + condition de biome | 24,3 | 193,6 | 277,0 | 301,0 | 313,1 |
| Occasionnel · bonus pleins (référence) | 24,4 | 217,2 | 288,9 | 313,1 | 324,8 |

Lecture :
- Joueur actif : les bonus proposés avancent le stade 12 d'environ 1 h (−9 %), moins que les bonus pleins (−11 %).
  Les stades 1 à 6 ne bougent pas : aucun saut, aucun mur créé. Cohérent avec F4.
- La condition de biome rallonge un peu la fin (11,9 h contre 11,6 h) : elle freine sans bloquer.
- **Anomalie non expliquée** (profil occasionnel) : avec les bonus, la 6ᵉ Renaissance arrive **plus tard** (217 h
  contre 110 h calendaires), puis l'écart se referme (12ᵉ identique, 312,8 h). Hypothèse non vérifiée : le joueur
  simulé dépense pour remplir la couveuse ou le lézard en plus, ce qui repousse sa Renaissance d'un jour entier
  (en temps calendaire, les écarts sont des multiples d'un jour). À analyser avant toute intégration ; 8 graines
  seulement.

---

## 3. La cinématique de Renaissance (planche 2)

### Règles
- **Le serveur applique la Renaissance tout de suite** (comme aujourd'hui dans `RebirthService`) ; la cinématique
  est **purement locale** au joueur qui renaît, lancée par un événement serveur → client (« RenaissanceFaite »,
  stade n). Aucune donnée ne dépend de la cinématique : la passer ou la rater ne change rien.
- **Passable** dès 0,8 s (bouton « Passer », touche Échap / bouton B de manette, appui long sur téléphone).
- **Version courte de 3 s** automatique quand le joueur a déjà vu la version longue de ce stade (une valeur « vu » par
  stade dans la sauvegarde, ou simple réglage « cinématique courte » dans les paramètres).
- **Les autres joueurs ne sont jamais bloqués** : ils voient seulement, dans le monde, l'implosion puis le jaillissement
  du vortex de cette base (4 s) et la notification existante (`notifyAll`). Leur caméra n'est pas touchée.
- Le joueur qui renaît n'est pas figé côté serveur ; localement, ses déplacements sont ignorés pendant la cinématique
  (personnage non ancré, aucune collision changée). S'il est en poursuite ou en vol, la cinématique est **différée**
  jusqu'au retour en zone sûre (la Renaissance se fait à l'Autel, donc dans sa base : cas rare).
- Mobile : particules ×0,5, pas de flou, bandes cinéma réduites ; même découpage.

### Découpage (structure commune, 9,5 s ; exemple stade 5)

| Plan | Durée | Caméra | Effets | Son | Texte affiché |
|---|---|---|---|---|---|
| P1 Le serment | 0,0–0,8 s | épaule du joueur, recul lent | bandes cinéma, HUD estompé | grondement grave qui monte | — |
| P2 L'ancien vortex s'emballe | 0,8–2,2 s | panoramique vers le haut, contre-plongée | vortex du stade précédent ×3 en rotation, couleurs qui pâlissent | souffle ascendant | — |
| P3 Effondrement | 2,2–3,2 s | plongée rapide sur le Calice | le vortex est aspiré dans l'anneau, éclat blanc | aspiration, coupure nette | « Pièces → 0 » (discret) |
| P4 La rune du stade | 3,2–4,2 s | gros plan fixe du socle | le glyphe du biome n+1 se grave en lumière | une cloche profonde | — |
| P5 Renaissance | 4,2–6,4 s | orbite large autour de la base | jaillissement + effet signature ; les éléments du palier de base apparaissent | motif musical du stade | — |
| P6 Le salut des dragons | 6,4–7,8 s | travelling le long des perchoirs | les dragons posés jouent « Rugissement » (animation existante, validée) | cris des dragons | — |
| P7 Le titre | 7,8–9,5 s | retour derrière le joueur | bannière + icônes des bonus gagnés | fanfare courte | « Renaissance n · Titre » + multiplicateur et bonus |

Version courte (3 s) : P3 condensé (0,8 s) → P5 (1,4 s) → P7 (0,8 s).

**Ce qui change par stade** (données, pas de code par stade) : palettes (P2-P7), glyphe (P4), émetteur signature et
motif (P5), titre (P7). Une table `RebirthStages` (proposée, à côté de `VortexStages`) suffit.

**Sons** : synthétisés maison comme les autres sons du projet (droits garantis, DECISIONS 2026-12-16) ; 12 motifs
de 2 s + 5 sons communs. Le « chœur » du stade 8 est une nappe synthétique, pas une voix enregistrée.

---

## 4. Le vortex magique : le « Calice draconique » (planche 3)

### Ce qu'il remplace (mesuré dans le code)
- `WorldBuilder` : entonnoir doré (6 disques `Foil` empilés + col `Metal`) à `Layout.Local.Funnel` (0, 14, 18),
  goulotte de pierre, réceptacle « Collecteur » à piliers de cristal.
- `VortexFx` (client) : tornade en Beams et ParticleEmitters (textures intégrées de Roblox), bas à 38 studs, 128
  faisceaux d'anneaux de volume, 3 niveaux de détail (complet / un anneau sur deux / filaments seuls).
- `Visuals` : trajet du dragon perchoir → vortex (orbite) → plané vers l'entonnoir (+6 studs) → perchoir.

### Proposition
Un **Calice draconique** prend la place de l'entonnoir, au même point (`Layout.Local.Funnel`) : le trajet des dragons,
la goulotte et le réceptacle **ne bougent pas** (aucun changement de gameplay ni de Layout). Le vortex de Beams reste
au-dessus ; il prend racine dans le cristal-cœur au lieu de flotter seul.

| Pièce | Description | Triangles LOD0 / LOD1 (PROPOSÉ) | Par stade ? |
|---|---|---|---|
| A. Socle octogonal à 2 gradins | pierre facettée, runes gravées (maillage _Neon séparé) | 1 800 / 500 | commun |
| B. Griffes-colonnes ×2 | pattes de dragon qui tiennent l'anneau (une pièce, miroir) | 1 400 / 400 | commun |
| C. Anneau-collecteur | remplace la coupe ; liseré de runes Neon | 900 / 300 | commun |
| D. Gueule de dragon | bec verseur vers la goulotte existante | 700 / 250 | commun |
| E. Cristal-cœur flottant | pulse à chaque orbe | 120 / 60 | commun |
| F. Ornement du stade | 12 variantes (tableau §1) | ≤ 1 200 / 300 | **oui** |
| G. Dalles-runes ×8 | s'allument en vague au dépôt | 8 × 40 | commun |

Chaîne de fabrication : `blender/scripts/lib_facette.py` (facettes, veines néon, plaques), même principe que
`dragon_v2.py` : 2 FBX par pièce (corps avec texture `_Color` cuite → SurfaceAppearance, et `_Neon`). La couleur du
stade est appliquée **par script** (Neon, Beams, émetteurs) : seul l'ornement F existe en 12 maillages. Collisions :
socle seulement (boîte simple) ; tout le reste CanCollide/CanQuery/CanTouch à faux (comme la tornade actuelle).
Aucune génération Tripo (droits non confirmés).

### Particules et effets (par base)
| Effet | Type Roblox | Débit proche (PROPOSÉ) |
|---|---|---|
| Filaments du vortex | Beams (actuels) | inchangé, nombre selon le stade (3 à 8) |
| Signature du stade | 1 ParticleEmitter, texture originale 256 px | 10–24 /s |
| Étincelles aspirées | ParticleEmitter (actuel) | `sparkRate / 3` (actuel) |
| Brume au pied du Calice | ParticleEmitter | 4 /s |
| Lueur du cristal | PointLight (1 seule) | — |
| Runes | Neon + `Color` animé | — |

Textures de particules : **12 signatures + 3 communes, toutes originales** (à dessiner ; aujourd'hui `VortexFx`
utilise les textures intégrées `smoke_main` et `sparkles_main`).

### Réaction quand un dragon dépose une orbe
1. Le dragon arrive en plané au-dessus de l'anneau (point actuel `Funnel + 6`), lâche l'orbe.
2. L'orbe tombe dans l'anneau : **les runes de l'anneau s'allument en vague** (0,3 s), le **cristal-cœur pulse**
   (échelle 1 → 1,08 → 1 en 0,25 s), **6 à 10 étincelles** de la couleur du stade jaillissent.
3. L'orbe ressort par la gueule de dragon dans la goulotte (trajet actuel), une dalle-rune s'allume sur son passage.
4. Son : tintement court ; hauteur selon la valeur de l'orbe (3 paliers).
5. **Orbe d'exception** (mutation rare ou dragon Mythique et plus, seuil à fixer) : éclair de lumière qui remonte du
   cristal jusqu'au vortex + anneau de choc au sol (1 s).
6. **Regroupement** : au plus 4 réactions par seconde et par base ; au-delà, une seule réaction plus forte. Bases
   voisines : pulsation du cristal seulement, aucune particule.

### Performances (budgets PROPOSÉS, NON MESURÉS — à mesurer dans Studio, profil Téléphone d'abord)
| Niveau | Distance (comme `VortexFx` + `GraphicsProfile`) | Calice | Vortex | Particules vivantes |
|---|---|---|---|---|
| 0 complet | sa base, < seuil « near » | LOD0 + ornement | tous les anneaux | ≤ 250 |
| 1 réduit | bases voisines ou mode réduit | LOD1 + ornement | un anneau sur deux | ≤ 80 |
| 2 lointain | > 420 studs | LOD1 sans ornement | filaments seuls | ≤ 20 |
| Téléphone | multiplicateur | — | — | ×0,5 sur tous les débits |

Budget total visé pour 4 bases : ≤ 500 particules vivantes, ≤ 4 PointLights, ≈ 26 000 triangles de Calices. La
tornade actuelle (128 faisceaux d'anneaux) n'a pas été mesurée ici : la mesurer avant d'ajouter le Calice.

---

## 5. Planches
- `planche_1_douze_stades.png` : 12 cartes (vortex, Calice, palette, bonus).
- `planche_2_storyboard_rebirth.png` : 7 plans avec caméra, effets, son, texte ; frise ; signatures des 12 stades.
- `planche_3_calice_pieces.png` : vue éclatée, pièces A–G, budgets.
Style : cartoon fantasy médiéval draconique (pierre facettée, or, runes, cristaux), dessiné de zéro ; aucune image
d'un autre jeu. Ce sont des intentions : le rendu Roblox sera différent.

---

## 6. Décisions à faire valider
1. **Définition d'un stade** : stade n = après la n-ième Renaissance, thème du biome n+1, stade 0 = Améthyste actuel ;
   réordonnancement des noms de vortex validés (Azur et Aurore retirés ; Feu-follet, Prisme, Couronne ajoutés).
2. **Bonus** : répartition des bonus réduits de C (lézards 3/6/9, couveuses 4/8, vol +1 % 5/10) sur une économie F4
   inchangée, + récompenses d'identité aux stades 1, 2, 7, 11, 12. Ou : identité seule, sans aucun bonus de jeu.
3. **Condition de biome** (`biomeGate` de C) : l'ajouter ou non. Sans elle, le thème « biome conquis » est décoratif.
4. **Cinématique** : durée 9,5 s / 3 s, passable dès 0,8 s, différée en poursuite.
5. **Calice draconique** au point actuel de l'entonnoir, trajets inchangés.
6. Budgets de performance (à confirmer par mesure).

## 7. Points incertains
- Simulations : le simulateur ne modélise ni la perte d'œuf en poursuite ni l'utilité réelle de la force (limites
  connues, ECONOMY.md) ; le profil occasionnel est très dispersé (temps calendaire). Peu de graines (8) : tendances,
  pas des chiffres précis.
- La couveuse et le lézard supplémentaires ont un effet réel qui dépend du rythme de vol d'œufs, peu représenté.
- Lisibilité des stades 9 et 10 (sombres) sur la base de nuit : non vérifiée.
- Coût réel des Beams et particules sur téléphone : non mesuré.
- « Perchoirs de cristal » (stade 7) et « aura de monture » (stade 11) touchent d'autres systèmes (bases, montures) :
  à coordonner avec les agents des bases et des créatures.

## 8. Reproduire
Depuis la racine du dépôt :
```
python PREPARATION/REBIRTH_VORTEX/calcul_stades.py
lune run PREPARATION/REBIRTH_VORTEX/sim_bonus_stades.luau 1 8 50      # ≈ 30 min
PYTHONIOENCODING=utf-8 python PREPARATION/REBIRTH_VORTEX/planches.py
```
