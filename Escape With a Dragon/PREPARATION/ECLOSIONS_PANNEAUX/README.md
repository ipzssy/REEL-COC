# Préparation : éclosions spectaculaires et panneaux physiques d'amélioration

> **Statut (2026-12-16) : PRÉPARATION SEULEMENT.** Rien n'est intégré au jeu. Aucun fichier hors de ce dossier n'a été modifié ;
> ni Studio, ni Git, ni publication. Toutes les valeurs proposées (durées, positions, budgets, niveaux) sont **PROVISOIRES**
> et à valider par le propriétaire (puis ChatGPT pour la direction artistique).
> Convention : **[MESURÉ]** = lu dans le code ou les données du dépôt ; **[CALCULÉ]** = déduit du code, jamais chronométré
> en jeu ; **[PROPOSÉ]** = nouvelle proposition.

Sources relues : CLAUDE.md, DECISIONS.md, GAME_DESIGN.md, AUDIT_REFONTE_V2.md, REFONTE_V2_INSTRUCTIONS.md (§8, §9, §16),
OBSERVATIONS_DA_CHATGPT.md, REFERENCES/DIRECTION_ARTISTIQUE_V2.md, REFERENCES/videos_v2/ANALYSE.md, CINEMATIC_STUDIO.md,
PHASE3_PLAN_SUITE.md, BASE_DESIGN.md ; code : `HatchReveal.luau`, `EggService.luau` (hatchReady), `EggFamilies.luau`,
`GraphicsProfile.luau`, `Config/Animations.luau`, `Config/Layout.luau`, `GameConfig.luau` (Upgrades, Eggs, Mounts, Backpack),
`UpgradeService.luau`, `UI/Ecrans/Ameliorations.luau`, `UI/Hud.luau` (invites de base), `World/WorldBuilder.luau` (panneau) ;
données : `DRAGON_DATABASE.json`, `EGG_DATABASE.json`, `MUTATIONS.json`.

## Fichiers de ce dossier
| Fichier | Contenu |
|---|---|
| `README.md` | ce document |
| `dessiner_maquettes.py` | script PIL qui régénère les 4 images (`python dessiner_maquettes.py`) |
| `storyboard_eclosion.png` | story-board de l'éclosion en 9 vignettes (P1 → P9), durées par rareté, caméra, son |
| `frise_raretes_eclosion.png` | durée et effets cumulés pour les 12 raretés, comparés à l'existant calculé |
| `plan_base_panneaux.png` | plan de dessus d'une base : existant (gris) + 14 emplacements de panneaux proposés |
| `croquis_objets_amelioration.png` | 3 croquis d'objets (Balance de l'Orfèvre, Pierre de l'Épreuve, Athanor runique) + plaque d'information |

Les maquettes sont des intentions de mise en scène et de disposition, pas des rendus du jeu : un rendu 2D n'est **pas** une
preuve de fonctionnement dans Roblox (DIRECTION_ARTISTIQUE_V2 §7).

---

# PARTIE 1 — Éclosions spectaculaires

## 1.1 Existant [MESURÉ]
- **Déclenchement** : `EggService.hatchReady` (intention C→S `HatchReady`) crée le dragon côté serveur, puis envoie
  `HatchReveal` (S→C, affichage seul) avec `species, size, mutation, power, orbValue, index, uid, slot, nouveau`.
  Tous les œufs prêts éclosent d'un coup ; le client les met **en file** et joue chaque cinématique **en entier**, l'une après l'autre.
- **Cinématique** (`HatchReveal.luau`, 912 lignes) : scène isolée à `y = 2400`, enceinte sombre de 8 murs, socle cylindrique +
  liseré octogonal, 8 pierres-runes, fissures en segments Neon, éclats en `WedgePart` balistiques, onde de choc en particules,
  flash d'écran teinté (adouci au CQ phase 8), dragon agrandi de 10 % à 100 %, orbite de caméra, puis fiche (`Resultat.montrer`).
