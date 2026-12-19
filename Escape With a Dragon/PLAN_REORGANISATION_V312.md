# Plan de réorganisation — retours du véritable test joueur (2026-12-19)

Point de restauration : **V311** (place privée). Biomes, place principale : non touchés. Rien publié.
Plan dessiné : `CAPTURES/2026-12-19_reorganisation/PLAN_PROPOSE_BASE_ET_VILLAGE.png` (à valider avant intégration, §13).

## Constats faits dans le code (Studio fermé, photos du test non reçues)
- **Deux architectures de base coexistent** : seule la base 1 a l'architecture « de référence » V248
  (`Shared/Config/BaseReference`) ; les bases 2 à 4 gardent l'ancienne. Selon la base attribuée, le joueur ne voit pas
  la même chose. La nouvelle disposition remplacera les deux, pour les quatre bases.
- **Habitats** : 2 débloqués au départ (`StartingProductionSlots = 2`), 8 au maximum, achetables. Le profil testé hier
  avait bien 2 habitats (« 2 > 3 » sur le panneau). « Un seul nichoir » vient donc de la disposition (habitats en
  terrasse au fond, les 6 fermés mal lisibles) ou d'un dragon non placé — à confirmer à l'image.
- **Permissions** : collecteur, vente et incubateurs contrôlés côté serveur ; panneaux et carte du Roll n'existent que
  sur la base du joueur. **Défaut trouvé : la piste draconique acceptait n'importe quel joueur → corrigé** (serveur,
  `PisteService.pisteSous`), test `tests/permissions_bases.spec.luau`. Aucune ancienne station Force/Vitesse active.
- **Forge** : atelier à colombages (section 11 de `buildBaseReference`) → à supprimer ; les 2 panneaux le remplacent.

## Nouvelle base (64 × 64 studs, allée centrale de ≈ 50 studs)
Porte draconique (nom du propriétaire gravé, évolue à chaque Renaissance) → apparition → **les deux panneaux de part
et d'autre de l'apparition** → collecteur magique au centre (orbes visibles, vente dorée juste à côté, bien distincte)
→ cour des lézards → piste en anneau → **8 habitats en arc au fond**, espacés pour les envols (2 ouverts, 6 scellés
lisibles comme « à acheter »). Roll (5 socles tournés vers l'allée) à gauche, incubateurs-nids (×3) à droite.
Supprimés : forge, donjon, bâtiments et textes flottants sans usage.

## Village
Place centrale avec classements (podiums, trophées, statues), reliée aux 4 bases ; entrée monumentale de l'arène
(tête de dragon, bannières, portail, lumières) au bout de l'allée nord ; zones sauvages au sud (biomes inchangés).

## Installations à refaire (présentation seulement, logique réutilisée)
Incubateurs-nids (griffes, cristaux, runes, œuf visible, temps lisible, animation d'éclosion proche) · collecteur
magique (réception, dépôt des dragons, reprise par les lézards, quantité simple) · lézards des socles tournés vers le
joueur, plaques réduites (nom, rareté, valeur) · aide visuelle (flèche, chemin lumineux, objet en évidence) à la place
des grandes fenêtres de conseils, aide détaillée sur demande.

## Validation prévue
Partie complète avec profil neuf (sans argent ni commande), deux joueurs pour les permissions, visite filmée de la base
et du village, gros plans, planche avant/après, FPS avec 4 bases remplies. Studio affiché seulement avec accord.
