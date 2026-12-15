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

> **Correctif du 2026-12-15 (convention des stades).** La première version de ce document comptait « le stade 12 »
> comme la 12ᵉ Renaissance et annonçait une « imprécision du simulateur ». **C'était faux.** Dans la règle simulée,
> la Renaissance n exige le biome n+1 : **les 12 biomes sont terminés à la 11ᵉ Renaissance**, et la 12ᵉ est déjà la
> 1re étoile de maîtrise. Le simulateur appliquait donc la bonne règle ; seul mon libellé était trompeur. Les tableaux
> distinguent maintenant « 12 biomes » (≥ 11 Renaissances) et « 1re étoile » (≥ 12). Aucune relance n'était nécessaire.

## 1. Anomalie du profil occasionnel : corrigée
- **Cause.** Le simulateur n'autorisait qu'un achat toutes les 20 à 90 s, en temps calendaire. L'occasionnel, enrichi
  par les gains hors ligne, n'avait jamais fini ses achats pendant ses courtes sessions : il ne renaissait jamais.
- **Correction.** Option « achat rapide » : les achats s'enchaînent tant qu'ils sont utiles.
- **Résultat.** L'occasionnel termine les 12 biomes et gagne sa 1re étoile dans **99 à 100 %** des parties, contre 8 à 32 % avant la correction.
- **Nouveau problème révélé.** L'occasionnel progresse maintenant **plus vite que les joueurs actifs** :
  - il atteint 26 à 46 stades en 50 h de jeu, contre 14 à 22 pour le profil base ;
  - ses longues attentes sont bien plus courtes (62 à 72 min contre 145 à 215 min) ;
  - j'avais attribué cette avance aux gains hors ligne : **la simulation l'a démenti** (§7) ;
  - à traiter avant de fixer quoi que ce soit (§7).

## 2. V1 + V2 + V3 seules (P2_A) contre la référence M7 (P2_R0)

| Profil | 12 biomes à 25 h : M7 → A | 1re étoile à 25 h : M7 → A | Renaissances à 50 h : M7 → A |
|---|---|---|---|
| base | 29 % → **92 %** | 4 % → 48 % | 14 → 15 |
| prudent | 12 % → **87 %** | 1 % → 52 % | 14 → 15 |
| explorateur | 12 % → **83 %** | 2 % → 35 % | 14 → 16 |

- V1 + V2 + V3 **avancent nettement la fin des 12 biomes** et suppriment le blocage par la Force : dans M7, la Force
  cause 87 % des longues attentes.
- Le blocage principal se déplace vers les étoiles de maîtrise, après les 12 biomes, et vers l'objectif de biome.
- Tous les profils terminent les 12 biomes et gagnent la 1re étoile avant 50 h, dans 98 à 100 % des parties.

## 3. Bonus de Rebirth réduits

| Configuration | 12 biomes à 25 h (base / prudent / explorateur) | 1re étoile à 25 h (mêmes profils) | Renaissances à 50 h (base) | Occasionnel à 50 h | Attente max. médiane (base) |
|---|---|---|---|---|---|
| A, sans bonus | 92 / 87 / 83 % | 48 / 52 / 35 % | 15 | 28 | 206 min |
| B, bonus complets | 99 / 99 / 100 % | 99 / 95 / 98 % | 21 | **46** | 146 min |
| **C, bonus réduits** | **100 / 99 / 100 %** | **92 / 91 / 92 %** | **19** | 41 | **159 min** |
| D, bonus minimaux | 99 / 94 / 96 % | 76 / 71 / 69 % | 17 | 35 | 181 min |
| E, réduits + étoiles ×2 | 100 / 99 / 100 % | 58 / 68 / 64 % | 15 | 26 | 159 min |

- Avec des bonus de Rebirth, même minimaux (D), **presque tous les joueurs actifs terminent les 12 biomes avant 25 h**.
- **C est le meilleur compromis.** L'attente la plus longue raccourcit d'environ 45 min et la fin de jeu s'emballe
  moins qu'avec B.
- **E freine seulement les étoiles de maîtrise**, comme prévu : les 12 biomes arrivent au même moment qu'avec C, la
  1re étoile arrive plus tard (58–68 % à 25 h au lieu de 91–92 %) et l'occasionnel passe de 41 à 26 Renaissances.
  E est donc une option sérieuse si l'on veut une fin de jeu plus longue sans toucher au parcours des biomes.
- Les étoiles de maîtrise n'existent pas encore dans le jeu (proposition M7).

## 4. Rentabilité des niveaux individuels des dragons

| Profil | 12 biomes à 25 h : A → F (niveaux à 20/12) → G (niveaux composés) | 1re étoile à 25 h : A → F → G |
|---|---|---|
| base | 92 → 92 → 92 % | 48 → 52 → 48 % |
| prudent | 87 → 87 → 88 % | 52 → 43 → 44 % |
| explorateur | 83 → 84 → 79 % | 35 → 37 → 44 % |

