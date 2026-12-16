# Phase 3 — état et lots suivants (préparé le 2026-12-16 soir, à valider)

Base : AUDIT_REFONTE_V2.md §Phase 3 + OBSERVATIONS_DA_CHATGPT.md. Aucune phase suivante n'est commencée sans
validation ; ce plan les prépare seulement.

## État par famille d'animations (place v230)
| Jeu d'animations | Animations | Vie au perchoir | Propriétaire (salut, caresse) | Sons | Virages |
|---|---|---|---|---|---|
| Dragon_Quadrupede (prototype) | 22 | oui (8 gestes, sommeil) | oui | 5 sons originaux | oui |
| Dragon_Wyverne | 7 | non | non | non | oui (commun) |
| Dragon_Hydre | 7 | non | non | non | oui |
| Dragon_Amphiptere | 7 | non | non | non | oui |
| Dragon_Raie | 7 | non | non | non | oui |
| Dragon_Serpentin | 4 | non | non | non | — (nage) |
| Lizard_Gecko / Varan / Basilic / Collerette | 6 chacun | non | — | non | — |

Les virages, les sons et le comportement au perchoir sont écrits une fois pour toutes : une famille en profite dès
que son jeu contient les animations (`CreatureAnim.dispo`). Généraliser = surtout produire les animations Blender.

## Lots proposés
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
