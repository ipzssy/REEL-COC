# DECISIONS.md

## [P] 2026-12-28 — Lot 27 (à valider par le propriétaire sur les planches `31a` à `31d` et le film)
- Trois dragons resculptés, PROPOSÉS : Ventelot, Galopin des Brises, Bourdrake. Le propriétaire a donné son accord pour les sculpter et
  les montrer, pas pour les mettre dans le jeu. Aucun modèle n'est remplacé, rien n'est envoyé à Roblox.
- Direction : volumes ronds, grands yeux brillants, gueule fermée au repos, une idée forte par dragon (cerf-volant, plumes, bourdon).
  Couleurs du catalogue gardées, un peu plus franches. Même taille que les modèles actuels.
- S'ils plaisent : installation dans la place privée comme variantes, l'ancien modèle restant en place. Il faut d'abord partager de
  nouveau le dossier `blender` dans Studio (étapes dans `blender/dragons_sculptes/README.md`).
- Gueules (F516) : corrigées dans le code, pour tous les dragons à la fois, plutôt qu'en renvoyant les animations une par une. Retour
  arrière : vider `MachoireInversee` dans `Shared/Config/Animations.luau`.

## [P] 2026-12-27 — Lot 26 (à valider par le propriétaire sur les planches `30a` et `30b`)
- Frontières des biomes : les deux sols se rejoignent sur une teinte commune, par un fondu irrégulier de 10 à 24 studs de chaque
  côté. Les frontières 1-2, 2-3 et 7-8 étaient déjà bonnes et ne changent pas. Les biomes 10, 11 et 12 ont maintenant leur propre
  copie du relief.
- Textures des gardiens : fabriquées dans Studio à partir de celles de la place. Rien n'est envoyé depuis le disque, rien n'est
  payé. L'intérieur des dessins ne change pas ; les vraies faces noires de Magmaroc et d'Abyssal sont gardées.
- Biome 2 : quatre colonnes de roche et deux rochers, avec les modèles déjà présents dans ce biome. Structure, chemins, nids et
  gardiens inchangés.
- Facettes blanches de Nécrospire et d'Abyssal (F515) : c'est le reflet du soleil, pas la texture. À juger Studio affiché.
- Retour arrière : lot 25 (commit 8c9f712), version 483 de la place ; `ETAPE = "annuler"` dans
  `tools/studio/install_monde9_lot26.luau` et `install_textures_gardiens.luau`.

## [P] 2026-12-24 — Troisième séance 3D et lot 25 (à valider par le propriétaire sur les planches `29a` à `29h`)
- Lueurs des créatures : réglées pour être justes entre 10 et 80 studs (`Neon.creature`), un peu trop franches de tout près.
- Portes des biomes : les lettres sculptées des portes 1 à 9 laissent la place au nom gravé des portes 10 à 12, plus net et mieux
  aligné ; même écriture partout.
- Rebirth : la caméra finit derrière le joueur, côté cour, puis un noir d'un tiers de seconde ; elle ne passe plus sous le crâne.
- Nuit : les biomes 10 et 11 seulement sont éclaircis. Un joueur n'y est la nuit que quelques secondes, ou avec un œuf en main.
- Biomes : structure, chemins, nids et gardiens inchangés. Onze petits décors retirés un par un (`CHOISIS` dans
  `tools/pieds_monde9.py`) : six dalles de roche en l'air (2, 6, 8), un pin et un champignon de la forêt, la corniche de neige devant
  la cascade du biome 5, le nuage qui bouchait le repaire des biomes 9 et 12, les roseaux sous la patte du gardien des biomes 4
  et 10. Cinq chutes tournent autour de leur île : elles perçaient une falaise ou une autre île.
- Retour arrière : lot 24 (commit fac9588), version 466 de la place. Anciens maillages : `ETAPE = "annuler"` dans chacun des outils
  `tools/studio/install_monde9_lot25*.luau` et `install_cous_gardiens.luau`.

## [P] 2026-12-24 — Deuxième séance 3D et lot 24 (à valider par le propriétaire sur les planches `28d` et `28e`)
- Pièces lumineuses : on écrit la couleur que le joueur doit voir, `Util/Neon` calcule celle à donner à Roblox. L'or du jeu est un
  or orangé, plus un jaune citron. Toute nouvelle pièce au néon passe par ce module.
- Colisée : pierre claire, braseros et bannières rouges ; l'arche est fermée par une herse, on entre par le pupitre, comme avant.
- Bases : deux cerisiers au lieu de quatre, contre le mur du fond ; arbres, rochers et lanternes du village ; à neuf Rebirths, sol
  ivoire et tissus pourpres.
- Une rune décorative ressemblait à un signe repris par des groupes extrémistes : retirée partout, remplacée par trois coups de
  griffe. Ne plus graver de hampe à deux bras levés.
- Lézards : dix trajets fixes entre les meubles ; les deux premiers attendent de chaque côté du compteur.
- Biomes : structure, chemins, nids et gardiens inchangés. Retirés : 79 décors accrochés à des parois, trois éclairs du biome 7 dont
  le pylône manquait. Le temple rond des biomes 9 et 12 est reculé et réduit : le gardien le traversait.
- Retour arrière : lot 23 (commit 95d8473), version 448 de la place. Anciens maillages : `ETAPE = "annuler"` dans
  `tools/studio/install_monde9_lot24.luau` ; signes du crâne : attributs `MaillageAvant24`.

## [P] 2026-12-24 — Contrôle 3D et lot 23 (à valider par le propriétaire sur les planches `27`)
- Sous « Accueil / Sauvage », un seul message à la fois : l'œuf dont le joueur s'occupe passe d'abord (jauge du gardien, carte de
  l'œuf). L'annonce d'un œuf rare attend, une minute au plus ; la nuit ou une annonce plus récente l'efface.
- Incubateurs pleins et un œuf prêt : il éclot avant qu'on range celui qu'on porte.
- Éclosion, fusion et Rebirth : une scène à la fois. Si une autre attend, la carte d'éclosion dure 12 s au lieu de 25.
- Sculptures de moins de 10 studs : version légère, même silhouette ; les grandes statues gardent le modèle détaillé.
- Biomes : structure, chemins, nids et gardiens inchangés. Seuls des défauts ont été repris : pieds, rives, cascades, cristaux,
  couleurs. Les nids perchés reposent sur un piton taillé exprès.
- Retirés, car ils gênaient ou flottaient : arche dorée du 9ᵉ Rebirth (elle barrait l'entrée), sphinx de droite du biome 3 (noyé
  dans le nid perché), rocher volant du biome 7.
- Retour arrière : lot 22 (commit 6849ae4), version 434 de la place ; anciens maillages dans
  `ServerStorage.ArchivesMonde9.AvantRetouche`.

## [P] 2026-12-24 — Nouvelles interfaces (à valider par le propriétaire sur les planches `23` à `26`)
- Demande du 23 décembre : refaire chaque interface dans l'esprit du jeu Roblox « Steal an Egg », mais pour notre jeu. Seules les
  habitudes du genre sont reprises ; aucune image, icône, phrase ou marque n'est copiée.
- Un seul style pour tout, « Nuit draconique » (`UI/CHARTE_INTERFACE.md`) ; il remplace le parchemin et les cadres dorés.
- Vert = achat possible ou action principale ; gris = impossible ; or = choisi ; bleu = aller ailleurs ; rouge = fermer, retirer ou
  danger.
- Une fiole ne peut plus remplacer une mutation égale ou plus forte : elle est refusée et gardée.
- Un œuf garde le dessin de sa famille (deux biomes voisins se ressemblent) ; l'Index écrit le numéro du biome dessous.
- Les fenêtres glissent ; seules les petites choses (grande carte, bouton, texte) grandissent.
- Devant le levier, sur un petit écran tactile, « Réglages » s'efface ; il revient dès qu'on s'éloigne.
- Retour arrière : lot 20 (commit ca66f8d), version 418 de la place.

## [P] 2026-12-23 — Audit avant lancement, suite (à valider par le propriétaire)
- Gardien : derrière le fond de son biome, il abandonne un voleur qu'il ne peut plus attraper (moitié de son corps + distance de
  capture + 4 studs, `GuardianChase.abandonFond`), choisit un autre voleur s'il y en a un et repart dès que le premier revient.
  Avant, la poursuite restait affichée sans fin.
- Dragon qui n'est plus ni monture ni compagnon : il prend un habitat libre ; s'il n'y en a pas, un message le dit. L'habitat du
  premier dragon lui reste réservé pendant qu'on le monte.
- Dragon posé et compagnon à la fois (ancienne erreur) : au chargement, il garde son habitat et perd l'autre rôle.
- Recherche d'un adversaire : le bandeau s'efface devant une fenêtre, une scène ou un conseil déplié ; la recherche continue.
- Autel de fusion et 3e incubateur, même touche : « Fusionner » s'affiche seulement plus près de l'autel, jamais un œuf en main.
- Réponse à un geste (« À savoir », « Impossible ») : affichée tout de suite, même avec une fenêtre ouverte. Les autres annonces
  attendent la fermeture ; une annonce restée 1,2 s à l'écran ne revient pas.
- Dialogue de choix : une croix, toujours, en plus du fond à toucher et de B à la manette.
- Listes de cartes : 14 % de la largeur d'une carte réservés au-dessus de la première rangée, pour l'ornement de rareté.
- Icônes de vitesse : botte ailée au sol, ailes en vol, lézard qui court pour les lézards.
- Un seul mot par chose : incubateur, habitat, Roll, Rebirth. « Aller-retour (s) », validé en phase 6, devient « Temps par
  orbe » : la valeur affichée a toujours été le temps d'une orbe. Titre du premier duel : « Recrue du Colisée ».
