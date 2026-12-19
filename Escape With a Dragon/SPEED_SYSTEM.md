# SPEED_SYSTEM.md : système de vitesse

> Statut (2026-12-11) : **conception, rien n'est intégré au jeu.** Décisions : DECISIONS.md « Validation de la phase 8 et extension majeure ». Plan : PLAN_DEVELOPPEMENT.md.

## 1. Inventaire des formules existantes (relevé dans `GameConfig.luau`, 2026-12-11)
| Élément | Valeur actuelle (PROVISOIRE) |
|---|---|
| Vitesse de départ du joueur | `Player.BaseWalkSpeed` = 18 studs/s, mode « Hybrid » |
| Amélioration Vitesse | +0,6 par niveau, 30 niveaux, prix 250 × 1,6^niv |
| Amélioration Force | +2 par niveau, 50 niveaux, prix 250 × 1,55^niv |
| Poids des œufs | −3,5 % de vitesse par kg au-delà de force × 0,5 ; plancher 45 % |
| Gardiens | 14 + 1,6 × (biome − 1) studs/s (biome 12 ≈ 31,6) ; hors de leur biome : 0,9 × vitesse du joueur sans œuf |
| Compagnons | 3 au maximum ; +2 % + 1 %/rang de rareté + 0,5 %/rang de mutation ; plafond 30 % par statistique |
| Montures | plafond 60 studs/s ; avec un œuf, 20 % seulement du bonus (`CarryFactor`) ; pas de vol avec un œuf |
| Selles | +15 % à +35 % de vitesse, +0 % à +15 % de force selon la selle |
| Index | Peu commun complété : +5 % vitesse ; Épique : +10 % force ; Transcendant : +15 % force ; tailles : +5 % force |
| Rebirth | multiplicateur d'argent seulement (pas de vitesse) |

## 2. À faire avant toute modification (étape 7 du plan)
1. Calculer, biome par biome, la vitesse d'un joueur gratuit (avec et sans œuf, avec la force atteignable) face au gardien.
2. Repérer les biomes où un joueur gratuit ne peut plus distancer le gardien (risque de blocage).
3. Simuler l'ajout des lézards explorateurs et du dragon d'entraînement ; vérifier le plafond pour les joueurs avancés.
4. Présenter les résultats (tableaux, courbes) AVANT de fixer les valeurs.

## 3. Contraintes validées
Un joueur gratuit atteint les 12 biomes ; les gardiens gardent leur intérêt ; les joueurs avancés ne deviennent pas
excessivement rapides ; achats jamais obligatoires.

## 4. Simulation complète des poursuites (2026-12-12, phase 9, lot 1) — RÉSULTATS À VALIDER
Outil : `tools/simulation_poursuite_v3.py` (poursuite 2D sur la vraie géométrie : nids à x = ±62 et z = −70/0/+70,
gardien posé près du nid du milieu, réveil 1,4 s sans capture, capture à 4 studs de la face avant du corps, vitesse
plafonnée à 0,9 × vitesse libre hors du biome, retour jusqu'à l'entrée du village). Sorties :
`REFERENCES/maquettes_phase9/v3_simulations/` (carte de chaleur, tableaux Markdown, JSON). 7 profils × 12 biomes × 5 œufs × 3 nids.
Les profils sont des **joueurs types (hypothèses)** : débutant (rien d'acheté), gratuit occasionnel (≈ 1,5 niveau de
vitesse et 3 de force par biome), gratuit avancé (≈ 2,6 et 4,5 par biome, Index peu commun, compagnons), et ces profils
avec explorateurs, entraînement, monture.

Constats sur le **jeu actuel** :
- Débutant : petit et moyen œuf faciles aux biomes 1 et 2 ; gros œufs impossibles (voulu).
- Gratuit avancé : **dès le biome 3, le poids de l'œuf ne compte plus** (seuil de force > 16 kg) et la marge dépasse
  22 studs partout : la difficulté disparaît trop tôt.
- Gratuit occasionnel : bloqué en partie aux biomes 8 à 12 (1 ou 2 nids sur 3) ; explorateurs, entraînement ou
  monture le débloquent avec les propositions V2.
- Aucun profil n'est bloqué sur les 12 biomes sans achat : le joueur gratuit avancé réussit partout.

**Nouvelle proposition (PROVISOIRE, non appliquée)** :
1. Poids d'un œuf = poids de sa taille × (1 + 0,15 × (biome − 1)) : un Gros œuf du biome 12 pèse 42 kg (force max
   105 → seuil 52 kg, donc toujours transportable au maximum de la progression).
2. Explorateurs : 1 % + 0,27 %/rang de rareté + 0,15 %/niveau (niveau 20 max) par lézard, cumul plafonné à 12 %, moitié
   avec un œuf ; 2 emplacements, 3e à 250 K.
3. Entraînement : +0,25 stud/s par palier, plafond +3 studs/s (bonus plat, compté comme les améliorations).
4. Inchangés : gardiens 14 + 1,6 × (biome − 1), réveil 1,4 s, monture × 0,2 avec un œuf, plafond 60.
Effet : le débutant garde les petits œufs des biomes 1 à 3 ; les gros œufs demandent de la force dans tous les biomes ;
l'occasionnel a une vraie raison de s'entraîner ; le joueur gratuit avancé réussit toujours les 12 biomes.
Limite constatée : au-delà du biome 7, un joueur au maximum de ses améliorations garde une grande avance (marges de 28
à 33 studs). Si tu veux plus de tension en fin de jeu, levier possible (à simuler) : gardiens + 1,8/biome au lieu de 1,6.