- **Paliers de rareté** : 4 seulement (`tierOf`) : ordre 1-2 → 1 ; 3-4 → 2 ; 5-7 → 3 ; 8-12 → 4. Les raretés 8 à 12
  (Cosmique → Primordial) ont donc **la même mise en scène**.
- **Familles d'œufs** : 8 couleurs coquille/lueur (`FAMILY_COLORS`) et 8 accélérations de particules d'élément.
- **Sons** : 4 sons originaux synthétisés (charge, fissure, éclat, révélation), communs à toutes les raretés et familles.
- **Textures de particules** : table `TEXTURES` **vide** → textures par défaut de Roblox (AUDIT §3.2 point 8).
- **Profils graphiques** (`GraphicsProfile`) : particules ×0,35 / ×0,6 / ×1 ; fissures 8 / 12 / 18 ; vitesse de cinématique
  ×1,5 / ×1,2 / ×1 ; faisceaux et lumières coupés sur téléphone ; option joueur « passer les cinématiques » ; option secousses.
- **Animation « Presentation »** : existe dans `Config/Animations.luau` pour **6 familles sur 12** (Quadrupède, Wyverne,
  Serpentin, Hydre, Amphiptère, Raie). **Elle n'est pas jouée explicitement par `HatchReveal`** : la présentation actuelle
  fait pivoter le modèle (`PivotTo`) pendant que la caméra orbite. Les 6 autres familles (Draconet, Béhémoth, Plume,
  Cristallin, Spectral, Astral) n'ont aucune animation.
- **Durée [CALCULÉ]**, profil PC, vitesse 1, hors fiche : ≈ **7,9 s** (rareté de palier 1) à ≈ **9,4 s** (palier 4).
  Un Commun dure donc presque autant qu'un Primordial. Jamais chronométré en jeu.
- **Incohérence possible à vérifier** : l'œuf du socle utilise `EggFamilies.ofElement(élément du dragon)`, alors que l'œuf
  vu au nid et porté utilise `EggFamilies.ofBiome(biome)`. Un dragon dont l'élément ne correspond pas à la famille du biome
  ferait éclore un œuf d'une autre couleur que celui que le joueur a rapporté.