- Décor devant la caméra : transparent à 80 % tant qu'il gêne (`VueDegagee`, `VOILE`) ; collisions, modèles et biomes inchangés.
- Bouton coupé par le cadre d'une fenêtre : il disparaît le temps de la fenêtre ; un bouton entier reste visible.
- Nids : l'œuf à voler est le seul œuf du nid ; un coussin remplace l'œuf de décor. Retour arrière : étape « annuler » de
  `tools/studio/install_monde9_retouches.luau`, anciens identifiants dans `ServerStorage.ArchivesMonde9.AvantRetouche`, ou
  version 383 de la place.
- Couleurs des modèles Blender : écrites en valeurs linéaires, lues par Roblox comme du sRGB ; les teintes sombres deviennent
  presque noires (5b412a → 170b04). Seuls les défauts visibles ont été recolorés dans Studio. Au prochain export, convertir les
  couleurs de sommets avant l'envoi.
- Cadeau du jour : quatrième case de la colonne de gauche ; à droite d'« Arène » si l'écran est trop bas.
- Choix en attente du propriétaire : dragons à facettes (F56), famille « Raie » (F62), sphinx du biome 3 (F104), noms des gardiens
  Magmaroc et Fulgurion, déjà portés par deux dragons (F253 ; libres : Basaltor et Voltarion), piste gratuite qui permet le biome
  12 après 12 à 23 minutes de course (F271).

## [P] 2026-12-22 — Audit avant lancement (à valider par le propriétaire sur images)
- Biomes 10, 11, 12 : décors des biomes 4, 8, 9 repris et recolorés (`GameConfig.Monde9.Variantes`) ; structure, nids et
  chemins inchangés ; retour arrière : vider cette table.
- Maillages des biomes corrigés dans Studio (EditableMesh, `tools/studio/install_monde9_endroit.luau`) ; anciens
  identifiants gardés dans `ServerStorage.ArchivesMonde9` ; étape « annuler » disponible, ou version 343 de la place.
- Mer continue sous la carte et falaises derrière les remparts (`World/WorldAmbience`, `World/FalaiseVillage`).
- Pitons des nids perchés en roche naturelle ; autel de fusion écarté du panneau PRODUCTION.
- Gardien : talonne et sprinte (`Guardian.Pression`), un trajet propre reste gagnant ; équilibre F4 inchangé.
- Introduction seulement : premier œuf porté presque sans ralentir (`PremiereExperience.PortageMin`).
- Dragons à facettes (91 sur 93) et famille « Raie » : aucune reprise sans accord (décision artistique).

## 2026-12-19 (V324)
- Dragon de départ : Voltrave RARE avec apparence exclusive Fulguraile, réservée au dragon marqué `depart` (PROVISOIRE).
- Entrée de base : crâne de dragon Blender ; la porte V312 reste invisible pour les collisions (pas de collision de maillage).
- Nid perché : 1 par biome, piton ajouté sans toucher à la disposition ; 2 tirages de rareté (PROVISOIRE).
- Gardien : 3,5 s avant de reprendre un œuf tombé (PROVISOIRE).
- Aucune valeur d'économie modifiée après les simulations du nouveau début (−8 % de gains sur 30 min, jugé acceptable).

## 2026-12-19 (V312)
- Base compacte commune aux 4 bases ; Forge supprimée ; panneaux d'améliorations dans la base (raccourci HUD gardé).
- Roll : lancé seulement dans sa base (serveur). Achats : profil de l'acheteur uniquement, sans contrôle de position.
- Habitats : nids ouverts en double arc, décollage vertical ; fermés = dalle scellée au ras du sol.
- Aide : chemin lumineux actif par défaut (migration unique `cheminV312`), bulle repliée, détail sur demande.

## 2026-12-19
- Installations personnelles : usage réservé au propriétaire, contrôlé côté serveur (piste corrigée).
- Réorganisation des bases : une seule disposition pour les 4 bases (fin de la base « de référence » isolée), après validation du plan.

## 2026-12-19
- Plaques d'infos des lézards : `AlwaysOnTop = false` (seul réglage vu à l'image dans Studio).
- La version jouable privée est publiée par le propriétaire (Fichier > Publier) : l'outil MCP ne fait qu'enregistrer.

## Retours V307 (2026-12-18 nuit)
- Isolement strict : dans Studio, la vraie sauvegarde n'est jamais utilisée sauf si le propriétaire pose lui-même
  ServerStorage « ProfilReelStudio » = true. Sans ProfilVierge : profil « ESSAI_studio_<UserId> ».
