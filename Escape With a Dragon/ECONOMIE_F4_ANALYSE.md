# Analyse économique sous F4 (CQ V6, 2026-12-13) — SIMULATIONS UNIQUEMENT

Aucune valeur de prix ou de récompense n'a été modifiée. Rien ici n'est une mesure en jeu : il faut des essais réels.
Sources : `tools/equilibrage_F4_profils.py` (poursuites, géométrie réelle des nids) →
`REFERENCES/maquettes_phase9/v3_simulations/equilibrage_F4_profils.md/.png` ; `tools/analyse_economie_f4.luau` et
`tools/compare_f4_progression.luau` (simulateur économique `tests/progression_sim.luau`, graine 7) →
`analyse_economie_f4.txt`, `progression_F4.json`. Ancienne version du rapport des profils conservée :
`equilibrage_F4_profils_v1.md/.png`.

## 0. Vérifications de F4
| Point | Résultat |
|---|---|
| Vitesse des gardiens | 14 + 1,5 × (biome − 1) : biome 1 = 14, biome 12 = 30,5 studs/s. Même convention d'index que l'ancien réglage (14 + 1,6 × (biome − 1)). Jeu (`Economy.guardianSpeed`), simulateurs et test `balancef4` identiques. |
| Planchers | 0 / 4 / 8 / 13 / 18 % (Petit → Gros), `GameConfig.Balance.Profiles.F4.CarryFloor`. |
| Force | plancher × (1 − 0,5 × niveau de force / 50) : jamais moins de la moitié (testé à 0, 25, 50 et 99). |
| Écart entre tailles | au maximum, facteur Petit 1,00 contre Gros 0,91 (test) ; niveaux requis toujours croissants avec la taille. |
| Accès gratuit | 0 situation impossible sur 12 biomes × 5 tailles, sans bonus comme avec chaque bonus. Aucun Robux. |
| Retour arrière | `Balance.Active = "Ancien"` redonne exactement l'ancienne formule (test sur 20 combinaisons). |

### Incohérences du rapport précédent (corrigées)
1. **Arrondi** : `round()` de Python arrondit au pair (0,5 → 0, 2,5 → 2). Le débutant avait le niveau 0 au biome 2
   et 1 au biome 3 : d'où le « 2 » entre deux « 3 » du graphique. Remplacé par l'arrondi classique.
2. **Départ commun à 0** : tous les profils arrivaient au biome 1 au niveau 0, si bien que l'« avancé » ratait le gros
   œuf du biome 1 (3/5) alors que la section 1 du rapport montre qu'il faut seulement le niveau 3. Départ par profil
   désormais (0 / 1 / 2 / 4), niveaux affichés dans le rapport.
3. **Totaux** : chaque total est vérifié comme somme de sa ligne et affiché sur le graphique (colonne « total »).
4. **Coût de 108 milliards** : il venait de mon hypothèse « force = 1,7 × vitesse » (force 44 = 107 milliards à elle
   seule). Le chemin le moins cher (section 5 du rapport) coûte **351 millions** sans bonus (vitesse 29, force 21) et
   **5,2 millions** avec tous les bonus gratuits (vitesse 20, force 14).

Résultats corrigés, œufs réussis sur 60 (sans bonus / monture / explorateurs / entraînement / tous) :
débutant 13 / 15 / 15 / 17 / 26 · occasionnel 22 / 27 / 27 / 35 / 43 · intermédiaire 48 / 52 / 52 / 54 / 59 ·
avancé 60 partout. (Ancienne version : 12 / 14 / 14 / 16 / 24 · 17 / 21 / 20 / 28 / 41 · 36 / 39 / 39 / 46 / 54 · 48 / 54 / 54 / 56 / 58.)