## 1.2 Principes de la proposition [PROPOSÉ]
1. **Courte en bas, grandiose en haut** : 3,4 s pour un Commun, 11,7 s pour un Primordial (vitesse normale, hors fiche).
2. **12 identités de rareté** (au lieu de 4 paliers), effets **cumulatifs** : chaque rareté ajoute un effet lisible.
3. **8 identités de famille d'œuf** : couleur, matière de la coquille, motif des fissures, particule d'élément, timbre sonore.
4. **12 cadrages de famille de dragon** + animation `Presentation` propre à chaque famille (réutilise la production phase 3).
5. **Toujours passable** : « Passer » dès 0,5 s (bouton, toucher n'importe où, touche Échap / bouton B de la manette).
6. **Le serveur reste seul juge** : la cinématique ne fait qu'afficher un résultat déjà créé ; aucune nouvelle intention C→S.

## 1.3 Découpage plan par plan (voir `storyboard_eclosion.png`)
Durées par plan : C = Commun, L = Légendaire, P = Primordial (interpolation pour les autres, voir 1.4).

| Plan | Caméra | Action / effets | Son | C | L | P |
|---|---|---|---|---|---|---|
| P1 Établissement | plan large fixe, FOV 50, hauteur 9 | l'œuf (vrai modèle de famille) descend sur le socle, brume basse | souffle grave | 0,4 | 0,8 | 1,2 |
| P2 Vacillement | gros plan, travelling avant lent | 3 à-coups de rotation, poussière qui tombe de la coquille | coquille qui gratte | 0,4 | 0,7 | 0,9 |
| P3 Runes | plongée 60°, rotation lente | 8 pierres s'allument en cercle (couleur de famille) | 8 notes montantes | — | 0,8 | 1,2 |
| P4 Charge | contre-plongée | liens d'énergie runes → œuf (Beam), particules aspirées, lévitation | charge (existant) | 0,6 | 1,2 | 1,8 |
| P5 Fissures | très gros plan | fissures progressives au motif de la famille, micro-secousses | fissure (existant) | 0,5 | 0,9 | 1,3 |
| P6 Éclatement | plan large | flash teinté (jamais blanc pur), onde au sol, éclats de coquille | éclat (existant) | 0,3 | 0,5 | 0,8 |
| P7 Révélation | même axe que P6 | silhouette à contre-jour, puis lumière de face (yeux d'abord) | rugissement de l'espèce | 0,4 | 0,8 | 1,5 |
| P8 Présentation | orbite de 50° | animation `Presentation` de la famille, veines/néons qui pulsent, effet de mutation | thème de rareté | 0,8 | 1,8 | 3,0 |
| P9 Fiche | 3/4 fixe, dragon à gauche | fiche existante (nom, rareté, taille, mutation, stats, « Poser sur un perchoir ») | carillon | joueur | joueur | joueur |
| **Total hors fiche** | | | | **3,4 s** | **7,5 s** | **11,7 s** |

Transitions : coupes franches sur l'impact (P5→P6, P6→P7), fondus enchaînés partout ailleurs (pas de saut de caméra
gratuit). Bandes cinéma 2 % en haut et en bas (masquées sur téléphone en portrait).

## 1.4 Les 12 raretés (voir `frise_raretes_eclosion.png`)
| # | Rareté | Durée | Effet ajouté (cumulatif) | Particules max PC / Tél. |
|---|---|---|---|---|
| 1 | Commun | 3,4 s | socle, vacillement, fissures, éclats ; P3 sauté | 150 / 50 |
| 2 | Peu commun | 4,0 s | runes rapides (P3 court) | 180 / 60 |
| 3 | Rare | 4,8 s | liens d'énergie, brume teintée par la rareté | 250 / 90 |
| 4 | Épique | 5,8 s | anneau runique flottant qui tourne autour de l'œuf, double vague de fissures | 320 / 110 |
| 5 | Légendaire | 7,5 s | secousse caméra (si option active), rayons de contre-jour, thème musical court | 420 / 150 |
| 6 | Mythique | 8,2 s | éclats incandescents qui retombent en braises, onde de choc double | 480 / 170 |
| 7 | Divin | 8,8 s | colonne de lumière verticale, étincelles dorées en pluie lente | 540 / 190 |
| 8 | Cosmique | 9,6 s | fond qui passe en voûte étoilée (Sky local de scène), teinte d'écran | 600 / 210 |
| 9 | Céleste | 10,2 s | aurores au plafond (Beam ondulants), l'œuf s'élève plus haut | 650 / 230 |
| 10 | Transcendant | 10,8 s | le socle s'ouvre en pétales de pierre, double anneau runique | 700 / 250 |
| 11 | Secret | 11,3 s | **faux départ** : P1-P2 joués comme un Commun gris, puis noir total, seuls les yeux s'allument, révélation brutale | 700 / 250 |
| 12 | Primordial | 11,7 s | séisme, fissures qui courent dans le sol de la scène, couronne de flammes, rugissement long | 800 / 280 |

Règles : la musique de rareté n'existe qu'à partir de Légendaire (évite la répétition sur les éclosions fréquentes) ;
la teinte d'écran ne dépasse jamais 15 % ; aucun flash plein écran blanc (retour CQ phase 8 conservé).

## 1.5 Les 8 familles d'œufs
| Famille | Coquille (matière) | Motif des fissures | Particule d'élément | Fond / brume | Timbre sonore |
|---|---|---|---|---|---|
| Feu | écailles de basalte rouge | veines de lave ramifiées | flammèches montantes, braises | brume orangée | craquement de braise |
| Glace | cristal givré translucide | étoile de givre depuis le sommet | flocons, éclats de glace qui tombent | brouillard bleu froid | tintement de verre |
| Nature | écorce et mousse | fissures en racines descendantes | feuilles et spores qui planent | brume verte, lucioles | bois qui craque |
| Électricité | métal sombre à rivets | zigzags qui sautent d'un point à l'autre | arcs électriques courts (Beam animés) | orage lointain (éclairs du fond) | grésillement |
| Cristal | facettes violettes | cassures droites géométriques | paillettes et éclats facettés | reflets prismatiques | carillon cristallin |
| Lumière | nacre dorée | rayons qui partent du centre | plumes de lumière, poussière d'or | halo crème | chœur bref |
| Ténèbres | obsidienne violette | fissures qui « saignent » une fumée violette | fumée lente, yeux dans la brume | noir violacé | souffle grave inversé |
| Cosmique | coquille-nébuleuse | constellations qui se relient | poussière d'étoiles, petites comètes | voûte étoilée dès P1 | nappe synthétique |

**Correction proposée** : la famille d'œuf affichée doit être celle de l'œuf rapporté (biome du nid). Le serveur ajoute
`eggFamily` (ou `biome`) au message `HatchReveal` : pure donnée d'affichage, aucune autorité donnée au client.

## 1.6 Les 12 familles de dragons (réutilisation de la phase 3)
| Famille (archétype) | Espèces | `Presentation` [MESURÉ] | Cadrage P7-P8 [PROPOSÉ] | Geste de présentation souhaité |
|---|---|---|---|---|
| Draconet | 6 | absente | caméra basse et proche (petit gabarit) | sautille, secoue la tête, petite flamme/éternuement |
| Quadrupède | 9 | existe | 3/4 face, hauteur d'épaule | se dresse, ailes ouvertes, rugit |
| Wyverne | 10 | existe | contre-plongée | bat des ailes-bras, s'élève d'un mètre et se repose |
| Serpentin | 11 | existe | caméra haute, corps enroulé en S | s'enroule autour du socle et lève la tête |
| Amphiptère | 4 | existe | plan large latéral | spirale ailée autour de l'œuf brisé |
| Béhémoth | 11 | absente | très basse contre-plongée, socle qui tremble | frappe le sol des deux pattes avant |
| Raie | 7 | existe | plongée | décolle à plat, plane un tour, se pose |
| Hydre | 9 | existe | plan plus large (têtes) | têtes qui se réveillent une à une, désynchronisées |
| Plume | 9 | absente | 3/4 face | déploie la collerette et les plumes, ébroue |
| Cristallin | 6 | absente | contre-jour coloré | éclats de son corps qui pivotent et s'emboîtent |
| Spectral | 5 | absente | lumière froide, fond plus sombre | apparaît en transparence puis se densifie |
| Astral | 6 | absente | fond étoilé imposé | les constellations du corps s'allument une à une |

Tant qu'une famille n'a pas son animation : repli sur `Repos` (ou modèle figé) + pivot lent actuel. La cadence de
production des 6 animations manquantes suit le plan de phase 3 (lots 4 à 6) ; cette préparation n'ajoute **aucun lot**,
elle demande seulement que chaque famille livre aussi `Presentation` (≈ 2 à 3 s, terminée en pose stable pour la fiche).

## 1.7 Mutations à la révélation (8, `MUTATIONS.json`)
Effet superposé en P7-P8, en plus des matériaux de mutation déjà en jeu :
Normal (aucun) · Or (paillettes dorées, reflets métalliques) · Diamant (éclats blancs qui scintillent) · Arc-en-ciel
(halo qui change de teinte) · Radioactif (lueur verte pulsée, bourdonnement) · Galactique (poussière violette en orbite) ·
Spectral (fantômes décalés qui rejoignent le corps) · Astral (petites étoiles qui gravitent). Une mutation ajoute 0,4 s à P8.

## 1.8 Passer, version express, éclosions groupées
- **Passer** : visible dès 0,5 s ; un appui = saut direct à la fiche (comme aujourd'hui) ; un 2e appui ferme la fiche.
- **Express (2 s)** [PROPOSÉ] : espèce **déjà connue** ET rareté ≤ Rare → P1 + P5-P6 + P8 raccourci.
- **Groupée** [PROPOSÉ] : si plusieurs œufs sont prêts, un seul plan montre tous les œufs côte à côte qui éclatent
  ensemble, puis une fiche récapitulative ; la cinématique complète n'est jouée que pour les espèces **nouvelles** ou les
  raretés ≥ Épique (dans l'ordre croissant de rareté, la meilleure en dernier).
- Accessibilité : « Réduire les animations » (existant) → version express partout, aucune secousse, aucun flash.

## 1.9 Coût en performances [PROPOSÉ, à mesurer]
- Budget d'instances de la scène : ≤ 160 pièces (aujourd'hui ≈ 120 [CALCULÉ] : 10 murs/sols, socle et 16 bords, 8 runes
  × 5, fissures jusqu'à 24, éclats jusqu'à 16) ; maillages réutilisés (socle et pierres en `MeshPart` uniques au lieu de
  primitives multiples) pour **réduire** ce nombre.
- Particules simultanées maximales : tableau 1.4 (téléphone ≈ 35 % du PC, cohérent avec `particles = 0,35`).
- Lumières : 3 `PointLight` sur PC (clé, contre-jour, œuf), 0 sur téléphone (déjà le cas).
- Pas de `Beam` sur téléphone (déjà le cas) ; aurores et liens remplacés par des particules.
- Mesures à faire dans Studio : temps d'image pendant P6 (pire moment) pour les raretés 1, 5 et 12, profils Téléphone et
  PC, mémoire avant/après (fuite si la scène n'est pas détruite). **Aucune mesure n'a été faite.**

## 1.10 Pièces 3D, textures et sons à produire
| # | Élément | Détail | Outil | Priorité |
|---|---|---|---|---|
| 1 | Socle de révélation | octogone à 2 étages, liseré à incruster, gravures ; 1 maillage + `_Neon` | Blender (lib_facette) | haute |
| 2 | Pierre-rune | 1 maillage, 8 glyphes originaux en `Decal`/néon | Blender + PNG | haute |
| 3 | Fragments de coquille | 6 fragments génériques (teinte par famille) au lieu de `WedgePart` | Blender | haute |
| 4 | Anneau runique flottant | anneau facetté + glyphes (Épique et +) | Blender | moyenne |
| 5 | Socle « pétales » | variante articulée du socle (Transcendant et +) | Blender | basse |
| 6 | Fonds | voûte de pierre, ciel étoilé (Sky de scène), nuit violacée | Blender / textures | moyenne |
| 7 | Couronne de flammes | anneau de flammes pour Primordial | particules + maillage | basse |
| 8 | Textures de particules | étincelle, éclat, lueur, rune, fumée, étoile + 8 d'élément (flamme, flocon, feuille, éclair, facette, plume de lumière, volute, poussière cosmique) | PNG originaux (PIL/Blender) | **haute** (champ `TEXTURES` vide) |
| 9 | Sons | 8 timbres de famille, 4 thèmes de rareté (Légendaire, Divin/Cosmique, Céleste/Transcendant, Secret/Primordial), 8 notes de runes, faux départ Secret | synthèse originale (`tools/synth_hatch_sounds.py`) | moyenne |
| 10 | Animations `Presentation` | 6 familles manquantes (voir 1.6) | Blender (phase 3) | dépend de la phase 3 |
Les 8 œufs de famille existent déjà (`Assets.Oeufs.<Famille>`, CQ V5) : à réutiliser, pas à refaire.

## 1.11 Intégration future (quand elle sera autorisée)
- Rendre la cinématique **pilotée par des données** : `Shared/Config/Eclosion.luau` (raretés, familles, durées, budgets,
  marqués PROVISOIRE) et une logique pure `Shared/Logic/PlanEclosion.luau` (durée et liste des plans selon rareté, profil,
  « déjà connu », nombre d'œufs) testée par Lune.
- Serveur : seul ajout `eggFamily` dans le message `HatchReveal` (affichage). Aucune nouvelle remote C→S.
- `HatchReveal.luau` (912 lignes) à découper en scène / caméra / effets / fiche en même temps (AUDIT §3.4 point 14).

---

# PARTIE 2 — Panneaux physiques d'amélioration

## 2.1 Existant [MESURÉ]
- **Un seul objet** : `PanneauAmeliorations` (pièce 16 × 12 × 1,2, plastique violet) en `(-30, 0, -42)` local, titre
  flottant « AMÉLIORATIONS ». Son invite (créée côté client dans `Hud.bindBasePrompts`) ouvre l'écran « La forge ».
- **8 améliorations** (`GameConfig.Upgrades`, toutes PROVISOIRES) : Valeur des orbes, Vitesse des lézards, Lézards actifs,
  Dragons producteurs (prix des emplacements de `BaseService`), Force, Vitesse, Chance de Roll, Emplacements de Roll.
  Plus 2 améliorations **par dragon** (Niveau, Vitesse de vol) dans l'écran Dragons.
- **Serveur autoritaire** : `Guard.on("BuyUpgrade", {id ∈ liste, quantité 1..99 optionnelle})`, prix recalculé à chaque
  niveau, argent débité par `Session.spend`, max respecté ; le client n'envoie que l'id et la quantité. Bon socle : les
  panneaux physiques peuvent **réutiliser exactement cette intention**.

## 2.2 Les 13 types demandés (§9 V2) face à l'existant
| §9 V2 | Existant | Statut |
|---|---|---|
| Production | aucune amélioration globale ; améliorations « Niveau » par dragon | **à arbitrer** (voir décision D5) |
| Valeur des orbes | `OrbSellValue` | existe |
| Emplacements | `ProductionSlots` | existe |
| Nombre de lézards | `LizardSlots` | existe |
| Vitesse des lézards | `LizardHarvestSpeed` | existe |
| Capacité de transport | aucune (sens à préciser : orbes par voyage de lézard ?) | **nouveau, à simuler** |
| Force | `Strength` | existe |
| Vitesse | `Speed` | existe |
| Sac | aucune ; **capacité 15 VALIDÉE** (`Backpack.Capacity`, CLAUDE.md « sac 15 ») | **conflit** avec une valeur validée |
| Incubation | aucune ; `MaxIncubators = 3` « achetables ensuite » (PROVISOIRE) | **nouveau, à simuler** |
| Chance des tirages gratuits | `RollLuck` | existe |
| Emplacements de tirage | `RollSlots` | existe |
| Capacités des montures | aucune (`GameConfig.Mounts` fixe) | **nouveau, à simuler** (vitesse plafonnée, poursuite) |

## 2.3 Objets, emplacements et retours visuels (voir `plan_base_panneaux.png` et `croquis_objets_amelioration.png`)
Positions en coordonnées locales de base `(x, z)`, -Z = devant. **PROVISOIRES** : vérifiées seulement contre `Layout.luau`
(perchoirs, incubateurs, Roll, collecte, vente, fusion, vitrine), **pas** contre le décor ajouté par `dressBase`/Monde9.

| # | Amélioration | Objet 3D (original) | Position | État selon le niveau | Retour à l'achat |
|---|---|---|---|---|---|
| 1 | Valeur des orbes | Balance de l'Orfèvre (fléau d'or, tête de dragon, plateaux d'orbes et de pièces) | (20, -48), près du comptoir | 1 rune du socle allumée tous les 5 niveaux ; yeux de la tête aux paliers | orbes qui roulent sur le plateau, pluie de pièces, tintement |
| 2 | Dragons producteurs | Stèle des Perchoirs (obélisque gravé de 21 encoches) | (-49, 36), à gauche des perchoirs | une encoche dorée par emplacement acheté | le nouveau perchoir s'élève et s'allume (le perchoir grisé existe déjà) |
| 3 | Production *(à arbitrer)* | Autel du Vortex (cristal-cœur sous l'entonnoir) | (-13, 12) | intensité du cœur | pulsation qui remonte jusqu'au vortex |
| 4 | Lézards actifs | Terrier de pierre à 10 alcôves | (13, -18), allée des lézards | une alcôve éclairée par lézard | un lézard sort de l'alcôve et salue |
| 5 | Vitesse des lézards | Sablier de cuivre à mousse | (13, -28) | le sable coule plus vite | sablier qui se retourne, étincelles vertes |
| 6 | Capacité de transport | Râtelier de hottes en osier | (-13, -24) | une hotte de plus par palier | la hotte se remplit d'orbes lumineuses |
| 7 | Force | Pierre de l'Épreuve (rocher facetté, anneau de fer, chaînes) | (-46, -38), cour de la forge | griffures lumineuses par palier | le rocher se soulève et retombe, secousse, poussière |
| 8 | Vitesse du joueur | Stèle des Vents (obélisque ailé et girouette) | (-44, -49) | la girouette tourne plus vite | rafale de vent et feuilles autour du joueur |
| 9 | Sac *(conflit)* | Malle du Voyageur | (-34, -33) | sangles / boucles | couvercle qui s'ouvre |
| 10 | Incubation | Athanor runique (four-tour à coupole, conduits vers les incubateurs) | (-31, 2), face aux incubateurs | braises et cadran de runes | les conduits s'illuminent jusqu'aux 3 incubateurs |
| 11 | Chance de Roll | Astrolabe draconique (anneaux qui tournent) | (31, 4), près des stations | un anneau de plus aux paliers | les anneaux s'alignent, éclat de chance |
| 12 | Stations de Roll | Lutrin du Dresseur | (31, -22) | — | la nouvelle station de Roll se déplie |
| 13 | Montures | Râtelier des Selles | (49, 36), à droite des perchoirs | selles plus ornées | la selle brille, rugissement de la monture |
| 14 | **Toutes (alternative)** | Grand Pupitre de la Forge (remplace le panneau violet actuel) | (-30, -44) | — | ouvre l'écran « La forge » (inchangé) |

Règle CLAUDE.md « pas de bâtiment pour les menus » : ces objets **achètent directement** ; seul le Grand Pupitre ouvre le
menu, comme le panneau actuel. Le menu reste partout accessible (alternative exigée par le §9).

## 2.4 Interaction (PC, téléphone, tablette, manette)
- **Deux invites par objet** (`ProximityPrompt`, créées côté client seulement dans **sa propre base**) :
  1. « Améliorer » : `HoldDuration` 0,35 s (anti-achat accidentel), touche E / bouton X, envoie `BuyUpgrade(id, 1)` ;
  2. « Détails » : touche F / bouton Y, ouvre l'écran existant directement sur la carte de cette amélioration (×1, ×5, Max).
- **Plaque d'information** (croquis du bas) : `SurfaceGui` sur l'objet, lisible à ≤ 14 studs (portée de l'invite actuelle) :
  nom, niveau actuel → suivant, valeur actuelle → après, prix, état (achetable / or insuffisant avec le manque / maximum).
  Au-delà de 14 studs : `BillboardGui` compact (nom + niveau) ; masquée au-delà de 40 studs.
- **Téléphone / tablette** : l'invite se touche ; taille du texte de plaque ≥ 18 px à l'écran (règle de l'écran actuel) ;
  `RequiresLineOfSight = false` (déjà le cas) ; pas de double invite superposée (décalage vertical des deux invites).
- **Manette** : X = acheter (maintien), Y = détails ; `ProximityPromptService` gère déjà la sélection de l'invite la plus
  proche ; aucune navigation de menu nécessaire pour un achat simple.
- **Visiteurs** : ils voient les objets et leur niveau (attributs répliqués) mais n'ont aucune invite dans une base qui
  n'est pas la leur ; le serveur n'agit de toute façon que sur le profil de l'expéditeur.
- Pendant une poursuite, un vol ou une cinématique : invites désactivées (comme le HUD aujourd'hui).

## 2.5 Autorité serveur
- **Aucune nouvelle remote** : achat = `BuyUpgrade(id, quantité)` existant, mêmes vérifications (`Guard`, prix, max, argent).
- Le serveur écrit le niveau en **attribut** sur l'objet de la base (`Niveau_<id>`) après chaque achat : l'apparence liée au
  niveau est identique pour tous les clients et survit au streaming.
- Le retour visuel « achat » est joué par le client **quand l'attribut change** (jamais à l'envoi de l'intention) : pas
  d'effet si le serveur refuse.
- Les nouvelles améliorations (transport, incubation, montures, éventuellement production) passent par `GameConfig` +
  simulateur économique **avant** toute valeur (CLAUDE.md, AUDIT §5 : règle de poursuite corrigée → simulations → prix).

## 2.6 Performances
14 objets × 4 bases = 56 modèles. Proposé : maillages à facettes partagés (≤ 1 500 triangles par objet), `SurfaceGui`
uniquement pour la base du joueur, animations de niveau en boucle coupées au-delà de 60 studs (`DecorLod` existant),
particules seulement au moment de l'achat. À mesurer avec 4 bases pleines (référence existante : 60 FPS PC, AUDIT §1).

## 2.7 Pièces 3D à produire
14 objets du tableau 2.3, chacun en 2 maillages (corps + `_Neon`) selon la chaîne `lib_facette` ; 1 gabarit de plaque
(`SurfaceGui`) commun ; textures de particules partagées avec l'éclosion (étincelle, pièce, poussière, feuille). Ordre
proposé : 14 (Grand Pupitre), 1, 7, 2, 4, 5, 11, 12, 8 (améliorations existantes), puis 10, 6, 13, 3, 9 après arbitrage.
Ces objets relèvent aussi de l'architecture médiévale des bases (préparation parallèle) : **harmoniser palette et
matières avec ce chantier** avant Blender.

---

# Décisions à valider
- **D1** Durées par rareté (3,4 s → 11,7 s) et suppression des 4 paliers au profit de 12 identités cumulatives.
- **D2** Versions express (espèce connue, ≤ Rare) et groupée (plusieurs œufs) ; seuil « Épique » pour la cinématique complète.
- **D3** Faux départ de la rareté Secret (amusant, mais peut être perçu comme une tromperie : à trancher).
- **D4** Ajout de `eggFamily` dans `HatchReveal` pour que l'œuf éclos soit celui rapporté du nid.
- **D5** « Production » : (A) nouvelle amélioration globale à simuler, ou (B) l'Autel du Vortex ouvre les améliorations
  individuelles existantes des dragons. **Recommandation : B** (aucune nouvelle économie).
- **D6** « Sac » : la capacité 15 est validée ; garder 15 (pas d'objet) ou rouvrir la décision.
- **D7** Sens de « Capacité de transport » (orbes par voyage de lézard ? autre ?), et « Incubation » (vitesse ou
  incubateurs supplémentaires — attention à l'éclosion instantanée payante de DECISIONS.md, qui vend du temps).
- **D8** Améliorations des montures (respect du plafond de vitesse et de la poursuite, simulation obligatoire).
- **D9** Emplacements du plan et noms des objets ; invite d'achat direct avec maintien 0,35 s.

# Points incertains
- Durées existantes **calculées** d'après le code, jamais chronométrées ; idem pour le nombre de pièces de la scène.
- Positions des panneaux non confrontées au décor réel des bases (`dressBase`, Monde9, futures bases médiévales).
- L'incohérence famille d'œuf (élément / biome) est déduite du code : à confirmer en jeu avec un dragon d'élément atypique.
- Je n'ai pas vérifié si `CreatureAnim` joue déjà `Repos` sur le modèle de la scène d'éclosion (attribut `AnimSet`).
- Budgets de particules et de triangles : estimations, aucune mesure sur téléphone ou console (limite connue, AUDIT §6).
- Le contenu des 6 animations `Presentation` manquantes dépend de la phase 3 (squelettes des familles non encore animées).
