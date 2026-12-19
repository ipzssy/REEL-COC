# VOL V324 — vol à dos de dragon plus spectaculaire (point 14 du brief V324)

Statut : **écrit, testé en Lune seulement, NON TESTÉ EN JEU**. Toutes les valeurs sont PROVISOIRES.
Retour du propriétaire sur la V323 : « le vol actuel est trop lent et manque de sensations ».

## 1. Vitesses : formule

- **Sans œuf** : croisière = (vitesse montée + `Vol.BonusAir` 14) × `vol` de la selle, plafonnée à
  `Vol.CroisiereMax` 68 ; élan = croisière × `elan` de la selle, plafonné à `Vol.VitesseMax` 90 (avant : 80).
  Avant V324 : croisière = vitesse montée × vol (aucun bonus) : le dragon de départ volait à 20,7 studs/s, à peine
  plus que la course (18).
- **Avec un œuf** : formule **inchangée** (règle R5 des gardiens volants : vitesse montée × 1,15 × facteur de
  portage²) ; seul ajout : un petit élan `ElanAvecOeuf` = 1,05 (avant 1,0), pour que la touche d'élan réponde.
- La vitesse montée (serveur, `Session.freeSpeed`) contient déjà la **progression** (piste draconique,
  explorateurs) et la **vitesse du dragon/selle** (bonus de monture plafonné à 60) : le vol en hérite.
- Le **serveur** calcule et publie (`VolMonture.vitesses`, appelé par `EggService.refreshFlight`, interface
  inchangée) ; `MoveWatchService` contrôle avec `VolElan`, `EggService` juge un retour d'œuf avec `VolElan`.

## 2. Comparaison chiffrée (biome = 260 studs ; 12 biomes = 3 120 studs)

| Profil | Course montée | AVANT croisière / élan | APRÈS croisière / élan | Traversée d'un biome (course → vol élan) |
|---|---|---|---|---|
| Départ (harnais, piste 0) | 18,0 | 20,7 / 26,9 | **36,8 / 49,7** | 14,4 s → 5,2 s (avant 9,7 s) |
| Milieu (piste +8, Voltige) | 31,2 | 42,1 / 59,0 | **61,0 / 88,5** | 8,3 s → 2,9 s (avant 4,4 s) |
| Fin (piste +16, Royale) | 45,9 | 64,3 / 80,0 | **68,0 / 90,0** | 5,7 s → 2,9 s (avant 3,2 s) |

Rapport vol/course au départ : croisière ×2,0 et élan ×2,8 (avant ×1,15 et ×1,5) : la différence entre courir et
voler devient nette dès la première minute. La fin de progression n'est presque pas accélérée (plafonds) : le gain
est surtout pour le débutant et le milieu de partie.

**Avec un œuf** (là où les gardiens comptent) — gardiens : sol 14 + 1,5 × (biome − 1), air × 1,10
(biome 1 : 15,4 · 4 : 20,4 · 6 : 23,7 · 9 : 28,6 · 12 : 33,6) ; hors de leur biome : min(leur vitesse ; 1,25 ×
croisière du porteur).

| Profil, facteur de portage | Course avec œuf | Vol croisière / élan | Gardien hors biome ≤ |
|---|---|---|---|
| Départ, petit œuf (1,0) | 18,0 | 20,7 / 21,7 | 25,9 |
| Départ, œuf moyen (0,85) | 15,3 | 15,0 / 15,7 | 18,7 |
| Départ, gros œuf (0,6) | 10,8 | 7,5 / 7,9 | 9,3 |
| Milieu, petit œuf (1,0) | 27,0 | 31,1 / 32,7 | 38,9 |
| Milieu, gros œuf (0,6) | 16,2 | 11,2 / 11,8 | 14,0 |
| Fin, petit œuf (1,0) | 36,4 | 41,8 / 43,9 | 52,3 |
| Fin, gros œuf (0,6) | 21,8 | 15,1 / 15,9 | 18,8 |

Conclusions : (1) avec un gros œuf, voler reste **plus lent que courir**, même en élan ; (2) l'élan avec œuf
(1,05 × croisière) reste toujours **sous** la vitesse permise d'un gardien hors de son biome (1,25 × croisière) ;
(3) 1,10 a été écarté : un porteur de petit œuf en milieu de partie (34,2) aurait semé le gardien du biome 12 en
l'air (33,6). Le vol rapide sans œuf raccourcit l'aller vers les nids, pas le retour avec l'œuf : les gardiens
restent l'obstacle et tous les biomes ne se « finissent » pas immédiatement.

## 3. Réactivité et pilotage

- Accélérations des selles relevées (Cuir 16→24, Voltige 26→36, Ondine 22→30, Course 24→34, Royale 30→40) ;
  virages +10 °/s ; montées +2 studs/s.
- `Vol.AccelElan` 1,7 : tenir l'élan accélère 1,7 × plus fort (accélération progressive mais nerveuse).
- `Vol.ElanDecollage` 0,35 : au décollage la monture part déjà à 35 % de sa croisière ; impulsion verticale 26→30.
- Inclinaison dans les virages plus marquée : roulis max 28°→34°, gain 0,45→0,55. Recul de caméra en élan 30→32.
- Vol plané, piqué/montée (énergie de pente), caméra amortie : inchangés (V253).

Commandes d'élan : **PC** Maj gauche · **manette** R2, et désormais aussi clic du stick gauche (L3) · **mobile**
bouton « Élan » (existant, VolFx). Décoller/atterrir : F / Y / bouton « Voler ». Monter : Espace / A ; descendre :
Ctrl ou C / B.

## 4. Sensations ajoutées (client, `Controllers/VolSpectacle.luau`, valeurs `Config/Sensations.Spectacle`)

- Vent : boucle sonore dont volume (0,05→0,6) et hauteur (0,8→1,35) suivent la vitesse ; × volume des effets.
  Son provisoire : `rbxasset://sounds/action_falling.ogg` (livré avec Roblox) ; le vent original choisi dans
  `SONS/SELECTION_V1.md` (« vent_vol_continu ») reste à téléverser par le propriétaire.
- Lignes de vitesse qui filent autour du cavalier au-delà de 55 % de l'élan.
- Sillage de particules de la couleur de l'**élément** du dragon (`ModelFactory.ElementColors`).
- Effet de passage : au franchissement de 92 % de l'élan, souffle + champ de vision +6° pendant 0,45 s (réarmé sous
  80 %, jamais en boucle au seuil).
- Corps : pattes repliées en vol (progressif, 0,6 s ; dépliées pour se poser), tête tournée vers l'intérieur du
  virage et gardant l'horizon, queue qui ondule plus fort avec l'effort et fait contrepoids. Battements d'ailes liés
  à l'effort : déjà présents (V253, cadence selon montée, élan, vol sur place).
- Existant conservé : champ de vision dynamique selon la vitesse, traînées au bout des ailes, poussière.

**Réduction** : Réglages > « Effets visuels » (aucun = 0, légers = 0,45, complets = 1) × « Réduire les animations »
(0,5, et pas d'à-coup de champ de vision) × particules du profil graphique (Faible 0,35).

## 5. Reste à vérifier EN JEU (rien n'a été essayé dans Roblox)

Sensation réelle des vitesses (PC, téléphone, manette) ; sens de rotation des os des pattes/tête/queue selon les
squelettes ; lisibilité des lignes de vitesse ; volume du vent ; coût en images/s ; aucun faux signalement
`MoveWatch` à 90 studs/s ; poursuites aériennes réelles avec œuf (biomes 1, 6, 12).