## 1. Biome 8 : 8,1 h → 14,8 h
- Accès réel (nouveau jalon `acces_b` : vitesse de portage suffisante) : ancien 7,9 h, F4 14,8 h.
- Cause dans le simulateur : F4 demande la vitesse 10 au lieu de 8 pour un œuf moyen (plancher de 4 %). Ces deux
  niveaux coûtent environ 2 800 pièces, une somme négligeable à 8 h de jeu. Le retard vient de la règle d'achat du
  simulateur, qui estime l'ouverture d'un biome à 1/1 800 du revenu par seconde (30 « minutes de biome ») : tant
  que le joueur économise pour une Renaissance, il ne paie pas ces niveaux.
- Sensibilité (accès au biome 8, ancien / F4) : valeur 30 min → 7,9 / 14,8 h ; 10 min → 6,5 / 7,2 h ;
  3 min → 3,6 / 4,6 h. **L'écart vient surtout du modèle de décision, pas du coût.**
- Le test « biome 8 après 10 Renaissances » est rétabli à 8 (il avait été abaissé à 7 au lot précédent, ce qui
  n'était pas justifié) : sous F4 il **échoue** (biome 7). Corriger le modèle de décision du simulateur serait un
  changement de méthode : il n'est pas fait sans votre accord.

### CQ V7 : analyse du test « biome 8 » et correction proposée (seuil inchangé, rien d'appliqué)
- Simulation, joueur actif, 10 Renaissances, 8 graines : règle actuelle → biome 8, 8, 10, 8, 8, 8, **7, 7**. Six
  graines sur huit passent ; le test ne regarde que la graine 7, qui est l'une des deux à 7.
- Cause : dans la règle d'achat, l'ouverture d'un biome vaut 1/1 800 du revenu par seconde, quel que soit le biome.
  Avec cette valeur fixe, les 2 niveaux de vitesse demandés en plus par F4 restent juste derrière l'économie pour la
  Renaissance. Avec 20 min, les 8 graines atteignent le biome 8 (accès à 9,5 h, graine 7).
- Correction proposée (deux changements de méthode, seuil « biome 8 » conservé) :
  1. Juger le critère sur la **médiane des 8 graines**, comme le critère des paliers depuis la phase 7 (une seule
     graine dépend trop du hasard). Médiane actuelle : 8 → le test passerait sans rien changer au jeu.
  2. Remplacer la valeur fixe d'un biome par le **gain réel estimé** (revenu moyen des dragons des œufs du biome suivant
     comparé à celui du biome actuel), au lieu de 30 « minutes de biome » arbitraires.
  Conséquences : 1 ne change ni le jeu ni les autres résultats ; 2 change les temps d'accès de toutes les analyses
  (probablement plus tôt) et doit être refait pour les profils occasionnel et soir (stagnation au biome 4).

## 2. Coûts de la force et de la vitesse
- Vitesse : 250 × 1,6^n ; force : 250 × 1,55^n. Pour un même niveau, la force coûte moins, mais il en faut
  beaucoup plus : le couplage 1,7 × rendait la force hors de prix en fin de partie.
- Force seule : utile jusqu'aux biomes 4 à 6. Vitesse seule : petits et moyens œufs partout, jamais un gros œuf
  au-delà du biome 4 sans bonus. Les deux restent nécessaires pour les gros œufs (rôle de la force préservé).
- Dans le simulateur économique, le joueur n'achète presque jamais de force (0 à 2 niveaux) : il ne modélise qu'un
  œuf moyen de 4,6 kg. **L'utilité de la force pour les gros œufs n'y est pas représentée** (limite connue).
- Revenus simulés (joueur actif, F4) : 7 150/min à 1 h, 424 000/min à 5 h, 7 M/min à 10 h, 28 M/min à 20 h,
  646 M/min à 40 h. Le gros œuf du biome 12 (351 M) représente ~30 s de revenu à 40 h : **en fin de partie les
  améliorations deviennent dérisoires** (prix ×1,6 par niveau contre des revenus qui explosent).