- **Les niveaux ne sont pas un levier de progression** : les écarts restent dans le bruit de mesure, et les stades à
  50 h ne changent pas. Le rythme est fixé par les objectifs de biome et de maîtrise, pas par le revenu.
- Rendre les niveaux plus rentables peut améliorer la sensation de jeu (gain visible à chaque niveau), sans risque pour
  l'équilibre. C'est un choix de ressenti, pas d'économie.

## 5. Longues périodes sans progression
- Ces mesures comptent le temps de jeu passé sans gagner de stade, par périodes de plus de 10 min. Une telle période
  n'est donc pas forcément vide : le joueur peut améliorer ou collectionner pendant ce temps.
- **Avant la fin des 12 biomes**, entre les Renaissances 8 et 11 :
  - M7 : 42 % du temps d'attente, presque entièrement à cause de la **Force** ;
  - A : 34 % ;
  - C : **21 %**.
- **Après les 12 biomes**, l'essentiel des attentes vient des étoiles de maîtrise : 51 à 69 % pour le profil base, plus
  de 80 % pour l'occasionnel. Cette partie de la fin de jeu reste à concevoir.
- **Attentes de plus de 60 min** pour le profil base : environ 13 à 15 par partie, qui commencent vers **28 h** de jeu,
  autour des Renaissances 12 à 15, donc après les 12 biomes.
  - Avec C, elles viennent à 84 % des étoiles de maîtrise.
  - Elles ne touchent donc plus le début ni le milieu du jeu.

## 6. Recommandation provisoire, à valider
1. Retenir **V1 + V2 + V3 avec les bonus de Rebirth réduits (C)** comme base de travail.
2. Choisir entre C et E selon la durée voulue pour la fin de jeu (étoiles de maîtrise) : le parcours des 12 biomes est
   identique dans les deux cas.
3. Avance de l'occasionnel : elle vient de l'incubation hors ligne (§7) ; décision à prendre entre trois options.
4. Ne pas compter sur les niveaux de dragons pour régler le rythme. Les régler seulement pour la sensation de jeu.

## 7. Avance du profil occasionnel : recherche de la cause

Profil occasionnel simulé : 45 min à 2 h de jeu par jour, puis absence jusqu'au lendemain. Toutes les durées des
tableaux sont des **heures jouées**. Trois essais sur la base de C, 100 parties chacun :

| Essai (profil occasionnel) | Renaissances à 25 h / 50 h | 1re étoile à 25 h | Attente max. médiane | Argent gagné à 25 h (médiane, graines 1–25) |
|---|---|---|---|---|
| C (référence) | 22 / 41 | 100 % | 64 min | 2,5 × 10¹³ |
| H : gains hors ligne plafonnés à 4 h (60 %) | 22 / 41 | 100 % | 64 min | 1,2 × 10¹³ |
| I : hors ligne 8 h à 30 % | 22 / 41 | 100 % | 64 min | 1,2 × 10¹³ |
| **J : incubation suspendue pendant l'absence** | **13 / 19** | **92 %** | **162 min** | — |
| *Profil base avec C, pour comparaison* | *13 / 19* | *92 %* | *159 min* | — |

- **H et I : l'argent n'y est pour rien.** Le plafond divise l'argent gagné par deux, sans changer une seule
  Renaissance. (H et I sont identiques car 4 h × 60 % et 8 h × 30 % donnent la même production.)
- **J : la cause est trouvée.** Si les œufs arrêtent de couver pendant l'absence, l'occasionnel retombe exactement au
  rythme du profil base. Son avance vient donc des **œufs qui éclosent pendant qu'il ne joue pas** : les objectifs de
  biome (« faire éclore 2 dragons ») et les étoiles de maîtrise avancent en temps réel, pas en temps joué.
- **Est-ce un défaut ?** Pas forcément. Le vrai jeu fait couver les œufs hors ligne (`EggService`, `readyAt` en
  `os.time`), comme beaucoup de jeux de ce genre. Par heure jouée, l'occasionnel avance plus vite ; **par jour
  calendaire, il reste bien plus lent** que le joueur actif (22 Renaissances en environ 18 jours, contre 13 en 25 h de
  jeu continu). La comparaison « par heure jouée » exagère donc le problème.
- **Trois possibilités, à décider (rien n'est appliqué) :**
  1. ne rien changer : jouer un peu chaque jour est récompensé, c'est voulu ;
  2. limiter l'incubation hors ligne (par exemple 8 h au plus par absence) : réduit l'écart sans le supprimer, à simuler ;
  3. faire dépendre les étoiles de maîtrise d'actions en jeu (fusions, captures) plutôt que d'éclosions : agit sur la fin
     de jeu seulement.
- Ma recommandation provisoire : **1**, éventuellement avec **3** pour la fin de jeu. Je ne limiterais pas
  l'incubation hors ligne, qui est la principale aide des joueurs qui jouent peu.

## Limites
- Les profils de joueurs sont modélisés : ils ne remplacent pas de vrais joueurs.
- Les étoiles de maîtrise sont une règle proposée (M7), absente du jeu actuel.
- Aucun prix n'a été simulé ni fixé.
