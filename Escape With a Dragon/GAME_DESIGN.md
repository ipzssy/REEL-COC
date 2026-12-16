# GAME_DESIGN.md — Cahier des charges reconstitué et centralisé

**Reconstitution du 2026-12-10, demandée au contrôle qualité de la phase 6.**

## Sources
Le prompt maître original (brief utilisateur du 2026-12-09, 37 sections) a été transmis dans une session cloud. Son texte
intégral **n'est pas présent sur ce PC** : il n'est ni dans le dépôt, ni dans l'historique git (première version de ce
fichier : 38 lignes de synthèse), ni dans les transcriptions locales de Claude Code.

Ce document a donc été reconstitué à partir des sources suivantes :
- la synthèse d'origine et les documents de domaine écrits pendant la session cloud, qui citent les sections du brief
  (§7 à §35) ;
- les messages de contrôle qualité de l'utilisateur (CQ du 2026-12-09, CQ V4, CQ V5, CQ phase 6), relus dans les
  transcriptions locales ;
- `DECISIONS.md`, `GameConfig.luau` et les catalogues JSON générés.

Rien n'a été inventé. Ce qui n'est écrit nulle part est listé dans la section « Informations manquantes ».
**Mise à jour du 2026-12-10 : la structure exacte des 37 sections et le texte des §12, 13, 14, 31, 36, 37 ont été
retransmis par l'utilisateur → `CAHIER_DES_CHARGES_ORIGINAL.md`** (copie exacte + comparaison avec le jeu). Les
numéros § ci-dessous suivent cette structure.

## Légende
- **[V]** : validé par le brief ou par un contrôle qualité de l'utilisateur.
- **[P]** : proposition provisoire de l'équipe technique, à valider.
- **[?]** : information manquante (voir la dernière section).

## 0. CORRECTIONS PRIORITAIRES DU PROPRIÉTAIRE (2026-12-16 nuit) — [V] PRIMENT SUR LES SECTIONS SUIVANTES
Retour du propriétaire après avoir joué. Suivi détaillé : `CORRECTIONS_PRIORITAIRES.md`.
1. **Entraînement du personnage** [V] : c'est le PERSONNAGE qui s'entraîne pour gagner de la **Force** (pas son
   dragon). Une station d'entraînement dans chaque base ou juste devant. **Gratuit, illimité, sans limite
   quotidienne.** Progression équilibrée. Animations d'entraînement et effets visuels satisfaisants.
2. **Zone des bases compacte** [V] : rapprocher les 4 bases, réduire les espaces vides et les distances inutiles,
   rapprocher bâtiments et points d'intérêt ; village compact, vivant, agréable à parcourir. Garder la place des
   futures transformations des bases, des Rebirth et du Colisée. **Les 12 biomes ne bougent pas** (taille, position,
   contenu) : seule la zone des bases et du village change.
3. **Carte sans défaut** [V] : impossible de tomber hors de la carte ; aucune structure flottante involontaire ; terrain
   et collisions corrigés ; **récupération automatique** du joueur tombé dans le vide. Les structures flottantes
   voulues (biomes célestes…) sont conservées.
4. **Vrai vol en monture** [V] : décollage, atterrissage, montée, descente, accélération, plané, virages naturels,
   battements d'ailes synchronisés, caméra fluide ; commandes PC, téléphone, tablette, console. Remplace « pas de vol
   libre, plané en maintenant le saut » (13 quater).
5. **Œufs et poursuites aériennes** [V principe, réglages à étudier] : le joueur peut aller chercher des œufs en volant.
   Quand l'œuf est pris, le gardien peut décoller et le poursuivre dans les airs. Difficulté équilibrée ; les
   poursuites au sol doivent rester utiles. Le vol est une vraie mécanique de jeu. Remplace « un joueur qui porte un
   œuf ne peut pas voler sur sa monture » (§10).
6. Dépendances techniques du vol et des poursuites aériennes déterminées AVANT les phases concernées
   (`VOL_ET_POURSUITES_AERIENNES.md`). Captures avant/après de la zone des bases et vidéos de jeu réel.

---

## 1. Concept (§1-6) [V]
- Jeu Roblox pour **4 joueurs par serveur**. Chaque joueur possède **1 base** et il y a **4 bases** autour d'un village.
- Les **dragons producteurs** fabriquent des orbes et les **lézards** les transportent jusqu'à la vente.
- Le joueur vole des **œufs** dans **12 biomes collés en ligne** derrière le village, sans portail indépendant, puis fuit
  les gardiens jusqu'à sa base.