- Informations des lézards : SurfaceGui sur pièce tournée vers la caméra (au lieu d'un BillboardGui jamais capturé).
- Ombres coupées sous 3 studs dans bases / piste / autels (jamais dans les 12 biomes).

## Corrections groupées (2026-12-18 nuit) — PROVISOIRE, À FAIRE VALIDER
- Roll payant au lancement : 250 × socles × (1 + Renaissances) ; plus d'adoption ; doublon > 10 exemplaires = 50 % d'un socle.
- Socles 1 500 ×5 (max 5) ; chance 400 ×1,7 (30 niveaux, +0,08 par niveau, affichée ×1,08) ; indépendantes, côte à côte.
- Piste : 4 + 0,5 × P^1,7 s (niveau 30 en 31 min) ; XP d'aventure à 50 % ; bonus de vitesse ×0,5 avec un œuf (simulation).
- 2 grands panneaux (Production / Progression) remplacent les 7 tableaux ; Force sans case (gagnée sur la piste).
- Arbres gênants construits hors du monde (pas supprimés) pour garder la suite aléatoire du décor et des biomes.

## V256 : suite de la validation conditionnelle (2026-12-17 nuit) — PROVISOIRE, À FAIRE VALIDER
- Harnais d'apprenti : le dragon de départ est montable sans selle achetée ; vole avec les statistiques de la selle de cuir.
  La règle validée « selle compatible obligatoire » (GAME_DESIGN 13 quater) n'est respectée qu'en considérant le harnais
  comme une selle gratuite : À VALIDER.
- Dragon de départ v2 choisi par `Config/DragonDepart.Variante` ; `nil` = modèle actuel (retour arrière).
- Îles flottantes du village retirées (`ILES_VILLAGE = false`, réversible).
- Toutes les valeurs de ressenti dans `Config/Sensations` et `Config/SensationsJeu` ; aucune règle d'équilibrage changée.

## V253 : corrections groupées, priorité à l'expérience du joueur (2026-12-17 nuit) — PROVISOIRE
- Première expérience : le dragon de départ est POSÉ AUTOMATIQUEMENT dans l'habitat 1 ; apparition au point local
  (0,3,-22), dégagé, tournée vers lui ; accueil de 5,5 s sautable ; la première caresse fait partir le premier lot
  (accéléré). Valeurs dans `GameConfig.PremiereExperience` (PROVISOIRE).
- Baptême de l'air : 45 s au-dessus du village, proposé après la première amélioration ou au bout de 180 s ; ramassage
  d'œuf refusé pendant le baptême (PROVISOIRE).
- Vortex : budget de 15 Beam par vortex au plus (60 pour 4), 3 émetteurs, aucune interface 3D ; 4 niveaux de détail ;
  le rendu dépend toujours du seul stade de Rebirth.
- Base de référence (base 1 seulement) : budget de 900 pièces ; rien au-dessus du lit sur 6 studs ni devant la sortie sur
  10 studs (test `basereference`). Les autres bases ne sont pas touchées. Les 12 biomes ne sont pas modifiés.
- Icônes V3 actives (`IconesV3.Actif = true`) avec repli V2/V1 si un id manque ; cases V3 en image téléversée.

## Contrôle qualité V248 : économie de la première expérience et outils d'essai (2026-12-18)
- [P] `Upgrades.LizardSlots.Base` 1 000 → 500 : le Lézardeau de départ (1 orbe par voyage) bride le débutant dès le
  2e dragon ; gain de 50 % sur 30 min (lézards seuls), moments des Renaissances inchangés (±0,03 h). ECONOMY.md
  « Première expérience ».
- [P] Prix du 3e habitat inchangé (150) : 100 ne fait gagner que ~40 s et retarde légèrement R1.
- [À DÉCIDER] `HabitatsVol.Production.PremierLot = 1` (1re orbe 11 s plus tôt) ; activité proposée la nuit au débutant
  (temps morts de 70 à 84 s par cycle quand il ne vend pas à la main).
- [P] Outils Studio `preparerMigration` / `verifierMigration` / `journalNouveauJoueur` / `mesurePerf` : clés d'essai
  seulement (`ESSAI_`), verrou de session respecté, lecture seule pour le journal. Procédures : TESTS.md.

## Bases compactes : économie et sauvegardes (2026-12-17)
- [V] Abandon des 21 emplacements visibles (propriétaire, citation : « Nous autorisons officiellement l'abandon des 21
  emplacements de dragons visibles dans chaque base »). Inventaire indépendant des dragons actifs. Aucun dragon supprimé.
- [P] `Base.MaxProductionSlots = 8` (6 possible), 2 gratuits, prix `150 × 2^(n−3)` (150 → 4 800), « Dragons producteurs »
  Max 6 (calculé), Renaissance : 4 / 6 / 8 emplacements, **+100 % par Renaissance** (au lieu de +50 %) pour garder les
  mêmes moments de Renaissance (±10 % jusqu'à R10). Chiffres : ECONOMY.md « Bases compactes ».
- [P] Migration v3 : emplacements retirés remboursés à l'ancien prix (`Base.RembourserEmplacementsRetires`), dragons
  au-delà du plafond rangés dans l'inventaire.
- [P] Test de progression : accès aux biomes jugé avec un joueur simulé qui achète la force/vitesse ouvrant un biome
  si elle est rentable en 10 min (`biomeHorizon = 600`) ; le joueur d'origine atteint le biome 8 vers 19,5 h au lieu de 13,5 h.

## Interfaces V3 et chantiers parallèles (2026-12-17 nuit)
- [V] DA des icônes V2 validée (ChatGPT, planche du commit dc95eb7) et étendue à toutes les icônes.
- [P] 23 icônes V3, kit de cadres V3, maquettes HUD : à valider avant tout envoi sur Roblox.
- [P] Boutons du HUD ≥ 48 px ; 24 px réservé aux compteurs (lisibilité constatée).
- [V] Bases à 4/6/8 emplacements : accord écrit du propriétaire le 2026-12-17 (section « Bases compactes » ci-dessus).
- [À DÉCIDER] Dragon de départ = Brindeflamme (pas Braisillon) ; variante recommandée « Braise malicieuse » ; style
  « mascotte » différent du catalogue à facettes v4 ; statistiques inchangées (production = médiane des Communs).

## Chaîne graphique et icônes (2026-12-17 soir)
- [V] Combinaison Penpot + HTML/CSS + SVG + Blender (propriétaire + ChatGPT). Chaîne HTML → PNG conservée.
- [V] Icônes V1 refusées (trop génériques, sans identité draconique) : refonte complète de leur direction artistique,
  anciennes ressources conservées.
- [P] DA des icônes V2 : illustrations détaillées, matériaux médiévaux, couleurs vives, relief, textures, contours épais,
  lumière en haut à gauche, ombre portée. Série d'essai de 4 icônes à valider avant les autres.
- [P] Index ChatGPT régénéré par `rendu_ui.py` et avant chaque commit de ressources. Le hook git automatique a été
  refusé par les règles de sécurité de Claude Code.

## Environnement de production sans abonnement (2026-12-17)
- [V] Installation Figma et SFXMint validée (propriétaire + ChatGPT). Aucun abonnement sans autorisation.
- [P] Interfaces : chaîne principale SVG/HTML → PNG → Roblox ; Penpot gratuit comme canevas de relecture (compte à créer
  par le propriétaire) ; Lunacy en secours. Choix à valider.
- [P] Sons : charte `SONS/CHARTE_SONORE.md` (palette fantasy organique, une source principale par famille, niveaux, mono/stéréo).
  Dépôt public : seulement des fichiers CC0 / CC-BY ; Sonniss, Pixabay, Mixkit, Zapsplat, 99Sounds hors dépôt.
  Creator Store Roblox pour musiques et ambiances (ids seulement).

## Outils externes (2026-12-17)
- [V] Demandé par le propriétaire : Figma = référence pour les interfaces ; SFXMint = effets sonores ; rôles dans `OUTILS_EXTERNES.md`.
- [P] Versions gratuites seulement. Figma Starter : 20 appels/mois et pas d'écriture dans le canevas → maquettes dessinées
  à la main dans Figma puis lues par Claude, tant qu'aucun abonnement n'est décidé par le propriétaire.
- [P] Sons SFXMint : bibliothèque CC0 seulement ; génération IA (payante) exclue sans accord. Aucun son retenu avant écoute
  par le propriétaire.

## Corrections prioritaires du propriétaire (2026-12-16 nuit) — [V] priment sur les décisions antérieures
- Force : gagnée par l'entraînement GRATUIT et ILLIMITÉ du personnage (station devant chaque base), plus par son dragon.
- Village et bases compacts ; les 12 biomes ne bougent pas.
- Carte : aucune sortie possible, récupération automatique des chutes, flottements involontaires corrigés.
- Vrai vol en monture (remplace « pas de vol libre, plané en maintenant le saut »).
- Vol avec œuf et gardiens volants (remplace « un joueur qui porte un œuf ne peut pas voler »), réglages après simulation.
- Organisation : dépendances du vol établies avant les phases concernées (`VOL_ET_POURSUITES_AERIENNES.md`).
- [P] Choix provisoires en attente de validation (2026-12-17) : achat de la Force en pièces désactivé
  (`Strength.Entrainement = true`) ; stations de Force ouvertes à tous ; toutes les selles volent ; règle R5 des
  gardiens volants ; œuf conservé lors d'une récupération de chute ; liste complète dans `CORRECTIONS_PRIORITAIRES.md`.

## Rebirth et vortex — préparation livrée, DÉCISIONS EN ATTENTE du propriétaire (2026-12-16 nuit)
Dossier `PREPARATION/REBIRTH_VORTEX/README.md`. Rien n'est intégré. À trancher :
1. Définition d'un stade : stade n = état après la n-ième Renaissance, thème du biome n+1 (comme la roue de la
   maquette) — réordonne les noms de vortex validés (10 réutilisés, « Azur » et « Aurore » retirés, 3 nouveaux).
2. Bonus de jeu : bonus réduits de la variante C (+1 lézard aux stades 3/6/9, +1 couveuse aux stades 4/8, +1 % de vol
   aux stades 5/10) ou apparence seule.
3. Condition de biome (`biomeGate`) : à écrire ou non.
4. Cinématique 9,5 s (3 s si déjà vue, passable dès 0,8 s, locale au joueur, différée pendant une poursuite).
5. « Calice draconique » à la place exacte de l'entonnoir (trajets inchangés).
6. Budgets : ≤ 500 particules et 4 lumières pour 4 bases, ~26 000 triangles de Calices (à mesurer).
Anomalie à analyser avant intégration : joueur occasionnel, 6ᵉ Renaissance plus tardive avec les bonus (217 h contre 110 h).

## Arène v2 — maquette 3D livrée, DÉCISIONS EN ATTENTE (2026-12-16 nuit)
`PREPARATION/ARENE/ARENE_V2.md` §13 : apparence du Colisée (museau à raccourcir de 3 studs ou Colisée décalé) ; noms
des rangs (matière + titre noble) ; formule du classé (statistiques de la famille seule) ; suppression des variations
d'espèce ; roue des éléments v2 et réglages ; cinématique d'intro 6 s puis 2,5 s ; mode spectateur ; catalogue de
récompenses ; marquage des Reflets (IA) ; zone large de Vent et Néant rendue déterministe.

## Arène — préparation validée CONDITIONNELLEMENT par le propriétaire (2026-12-16 nuit)
- Conservé : équipes de 3 dragons, 2 manches gagnantes, 3 actions manuelles (Esquive, Capacité, Ultime).
- Demandé : Colisée monumental draconique (entrée-gueule, statues, bannières, gradins animés, runes) avec une
  VRAIE maquette en perspective 3D ; présentation cinématique des deux dragons ; effets propres aux capacités et
  ultimes ; réactions des spectateurs, animation de victoire ; 8 emblèmes de rang ; mode spectateur ; récompenses
  exclusives et déterminées ; adversaires IA clairement identifiés ; statistiques normalisées en classé (aucun
  avantage lié aux achats) ; correction des déséquilibres familles/éléments ; tests futurs PC, téléphone, console.
- Extensions ultérieures : 2 contre 2, boss coopératifs, courses aériennes.
- L'arène ne ralentit pas la phase 3 : préparation en parallèle seulement, rien de construit maintenant.

## Grande livraison de la phase 3 (2026-12-16 nuit)
- Lots 4 à 8 regroupés à la demande du propriétaire, sans validation intermédiaire par famille.
- Modèles v4 par SURCOUCHE (v3 conservée et réinstallable) ; squelettes inchangés pour garder les animations.
- [P] Profils de mouvement par famille (cadence 0,78 à 1,2 ; poids des gestes) dans `Animations.Profils`.
- [P] Gardiens : contour Highlight (transparence 0,35, masqué par le décor) ; 12 au plus, sous la limite de 31.

## Lot 3 et observations ChatGPT (2026-12-16 nuit)
- Observations artistiques archivées (`OBSERVATIONS_DA_CHATGPT.md`) ; interfaces non reprises avant la finition.
- [P] Roulis : gain 0,4, 35° en vol libre, 16° en monture (cavalier droit), lissage 5/s.
- [P] Sons de créatures : synthétisés maison (droits garantis), portée 70 studs, un son par créature toutes les 0,8 s.

## Collaboration visuelle Claude × ChatGPT (2026-12-16)
- Toute livraison importante produit un relevé `SUIVI_VISUEL/<date>_<sujet>/` et met à jour `INDEX_VISUEL.md`
  (outil `tools/visite/classer.py`). Les rendus Blender y sont marqués « NON STUDIO ».
- [P] Lot 2 : salut à 14 studs, pause 25 s ; caresse sur la touche F (E reste aux œufs) ; Flaire 3, Gratte 2.
  « Rugissement » existant (validé) conservé, pas de nouvelle version.

## Phase 3 — famille prototype (2026-12-16) — PROVISOIRE, en attente de validation
- [P] Famille prototype : Quadrupède (Braisillon, Alpha Draconis…). 18 animations sur ~25 visées ; les 11 autres
  familles attendent la validation de celle-ci (méthode de l'audit V2, phase 3 §1).
- [P] Gestes calmes surtout (Regard 5, Toilettage 3, Bâillement/Secoue/Étirement 2, Content 1), 7-16 s d'écart,
  35 % des dragons posés dorment la nuit.
- [P] Collecte et dépôt joués à 65 % par-dessus le vol, pour que les ailes continuent de battre.

## Validation conditionnelle CQ V3 (2026-12-16)
- [V] Fondations des interfaces validées sous conditions ; phase 3 autorisée après la dernière passe groupée.
- [V] F4 reste active tant que C n'est pas entièrement écrite et testée ; simulation ≠ fonctionnalité disponible.
- [V] Direction graphique : Roblox cartoon premium médiéval draconique (couleurs vives, boutons épais en relief,
  typographie grasse à contour, icônes illustrées, bordures thématiques, comparaisons avant/après), en réutilisant
  les composants, sans reconstruire les systèmes. Référence vidéo : non reçue.
- [P] Thème Royaume étendu à tous les menus ; matière de chaque écran PROVISOIRE (GameConfig.Interface.Matieres).
- [P] Sons d'interface : modèles préchargés puis copiés (le « Sound » neuf à chaque clic coûtait 0,33 s).

## CQ V3 interfaces (2026-12-15) — PROVISOIRE, en attente de validation
- Économie : F4 active ; C sélectionnable (`GameConfig.Economie.Active`) seulement sur la place privée listée ;
  paramètres de C partagés jeu/simulateur. Seule la Force adoucie est branchée ; porte de biome, étoiles,
  collections et bonus de Renaissance réduits restent à écrire avant toute activation réelle de C.
- Images d'interface ≤ 1 024 px (Roblox réduit au-delà).
- Antre : 3 cartes construites au plus par image.

- [P] 2026-12-15 : piste économique de travail proposée = V1+V2+V3 + bonus de Rebirth réduits (C). En attente de validation.

- [V] 2026-12-15 : abonnement d'administration non bloquant (task.spawn), accord de l'utilisateur.

## CQ intégration V2 (2026-12-15) — PROVISOIRE, en attente de validation
- Inventaire sans limite de nombre (aucune capacité de 200) : inchangé.
- Sons d'interface : originaux synthétisés uniquement (aucune bibliothèque tierce), groupe « Effets ».
- Résultat d'« Équiper les meilleurs » affiché même menu ouvert ; les autres informations attendent la fermeture.
- Configuration économique active : F4 (la configuration C reste dans le simulateur).

## Préparation phase 2 (2026-12-14) — en attente de validation
- [V] Aide de progression = même règle que l'indicateur « Accessible » (correction d'une incohérence, pas un équilibrage).
- [P] Direction artistique : 3 propositions ; recommandation D1 « Forge royale » commune + emprunts Grimoire
  (Index, aide) et Cristal (Œufs, Rebirth). À choisir par l'utilisateur et ChatGPT.
- [P] Variantes V1–V7 simulées : aucune appliquée, aucun prix fixé (voir COMPARAISON_VARIANTES.md).
- [P] Hypothèse de simulation : « Force après le biome 6 » ≈ au-delà du niveau 12 de Force.
- [V] Ressources 3D sauvegardées hors du .rbxl (dépôt privé ipzssy/ewad-sauvegardes).

## Refonte V2, contrôle qualité final phase 1 (2026-12-14)
- [V] « Porte ×1,2 » VALIDÉE pour la place privée : appliquée.
- [V] Rebirth : un stade visuel = un biome conquis, 12 stades ; plus de tutoriel obligatoire ; sauvegarde `.rbxl` (principe).
- [P] Indicateur de risque : seuils 0 / −1,5, malus nid 1 = 1,5.
- [P] M7 : objectif « 3 dragons éclos d'œufs du biome » par stade, étoiles de maîtrise après R12, bonus de collection +5 %.
- [P] Inventaire : capacité 200 (étude ; 41 Ko de sauvegarde), aucune suppression automatique.
- [P] Améliorations individuelles : courbe ×1,42 trop raide au-delà du niveau 10 (à simuler).

## Refonte V2, contrôle qualité phase 1 (2026-12-14) — propositions en attente de validation
- [P] « Porte ×1,2 » toujours recommandée (516 essais réels) ; nid 1 très dangereux : à garder ou adoucir.
- [P] Économie : les hausses de prix seules (M1, M3, M4, M5) créent des attentes de près de 3 h → écartées ; proposé :
  condition « biome R+2 conquis » (M6) pour les 12 stades + objectifs de collection pour les étoiles (non simulé).
- [P] Corriger l'arrondi de la valeur d'orbe ; plafond d'inventaire des dragons.
- [P] Assistance : DisplaySeconds 60, IgnoreDelays {120, 600, 1800}, MinTextPx 12, MaxWidthShare 0,5 (PROVISOIRES).

## Refonte V2, phase 1 (2026-12-14) — propositions en attente de validation
- [P] Poursuite hors biome : « porte ×1,2 » recommandée (1,2 × vitesse réelle du porteur, plafonnée à la vitesse du
  gardien). NON appliquée : `OutsideRule = "actuelle"`.
- [P] Coût des Renaissances inchangé (les courbes ×1,6 / ×2,0 créent des stagnations de près de 3 h).
- [P] Tutoriel linéaire remplacé par l'assistance contextuelle (une indication faisable à la fois, désactivable).
- [P] « Content de te revoir » : notification seulement s'il y a des gains (l'écran bloquait les invites).
- [P] Tolérances du contrôle des déplacements (×1,5 ; +6 studs/s ; 3 mesures) et report de l'aide (5 min) PROVISOIRES.