## 3. Renaissances
- Multiplicateur permanent 1 + 0,5 × R ; les emplacements repartent à zéro.
- Mesuré dans la simulation (échantillon toutes les 30 min, donc imprécis au début) : après R10 et R20, revenu ×0,84 à
  ×1,07 juste après, ×1,15 à ×2,1 deux heures après. La baisse temporaire reste faible et le gain revient vite.
- Les rapports des toutes premières Renaissances (×77 à ×98) ne sont pas fiables : le revenu double en quelques minutes
  à ce moment-là, l'échantillon de 30 min ne permet pas de les mesurer.

## 4. Utilité des bonus gratuits (poursuites)
Gain d'œufs réussis sur 60 par rapport à « sans bonus » : entraînement +4 à +13 (le plus utile), monture +2 à +5,
explorateurs +2 à +5, tous ensemble +11 à +21. Pour l'avancé, aucun gain (il réussit déjà tout). Dans le simulateur
économique, le profil « équipe » (monture + compagnons) atteint le biome 10 à 20 h contre 21 h pour l'actif : gain modeste.
Coûts : entraînement complet 701 187 pièces ; 2e place d'explorateur + 2 explorateurs niveau 20 : 5,1 M.

## 5. Hors ligne et sessions courtes
- 2 h/jour : 7,21 milliards gagnés hors connexion en 10 jours (ancien : 15,0) ; ~80 événements (achats, jalons) par
  séance, soit un toutes les 1,5 min : les séances courtes restent rythmées.
- 1 h/jour : ~42 événements par séance, mais **la progression des biomes stagne** : biome 4 pendant 7 jours, biome 6
  au 10e jour (simulateur : ce joueur n'achète pas de vitesse, toujours la règle d'achat du point 1).

## 6. Périodes creuses (jeu continu, > 20 min sans achat, Renaissance ni jalon)
- Actif F4 : 27 périodes, la plus longue 94 min (surtout entre 10 et 40 h). Ancien : 28, la plus longue 96 min.
- Prudent F4 : peu de creux avant 47 h, puis 45 à 90 min entre deux événements (tout est acheté, seule reste la
  Renaissance suivante). **Fin de partie à enrichir.**
- Pistes (non appliquées, à décider) : objectifs de collection (Index, mutations), événements (Chute Céleste),
  améliorations de fin de partie, et surtout une règle d'achat du simulateur qui valorise l'ouverture des biomes.

## Décisions demandées
1. Corriger la règle d'achat du simulateur (valeur d'un nouveau biome) : changement de modèle, pas de seuil.
2. Revoir la croissance des prix de vitesse et de force en fin de partie, ou ajouter des activités de fin de partie.
3. Ajouter au simulateur économique la distribution réelle des tailles d'œufs, pour mesurer l'utilité de la force.


## CQ V8 : les 3 décisions et leurs conséquences par type de joueur (rien n'est appliqué)
Rappel : simulations sans aucun achat Robux ; toute la progression reste accessible gratuitement dans chaque option.