- Le joueur incube et fait éclore ses œufs, ce qui lui donne de nouveaux dragons.
- Plateformes : PC, mobile, tablette et console, avec navigation à la manette.
- **Aucun achat n'est requis** pour le tutoriel ni pour le gameplay principal.

## 2. Boucle principale [V]
1. Un dragon fait le trajet perchoir → vortex → entonnoir. Il produit **1 orbe par voyage**.
2. Les orbes tombent dans la collecte. Le joueur les ramasse (**sac de 15**) ou les lézards les transportent.
3. La vente donne de l'argent. L'argent sert aux améliorations, aux emplacements, aux lézards (**Roll gratuit**) et au
   Rebirth.
4. De jour, le joueur explore les biomes : il vole un œuf, fuit le gardien, incube l'œuf, puis le fait éclore.
5. Le Rebirth remet à zéro l'argent et les emplacements achetés. Il donne un multiplicateur permanent et fait évoluer la
   base visuellement.

## 3. Jour et nuit [V]
- Le cycle dure 5 min de jour et 1 min de nuit.
- La nuit, la production est **×2**. [P] Concrètement, les trajets des dragons sont deux fois plus courts, ce qui
  respecte la règle « 1 orbe par voyage ».
- La nuit, l'incubation est accélérée. [P] Elle est ×2.
- [P] La nuit, l'entrée dans la zone sauvage est fermée par une barrière à sens unique. Aucun nouvel œuf n'apparaît.
  Un joueur sans œuf est ramené au village après 20 s. Un joueur qui porte un œuf peut finir sa course.

## 4. Monde (WORLD_DESIGN.md) [V]
- Le village contient la place, la statue, les classements et l'arche « ZONES SAUVAGES ».
- **Il n'y a pas de bâtiment pour les menus** : les menus s'ouvrent depuis le HUD.
- Les 12 biomes, dans l'ordre :

  | # | Biome |
  |---|---|
  | 1 | Prairie enchantée |
  | 2 | Forêt ancestrale |
  | 3 | Désert oublié |
  | 4 | Marais mystérieux |
  | 5 | Royaume glacé |
  | 6 | Terres volcaniques |
  | 7 | Vallée électrique |
  | 8 | Grottes de cristal |
  | 9 | Royaume céleste |
  | 10 | Terres corrompues |
  | 11 | Royaume du néant |
  | 12 | Dimension primordiale |

- Chaque biome a un gardien qui repère le voleur dans son biome, puis le poursuit jusqu'à l'entrée du village. [P] Sa
  vitesse est 14 + 1,6 × (biome − 1), plafonnée hors de son biome à 0,9 × la vitesse du joueur sans œuf.
- [P] Un joueur rattrapé lâche l'œuf, qui revient au nid. Il ne perd pas d'argent.
- [V 2026-12-10] **Le gardien abandonne la poursuite à l'entrée du village. Le joueur rapporte ensuite l'œuf jusqu'à
  sa base pour l'incuber.** **Corrigé et testé le 2026-12-10** (biomes 1, 10, 12).

## 5. Base (§7, BASE_DESIGN.md) [V]
- **21 emplacements de production** au maximum.
- Vortex, entonnoir, collecte, chemin des lézards et zone de vente.
- Incubateurs, stations de Roll et panneau d'améliorations.
- [V CQ 2026-12-09] Le **vortex évolue visuellement à chaque Rebirth**. Il a 12 stades nommés, puis s'intensifie de façon
  continue.
- [V CQ V5] La base évolue graphiquement selon le Rebirth.

## 6. Production et économie (§8-10, ECONOMY.md)
- [V] 1 orbe par voyage.
- [V] La valeur d'une orbe dépend de la rareté, de la mutation, de la taille et de la puissance du dragon.
  [P] Les coefficients exacts sont dans `ECONOMY.md`.
- [V] Bonus d'amis : **+5 % par ami présent**, au maximum **+15 %**.
- [P] Les multiplicateurs (Valeur des orbes, Rebirth, amis) s'appliquent au moment de la vente.

## 7. Catalogue (§12), mutations (§13), œufs et tailles (§14) [V]
- §12 : chaque espèce a de vraies différences de silhouette, cornes, ailes, queue, écailles et comportement ; pas
  93 recolorations d'un même modèle. Champs : nom, rareté, élément, taille, poids, puissance, vitesse, force,
  production, niveau, mutation, compatibilité selles, modèle 3D, animations, sons, effets.
- §13 : obtention des mutations par éclosion, fusion, événement, récompense, objet de mutation, achat d'un objet
  déterminé ; recettes claires, résultat affiché avant confirmation, confirmation anti-perte (phase 7 / 10).