### 4 bis. Balayage demandé le 2026-12-12 (poids +5/8/10/12/15 % × 4 progressions de gardiens) — À VALIDER
Script : `tools/balayage_vitesse.py` ; résultats : `REFERENCES/maquettes_phase9/v3_simulations/balayage_vitesse.md/.png`.
Ajout d'un profil « Gratuit intermédiaire » (vitesse 2b, force 3,6b, index 3 %, compagnons ≤ 6 %).
Constats (simulation, pas mesure en jeu) :
- L'occasionnel gratuit rapporte au moins le petit et le moyen œuf dans les 12 biomes dans TOUS les cas.
- L'intermédiaire réussit des gros œufs (11 et 16 kg) dans les 12 biomes dans tous les cas : jamais systématiquement impossible.
- Le poids +x %/biome change peu (70 → 60-68 nids de gros œufs pour l'intermédiaire) : la force achetée avec l'argent du jeu
  progresse plus vite que le poids. Ce n'est pas le levier principal.
- La vitesse des gardiens est le vrai levier : elle réduit la marge de l'avancé (33 → 26 studs au mieux) MAIS rend les bonus
  moins perceptibles pour l'occasionnel (explorateurs : +26 nids à +1,6/biome, +10 à +2,0/biome).
- Recommandation provisoire : gardiens +1,8/biome et poids +8 %/biome (explorateurs +18, entraînement +40, monture +24 nids ;
  intermédiaire 68 nids de gros œufs). Non appliquée.

## 6. Contrôle qualité V4 (2026-12-12 nuit) — variantes F, puis intégration de l'entraînement et des explorateurs
Outil : `tools/equilibrage_F.py`, résultats `REFERENCES/maquettes_phase9/v3_simulations/equilibrage_F.md` (+ `.png`, `_grille.png`).
| Variante | Impossibles sans bonus | avec tous les bonus gratuits | Écart petit/gros au maximum |
|---|---|---|---|
| F0 (proposée) | 3 (B11 Gros, B12 Grand, B12 Gros) | 0 | 18 % |
| F1 plancher adouci | 1 | 0 | 14 % |
| F2 force → plancher ≥ 50 % | 0 | 0 | 9 % |
| F3 gardiens +1,5 | 1 | 0 | 18 % |
| **F4 = F2 + gardiens +1,5 (recommandée)** | **0** | **0** | **9 %** |
| F5 = F4 + plancher adouci | 0 | 0 | 7 % |
Rien n'est appliqué aux gardiens ni au poids des œufs. Intégré (PROVISOIRE) : `GameConfig.Training`, `GameConfig.Explorers`,
calcul dans `Session.speedBonus` / `Session.freeSpeed` (explorateurs à moitié avec un œuf).

## 7. F4 appliquée à titre EXPÉRIMENTAL (CQ V5, 2026-12-13)
`GameConfig.Balance.Active = "F4"` ; `"Ancien"` rétablit exactement l'ancien comportement (test `balancef4.spec`).
Simulation de poursuite (`tools/equilibrage_F4_profils.py`, résultats `equilibrage_F4_profils.md/.png`) :
- 0 situation impossible (12 biomes × 5 tailles, 3 nids) sans bonus, avec chaque bonus, avec tous.
- Œufs réussis sur 60 (sans bonus / tous bonus gratuits) : débutant 12 / 24, occasionnel 17 / 41, intermédiaire 36 / 54,
  avancé 48 / 58.
- Force SEULE : utile seulement jusqu'au biome 4-6 ; vitesse SEULE : suffit pour petits et moyens œufs partout,
  jamais pour un Gros au-delà du biome 4 (sans bonus) : les deux améliorations sont nécessaires.
- Coût du niveau requis pour un œuf Gros (sans bonus) : 4 902 pièces (B1) → 97 723 (B4) → 3,0 M (B6) → 152 M (B8)
  → 108 B (B12). Entraînement complet : 701 187 pièces ; 2 explorateurs au niveau 20 : 5,1 M.
Simulation économique (`tools/compare_f4_progression.luau`, modèle de portage simplifié, joueur actif) : biome 6 à 5,3 h
(ancien 6,5 h), biome 8 à 14,8 h (ancien 8,1 h), biome 12 à 41,8 h (ancien 51,5 h). Joueur 2 h/jour : biome 6 en
96,7 h simulées (ancien 73,0 h). Aucune de ces valeurs n'est une mesure : essais réels nécessaires.

## V318 (2026-12-19) — la vitesse ne s'achète plus
Vitesse du joueur = piste draconique (entraînement avec l'œuf, vrais œufs portés en aventure) : +0,5 stud/s par niveau,
au plus +16 (niveau 32), plein effet en portant un œuf. Les niveaux achetés avant la V318 restent un plancher
(`Session.speedBonus` = max(achats × PerLevel, piste)) ; ensuite Index, compagnons et monture comme avant.
Simulation (8 graines) : médiane biome 8 à 30 h (min 8, max 9), biome 8 en 10,1 h, biome 12 en 36,9 h.