## Refonte globale V2 (2026-12-14) — détail : REFONTE_V2_INSTRUCTIONS.md, AUDIT_REFONTE_V2.md
- [V] Nouvelle consigne maîtresse en 10 phases (0 à 9) ; une phase à la fois ; validation utilisateur + ChatGPT.
- [?] À arbitrer (AUDIT §4) : remplacement de « Grand Ciel » et du tutoriel linéaire ; biomes 10-12 en phase 5 ;
  boutique en maquettes seulement ; événements, saisons, Noël en phase 7.


Légende : **[V]** validé par le cahier des charges · **[P]** proposition provisoire de l'équipe technique, à valider.

## Contrôle qualité V10, lot 2 (2026-12-13)
- [V provisoire] Direction artistique des biomes 1-9 ; premier Roll garanti Commun (principe).
- [P] Corrections ciblées 4-9 (pas de refonte) ; décor sans collision (inchangé).
- [P] F4 conservé, AUCUN prix modifié ; solutions présentées avant tout changement (rapport §3.6).
- [P] Les rendus Blender ne sont jamais des preuves Roblox.
- Interdits jusqu'à validation : biomes 10-12, phase 10.

## Contrôle qualité V10 (2026-12-13) — détail : CQ_V10_INSTRUCTIONS.md
- [V] Progrès techniques et direction artistique générale des biomes 1 à 9 validés.
- [V] Premier Roll du tutoriel garanti Commun (250 pièces), une seule fois par profil.
- [V] Construction des biomes 10 à 12 autorisée après les corrections bloquantes des biomes 1-9 vérifiées.
- [V] F4 conservée provisoirement ; aucune hausse artificielle des prix ; progression complète gratuite.
- [V] Studio au premier plan : demander l'autorisation avant chaque séance.

## Contrôle qualité V9 (2026-12-13)
- [P] Direction artistique des biomes 4-9 validée PROVISOIREMENT (Cristal jugé en net progrès).
- [V] Explication du profil de test à 199 milliards acceptée.
- [V] Studio au premier plan ~40 min autorisé pour cette séance de vérification uniquement (place privée).
- [V] Fin de partie : privilégier de nouvelles activités plutôt qu'une hausse artificielle des prix.
- [V] Médiane de 8 graines acceptée comme première méthode, avec extrêmes et stabilité.
- [V] Biomes 10-12 et phase 10 interdits avant le CQ V10.
- [P] Test « biome 8 » jugé sur la médiane des 8 graines (+ pire graine ≥ 7), seuil inchangé : appliqué.
- [P] Corrections visuelles par code en attendant Blender : eau +2,3, lave +2,0, colonnes écartées des nids,
  blocs prototypes archivés (leurs collisions décoratives partent avec eux). PROVISOIRE.
- [P] À décider : premier Roll du tutoriel garanti Commun ? Porte prototype « 10 » visible au bout du biome 9 ?

## Contrôle qualité V8 (2026-12-13) — détail : CQ_V8_INSTRUCTIONS.md
- [P] Direction artistique des biomes 4 à 6 validée PROVISOIREMENT (corrections demandées avant 7-9).
- [V] Biomes 7 à 9 autorisés après corrections ; arrêt après 7-9 pour le contrôle suivant.
- [V] F4 conservée provisoirement ; aucune valeur économique modifiée sans validation ; test biome 8 = problème ouvert.
- [V] Ne pas changer la fenêtre active sans autorisation (en plus des règles précédentes).
- [P] Eau du marais purement visuelle (verre à 0,28 stud au-dessus du sol de jeu) : trajectoires et collisions inchangées.
- [P] Effets d'ambiance des biomes côté client (Monde9Fx) ; « Effets visuels : Légers » coupe les éclairs, « Aucun »
  fige tout. Aucun flash d'écran.