- §14 : plus un œuf est gros, plus il est lourd, difficile à transporter, puissant et long à incuber ; œufs rares :
  vibrations, lumière, particules, mouvements de coquille pendant le transport.

| Élément | Contenu |
|---|---|
| Dragons | 93 espèces sur 12 raretés : 15/12/12/10/10/8/6/6/5/4/3/2, de Commun à Primordial (`DRAGON_DATABASE.json`) |
| Œufs de biome | 12 |
| Œufs d'événement | 3 (Or, Diamant, Arc-en-ciel) |
| Familles d'œufs | **8** [V CQ V5] |
| Tailles | **5** (Petit → Gros), indépendantes de la rareté |
| Mutations | 8 : Normal, Or, Diamant, Arc-en-ciel, Radioactif, Galactique, Spectral, Astral (`MUTATIONS.json`) |

- [P] Le contenu d'un œuf (rareté, taille, espèce, mutation) est tiré par le serveur **à l'apparition de l'œuf**, puis
  figé.

## 8. Lézards et Roll (§11) [V]
- 60 lézards (`LIZARD_DATABASE.json`), un modèle chacun (phase 7), sur 12 morphologies quadrupèdes : Gecko, Anolis,
  Scinque, Varan, Salamandre, Iguane, Uromastyx, Basilic, Caméléon, Collerette, Moloch, Héloderme.
- Le panneau Roll montre le lézard proposé en 3D, avec sa description, sa vitesse et sa capacité.
- **Le Roll est gratuit.** Il y a des emplacements de Roll supplémentaires (1 au départ, 5 au maximum) et une
  amélioration « Chance de Roll ».
- Les probabilités sont affichées.
- [P] Le Roll est cadencé à 12 s par emplacement, pour éviter un tirage infini.
- Le nombre de lézards actifs et leur vitesse de récolte s'améliorent.

## 9. Incubation (§15) [V]
- La durée dépend de la rareté et de la taille (tableau du brief, interpolé).
- L'incubation continue hors connexion.
- La révélation d'éclosion se fait en 11 temps [V DA v2], avec un bouton « Passer ».

## 10. Poursuites (§16) et montures (§17)
- [V] Les gardiens poursuivent le voleur [V CQ V5].
- [V] **Un seul gardien par joueur : celui du biome de l'œuf transporté** (confirmé le 2026-12-11). Il abandonne à
  l'entrée du village ; le joueur rapporte ensuite l'œuf jusqu'à sa propre base.
- ~~[P] Un joueur qui porte un œuf ne peut pas voler sur sa monture.~~ **Remplacé (§0.5) : vol avec œuf et poursuites aériennes.**
- Montures et selles : voir « 13 quater » (phase 7, valeurs provisoires).

