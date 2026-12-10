# GAME_DESIGN.md — Cahier des charges

Source : brief utilisateur du 2026-12-09 (37 sections). Ce document en est la synthèse opérationnelle ;
toute décision complémentaire est dans DECISIONS.md.

## Boucle principale
1. Les dragons producteurs volent perchoir → vortex → entonnoir : 1 orbe par voyage.
2. Les orbes descendent dans la collecte. Le joueur les ramasse (sac 15) ou les lézards les transportent.
3. Vente → argent → améliorations, emplacements, lézards (Roll gratuit), Rebirth.
4. De jour, exploration des biomes : voler un œuf, fuir les gardiens jusqu'au village, incuber, éclore.
5. Rebirth : reset argent + emplacements, multiplicateur permanent, évolution visuelle de la base.

## Contenu
| Élément | Quantité | Fichier |
|---|---|---|
| Dragons | 93 (15/12/12/10/10/8/6/6/5/4/3/2) | DRAGON_DATABASE.json |
| Lézards | 60 | LIZARD_DATABASE.json |
| Biomes | 12 | WORLD_DESIGN.md |
| Œufs | 12 de biome + 3 d'événement (Or, Diamant, Arc-en-ciel) | EGG_DATABASE.json |
| Tailles | 5 (Petit → Gros, indépendantes de la rareté) | EGG_DATABASE.json |
| Mutations | 8 | MUTATIONS.json |

## Systèmes (section du brief → document)
Bases §7 → BASE_DESIGN.md · Production §8-10 → ECONOMY.md · Roll §11 · Incubation §15 · Poursuites §16 ·
Montures §17 · Améliorations §18 · Rebirth §19 · Hors ligne §20 · Index §21 · Classements §22 · Amis §23 ·
Cadeaux §24 · Passe §25 · Boutique §26 → MONETIZATION.md · Interfaces §27-29 → UI_DESIGN.md ·
Tutoriel §30 · Modélisation §32 → BLENDER_ASSETS.md · Animations §33 → ANIMATIONS.md ·
Optimisation §34 → OPTIMIZATION.md · Architecture §35 → ARCHITECTURE.md.

## Classements (§22) — état et suite prévue
- En jeu : 4 panneaux au village (richesse, meilleurs récolteurs, collection, Rebirth), top 5 des joueurs du serveur.
- Prévu (non commencé) : classements **mondiaux** (OrderedDataStore, rafraîchis toutes les quelques minutes),
  **régionaux** (par pays du joueur, `LocalizationService:GetCountryRegionForPlayerAsync`) et **entre amis**
  (filtre sur la liste d'amis du joueur, affiché dans l'interface et non sur les panneaux).
- Toujours exclu : tout classement de dépenses (Robux ou monnaie).

## Contraintes
- Serveur autoritaire, aucun achat requis pour le tutoriel ou le gameplay principal.
- Achats aléatoires payants : vérifier PolicyService (`ArePaidRandomItemsRestricted`) et afficher les probabilités.
- PC, mobile, tablette, console (navigation manette).
- Ne jamais publier sans validation.

## Tutoriel (16 étapes du brief)
`profile.tutorialStep` existe et avance déjà aux étapes 8 → 11 (amélioration, Roll, achat de lézard).
Flèches, textes et étapes 1-7 / 12-16 : phase 8.
