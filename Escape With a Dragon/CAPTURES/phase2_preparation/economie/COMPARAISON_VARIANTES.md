# Finalisation économique : comparaison des variantes (simulation uniquement)

**Aucune valeur du jeu n'a été modifiée et aucun prix n'est fixé.** Toutes les variantes sont des options du
simulateur (`tests/progression_sim.luau`), inactives par défaut. Le tableau complet (médianes et P90, 4 profils) est
dans `TABLEAU_VARIANTES.md` ; les données brutes sont dans `sim/`. Les outils : `tools/campagne_phase2.sh` et
`tools/agrege_phase2.py`.

## Méthode
- **Référence :** M7, objectifs de biome (3 dragons éclos par biome), règle « porte ×1,2 », 100 graines × 4 profils.
- **Variantes :** 50 graines (profil base) et 25 graines (profils prudent, occasionnel, explorateur). Il y a moins de
  graines que pour M7 : la campagne complète aurait duré 4 h, et Studio s'est fermé par manque de mémoire pendant le
  premier essai à 10 simulations parallèles.
- **Durée :** 50 h de jeu simulées.
- **Lecture :** « Rb » = stades atteints, au-delà de 12 ce sont des étoiles de maîtrise. « Attente max » = plus
  longue période sans aucun progrès.

| Variante | Réglage simulé |
|---|---|
| V1 | Toutes les tailles d'œufs comptent pour la conquête |
| V2 | Prix de la Force ×1,3 par niveau au lieu de la croissance actuelle, au-delà du niveau 12. **Hypothèse : niveau 12 de Force ≈ biome 6** |
| V3 | 2 dragons éclos par biome au lieu de 3 |
| V4a / V4b | Niveaux individuels des dragons ×1,25 / ×1,30 au lieu de ×1,42 |
| V5 | Bénéfice des niveaux progressif (k = 15) |
| V6 | V1 + V2 + V3 + V4b + V5 |
| V7 | V6 + bonus de Rebirth : couveuses aux stades 3, 6 et 9 ; lézards aux stades 2, 5, 8 et 11 ; vol +2 % aux stades 4, 7 et 10 |
| V8 | V1 + V2 + V3 + bonus de Rebirth, **sans** V4 ni V5 |

## Résultats clés (médianes)
| Variante | Base : stade 12 atteint en 50 h | Prudent | Occasionnel | Explorateur | Base : attente max (min) | Base : stagnations |
|---|---|---|---|---|---|---|
| M7 (référence) | 87 % | 45 % | 86 % | 76 % | 160 | 35 |
| V1 toutes tailles | 87 % | 44 % | 80 % | 68 % | 158 | 35 |
| **V2 Force adoucie** | **100 %** | **96 %** | 84 % | **100 %** | 172 | 28 |
| **V3 deux dragons** | **98 %** | **84 %** | 84 % | **96 %** | 173 | 31 |
| V4a niveaux ×1,25 | 56 % | 20 % | 40 % | 40 % | 160 | 31 |
| V4b niveaux ×1,30 | 60 % | 20 % | 68 % | 60 % | 160 | 33 |
| V5 niveaux progressifs | 80 % | 28 % | 76 % | 76 % | 170 | 34 |
| V6 combinée | 100 % | 100 % | 60 % | 100 % | 163 | 21 |
| V7 combinée + Rebirth | 100 % | 100 % | **8 %** | 100 % | **92** | **16** |
| V8 sans V4/V5 + Rebirth | 100 % | 100 % | **32 %** | 100 % | 105 | 24 |

**Rythme du profil base (stade médian) :**

| Variante | 1 h | 5 h | 10 h | 25 h | 50 h |
|---|---|---|---|---|---|
| M7 | 1 | 4 | 6 | 8 | 12 |
| V8 | 1 | 5 | 8 | 12 | 20 (8 étoiles) |

## Lecture
1. **Début rapide.** Il est inchangé partout : stade 1 en moins d'une heure dans toutes les variantes.
2. **V2, la Force adoucie, est le levier le plus efficace.** Dans M7, la Force est l'objectif bloquant pour 64 % des
   joueurs du profil base à 50 h ; avec V2, pour **0 %**. Le stade 12 passe de 87 à 100 %, et de 45 à 96 % chez les
   joueurs prudents. Aucun effet négatif mesuré.
