# Corrections du propriétaire (2026-12-16 nuit) : village compact et défauts de la carte

**PLANS CALCULÉS, pas des captures du jeu.** Les trois images sont dessinées par `tools/plan_village.py` à partir des
positions réelles de `Layout.luau` : l'ancienne version (copie `Layout_avant.luau.txt`, relevée avant modification)
et la nouvelle (`src/ReplicatedStorage/Shared/Config/Layout.luau`). Rien n'a été lancé dans Roblox Studio : les
captures et vidéos de jeu restent à faire après synchronisation.

| Fichier | Contenu |
|---|---|
| `plan_avant.png` | village 560 × 460, bases à x = ±170, z = 60 / 180, tournées (`lookAt(0, 0, z × 0,2)`) : parcelles 1/3 et 2/4 superposées de 12,4 studs |
| `plan_apres.png` | village 420 × 280, bases parallèles à x = ±140, z = -105 / 15, place au centre des 4 entrées, bandes libres de 33 studs devant les bases, réserve du Colisée au nord |
| `plan_comparaison.png` | les deux côte à côte, même échelle |
| `distances.md` | tableau des distances avant / après (lignes droites) |
| `Layout_avant.luau.txt`, `Espace_avant.luau.txt` | état des deux fichiers avant cette correction (référence) |

Régénérer : `python tools/plan_village.py` (Pillow). Détails, décisions et vérifications : `VILLAGE_COMPACT.md`.

Biomes : **inchangés** (entrée z = -200, 260 × 200 chacun) ; seule la zone des bases et du village a bougé.