- [P] Tutoriel : bulle plus petite, repliée après 5 s ; aucune flèche pendant une poursuite sauf le retour de l'œuf.
- [?] Profil ESSAI_admin1 (199 milliards, étape 5/16) : profil de TEST, argent reçu par commandes d'essai sans faire
  les actions du tutoriel (l'étape 5 exige 3 orbes ramassées à la main). Pas un défaut du jeu ; proposition : commande
  d'essai « terminer / remettre le tutoriel » (non faite).

## Contrôle qualité V7 (2026-12-13) — détail : CQ_V7_INSTRUCTIONS.md
- [V] Direction artistique générale des biomes 1 à 3 (Prairie, Forêt, Désert) ; améliorations demandées (§2).
- [V] Construction des biomes 4 à 12 autorisée, d'après les maquettes V2, avec optimisation AVANT généralisation.
- [V] Conservés : gardiens et animations, F4 actif (expérimental), 36 nids, 1 gardien par biome, retour arrière.
- Exigé : plus aucune barre jaune flottante ni titre en doublon ; titres dans les portes ; transitions progressives.
- Mesures intermédiaires après les biomes 4-6, 7-9, 10-12, dans des conditions identiques.
- [P] Niveaux de détail du décor (Monde9Lod) : complet < decorNear, allégé jusqu'à decorFar, petits répétés < smallFar,
  structures uniques < uniqueFar, relief toujours visible. Distances PROVISOIRES par profil (Élevé 200/520/360/700).
- [P] Relief à grille de 6 ; versions allégées à 30 % pour les modèles répétés de 120 triangles et plus.
- [P] Biomes 4-6 intégrés en ESSAI (`GameConfig.Monde9.Biomes`), non vus à l'image.
- [?] Test « biome 8 » : correction proposée dans ECONOMIE_F4_ANALYSE.md (médiane de 8 graines ; valeur réelle d'un
  biome). En attente de votre décision. Seuil inchangé.

## Contrôle qualité V6 (2026-12-13)
Instructions complètes : `CQ_V6_INSTRUCTIONS.md`.
- F4 validée **provisoirement** comme base expérimentale (économie et phase 9 non validées).
- Règle de méthode : ne jamais abaisser un seuil de test pour le faire passer ; justifier tout changement de critère et
  garder les anciens résultats. En conséquence, le seuil « biome 8 après 10 Renaissances » abaissé à 7 au lot A du
  CQ V5 est **rétabli à 8** ; sous F4 ce test échoue (biome 7) : écart connu, analysé dans `ECONOMIE_F4_ANALYSE.md`.
- Index de départ des gardiens : biome 1 = 14 studs/s (14 + 1,5 × (biome − 1)), biome 12 = 30,5 (inchangé depuis
  l'ancien réglage, même convention).
- [P] Décor des maquettes V2 dans le jeu (lot 2) : un Model Roblox par biome (FBX groupé, téléversé gratuitement par
  Open Cloud), maillages importés dans `ServerStorage.Monde9Meshes` et placés par `World/Monde9` depuis
  `World/Monde9Data` ; visuel seulement (sol, murs et nids de jeu inchangés, rendus invisibles). Retour arrière :
  `GameConfig.Monde9.Biomes = {}`.
- Constat technique (corrigé le 2026-12-22) : l'import Roblox de nos FBX fait un DEMI-TOUR (X et Z inversés), pas un miroir
  X comme noté le 2026-12-13. Le miroir X seul (`blender/scripts/monde9/miroir_fbx_roblox.py`) laissait chaque maillage
  retourné avant/arrière, faces vers l'intérieur. Réparé dans Studio par `tools/studio/install_monde9_endroit.luau`.
  Le même script retourne les faces des maillages « U_Terrain* » (sol vu seulement par en dessous après import) ;
  modèles en usage : 124944798463842 / 98539706212970 / 80330081354501 (versions précédentes inutilisées).
- [P] `GameConfig.Monde9.Biomes = {1, 2, 3}` dans le dépôt comme dans la place privée (biomes vus en jeu, non validés).
- [P] Correctif `GuardianFx` : vitesse des gardiens lissée côté client (mode Retour/Sommeil qui basculait à chaque
  image, respiration recréée ~28 fois/s). Comportement serveur et zone de capture inchangés.
- Ordre des lots : F4 → carte et biomes → village → bases/Rebirth/vortex → entraînement/explorateurs → optimisation →
  Admin → Chute Céleste → saisons et Noël → contrôle qualité global.

## Contrôle qualité V5 (2026-12-13) — détail : CQ_V5_INSTRUCTIONS.md
- [V provisoire] Design des 12 gardiens (G6/G8 V5.2), 8 animations, bruitages ; 1 gardien par biome, 36 nids.
- [V base de test] Taille visuelle ×1,3 → ×1,9 uniforme ; zone de capture inchangée.
- [V expérimental] Équilibrage F4 (gardiens +1,5/biome ; 0/4/8/13/18 % réduits par la force, jamais sous 50 %),
  anciens paramètres conservés pour retour arrière ; essais réels exigés.

## Contrôle qualité V4 (2026-12-12 nuit) — PROPOSITIONS, en attente de validation
- [P] Équilibrage F : variante recommandée **F4** (gardiens +1,5/biome ; plancher 0/4/8/13/18 % réduit par la force,
  jamais sous 50 %) : 0 situation impossible sans bonus, écart petit/gros 9 %. NON appliquée.
- [P] Entraînement : +0,25 stud/s par palier, 12 paliers (+3 max), séance 20 s, prix 1 500 × 1,6^palier.
- [P] Explorateurs : +1 % + 0,27 %/rareté + 0,15 %/niveau (20 max), cumul 12 %, moitié avec un œuf ; 1 place gratuite,
  puis 25 K et 250 K pièces ; niveau 400 × (1 + 0,35 × rareté) × 1,45^niveau.

## Monde
- [V] 4 joueurs, 4 bases, 12 biomes collés en ligne (axe -Z), pas de portails autour du village.
- [P] Biome = 260 × 200 studs, chemin central de 70 studs, falaises latérales infranchissables.
- [V] Jour 5 min / nuit 1 min. [P] Le cycle est dérivé de l'heure serveur (identique sur tous les serveurs, réutilisé tel quel pour le calcul hors ligne).
- [P] Nuit : barrière à sens unique. On peut sortir, pas entrer. Sans œuf : retour automatique après 20 s. Porteur d'œuf : doit finir sa course.
- [P] Nouveaux œufs : uniquement de jour ; un œuf tenu au crépuscule reste livrable.

## Œufs et poursuite
- [P] Le contenu (rareté, taille, espèce, mutation) est tiré à l'apparition de l'œuf, côté serveur, et figé.
  → L'éclosion instantanée payante n'achète que du temps, jamais un tirage : ce n'est pas une « paid random item ».
- [V, 2026-12-11] UN SEUL gardien poursuit chaque joueur : celui du biome de l'œuf transporté. Il traverse les biomes,
  abandonne à l'entrée du village ; l'œuf se pose dans un incubateur de sa propre base. (Remplace : « chaque gardien
  poursuit tout porteur présent dans SON biome ».)
- [P] Un seul corps de gardien par biome : deux voleurs du même biome sont poursuivis l'un après l'autre.
- [P] Rattrapé : l'œuf tombe, revient au nid en 10 s, joueur étourdi 1,5 s. Aucune perte d'argent.
- [P] Vitesse gardien = 14 + 1,6 × (biome − 1) studs/s (biome 12 ≈ 31,6).
- [P] Ralentissement en portage = 3,5 % par kg au-delà de (force × 0,5), plancher 45 %.
- [P] Montures : interdiction de voler en portant un œuf (déplacement au sol uniquement) — à implémenter phase 6/7.

## Économie
- [V] 1 orbe par voyage ; sac 15 ; 21 emplacements ; bonus amis +5 %/ami, max 15 %.
- [P] Nuit = trajets 2× plus rapides (respecte « une orbe par voyage »).
- [P] Multiplicateurs de vente, Rebirth et amis appliqués à la VENTE (une amélioration achetée profite immédiatement aux orbes déjà stockées).
- [P] Hors ligne : 60 % d'efficacité, plafond 12 h, lézards nécessaires pour convertir en argent.
- [P] Roll gratuit cadencé (12 s par emplacement) pour éviter le tirage infini.
- [P] Vitesse du joueur : mode « Hybrid » (améliorations permanentes + bonus des dragons) — test A/B prévu.

- ~~[P] Phase 6 : Rebirth `15 000 × 12^r`~~ : remplacé au CQ phase 6 (mur exponentiel après R9, voir ECONOMY.md).
- [V] CQ phase 6 (2026-12-10) : emplacements nécessaires au Rebirth `5 + 2 r` **plafonnés à 21** (testé r = 8 → 1000).
- ~~[P] CQ phase 6 : plancher ×1,25~~ → remplacé le 2026-12-10 par le choix de l'utilisateur ci-dessous.
- [P] CQ phase 7 (2026-12-11) : 1er Rebirth à **25 000 au lieu de 15 000** (nouvelle valeur reprise par l'utilisateur
  dans sa demande du 2026-12-11), 2e 175 000, 3e 979 k ; palier multiplié par `1,15 + 5,85 × 0,76^r` ; emplacements
  nécessaires `min(21, 6 + 2 r)`. But : supprimer la marche entre la 2e et la 3e (ECONOMY.md). Le plancher ×1,15 reste.
- [REMPLACÉ pour 15 000 / 150 000 / 8,85 / 0,72 par la ligne ci-dessus] CQ phase 6 (choix utilisateur, 2026-12-10, provisoire) : coût du Rebirth à croissance dégressive avec
  **plancher ×1,15** — palier r → r+1 multiplié par `1,15 + 8,85 × 0,72^r`. 1er Rebirth = **15 000** (inchangé),
  2e = 150 000 (le « 150 000 » de l'ancien tableau était le 2e Rebirth : erreur d'étiquette corrigée + test).
  10e Rebirth ≈ 20-23 h, biome 12 ≈ 44-55 h, 50e Rebirth ≈ 90-108 h en jeu actif, sans achat. Clés : `GameConfig.Rebirth`
  (ECONOMY.md, « Modifier l'économie »).
- [V] CQ phase 6 : améliorations individuelles des dragons conservées telles quelles ; vraies cartes de dragons
  (portrait/aperçu 3D, nom, rareté, taille, mutation, niveau, production, force, vitesse, boutons) ajoutées aux finitions.
- [V] CQ phase 6 : statistiques nommées sans ambiguïté — « pièces/orbe », « orbes/min », « pièces/min »,
  « aller-retour (s) » (« temps par orbe » depuis le 2026-12-23), « vitesse de vol », « puissance », multiplicateurs de vente détaillés.
- [?] Bonus de l'Index : non défini par le cahier des charges disponible → 0 % en jeu (GAME_DESIGN.md, « manquant »).
- [P] Phase 6 : améliorations individuelles des dragons (Niveau +12 %/niv., Vitesse de vol +5 %/niv.) conservées à la Renaissance.
- [V] 2026-12-10 : CQ V5 validé avec réserves ; liste de finitions conservée dans PROGRESS.md (ne bloque pas le développement).

## Mutations
- [V] 8 variantes. [P] Fusion déterministe même espèce + même mutation → mutation supérieure (résultat affiché avant confirmation).

## Technique
- [P] Les dragons/lézards sont animés côté client à partir de minuteries serveur (attributs), pas de réplication de CFrame.
- [P] Sauvegarde : verrou de session maison via UpdateAsync (pas de dépendance externe).
- [P] CQ phase 6 : une sauvegarde refusée parce qu'un autre serveur tient le verrou est désormais signalée comme
  ÉCHEC (avant : écriture bien refusée mais retour « réussi »). Testé en Studio (TESTS.md).
- [P] CQ phase 6 (2026-12-10) : verrou mort après **180 s** (3 sauvegardes automatiques manquées) au lieu de 600 s ;
  identifiant de serveur unique (`JobId`, ou `studio-<GUID>` en Studio où `JobId` est vide) ; un serveur qui découvre
  que son verrou a été repris **expulse** le joueur (« Ta progression a été ouverte sur un autre serveur ») au lieu de
  continuer en mémoire ; le chargement **attend** (jusqu'à 200 s) qu'un verrou récent se libère au lieu d'expulser
  tout de suite ; la sauvegarde de départ est retentée 3 fois.
- [V] CQ phase 6 : vrai DataStore testé UNIQUEMENT dans l'expérience privée séparée « EWAD - Test DataStore (prive) »
  (univers 10783922406) ; accès API Studio activé seulement là. Jeu principal (univers 10783330512) non modifié.
- [V] 2026-12-10 : structure exacte des 37 sections du brief + texte des §12, 13, 14, 31, 36, 37 reçus
  (`CAHIER_DES_CHARGES_ORIGINAL.md`). Les décisions des contrôles qualité plus récentes priment.
- [V] 2026-12-10 : cadeaux aux paliers 5 min, 15 min, 30 min, 45 min, 1 h 15, 2 h 30, 3 h de jeu **cumulées entre
  plusieurs sessions** ; récompenses modestes, sans obligation de jouer sans interruption (pas de conflit avec LIRE_AVANT).
- [V] 2026-12-10 : le gardien abandonne la poursuite **à l'entrée du village** ; le joueur rapporte ensuite l'œuf
  **jusqu'à sa base** pour l'incuber. Écart avec le jeu actuel (abandon à 160 studs du nid, œuf posé automatiquement
  en incubateur) → correction à faire avant la phase 9.
- [V] 2026-12-10 : **phase 6 validée** ; phase 7 autorisée après correction des écarts œufs/gardiens (faite, TESTS.md).
- [V] Phase 7 : poursuite jusqu'à l'entrée de la zone sécurisée du village ; œuf gardé en main au village ; dépôt
  VOLONTAIRE dans un incubateur libre de SA base ; aucune incubation automatique (ni à l'entrée, ni après éclosion).
- [P] Phase 7 : hors de son biome, la vitesse d'un gardien est plafonnée à 0,9 × vitesse du joueur sans œuf
  (`GameConfig.Guardian.OutsideBiomeSpeedFactor`) ; mort/déconnexion avec un œuf en sécurité → inventaire ; une seule
  invite par incubateur (poser / éclore).
- [V] Section 36 : montures et selles en phase 7 ; sauvegarde et sécurité fondamentales dès le prototype (fait).
- [V] Lézards quadrupèdes (4 morphologies, CQ V4/V5) et direction artistique v2 conservés.
- [P] Test de sauvegarde en Studio sans accès API : magasin mémoire au format JSON (comme DataStore) + graine
  `ServerStorage.StudioSaves` (Studio uniquement). Un vrai DataStore demande d'activer l'accès API (accord utilisateur).
- [P] Géométrie du prototype générée par script ; remplacée par les maillages Blender au même nom.

## Direction artistique v2 (2026-12-09, prioritaire)
- [V] Références vidéo v2 = niveau de qualité visé (REFERENCES/DIRECTION_ARTISTIQUE_V2.md). Mécaniques inchangées.
- [V] 9 familles anatomiques de dragons ; 3 dragons de référence validés avant le catalogue.
- [V] Révélation d'éclosion en 11 temps (réf. vidéo 2), effets par rareté, bouton Passer, version mobile.
- ~~[P] Production des maillages par génération IA~~ : abandonné après analyse des vidéos (2026-12-09) — le style visé
  (facettes + néons) se produit en Blender scripté, sans coût ni licence tierce.
- [P] Style v2 « facetté à néons » : corps sombre à facettes, veines/fissures lumineuses (maillage Neon séparé), éclats,
  plaques d'armure, yeux lumineux, crocs blancs. 3 dragons de référence : Braisillon (commun, quadrupède, feu),
  Orageante (légendaire, wyverne, orage), Astreon (cosmique, serpentin céleste). À valider avant tout le catalogue.
- [P] Éclosion : incubateur à runes (pas de cage ni de cadenas, différent de la vidéo 2) ; cinématique client,
  événement S->C `HatchReveal` purement visuel (le dragon est créé côté serveur avant l'envoi).
- [P] Profils graphiques Téléphone / Tablette / Console / PC (`GraphicsProfile.luau`), seuils à mesurer en Studio.
- Brindeflamme / lézard v1 : conservés comme prototypes de rig et d'animation, pas comme niveau final.

## Direction artistique (maquettes du 2026-12-09)
- [V] Les maquettes de `REFERENCES/maquettes/` fixent la direction artistique ; le cahier des charges reste prioritaire.
- [V] (demande explicite du 2026-12-09, CONTRÔLE QUALITÉ) Le vortex ÉVOLUE VISUELLEMENT À CHAQUE REBIRTH : couleur,
  apparence, particules, effets. 12 stades nommés (`Shared/Config/VortexStages.luau`, testés dans `tests/vortex.spec.luau`) :
  Améthyste, Azur, Solaire, Émeraude, Écarlate, Glacier, Abysses, Aurore, Tempête, Céleste, Néant, Cosmique (arc-en-ciel) ;
  au-delà : intensification continue. Rendu : tornade magique animée (filaments en spirale, voile, nuage, étincelles,
  éclairs, orbiteurs, couronne) à 40–86 studs de haut, au-dessus de la caméra. Les anneaux superposés sont supprimés.
  ~~[P] couleur d'identité par base~~ : rejeté par l'utilisateur.
- [P] Argent affiché deux fois (pilule en haut comme la maquette, statistiques en bas comme le §27).
- [P] Village : pas de bâtiments-menus (Boutique, Laboratoire…) ; les menus s'ouvrent par le HUD et les panneaux de la base.
- [P] Classements limités aux performances de jeu (pas « Robux dépensés » ni « Temps joué »).

## Phase 7 (2026-12-10)
- [P] Mutation = matière propre qui remplace la texture ; vitesse ×1 → ×1,40 et puissance +0 → +50.
- [P] Fusion déterministe : même espèce + même mutation → mutation supérieure ; confirmation renforcée dès Légendaire
  ou Diamant ; cadenas par dragon.
- [P] Monture au sol avec plané, jamais de vol libre ; bonus avec œuf réduit à 20 % après simulation.
- [P] Un dragon = un seul rôle (producteur, compagnon, monture) ; une espèce ne compte qu'une fois en compagnon.
- [P] Un modèle par espèce (dragons et lézards) : jamais une simple recoloration. Les animations sont partagées par
  famille ou morphologie (même squelette), avec un tempérament différent par morphologie de lézard.
- [P] Le modèle d'un lézard ne change ni son prix, ni sa capacité, ni ses chances ; le Roll reste gratuit.
- [P, 2026-12-11] Rebirth : 25 000, ×7 dégressif (0,76), plancher ×1,15 conservé, 6 + 2 r emplacements (ECONOMY.md).
- [P, 2026-12-11] Fusion à une station physique par base ; cinématique dans le monde, caméra du propriétaire seulement.
- [P, 2026-12-11] Créatures hors de l'image animées 4 fois par seconde au lieu de chaque image (`Controllers/Champ`).

## Phase 8 (2026-12-11)
- [V] Direction « Grand Ciel » validée par l'utilisateur ; intégration des 17 interfaces et 16 étapes dans la place privée.
- [P] Lézard de départ (Lézardeau) et premier dragon à poser soi-même ; tutoriel passé = reprise possible à la même étape.
- [V] Phase 7 validée avec réserves ; phase 8 autorisée ; phase 9 interdite avant validation.
- [V] Tripo facultatif, Blender principal ; aucune génération sans solde vérifié, aucun modèle aux droits incertains vendu.
- [V] Maquettes d'abord, direction graphique validée par l'utilisateur, puis intégration.
- [V] Portraits des 93 dragons et 60 lézards : validés provisoirement. Interfaces : vraie évolution, sans panneaux violets.
- [P] Direction « Grand Ciel » (UI_DESIGN.md ; « Écailles & Or » abandonnée), cartes de collection et 16 étapes du tutoriel : à valider.
- [P] Fusion : −25 à −33 % sur la production cumulée, compensés par une place libérée ; affiché, non rééquilibré.

- [P→V provisoire] Lézardeau gratuit au démarrage : validé provisoirement par l'utilisateur.
- [P] Ordre du tutoriel : vol d'œuf avant les économies (13 min 33 s → 6 min 28 s mesurés) ; premier œuf plafonné à 30 s.

## Validation de la phase 8 et extension majeure (2026-12-11, nuit)
- [V] Phase 8 validée avec réserves techniques : 17 interfaces, 153 cartes de créatures, direction artistique « Grand Ciel »,
  panneaux clairs, une couleur par menu, nouvelles cinématiques, NOUVEL ORDRE des 16 étapes du tutoriel, Lézardeau gratuit
  au démarrage, première incubation limitée à 30 s (`GameConfig.Eggs.TutorialIncubationSeconds`).
- [V] Ne pas recommencer les interfaces validées ; les nouvelles fonctions s'ajoutent dans la même charte.
- [V] Ordre de travail imposé (section 18) : corrections phase 8 → décisions → maquettes carte + Admin Panel → architecture
  admin sécurisée → spawn et outils de test → finalisation de la carte (phase 9) → vitesse et lézards explorateurs → saisons
  et Noël → Chute Céleste et événements → studio de tournage et 1re publicité → boutique (phase 10, seulement après
  validation de la phase 9). Plan détaillé : PLAN_DEVELOPPEMENT.md. Maquettes présentées avant chaque intégration majeure.
- [V] Admin Panel : permissions vérifiées CÔTÉ SERVEUR par UserId (Propriétaire, Administrateur, Modérateur, Organisateur
  d'événements, Créateur de contenu) ; jamais d'exécution de code arbitraire en production ; actions sensibles journalisées,
  confirmées, réversibles ; refus testé pour un joueur non autorisé. Détail : ADMIN_*.md.
- [V] Mode propriétaire (vol, caméra libre, argent de test, inventaire complet…) : environnements de test seulement ;
  ne contamine jamais l'économie publique ni les classements. Récompenses de test (temporaires) ≠ récompenses persistantes.
- [V] Sanctions : toujours un motif ; historique ; annulation possible. Aucune donnée personnelle inutile collectée.
- [V] Économie réglable depuis l'Admin Panel : configurations versionnées, testées, réversibles (GameConfig reste la valeur par défaut).
- [V] Événements gratuits, objectifs raisonnables, récompenses récupérables sans rester connecté longtemps.
- [V] Thèmes saisonniers modulaires ; d'abord Normal et Noël. Un thème ne change ni progression, ni collisions essentielles,
  ni chemins, ni mécaniques. Noël activable/désactivable depuis l'Admin Panel ; réglage pour réduire les effets.
- [V] RÈGLE ABSOLUE DES VORTEX : ils représentent uniquement le stade de Rebirth ; même stade = même vortex ; jamais vendus
  ni personnalisables avec des Robux ; une variante saisonnière globale garde les stades reconnaissables.
- [V] Chute Céleste : récompenses équilibrées (surtout Rare ou Épique) ; récompense récupérable plus tard si le joueur part ;
  jamais déclenchée par une tentative de déconnexion.
- [V] Vitesse : analyser TOUTES les formules avant de changer quoi que ce soit ; un joueur gratuit doit atteindre les 12 biomes ;
  les gardiens gardent leur intérêt ; simulations présentées AVANT de fixer les valeurs (SPEED_SYSTEM.md).
- [V] Lézards : deux rôles exclusifs (Récolteur / Explorateur), améliorations individuelles payées en pièces (LIZARD_PROGRESSION.md).
- [V] Dragon d'entraînement : plusieurs maquettes et comparaison avec les lézards explorateurs AVANT intégration définitive.
- [V] Boutique : contenus identifiés et prix affichés, achats facultatifs, alternatives gratuites pour l'essentiel, pas de
  fausses promotions, pas d'offres sur échec ou départ, aucun prix définitif avant validation, vortex jamais vendus,
  mécanismes officiels Roblox (SHOP_DESIGN.md). Le bouton « ×2 Force » de la capture inspire seulement la fonction.
- [V] Compte TikTok officiel : @escapewithadragon. Aucune vidéo publiée sans validation ; mention « en développement ».
- [V] Corrections de fin de phase 8 faites le 2026-12-11 (CHANGELOG) ; tests sur vrais appareils, manette et multijoueur : restent ouverts (PROGRESS.md).
## Marketing (2026-12-11)
- [V] Vidéos 1080 × 1920, FR et EN, captures authentiques ; production après validation des interfaces de la phase 8.
- [V] Mention « en développement » obligatoire avant la sortie ; aucune publication sans autorisation de l'utilisateur.
- [P] Sous-titres un mot à la fois en Fredoka One, 205 mots/min, −14 LUFS ; première série : poursuites, éclosions, concept.
- [V] Aucun clonage de voix sans autorisation ; aucune dépense ; plusieurs accroches par scénario.
- [V] Première publicité : vraies nouvelles interfaces du jeu et mention « en développement ».
- [P] Voix maison synthétique (VoxCPM2, Apache-2.0), même timbre en FR et EN : à valider à l'écoute. Musique originale synthétisée.

## Contrôle qualité des maquettes de la phase 9 (V2) — 2026-12-12
- [V] Structure générale de la carte (village, 4 bases, 12 biomes consécutifs physiquement reliés) et direction sombre et
  futuriste de l'Ultimate Admin Panel validées. Qualité graphique jugée insuffisante : refonte V2 avant toute intégration.
- [V] Admin téléphone : vraie interface mobile (grands boutons, navigation au pouce, catégories, recherche, favoris,
  aperçus 3D, confirmations) ; mêmes fonctions et mêmes contrôles de sécurité que sur PC.
- [V] Admin PC : lisibilité, icônes, graphiques, animations, espacements, aperçus 3D, raccourcis personnalisables ;
  17 modules + fonctions supplémentaires conservés ; données fictives remplacées par les vraies données à l'intégration.
- [V] Carte : vrais éléments 3D détaillés (reliefs, falaises, bâtiments, ponts, cascades, rivières, ruines, îles), pas de
  simple dispersion aléatoire ; une structure emblématique par biome ; derniers biomes particulièrement impressionnants ;
  chemin clair pour les poursuites et le transport des œufs.
- [V] Transitions progressives (sol, végétation, relief, éclairage, couleurs, particules, son), pas de portes identiques ;
  aucune téléportation obligatoire.
- [V] Village : bâtiments médiévaux fantastiques, tours, ponts, cascades, entrée monumentale vers les zones sauvages.
- [V] Bases : vraie architecture (entrée à la couleur de la base, sol, perchoirs, incubateurs, Roll, fusion, entonnoir,
  vortex, réceptacle, stand, circulation des lézards) ; mêmes capacités pour les 4 bases (21 emplacements).
- [V] 12 stades visuels de Rebirth (un par stade de vortex) ; les derniers ressemblent à des royaumes magiques.
  Règle absolue inchangée : vortex identique par stade, jamais vendu ni personnalisable en Robux.
- [V] Cascades réintégrées (la suppression n'est pas validée).
- [V] 12 gardiens exclusifs, différents des dragons ordinaires ; concepts présentés avant production ; règles de
  poursuite déjà validées conservées.
- [V] Nids propres à chaque biome ; repaires fantastiques ; aucun décor ne doit bloquer les poursuites.
- [V] Station d'entraînement : le joueur monte un dragon qui vole sur place (pas de piste ovale) ; plusieurs concepts
  avant intégration ; objectifs courts ; arrêt et reprise libres.
- [V] Lézards explorateurs : amélioration individuelle avec l'argent du jeu, emplacements supplémentaires déblocables ;
  un joueur gratuit doit atteindre les 12 biomes.
- [V] Chute Céleste : vraie cinématique, configurable depuis l'Admin Panel, récompense récupérable plus tard.
- [V] Noël : refonte festive complète (village, bases, 12 biomes avec identité conservée, créatures, effets),
  activable depuis l'Admin Panel ; mêmes chemins, géométrie et collisions essentielles.
- [V] Optimisation pensée dès la conception (LOD, streaming, profils graphiques ; 84 dragons, 40 lézards, 4 joueurs).
- [V] Livrables : images individuelles en bonne résolution + comparaisons avant/après. Aucun fichier source du jeu modifié.
- [P] Propositions V2 à valider (PROVISOIRES, issues de `tools/simulation_vitesse_v2.py`) : bonus d'un explorateur
  1 % + 0,27 %/rang de rareté + 0,15 %/niveau (niveau 20 max), cumul plafonné à 12 %, réduit de moitié avec un œuf ;
  2 emplacements (3e à 250 K pièces) ; entraînement +0,25 stud/s par palier, plafond +3 studs/s ; profils graphiques
  PC 40 / console 30 / tablette 20 / téléphone 12 créatures animées (OPTIMIZATION.md).
- [P] 2026-12-12 : validées PROVISOIREMENT par l'utilisateur, à vérifier en conditions réelles : poids des œufs
  +8 % par biome, vitesse des gardiens +1,8 stud/s par biome.
- [P] Admin téléphone : confirmation des actions sensibles par appui long de 2 s (au lieu d'un texte à taper sur PC),
  toujours journalisée et vérifiée côté serveur.
- [P] 2026-12-12, CQ gardiens V3 (à valider, rien n'est fixé) :
  - **Un seul gardien physique par biome** (`GameConfig.Guardian.Reinforcements = false`) : il poursuit un voleur à la fois
    (`GuardianChase.pickSingle` : garde sa cible tant qu'elle est poursuivable, sinon la plus proche). Remplace la copie
    par voleur du CQ phase 7, conservée derrière `Reinforcements = true` pour revenir en arrière.
  - Taille visuelle des gardiens `VisualScale = 1.3` (essais 1 / 1,15 / 1,3 via l'attribut Workspace « EchelleGardiens ») ;
    (le « constat » du 2026-12-12 soir était faux : le modèle restait en cache ; l'agrandissement est uniforme) ;
    le museau est aligné sur l'avant de la zone de capture, qui ne change pas.
  - Simulation « +8 % de poids / +1,8 stud/s par biome » : défavorable aux profils gratuits débutant et occasionnel
    (voir `REFERENCES/maquettes_phase9/v3_simulations/resultats_poursuites.md`). La configuration garde +1,6 stud/s.
  - Nom du gardien 12 : le document de CQ dit « Omega Draconis », le catalogue « Primordrake / Gardien Primordial ».
    Non renommé, en attente de décision.

## [P] 2026-12-12 (nuit) — Validation PROVISOIRE des gardiens V5.1 (direction graphique)
- Gardiens V5.1 validés provisoirement ; validation définitive dans leurs vrais biomes (animations, sons, effets actifs).
- G6 et G8 : écailles refaites (V5.2) ; V5.1 conservés (`ArchivesGardiens.V5.1`, `blender/exports/gardiens5_v51/`).
- Gardien 12 : NE PAS renommer (« Omega Draconis » dans les consignes, « Primordrake » dans le catalogue) sans accord.
- Taille (PROPOSITION, `GameConfig.Guardian.VisualScaleByBiome`) : échelle visuelle UNIFORME 1,3 (biome 1) → 1,9 (biome 12),
  séparée de la zone de capture du serveur (inchangée : aucune hausse de difficulté). Mesures : 0 contact avec le décor au
  repos et en poursuite, pattes au sol. Au repos, le gardien avance vers le chemin si sa queue toucherait une paroi (visuel).
- Équilibrage : rien n'est appliqué ; 7 propositions simulées (`tools/equilibrage_complet.py`). Constat principal : la force
  annule entièrement le poids (force ≥ 2 × poids), donc les gros œufs ne demandent pas plus de progression en fin de jeu.
  Propositions F et G : « charge incompressible » (ralentissement minimal par taille d'œuf). À choisir par l'utilisateur.
- Optimisation : vortex par niveaux de détail (anneaux de volume), lumières et particules du décor éteintes au loin
  (`DecorLod`, distances PROVISOIRES par appareil).

## 2026-12-13 — Décor devant les nids et les gardiens (PROVISOIRE)
Les grands décors Monde9 posés devant un nid ou la place du gardien ne sont plus posés (règle `hidesSpot`) : la lisibilité du gameplay prime sur la fidélité exacte à la maquette. À confirmer à l'image.

## 2026-12-13 — Tutoriel : œuf perdu (CQ V10 final, PROVISOIRE)
- Un joueur sans aucun œuf (inventaire, incubation, éclos) à l'étape « pose l'œuf » revient à « vole un œuf » ;
  un ancien œuf mis à l'abri ne valide pas l'étape « mets-le à l'abri » tant que l'œuf porté est exposé.
- Œuf porté perdu à la déconnexion dans la zone sauvage : règle du jeu inchangée (l'œuf retourne au nid).

## [P] 2026-12-15 — Maquettes V2 « Royaume draconique » (CQ graphique phase 2) — EN ATTENTE DE VALIDATION
- Direction hybride demandée : pierre sculptée et or (Forge royale), parchemin et cuir (Grimoire), cristaux et magie
  (Cristal draconique). Maquettes : `CAPTURES/phase2_preparation/maquettes_v2/` (13 images, `PRESENTATION_V2.md`).
- Une personnalité par menu : Antre des dragons (inventaire), Marché royal (boutique), La forge (améliorations),
  Autel des stades (Rebirth). 12 cadres de rareté à cimier propre ; mutations appliquées au portrait.
- Emblèmes des stades : couleurs réelles des vortex + glyphe du biome exigé selon la règle SIMULÉE (Renaissance n →
  biome n+1, 12e = 1re étoile de maîtrise). Règle non intégrée au jeu.
- Structures physiques : concepts 2D seulement ; elles entourent les panneaux existants (règle « pas de bâtiment pour
  les menus » conservée). « Entraînement des dragons » : aucune mécanique existante, fonction à décider.
- Aucun prix fixé, aucune intégration, rien de publié.

## [P] 2026-12-15 — Intégration phase 2 : choix techniques (à valider avec les tests Studio)
- Thème appliqué écran par écran (`GameConfig.UI.EcransRoyaume`) pour tester HUD, Antre et Forge avant de généraliser ;
  l'ancien style reste disponible par un seul réglage (retour arrière sans perte).
- « Équiper les meilleurs » ne déplace jamais un favori déjà posé, ni la monture, ni le compagnon ; ne supprime rien.
- Économie : configuration C retenue (consigne). Mesures séparées : temps sans Renaissance et temps sans progrès
  SIGNIFICATIF (Renaissance, nouveau biome volé, nouvelle entrée d'Index, collection complète ; les achats ne comptent
  pas). Étoiles de maîtrise : proposition « activités variées » simulée (P2_K), non intégrée, aucun prix fixé.

- 2026-12-18 : dragon de départ v2 conservé en jeu (testé sur profil vierge) ; défauts à corriger : ailes devant la caméra
  près du perchoir, bulle de conseil trop large sur téléphone (masque Rebirth), œuf de la révélation d'une autre couleur
  que l'œuf volé (à vérifier). Corrigés le jour même (v271), voir CHANGELOG. Tests MCP : se déplacer par PathfindingService (character_navigation a bloqué 16 min).

- 2026-12-18 : phase de finalisation (consigne du propriétaire) : finir l'existant par priorité (FINALISATION.md), aucune
  nouvelle fonctionnalité. Pupitres limités aux 7 améliorations existantes, groupés autour de la forge (aucune place
  libre pour une rangée). Cinématique de Renaissance sans bonus de stade (décisions 2-3 toujours en attente). PROVISOIRE.
- 2026-12-18 : finalisation accélérée V1 (consigne du propriétaire) : enchaîner les chantiers sans validation
  intermédiaire ; bonus économiques des stades de Renaissance conservés tels quels ; arène limitée au duel 1 contre 1.
- 2026-12-18 : version candidate V1 = tag `v1-candidate` + place privée v288 ; intégration dans la place principale et publication réservées à l'accord du propriétaire.
- 2026-12-18 : pendant un duel d'arène, toutes les interfaces du jeu sont masquées (lisibilité, surtout au téléphone).
- 2026-12-18 : icônes V4 = famille V3 complétée (pas de refonte de style) ; chaque fonction a sa propre icône ; Argent V3 validée conservée ; sauvegarde V3 = tag `icones-v3-sauvegarde`.
- 2026-12-18 : icônes V4 conservées comme base PROVISOIRE (examinées par ChatGPT) ; aucune nouvelle refonte ; les icônes principales seront remplacées une à une par les créations premium validées avec ChatGPT.
- 2026-12-18 : l'inactivité du PC n'autorise JAMAIS à prendre l'écran ; Studio n'est affiché que sur annonce explicite du propriétaire.
- 2026-12-18 : version candidate définitive = tag `v1-candidate-def` + place privée v292 ; l'intégration doit copier `ReplicatedStorage/Assets` et `ServerStorage/Monde9Meshes` (absents du dépôt), jamais les archives et essais.
- 2026-12-18 : toute RemoteFunction passe par `Guard.func` (même règle que Guard.on).
- 2026-12-18 : essais joueurs sur la place privée en mode Essai (testeurs anticipés Roblox), jamais en public sans accord. V294 = point de restauration ; V296 = version d'essai.
- 2026-12-18 : bases réduites d'un bloc (EchelleBase 0,8, PROVISOIRE) plutôt que redessinées : géométrie cohérente, aucune pièce oubliée ; dragons et joueurs gardent leur taille.
- 2026-12-18 : panneaux d'amélioration devant l'entrée (miroir de la station de Force) : la cour reste aux lézards, aux vols et à l'accueil.
- 2026-12-18 : entraînements de Force et de vitesse automatiques et gratuits ; Force 1 rép./s (au lieu de 0,8 s au clic), vitesse 30 × 1,25^palier s.

## [P] 2026-12-18 — Piste draconique : un seul entraînement (demande du propriétaire)
Un niveau de piste = +1 Force et +0,1 stud/s (plafond +3 au niveau 30) ; temps 6 + 1,2 × P^1,7 s ; migration :
niveau = Force acquise, ancienne vitesse en plancher. La piste remplace la station de Force devant chaque base
(à gauche de l'entrée). Les 7 panneaux d'amélioration sont gardés tels quels (le message parle de « deux grands
panneaux » : à confirmer). Valeurs PROVISOIRES. Détail : PISTE_DRACONIQUE.md.

## [V] 2026-12-19 — V315 : sculptures Blender pour la porte, les statues et l'arène
Retours ChatGPT sur la V314 appliqués sans changer la disposition ni les biomes. Les sculptures sont des modèles FBX
(TeteDragon, Griffe) dans Assets.Decor, avec repli en primitives. Orbes du collecteur animés côté client seulement.

## [P] 2026-12-19 — V318 : vortex extérieur, panneaux muraux, vitesse entraînée seulement
- Vortex derrière chaque base, hors du rempart du fond ; les dragons y prennent leurs orbes (narration visuelle).
  L'économie ne change pas : production au même rythme, seul le trajet dessiné change.
- Panneaux d'amélioration muraux (rempart avant, x = ±20) ; aucun pied.
- Vitesse du joueur : plus d'achat. Piste : +0,5 stud/s par niveau, plafond +16 (niveau 32), plein effet avec un œuf.
  Valeurs choisies par simulation (médiane biome 8 à 30 h, biome 12 en 36,9 h). PROVISOIRE.
- Anciens achats : gardés comme plancher (max(achats, piste)), sans cumul : aucune perte. Pas de remboursement en
  argent pour l'instant (décision du propriétaire attendue).

## [V] 2026-12-19 — V319 : tornades derrière les bases (définitif), aucun remboursement de vitesse
- Tornades derrière les bases : validées par le propriétaire et ChatGPT, définitives.
- Anciens bonus de vitesse : conservés comme plancher, sans remboursement supplémentaire (décision du propriétaire).
- Tornade : orbes internes 6 + 2 par Renaissance (au plus 34), traînées et lumière croissantes. PROVISOIRE (à juger).
- Panneaux : avant-corps crénelé du rempart de part et d'autre de la porte.