3. **V3, deux dragons par biome, accélère le milieu de partie** : stade 5 au lieu de 4 à 5 h, sans effet négatif mesuré.
4. **V1, toutes tailles, est neutre** économiquement. Elle se justifie par la clarté : une règle plus simple à expliquer.
5. **V4 est contre-productive, quel que soit le profil.** Avec des niveaux individuels moins chers, le joueur simulé
   les achète en priorité et retarde sa Renaissance. Résultat : le stade 12 est atteint par 56–60 % des joueurs au lieu
   de 87 % (profil base). **Garder ×1,42 pour le moment** ; si la courbe paraît trop raide au-delà du niveau 10, mieux
   vaut plafonner le nombre de niveaux qu'abaisser le prix.
6. **V5 est neutre ou légèrement négative** : à ne pas retenir seule.
7. **Bonus de Rebirth (V7, V8) : ils rendent la fin trop facile.** Avec V8, le profil base atteint le stade 12 vers
   25 h et gagne 8 étoiles de maîtrise à 50 h. L'objectif « fin exigeante » n'est plus atteint. Les bonus doivent être
   plus faibles, ou les étoiles plus chères.
8. **Attente maximale (≈ 160 min).** Elle ne disparaît qu'avec les bonus de Rebirth : 92 à 105 min. À 50 h, l'objectif
   en cours n'est plus la Force mais « autre » (emplacements, lézards, maîtrise) : la longue attente restante vient de
   la fin de partie et devra être étudiée à part.

## ⚠ Anomalie non expliquée : le profil « occasionnel »
Ce profil joue de 45 min à 2 h par jour, puis reste hors ligne. Il **s'effondre dès que plusieurs variantes sont
combinées** :

| Variante | Occasionnels au stade 12 à 50 h |
|---|---|
| V6 | 60 % |
| V7 | 8 % |
| V8 | 32 % |

Chaque variante prise seule ne donne pourtant qu'un effet faible : V2 et V3 donnent chacune 84 %.

Dans ces parties, le joueur n'est jamais bloqué : 0 stagnation, attente maximale de 5 min. Il atteint le biome 12,
mais **ne renaît pas**.

Mon premier soupçon, les niveaux bon marché de V4, est **réfuté** : V8, qui n'a pas V4, chute aussi.

Il s'agit plus probablement d'un **défaut de la stratégie simulée** (la décision de renaître pendant les sessions
courtes) que d'un vrai problème de jeu. Rien ne le prouve pour l'instant, et je ne tire aucune conclusion de ces
chiffres. C'est à examiner avant toute décision sur les combinaisons.

## Recommandation (à valider, rien n'est appliqué)
- **À retenir :**
  - V2, Force adoucie ;
  - V3, deux dragons par biome ;
  - V1, toutes tailles, pour la clarté.
- **À écarter :** V4a, V4b et V5.
- **Bonus de Rebirth :** garder le principe (couveuses, lézards, vol plafonné), mais les **réduire ou espacer**. Exemple
  à simuler : couveuses aux stades 4 et 8 seulement, vol +1 % ; ou étoiles de maîtrise deux fois plus chères.
- **Prochaine étape de simulation :**
  - comprendre l'anomalie du profil occasionnel ;
  - simuler V1+V2+V3 seule, et la même combinaison avec des bonus de Rebirth réduits ;
  - le faire avec 100 graines par profil, en une nuit, Studio fermé.

## Bonus de Rebirth combinés (point 2 de la consigne)
Combinés, les bonus simulés (couveuses 3/6/9, lézards 2/5/8/11, vol +2 % aux stades 4/7/10, plafonné à +6 %) :
- multiplient le revenu à 10 h (profil base) par 1,9 avec V8 (4,4e7 contre 2,3e7 pour M7) et par 5,4 avec V7 ;
- avancent le stade 12 de 50 h à environ 25 h.

Ils sont donc **trop forts tels quels**. Ce qui n'a pas d'effet économique et peut être retenu sans risque :
- les décorations exclusives ;
- la transformation de la base et du vortex.