| Décision | Débutant (premières heures) | Occasionnel (sessions courtes, hors ligne) | Avancé (Renaissances, fin de partie) |
|---|---|---|---|
| 1. Règle d'achat du simulateur (médiane de 8 graines + valeur réelle d'un biome) | Aucun effet sur le jeu. | Aucun effet sur le jeu ; ses temps d'accès sont recalculés (aujourd'hui il stagne au biome 4 dans la simulation). | Aucun effet sur le jeu ; le test « biome 8 » est jugé sur une méthode plus juste (médiane actuelle : 8). |
| 2. Fin de partie : prix de vitesse et force plus forts, OU activités de fin de partie | Aucun effet (prix des premiers niveaux inchangés). | Prix plus forts : biomes 9-12 plus lents, risque de ne pas tous les atteindre sans Robux (contraire à la règle). Activités : aucun frein. | Prix plus forts : les améliorations gardent un sens (aujourd'hui un gros œuf du biome 12 ≈ 30 s de revenu à 40 h). Activités : objectifs nouveaux sans ralentir. |
| 3. Vraies tailles d'œufs dans le simulateur | Aucun effet sur le jeu. | Aucun effet ; mesure l'utilité de la force pour les gros œufs. | Aucun effet ; pourrait justifier plus tard un ajustement de la force (nouvelle validation). |

Recommandation : 1 et 3 (méthode de mesure seulement) ; pour 2, des activités de fin de partie plutôt qu'une hausse
des prix, qui menacerait l'accès gratuit aux 12 biomes.

## CQ V9 : contenu chiffré des 3 décisions (F4 conservée, 8 graines, SIMULATION)
Script : `lune run tools/decisions_f4_v9` (résultats : `REFERENCES/maquettes_phase9/v3_simulations/decisions_f4_v9.json`).
Accès = vitesse de portage suffisante (jalon `acces_b`, aucun biome sauté). « 61 h » ou « 31 h » = non atteint.

### Décision 1 : méthode de mesure (aucun effet sur le jeu)
| Profil (durée simulée) | Règle actuelle « 30 min de revenu par biome » | Règle « gain réel » (borne haute) |
|---|---|---|
| Actif, 10 Renaissances (30 h) | biome final méd 8 (min 7, max 10, é.-t. 0,87) ; accès B8 méd 13,4 h (10,2 à non atteint) | biome 12 pour les 8 graines ; B8 0,8 h, B10 1,3 h |
| Occasionnel (60 h) | biome 4 (4 à 5) ; B8 jamais | biome 12 ; B8 0,8 h |
| Soir (60 h) | biome 4 (8 graines) ; B8 jamais | biome 12 ; B10 méd 24,1 h (1,0 à 24,3) |
| Prudent (60 h) | biome 12 ; B8 méd 5,3 h (4,3 à 7,8) ; B10 8,1 h (7,0 à 10,4) | biome 12 ; B8 0,7 h, B10 1,1 h |

Lecture :
- Options : **A** garder la règle actuelle et juger sur la médiane (appliqué, méthode validée) ; **B** règle « gain
  réel » ; **C** valeur intermédiaire (ex. 10 min de revenu : B8 vers 7,2 h d'après la sensibilité du CQ V6).
- La règle « gain réel » suppose que tous les dragons sont remplacés aussitôt par ceux du biome suivant : c'est une
  borne haute, trop optimiste. Elle montre pourtant une chose importante : **le prix des niveaux de vitesse ne freine
  presque pas l'accès aux biomes** ; c'est le choix d'économiser pour la Renaissance qui le freine. Le rythme réel
  dépend donc surtout du comportement du joueur et de la réussite des poursuites (non modélisée ici).
- Stabilité : avec la règle actuelle, l'accès au biome 8 du profil actif varie beaucoup d'une graine à l'autre
  (écart-type 8 h) ; la médiane est le bon indicateur, les extrêmes sont toujours affichés.
- Test « biome 8 » : médiane 8, extrêmes 7 et 10 → passe ; contrôle ajouté : la pire graine atteint le biome 7.

### Décision 2 : fin de partie (votre choix validé : activités, pas de hausse des prix)
Chiffres de départ (graine 7, actif F4) : revenus 7 M/min à 10 h, 28 M/min à 20 h, 646 M/min à 40 h ; un gros œuf
du biome 12 vaut ~30 s de revenu à 40 h ; 27 périodes creuses de plus de 20 min, la plus longue 94 min.
Options d'activités (aucune n'est construite, phase 10 interdite) : objectifs de collection (Index, mutations,
tailles), défis de poursuite chronométrés, Chute Céleste plus fréquente en fin de partie, objectifs de Renaissance.
Toutes gratuites et sans effet sur l'accès aux 12 biomes.

### Décision 3 : vraies tailles d'œufs dans le simulateur
Non simulé dans ce lot (le simulateur garde un œuf moyen de 4,6 kg). Effet attendu : mesurer l'utilité réelle de
la force (gros œufs). Aucun effet sur le jeu. Reste à faire si vous le confirmez.
