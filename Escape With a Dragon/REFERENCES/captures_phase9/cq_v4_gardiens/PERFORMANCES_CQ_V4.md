# Performances, contrôle qualité V4 (2026-12-12) — MESURES RÉELLES dans Studio, place privée

Conditions identiques pour chaque ligne : partie Studio en solo, vue de jeu d'environ 1180 × 590, 4 bases pleines
(84 dragons), lézards actifs au maximum, caméra fixe au village, 6 s de mesure.

## Ce qui a pu être mesuré de façon fiable
| Mesure | Valeur |
|---|---|
| Serveur | 60 Hz, pas de temps médian 16,9 ms, HeartbeatTimeMs 0,09, envoi 8,4 kbps |
| Lua client (profileur ScriptProfilerService) | ≈ 0,25 s sur 6 s, soit ≈ 2,8 ms par image (RenderStepped 0,163 s, Heartbeat 0,037 s) |
| Instances | ≈ 80 400 |
| Mémoire client | 647 → 863 Mo au fil des essais (hausse à expliquer : fuite possible ou effet du profileur) |

## Éléments réellement affichés (comptés au village) : AVANT / APRÈS les profils graphiques
| Profil | Lumières | Faisceaux | Émetteurs de particules |
|---|---|---|---|
| Sans niveaux de détail (AVANT) | 123-130 | 760-764 | 70-74 |
| Ultra | 95 | 764 | 55 |
| Élevé | 78 | 568 | 54 |
| Moyen | 4 | 504 | 48 |
| Faible | 4 | 508 | 48 |

## Ce qui n'a PAS pu être mesuré
- **Images par seconde** : bloquées à 15,0 exactement dans tous les cas (même interface masquée, même caméra au
  biome 12). C'est le plafond imposé par Studio quand sa fenêtre n'est pas au premier plan, pas une mesure du jeu.
- Temps de rendu CPU (7-12 ms) et GPU (4-7 ms) : trop bruités sous ce plafond pour comparer avant/après.
- Fin de séance : rendu 3D de Studio suspendu (GPU 0,13 ms par image, aucune scène dessinée : fenêtre réduite).
- Téléphone réel : non testé (aucun appareil branché).
Pour une vraie mesure : Studio au premier plan environ 3 minutes, à faire avec l'accord de l'utilisateur.