## 11. Améliorations (§18) [V]
- Améliorations du panneau : vitesse des lézards, valeur des orbes, lézards actifs, force (**§0.1 : la Force se gagne
  par l'entraînement gratuit du personnage**), vitesse du joueur,
  emplacements de production, chance de Roll, emplacements de Roll.
- [V CQ phase 6] Les **améliorations individuelles des dragons** (Niveau, Vitesse de vol) sont conservées.
- [P] Vitesse du joueur en mode « Hybrid » : améliorations permanentes plus bonus des dragons. Un test A/B est prévu.
  [?] Le choix définitif reste à faire.

## 12. Rebirth (§19) [V CQ phase 6]
- Le Rebirth remet à zéro l'argent et les emplacements achetés.
- Il donne un multiplicateur permanent et fait évoluer le royaume et le vortex.
- Il conserve les dragons et les éléments validés.
- Les coûts sont croissants.
- **Emplacements nécessaires : `6 + 2 r`, plafonnés à 21** (phase 7, 2026-12-11 ; [P]. Avant : `5 + 2 r`).
- [P] Les valeurs du coût et du multiplicateur sont dans `ECONOMY.md`. Elles sont **non définitives**.

## 13. Hors connexion (§20)
- [V] Une progression hors connexion existe.
- [P] Elle est à 60 % d'efficacité, plafonnée à 12 h, avec une collecte limitée à 60 orbes. L'argent passe par le
  débit des lézards.
- [P] Un récapitulatif « Bon retour ! » s'affiche à la reconnexion.

## 13 bis. Mutations (phase 7)
- [V] 8 mutations : Normal, Or, Diamant, Arc-en-ciel, Radioactif, Galactique, Spectral, Astral. Chacune change
  l'apparence ET les statistiques. [P] production ×1 / 1,5 / 2 / 3 / 4 / 6 / 8 / 12 ; vitesse de vol ×1 → ×1,40 ;
  puissance +0 → +50 (MUTATIONS.json, généré).
- [V] Les fioles de mutation garantissent la mutation indiquée : sur un dragon possédé (immédiat) ou sur un œuf possédé
  (à l'éclosion). [P] Sources des fioles (boutique, cadeaux, événements) : phases suivantes ; en Studio, commande `item`.
- [V] Visibles en production (perchoir), en exploration (halo de l'œuf dans le nid, texte de l'invite), dans
  l'inventaire (pastille colorée) et à l'éclosion.

## 13 ter. Fusions (phase 7)
- [V] Choix de deux dragons → vérification de compatibilité → aperçu du résultat avec statistiques avant/après → coût
  éventuel → confirmation → animation → enregistrement dans l'Index.
- [P] Recettes déterministes : même espèce + même mutation → mutation supérieure (Normal→Or→…→Astral). Le résultat garde
  la meilleure taille, les meilleurs niveaux et la meilleure puissance, et reprend l'emplacement de production.
- [P] **Station de fusion physique** dans chaque base (deux autels, cœur, anneau) : touche E à sa propre station, au
  village seulement. La cinématique se joue sur la station, visible par les joueurs proches ; la caméra ne bouge que
  pour le propriétaire, qui peut la passer.
- [V] Protection : cadenas par dragon (jamais fusionnable), et confirmation obligatoire pour un dragon Légendaire ou
  plus, ou déjà Diamant ou plus. Le serveur rejoue toute la vérification.

## 13 quater. Montures, selles et compagnons (phase 7)
- [V] Selle compatible obligatoire, plusieurs selles aux statistiques différentes ; producteurs, compagnons et monture
  clairement séparés (un seul rôle par dragon, aucun doublon de bonus) ; ne contourne ni biomes ni poursuites.
- [P] 5 selles (`GameConfig.Saddles`), dragons montables : `saddleCompatible` du catalogue (Rare et plus, hors Draconet
  et Spectral). ~~Pas de vol libre : plané en maintenant le saut, interdit avec un œuf.~~ **Remplacé (§0.4-0.5) : vrai vol.** Avec un œuf, 20 % seulement du
  bonus de vitesse. Les gardiens hors de leur biome suivent la vitesse réelle du joueur monté. Rattrapé = chute.
- [P] 3 compagnons ; +2 % + 1 % par rang de rareté + 0,5 % par rang de mutation, plafond 30 % par statistique.

## 14. Index (§21)
- [V] Il y a un Index de collection : dragons, lézards, tailles, mutations, œufs. Il est en jeu.
- [V] Phase 7 : une catégorie TERMINÉE donne un bonus permanent, cumulable (valeurs PROVISOIRES de l'utilisateur,
  `GameConfig.IndexBonus`) : Commun +5 % argent · Peu commun +5 % vitesse · Rare +5 % chance · Épique +10 % force ·
  Légendaire +10 % argent · Mythique +10 % vitesse d'incubation · Divin +10 % vitesse de récolte · Cosmique +15 % argent ·
  Céleste +10 % chance · Transcendant +15 % force · Secret +20 % argent · Primordial +25 % production.
- [P] Catégories ajoutées : Lézards (60) +10 % récolte · Mutations (8) +10 % argent · Tailles (5) +5 % force ·
  Fusions (recettes réalisées) +10 % chance. L'écran Index affiche chaque catégorie, sa progression et son bonus.

## 15. Classements (§22)
- [V] Le jeu n'a **aucun classement de dépenses** (Robux ou monnaie). [P] Pas de classement « Temps joué » non plus.
- En jeu aujourd'hui : 4 panneaux au village (richesse, récolte, collection, Rebirth) avec le top 5 du serveur.
- [V CQ V5] Classements **mondiaux, régionaux et entre amis** : à implémenter (liste des finitions).

## 16. Amis (§23), cadeaux (§24), passe (§25), boutique (§26)
- [V] Bonus d'amis, voir la section 6.
- [V 2026-12-10] Cadeaux : paliers à 5 min, 15 min, 30 min, 45 min, 1 h 15, 2 h 30 et 3 h de jeu **cumulées entre
  plusieurs sessions** (compteur sauvegardé). Récompenses **modestes**, qui n'obligent pas à jouer sans interruption
  (contenu exact : phase 10).
- Passe saisonnier : l'XP est déjà comptée. [?] Le contenu du passe est manquant.
- Boutique (MONETIZATION.md) : catégories listées.
  - [?] **Les prix en Robux sont manquants.**
  - [V] Pour un achat aléatoire payant : vérifier PolicyService et afficher les probabilités.

## 17. Interfaces (§27-29, UI_DESIGN.md) [V CQ V5 : direction graphique validée]
- HUD fidèle aux maquettes 03 et 04, une seule monnaie, menus ouverts depuis le HUD.
- [V CQ phase 6] Les statistiques doivent être **correctement nommées et calculées** :
  - pièces par orbe ;
  - orbes/min ;
  - pièces/min ;
  - durée d'aller-retour ;
  - vitesse de vol ;
  - puissance ;
  - multiplicateurs actifs.
- [V CQ phase 6] Il faut créer de **vraies cartes de dragons** (phase interface), voir PROGRESS.md.

## 18 bis. Écran de retour et de départ (§31) [V]
- Retour : production hors connexion et incubations terminées (« Bon retour ! », en jeu).
- Départ : récapitulatif discret quand le joueur ouvre le menu Roblox (si l'API officielle le permet :
  `GuiService.MenuOpened`) ; **ne jamais bloquer la sortie**. Phase 8.

## 18. Tutoriel (§30)
- Le tutoriel a 16 étapes. `profile.tutorialStep` existe. Flèches, textes et étapes guidées : phase 8.
- [?] Le texte des 16 étapes n'est pas reproduit localement.

## 19. Production graphique (§32-33) [V]
- Blender scripté, modèles **originaux** uniquement.
- Direction artistique v2 « facettes + néons » (`REFERENCES/DIRECTION_ARTISTIQUE_V2.md`).
- Maquettes de `REFERENCES/maquettes/`.

## 20. Technique (§34-35) [V]
- Serveur autoritaire : toute remote client → serveur passe par `Guard.on`.
- Sauvegarde avec verrou de session, reçus idempotents, StreamingEnabled.
- **Ne jamais publier sans autorisation explicite.**

---

## Informations manquantes (à fournir par l'utilisateur, aucune règle inventée)
| # | Sujet | État actuel dans le jeu |
|---|---|---|
| 1 | ~~Texte du prompt maître~~ | Structure des 37 sections + §12, 13, 14, 31, 36, 37 reçus le 2026-12-10 (`CAHIER_DES_CHARGES_ORIGINAL.md`) |
| 2 | ~~Bonus de l'Index~~ | **Résolu en phase 7** (§14) |
| 3 | Valeurs définitives de l'économie (coûts, croissances, Rebirth) | PROVISOIRES (CQ phase 6 : « chiffres non définitifs ») |
| 4 | Règles des montures et des selles (§17) | Implémentées en phase 7 (valeurs provisoires, « 13 quater ») |
| 5 | Fusions et fioles de mutation (coûts, règles) | [P] Fusion déterministe proposée, non implémentée |
| 6 | Récompenses des cadeaux de temps de jeu | Paliers validés (cumulés, récompenses modestes) ; contenu exact en phase 10 |
| 7 | Contenu du passe saisonnier | XP comptée seulement |
| 8 | Prix Robux de la boutique | Non définis |
| 9 | Texte des 16 étapes du tutoriel | Étapes 8 → 11 seulement |
| 10 | Mode de vitesse du joueur (Player / Dragon / Hybrid) | « Hybrid » provisoire, test A/B prévu |
| 11 | Nombre d'incubateurs (achetables ?) et leurs prix | 3 provisoires |
| 12 | Effets de déplacement par biome (glace, sable, vent) | Listés « à faire », non validés |
| 13 | Rebirth : existe-t-il un nombre maximal de Rebirth ? | Aucun plafond. Les coûts restent finis et précis jusqu'à R60 et plus (testé) |

## Extension validée le 2026-12-11 (conception, non intégrée)
- Centre de contrôle administrateur : ADMIN_CONTROL.md (+ PERMISSIONS, COMMANDS, SECURITY, TESTS).
- Événements et Chute Céleste : EVENT_SYSTEM.md. Thèmes saisonniers : SEASON_SYSTEM.md ; Noël : CHRISTMAS_UPDATE.md.
- Vortex : uniquement le stade de Rebirth, jamais vendus (DECISIONS.md).
- Vitesse : SPEED_SYSTEM.md ; lézards Récolteur / Explorateur et améliorations individuelles : LIZARD_PROGRESSION.md.
- Studio de tournage : CINEMATIC_STUDIO.md. Boutique (phase 10) : SHOP_DESIGN.md.
- Phase 9 : finalisation de la carte (4 bases, 12 biomes reliés, village, classements, chemins, gardiens, nids,
  incubateurs, stations, 21 emplacements conservés ; relief, végétation, transitions, repaires, éclairage améliorés).
