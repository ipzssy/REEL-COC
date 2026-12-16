# Phase 3 — état et lots suivants (préparé le 2026-12-16 soir, à valider)

Base : AUDIT_REFONTE_V2.md §Phase 3 + OBSERVATIONS_DA_CHATGPT.md. Aucune phase suivante n'est commencée sans
validation ; ce plan les prépare seulement.

## Couverture des 12 familles (corrigé le 2026-12-16 : l'ancien tableau ne listait que les 6 JEUX d'animations)
Le catalogue compte **12 familles** (93 dragons). Plusieurs familles partagent le même squelette, donc le même jeu
d'animations ; depuis la grande livraison, chaque famille a en plus son **profil de mouvement**
(`Animations.Profils` : cadence et préférences de gestes).

| Famille | Espèces | Jeu d'animations (squelette) | Profil propre |
|---|---|---|---|
| Draconet | 6 | Dragon_Quadrupede (22 anims) | vif (×1,2), joueur |
| Quadrupède | 9 | Dragon_Quadrupede | référence |
| Behemoth | 11 | Dragon_Quadrupede | lourd et lent (×0,78) |
| Plume | 9 | Dragon_Quadrupede | lisse ses plumes |
| Cristallin | 6 | Dragon_Quadrupede | posé (×0,9) |
| Astral | 6 | Dragon_Quadrupede | majestueux (×0,85) |
| Wyverne | 10 | Dragon_Wyverne | référence |
| Spectral | 5 | Dragon_Wyverne | flotte, lent (×0,85) |
| Hydre | 9 | Dragon_Hydre | têtes qui surveillent |
| Amphiptère | 4 | Dragon_Amphiptere | vif (×1,1) |
| Raie | 7 | Dragon_Raie | ondulation ample |
| Serpentin | 11 | Dragon_Serpentin | regard |

Les 6 familles à pattes disposent donc déjà des 22 animations (vie au perchoir, salut, caresse, sons, virages).
Les animations complètes de Wyverne, Serpentin, Hydre, Amphiptère et Raie sont en production (grande livraison).
Lézards : 12 archétypes (60 espèces), 4 jeux d'animations (Gecko, Varan, Basilic, Collerette) ; modèles et
animations de personnalité v8 en production.

## Lots (regroupés en une grande livraison le 2026-12-16 à la demande du propriétaire)
- **Lot 4 — Wyverne + Amphiptère** (squelettes ailés proches du prototype) : Marche, Collecte, Depot, Regard, Secoue,
  Toilettage, Sommeil, Content, Salut, Caresse, Flaire. Réutilise `phase3_braisillon*.py` adapté à leurs os.
- **Lot 5 — Hydre + Raie** : mêmes gestes, adaptés (trois têtes désynchronisées ; raie : ondulation des ailes).
- **Lot 6 — Serpentin** : vol ondulant (sans ailes), gestes d'enroulement.
- **Lot 7 — Lézards** : personnalité par espèce (Gecko vif, Varan lent et lourd, Basilic dressé, Collerette qui
  déploie sa collerette), petits sons propres.
- **Lot 8 — Gardiens** : silhouette et couleur lisibles dans leur biome (contraste avec le décor, halo élémentaire),
  vérifiés par captures du plan de prises `tools/visite/prises.luau`.
- **Restes du prototype** : pattes posées par IK sur le perchoir, personnalité par espèce (poids des gestes selon
  l'espèce plutôt que la famille).

## Préparation des phases suivantes (sans les commencer)
- **Bases médiévales draconiques** : maquettes 2D d'abord (perchoirs, statues, incubateurs, entonnoir magique,
  12 identités de Rebirth), soumises au propriétaire et à ChatGPT avant tout Blender.
- **Monde** : relevé par biome de la largeur du chemin et du dénivelé, puis propositions de chemins secondaires
  et ruines qui ne changent pas la distance de poursuite (simulation `tools/simulation_poursuite_v3.py`).
- **Captures** : à chaque séance où Studio est au premier plan, rejouer les 20 prises et `classer.py`.
