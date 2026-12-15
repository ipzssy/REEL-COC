# Deuxième campagne économique : analyse (2026-12-15)

**Simulation seulement : aucune valeur n'est appliquée au jeu et aucun prix n'est fixé.**

- **Volume :** 8 configurations × 4 profils × 100 graines, soit 3 200 parties simulées de 50 h de jeu.
- **Conditions :** calcul fait Studio fermé, de 10 h 16 à 13 h 57, avec une pause pendant la vérification dans Studio.
- **Tableau complet :** `TABLEAU_CAMPAGNE2.md`.
- **Données brutes :** `sim2/`.

Les configurations P2_A à P2_G partent toutes de **V1 + V2 + V3**, sans les autres variantes :
- deux espèces du biome suffisent pour valider l'objectif ;
- toutes les tailles comptent ;
- la Force progresse moins vite après le biome 12.

Les huit configurations, la référence M7 comprise, utilisent aussi la correction de l'achat rapide (§1).

## 1. Anomalie du profil occasionnel : corrigée
- **Cause.** Le simulateur n'autorisait qu'un achat toutes les 20 à 90 s, en temps calendaire. L'occasionnel, enrichi
  par les gains hors ligne, n'avait jamais fini ses achats pendant ses courtes sessions : il ne renaissait jamais.
- **Correction.** Option « achat rapide » : les achats s'enchaînent tant qu'ils sont utiles.
- **Résultat.** L'occasionnel atteint le stade 12 dans **99 à 100 %** des parties, contre 8 à 32 % avant la correction.
- **Nouveau problème révélé.** L'occasionnel progresse maintenant **plus vite que les joueurs actifs** :
  - il atteint 26 à 46 stades en 50 h de jeu, contre 14 à 22 pour le profil base ;
  - ses longues attentes sont bien plus courtes (62 à 72 min contre 145 à 215 min) ;
  - la cause : les gains hors ligne s'accumulent entre ses sessions, et les étoiles de maîtrise s'obtiennent alors
    presque sans jouer ;
  - à corriger avant de fixer quoi que ce soit, par exemple en plafonnant les gains hors ligne ou en exigeant des
    objectifs de maîtrise qui demandent de jouer (fusions, captures). À simuler.

## 2. V1 + V2 + V3 seules (P2_A) contre la référence M7 (P2_R0)

| Profil | Stade 12 à 25 h : M7 → A | Stades à 50 h : M7 → A |
|---|---|---|
| base | 4 % → **48 %** | 14 → 15 |
| prudent | 1 % → **52 %** | 14 → 15 |
| explorateur | 2 % → **35 %** | 14 → 16 |

- V1 + V2 + V3 **avancent nettement le stade 12** et suppriment le blocage par la Force : dans M7, la Force cause
  87 % des longues attentes.
- Le blocage principal se déplace vers les étoiles de maîtrise, après le stade 12, et vers l'objectif de biome.
- Tous les profils atteignent le stade 12 avant 50 h, dans 98 à 100 % des parties.

## 3. Bonus de Rebirth réduits

| Configuration | Stade 12 à 25 h (base / prudent / explorateur) | Stades à 50 h (base) | Occasionnel à 50 h | Attente max. médiane (base) |
|---|---|---|---|---|
| A, sans bonus | 48 / 52 / 35 % | 15 | 28 | 206 min |
| B, bonus complets | 99 / 95 / 98 % | 21 | **46** | 146 min |
| **C, bonus réduits** | **92 / 91 / 92 %** | **19** | 41 | **159 min** |
| D, bonus minimaux | 76 / 71 / 69 % | 17 | 35 | 181 min |
| E, réduits + étoiles ×2 | 58 / 68 / 64 % | 15 | 26 | 159 min |

- **C est le meilleur compromis.** Presque tous les joueurs actifs atteignent le stade 12 vers 25 h. L'attente la plus
  longue raccourcit d'environ 45 min. La fin de jeu s'emballe moins qu'avec B.
- **D** garde un rythme plus lent : environ 70 % au stade 12 à 25 h.
- **E** ralentit bien l'occasionnel (26 stades au lieu de 41), mais ralentit aussi le stade 12 des joueurs actifs :
  - la cause est une **imprécision du simulateur** : la condition de maîtrise s'y applique dès le **12ᵉ** stade, alors
    que la règle prévue la place après le stade 12 ;
  - toutes les configurations sont touchées de la même façon, sauf E, où elle pèse double ;
  - cette règle de maîtrise n'existe pas encore dans le jeu ;
  - à corriger dans le simulateur avant de juger E.

## 4. Rentabilité des niveaux individuels des dragons

| Profil | Stade 12 à 25 h : A → F (niveaux à 20/12) → G (niveaux composés) |
|---|---|
| base | 48 → 52 → 48 % |
| prudent | 52 → 43 → 44 % |
| explorateur | 35 → 37 → 44 % |

- **Les niveaux ne sont pas un levier de progression** : les écarts restent dans le bruit de mesure, et les stades à
  50 h ne changent pas. Le rythme est fixé par les objectifs de biome et de maîtrise, pas par le revenu.
- Rendre les niveaux plus rentables peut améliorer la sensation de jeu (gain visible à chaque niveau), sans risque pour
  l'équilibre. C'est un choix de ressenti, pas d'économie.

## 5. Longues périodes sans progression
- Ces mesures comptent le temps de jeu passé sans gagner de stade, par périodes de plus de 10 min. Une telle période
  n'est donc pas forcément vide : le joueur peut améliorer ou collectionner pendant ce temps.
- **Avant le stade 12**, entre les stades 8 et 11 :
  - M7 : 42 % du temps d'attente, presque entièrement à cause de la **Force** ;
  - A : 34 % ;
  - C : **21 %**.
- **Après le stade 12**, l'essentiel des attentes vient des étoiles de maîtrise : 51 à 69 % pour le profil base, plus
  de 80 % pour l'occasionnel. Cette partie de la fin de jeu reste à concevoir.
- **Attentes de plus de 60 min** pour le profil base : environ 13 à 15 par partie, qui commencent vers **28 h** de jeu,
  autour des stades 12 à 15.
  - Avec C, elles viennent à 84 % des étoiles de maîtrise.
  - Elles ne touchent donc plus le début ni le milieu du jeu.

## 6. Recommandation provisoire, à valider
1. Retenir **V1 + V2 + V3 avec les bonus de Rebirth réduits (C)** comme base de travail.
2. Corriger dans le simulateur le moment où s'applique la condition de maîtrise, puis comparer de nouveau C et E.
   Il suffit de relancer ces deux configurations, soit environ 1 h de calcul.
3. Traiter l'avance de l'occasionnel : plafonner les gains hors ligne ou demander des objectifs actifs, puis simuler.
4. Ne pas compter sur les niveaux de dragons pour régler le rythme. Les régler seulement pour la sensation de jeu.

## Limites
- Les profils de joueurs sont modélisés : ils ne remplacent pas de vrais joueurs.
- Les étoiles de maîtrise sont une règle proposée (M7), absente du jeu actuel.
- Aucun prix n'a été simulé ni fixé.
