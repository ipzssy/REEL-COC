# Vérification des propositions (générée par scripts/verif_secrets.py)

Rien n'est intégré au jeu. Règles de poursuite : celles de `tools/simulation_poursuite_v3.py` (code relevé le 2026-12-12), importées sans modification.

## 1. Géométrie des 12 secrets

| Biome | Secret | Écart min. au couloir libre (|x| ≥ 36) | Écart min. nids (≥ 30) | Emblème (≥ 52) | Repaire (≥ 30) | Cascades | Gain vers le village | Verdict |
|---|---|---|---|---|---|---|---|---|
| 1 | L'Arbre creux aux pétales | +64 | +31 | +190 | +189 | +14 | +0 studs | OK |
| 2 | La Vigie des Anciens Bois | +64 | +12 | +171 | +44 | +7 | -12 studs | OK |
| 3 | Le Tombeau ensablé | +64 | +43 | +180 | +198 | +99 | +0 studs | OK |
| 4 | Le Sanctuaire englouti | +64 | +8 | +23 | +194 | +44 | +0 studs | OK |
| 5 | La Grotte derrière la cascade gelée | +64 | +34 | +189 | +190 | voulue | +0 studs | OK |
| 6 | La Forge des anciens | +64 | +10 | +27 | +191 | +196 | +0 studs | OK |
| 7 | Le Pylône endormi | +64 | +34 | +177 | +195 | +99 | -18 studs | OK |
| 8 | La Salle des échos | +64 | +13 | +33 | +189 | +34 | +0 studs | OK |
| 9 | L'Escalier de nuages | +64 | +25 | +175 | +205 | +99 | -4 studs | OK |
| 10 | Le Sanctuaire purifié | +64 | +10 | +29 | +191 | +199 | +0 studs | OK |
| 11 | La Faille inversée | +64 | +46 | +181 | +196 | +99 | +0 studs | OK |
| 12 | L'Atlas des étoiles | +64 | +14 | +82 | +189 | +108 | +0 studs | OK |

Résultat : les 12 secrets respectent les zones protégées. Écarts positifs = marge en studs. Gain vers le village ≤ 0 : aucun raccourci.

## 2. Poursuites : les secrets ne changent rien, un raccourci changerait tout

Contrôle de fidélité (la copie modifiable donne le même total que l'outil d'origine) :

| Jeu de règles | Outil d'origine | Copie (gain 0) |
|---|---|---|
| Jeu actuel (code relevé) | 1139 / 1440 | 1139 / 1440 |
| Proposition V3 (+8 % / +1,8) | 1055 / 1440 | 1055 / 1440 |

Les 12 secrets proposés ne touchent ni le couloir, ni les nids, ni la position du gardien, ni l'entrée du village, et ils sont scellés pour qui porte un œuf : **le résultat de la simulation est donc identique par construction** (gain 0, chemin inchangé). Sensibilité (pour justifier les règles) :

| Variante hypothétique (INTERDITE) | Jeu actuel (code relevé) | Proposition V3 (+8 % / +1,8) |
|---|---|---|
| Référence (secrets proposés) | 1139 (+0) | 1055 (+0) |
| Raccourci de 20 studs vers le village | 1139 (+0) | 1055 (+0) |
| Raccourci de 40 studs | 1142 (+3) | 1055 (+0) |
| Couloir sinueux : trajet du porteur +5 % | 1033 (-106) | 968 (-87) |
| Couloir sinueux : +10 % | 947 (-192) | 883 (-172) |

Lecture : nombre de poursuites réussies sur 1 440 (écart à la référence). Dans ce modèle, les captures ont lieu près du nid : un raccourci en fin de course change peu le total (+0 à +3), mais un passage où le gardien ne pourrait pas suivre (cachette, tunnel) n'est pas modélisé et casserait la poursuite ; un couloir sinueux aide le gardien (dans la simulation, il coupe en ligne droite). D'où les règles : aucun gain vers le village, collisions du couloir inchangées, courbes seulement visuelles (bords, sol, décor hors de |x| < 36), et nouvelle simulation avant toute modification réelle du relief du couloir.

## 3. Bases : mesures sur le plan actuel (calculées depuis Layout.luau, non vues dans Studio)

Orientation actuelle : `CFrame.lookAt(origine, (0, 0, z × 0,2))` ; les bases 3 et 4 sont donc tournées d'environ 40° et les bases 1 et 2 d'environ 16° : elles ne sont pas parallèles.

| Orientation (k de lookAt(0, 0, z × k)) | Bases 1-3 (parcelle 110 × 110) | Bases 1-3 (arrière prolongé à +62) | Bases 2-4 (arrière +62) |
|---|---|---|---|
| 0,2 (code actuel) | -12.4 | -12.4 | -12.4 |
| 0,6 | -3.5 | -3.5 | -3.5 |
| 0,8 | +2.8 | +2.7 | +2.7 |
| 1 (bases parallèles) | +10.0 | +10.0 | +10.0 |

Valeur négative = les deux parcelles se recouvrent de ce nombre de studs. **Dans le code actuel, le coin avant gauche de la base 3 tombe dans la base 1 au point local (42.6 ; 5.4)**, c'est-à-dire sur la ligne des stations Roll de la base 1 (x = 42). Symétrique pour les bases 2 et 4. À confirmer à l'image dans Studio (clôtures et sols superposés).


- Perchoir 18 (rangée 3, centre) : x = 0.0, y = 8, z = 54 ; rayon du pilier 3,5 → bord arrière à z = 57.5. La clôture arrière actuelle est à z = 54 : **elle traverse ce perchoir** (mesuré dans le plan). Le rempart arrière proposé est donc reculé à z = 60-64 (parcelle prolongée de 9 studs vers l'extérieur du village, côté libre).
- Incubateurs 4 et 5 (si achetables plus tard) : (-42, 1, -21) et (-42, 1, -32) ; la station de fusion est à (-44.5, 0.3, -27), à 6,5 et 5,6 studs de leurs centres → **chevauchement** : prévoir d'autres places (proposé : deuxième colonne de la halle des couvées, (-30 ; 12) et (-30 ; 1), voir README).
- Stand de vente ±8 dans une ouverture ±22 : passages libres de 14 studs de chaque côté (CQ phase 7) ; conservés tels quels par la porte proposée.
