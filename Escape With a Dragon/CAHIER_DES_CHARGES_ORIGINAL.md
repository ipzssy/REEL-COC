# CAHIER_DES_CHARGES_ORIGINAL.md — Escape With a Dragon

Brief maître du 2026-12-09, **37 sections**. Structure exacte et texte des sections 12, 13, 14, 31, 36 et 37
retransmis par l'utilisateur le 2026-12-10 (retrouvés avec ChatGPT) : **copiés mot pour mot**.
Pour les 31 autres sections, le texte intégral n'a pas été retransmis : leur contenu connu est indiqué avec sa source
(synthèse d'origine, LIRE_AVANT.txt, contrôles qualité). Les décisions plus récentes des contrôles qualité
(DECISIONS.md) priment sur ce document quand elles le modifient.

## Structure exacte (à conserver)

1. Connexion et environnement de travail.
2. Mémoire permanente du projet.
3. Jeux de référence.
4. Direction artistique.
5. Carte générale.
6. Cycle jour et nuit.
7. Bases personnelles.
8. Production des orbes.
9. Récolte manuelle.
10. Lézards travailleurs.
11. Système de Roll.
12. Catalogue des dragons.
13. Mutations.
14. Œufs et tailles.
15. Incubation.
16. Exploration et poursuites.
17. Montures et compagnons.
18. Panneau d’améliorations.
19. Rebirth.
20. Progression hors connexion.
21. Index.
22. Classements.
23. Bonus d’amis.
24. Récompenses et cadeaux.
25. Passe de saison.
26. Boutique et monétisation.
27. Interfaces.
28. Menus.
29. Paramètres.
30. Tutoriel de départ.
31. Écran de retour et de départ.
32. Modélisation Blender.
33. Animations.
34. Compatibilité et optimisation.
35. Architecture et sécurité.
36. Organisation du développement.
37. Exigences de validation.

---

## Contenu des 37 sections

### SECTION 1 — CONNEXION ET ENVIRONNEMENT DE TRAVAIL

*Texte intégral non retransmis.* Contenu connu : Rojo, Lune, StyLua, luau-lsp, MCP Roblox Studio, MCP Blender (PROGRESS.md, phase 1).

### SECTION 2 — MÉMOIRE PERMANENTE DU PROJET

*Texte intégral non retransmis.* Contenu connu : Fichiers de mémoire du projet : CLAUDE.md, PROGRESS.md, DECISIONS.md, GAME_DESIGN.md, documents de domaine.

### SECTION 3 — JEUX DE RÉFÉRENCE

*Texte intégral non retransmis.* Contenu connu : Les jeux cités inspirent les mécaniques ; contenus originaux uniquement (CLAUDE.md).

### SECTION 4 — DIRECTION ARTISTIQUE

*Texte intégral non retransmis.* Contenu connu : Remplacée/précisée par la direction artistique v2 (REFERENCES/DIRECTION_ARTISTIQUE_V2.md) et les maquettes.

### SECTION 5 — CARTE GÉNÉRALE

*Texte intégral non retransmis.* Contenu connu : Village central, 4 bases, 12 biomes physiques consécutifs sans portails indépendants (WORLD_DESIGN.md, LIRE_AVANT).

### SECTION 6 — CYCLE JOUR ET NUIT

*Texte intégral non retransmis.* Contenu connu : Jour 5 min / nuit 1 min ; nuit : production ×2, incubation accélérée.

### SECTION 7 — BASES PERSONNELLES

*Texte intégral non retransmis.* Contenu connu : 4 bases, 21 emplacements, vortex, entonnoir, collecte, chemin des lézards, vente, incubateurs, Roll, panneau (BASE_DESIGN.md).

### SECTION 8 — PRODUCTION DES ORBES

*Texte intégral non retransmis.* Contenu connu : 1 orbe par voyage perchoir → vortex → entonnoir ; valeur selon rareté, mutation, taille, puissance (ECONOMY.md).

### SECTION 9 — RÉCOLTE MANUELLE

*Texte intégral non retransmis.* Contenu connu : Sac à dos de 15 orbes.

### SECTION 10 — LÉZARDS TRAVAILLEURS

*Texte intégral non retransmis.* Contenu connu : 60 lézards transporteurs, nombre actif et vitesse améliorables.

### SECTION 11 — SYSTÈME DE ROLL

*Texte intégral non retransmis.* Contenu connu : Roll gratuit, emplacements 1 → 5, Chance de Roll, probabilités affichées.

### SECTION 12 — CATALOGUE DES DRAGONS

Objectif : 93 espèces.

Répartition :

* Commun : 15.
* Peu commun : 12.
* Rare : 12.
* Épique : 10.
* Légendaire : 10.
* Mythique : 8.
* Divin : 6.
* Cosmique : 6.
* Céleste : 5.
* Transcendant : 4.
* Secret : 3.
* Primordial : 2.

Chaque dragon possède un nom unique, une rareté, un élément, une taille, un poids, une puissance, une vitesse, une force, une valeur de production, un niveau, une éventuelle mutation, une compatibilité avec les selles, un modèle 3D, des animations, des effets sonores et des effets visuels.

Crée de véritables différences de silhouette, de cornes, d’ailes, de queue, d’écailles et de comportement entre les espèces.

Ne fais pas simplement 93 changements de couleur du même modèle.

### SECTION 13 — MUTATIONS

Prévoir :

* Normal.
* Or.
* Diamant.
* Arc-en-ciel.
* Radioactif.
* Galactique.
* Spectral.
* Astral.

Les mutations modifient l’apparence, les effets et les statistiques.

Méthodes d’obtention :

* Éclosion naturelle.
* Fusion de deux dragons compatibles.
* Événement.
* Récompense.
* Objet de mutation.
* Achat d’un objet de mutation déterminé.

Les objets de mutation permettent d’appliquer directement la mutation indiquée.

Utilise des recettes de fusion clairement définies et affiche le résultat attendu avant confirmation.

Ajoute une confirmation pour éviter de perdre accidentellement un dragon important.

### SECTION 14 — ŒUFS ET TAILLES

Cinq tailles :

* Petit.
* Moyen.
* Demi-grand.
* Grand.
* Gros.

La taille est indépendante de la rareté.

Un œuf commun peut être gros et un œuf primordial peut être petit.

Les gros œufs sont moins fréquents.

Plus un œuf est gros, plus il est lourd, plus son transport est difficile, plus le dragon obtenu bénéficie d’un bonus de puissance et plus son incubation est longue.

Les œufs rares peuvent produire des effets spéciaux pendant leur transport : vibrations, lumière, particules et mouvements de la coquille.

### SECTION 15 — INCUBATION

*Texte intégral non retransmis.* Contenu connu : Durée selon rareté et taille ; continue hors connexion ; accélérée la nuit.

### SECTION 16 — EXPLORATION ET POURSUITES

*Texte intégral non retransmis.* Contenu connu : Gardien par biome. Réponse de l'utilisateur (2026-12-10) : le gardien abandonne la poursuite à l'entrée du village ; le joueur rapporte ensuite l'œuf jusqu'à sa base pour l'incuber.

### SECTION 17 — MONTURES ET COMPAGNONS

*Texte intégral non retransmis.* Contenu connu : Montures, selles et compagnons ; prévus en phase 7.

### SECTION 18 — PANNEAU D’AMÉLIORATIONS

*Texte intégral non retransmis.* Contenu connu : Vitesse des lézards, valeur des orbes, lézards actifs, force, vitesse du joueur, emplacements, chance et emplacements de Roll ; vitesse du joueur Player/Dragon/Hybrid à tester.

### SECTION 19 — REBIRTH

*Texte intégral non retransmis.* Contenu connu : Reset argent + emplacements, multiplicateur permanent, évolution visuelle, coûts croissants.

### SECTION 20 — PROGRESSION HORS CONNEXION

*Texte intégral non retransmis.* Contenu connu : Production et incubation hors connexion.

### SECTION 21 — INDEX

*Texte intégral non retransmis.* Contenu connu : Index de collection (dragons, lézards, tailles, mutations, œufs).

### SECTION 22 — CLASSEMENTS

*Texte intégral non retransmis.* Contenu connu : Classements de performance au centre, sans classement de dépenses (LIRE_AVANT).

### SECTION 23 — BONUS D’AMIS

*Texte intégral non retransmis.* Contenu connu : +5 % par ami présent, maximum +15 %.

### SECTION 24 — RÉCOMPENSES ET CADEAUX

*Texte intégral non retransmis.* Contenu connu : Réponse de l'utilisateur (2026-12-10) : paliers de 5 min, 15 min, 30 min, 45 min, 1 h 15, 2 h 30 et 3 h de jeu cumulées entre plusieurs sessions ; récompenses modestes, n'obligent pas à jouer sans interruption.

### SECTION 25 — PASSE DE SAISON

*Texte intégral non retransmis.* Contenu connu : Passe saisonnier.

### SECTION 26 — BOUTIQUE ET MONÉTISATION

*Texte intégral non retransmis.* Contenu connu : Boutique ; PolicyService + probabilités affichées pour les achats aléatoires ; aucun achat requis.

### SECTION 27 — INTERFACES

*Texte intégral non retransmis.* Contenu connu : HUD adapté aux appareils, une seule monnaie (UI_DESIGN.md, maquettes 03/04).

### SECTION 28 — MENUS

*Texte intégral non retransmis.* Contenu connu : Menus ouverts depuis le HUD, sans bâtiment (LIRE_AVANT).

### SECTION 29 — PARAMÈTRES

*Texte intégral non retransmis.* Contenu connu : Paramètres (volumes, etc.).

### SECTION 30 — TUTORIEL DE DÉPART

*Texte intégral non retransmis.* Contenu connu : Tutoriel de 16 étapes, sans achat requis.

### SECTION 31 — ÉCRAN DE RETOUR ET DE DÉPART

Lors du retour, montrer la production hors connexion et les incubations terminées.

Si les capacités officielles de Roblox le permettent, afficher un récapitulatif discret des activités en cours lorsque le joueur ouvre le menu pour quitter.

Ne bloque jamais la possibilité de quitter le jeu.

### SECTION 32 — MODÉLISATION BLENDER

*Texte intégral non retransmis.* Contenu connu : Blender scripté, modèles originaux (BLENDER_ASSETS.md).

### SECTION 33 — ANIMATIONS

*Texte intégral non retransmis.* Contenu connu : Animations des dragons et des lézards (ANIMATIONS.md).

### SECTION 34 — COMPATIBILITÉ ET OPTIMISATION

*Texte intégral non retransmis.* Contenu connu : PC, mobile, tablette, console (manette), StreamingEnabled (OPTIMIZATION.md).

### SECTION 35 — ARCHITECTURE ET SÉCURITÉ

*Texte intégral non retransmis.* Contenu connu : Serveur autoritaire, Guard.on, verrou de session, reçus idempotents (ARCHITECTURE.md).

### SECTION 36 — ORGANISATION DU DÉVELOPPEMENT

Phase 1 : vérification des connexions et environnement technique.

Phase 2 : création de la documentation et architecture.

Phase 3 : prototype fonctionnel d’une base complète.

Phase 4 : dragon producteur, vortex, orbe, entonnoir, sac à dos, lézard et vente.

Phase 5 : premier biome, récupération d’œuf, gardien, retour et incubation.

Phase 6 : progression, améliorations et Rebirth.

Phase 7 : catalogue de créatures, Roll, mutations et fusions. Les montures et selles sont également prévues dans cette phase selon nos décisions ultérieures.

Phase 8 : interfaces et tutoriel.

Phase 9 : construction des douze biomes et des quatre bases.

Phase 10 : classements, récompenses, passe de saison et boutique.

Phase 11 : sons, animations et effets définitifs.

Phase 12 : sauvegardes, sécurité et progression hors connexion.

Phase 13 : optimisation PC, mobile, tablette et console.

Phase 14 : tests complets et corrections.

Phase 15 : préparation de la version finale pour validation.

Les systèmes de sauvegarde et de sécurité fondamentaux doivent toutefois être prévus dès le prototype.

### SECTION 37 — EXIGENCES DE VALIDATION

Pour chaque phase :

* Vérifie que le code fonctionne.
* Lance les tests disponibles.
* Inspecte le résultat dans Roblox Studio.
* Compare visuellement avec les maquettes.
* Corrige les défauts constatés.
* Documente les modifications.
* Enregistre des captures de la progression.
* Mets à jour les fichiers de mémoire.

Ne marque jamais une fonctionnalité comme terminée si elle n’a pas été testée.

Ne remplace pas un élément important par un placeholder définitif.

Lorsque des valeurs ne sont pas encore validées, utilise une configuration modifiable et indique clairement qu’il s’agit de valeurs provisoires.

---

## Réponses de l'utilisateur du 2026-12-10 (copie exacte)

1. Les cadeaux sont prévus aux paliers de 5 min, 15 min, 30 min, 45 min, 1 h 15, 2 h 30 et 3 h de jeu cumulées entre plusieurs sessions. Les récompenses restent modestes et n’obligent pas à jouer sans interruption.
2. Le gardien abandonne la poursuite à l’entrée du village. Le joueur rapporte ensuite l’œuf jusqu’à sa base pour l’incuber.
3. Les six sections manquantes sont détaillées ci-dessus. Tu peux donc supprimer les hypothèses correspondantes.

---

## Comparaison avec le jeu, GAME_DESIGN.md et DECISIONS.md (2026-12-10)

Aucune décision validée n'est supprimée. Phase prévue = plan de la section 36.

### Écarts avec le jeu actuel (à corriger)
| § | Exigence | Jeu actuel | Phase prévue |
|---|---|---|---|
| 16 | Le gardien poursuit jusqu'à l'**entrée du village** | Abandonne à 160 studs de son nid (`GameConfig.Guardian.LeashRadius`) : avant le village pour les biomes éloignés | Correction de la phase 5 — **à faire avant la phase 9** (ou plus tôt si l'utilisateur le demande) |
| 16 | Le joueur rapporte l'œuf **jusqu'à sa base** pour l'incuber | L'œuf est « sécurisé » à l'entrée du village et posé **automatiquement** dans un incubateur | Même correction |

### Fonctionnalités manquantes et phase prévue
| § | Fonctionnalité | État | Phase |
|---|---|---|---|
| 12 | Modèle 3D, animations, sons et effets **propres à chaque espèce** (silhouettes, cornes, ailes, queue, écailles, comportement) | Données présentes (silhouette, poids, force, selles…) ; 3 dragons v2 modélisés ; les autres partagent des archétypes | 7 (catalogue), 11 (sons, effets) |
| 13 | Fusion de deux dragons compatibles, recettes, résultat affiché, confirmation anti-perte | Non codée ([P] fusion déterministe) | 7 |
| 13 | Objets de mutation (appliquent la mutation indiquée) | Non codés | 7 ; achat en 10 |
| 13 | Mutation par événement et par récompense | Non codées | 10 |
| 17 | Montures, selles, compagnons | Non codés | 7 |
| 21 | Bonus de l'Index | 0 % : valeur non définie (seule information encore manquante du brief) | 7 ou 10, à définir |
| 22 | Classements mondiaux, régionaux, entre amis | 4 panneaux top 5 du serveur | 10 |
| 24 | Récompenses des cadeaux (modestes) | Paliers codés et cumulés entre sessions ; récompenses à définir | 10 |
| 25 | Passe de saison | XP comptée seulement | 10 |
| 26 | Boutique, prix Robux, reçus d'achat | Non codés | 10 (reçus testés en 12) |
| 27-29 | Vraies cartes de dragons/lézards, menus définitifs, paramètres complets | Partiel | 8 |
| 30 | Tutoriel guidé 16 étapes | Étapes 8 → 11 | 8 |
| 31 | Récapitulatif discret à l'ouverture du menu Roblox (`GuiService.MenuOpened`), sans jamais bloquer la sortie | Non codé (le « Bon retour ! » du retour existe) | 8 |
| 5, 9 | 12 biomes et 4 bases définitifs, 9 biomes à terminer | Prototype | 9 |
| 32-33 | Modèles et animations définitifs | 3 dragons v2 + 3 lézards quadrupèdes importés | 7, 11 |
| 34 | Optimisation console/mobile, mesures | Mesures CQ V5 partielles | 13 |
| 35 | Message « chargement de ta progression… » pendant l'attente du verrou | Non codé | 12 |

### Exigences déjà respectées (testées)
§9 sac 15 · §11 Roll gratuit et probabilités · §12 répartition 15/12/12/10/10/8/6/6/5/4/3/2 et champs du catalogue ·
§13 les 8 mutations, effet sur l'apparence et la production · §14 5 tailles indépendantes de la rareté, gros œufs plus
rares, plus lourds (Force = poids porté), plus puissants, incubation plus longue, effets des œufs rares (lumière,
particules, vibration) · §15 incubation hors connexion · §19 Rebirth · §20 hors connexion · §23 bonus d'amis ·
§24 paliers cumulés · §31 écran de retour · §35-36 sauvegarde et sécurité dès le prototype, **vrai DataStore testé dans
une expérience privée séparée** (TESTS.md).

### Décisions plus récentes conservées (elles priment)
Direction artistique v2 (facettes + néons) ; lézards quadrupèdes (4 morphologies) ; coût du Rebirth dégressif avec
plancher ×1,15 et 1er Rebirth à 15 000 ; emplacements nécessaires `5 + 2 r` plafonnés à 21 ; améliorations
individuelles des dragons ; statistiques renommées ; montures et selles en phase 7 ; verrou de sauvegarde 180 s.
Voir DECISIONS.md.

---

## Textes d'origine conservés (copies exactes)


### A. Synthèse du brief (session cloud, 2026-12-09), copie exacte

````markdown
# GAME_DESIGN.md — Cahier des charges

Source : brief utilisateur du 2026-12-09 (37 sections). Ce document en est la synthèse opérationnelle ;
toute décision complémentaire est dans DECISIONS.md.

## Boucle principale
1. Les dragons producteurs volent perchoir → vortex → entonnoir : 1 orbe par voyage.
2. Les orbes descendent dans la collecte. Le joueur les ramasse (sac 15) ou les lézards les transportent.
3. Vente → argent → améliorations, emplacements, lézards (Roll gratuit), Rebirth.
4. De jour, exploration des biomes : voler un œuf, fuir les gardiens jusqu'au village, incuber, éclore.
5. Rebirth : reset argent + emplacements, multiplicateur permanent, évolution visuelle de la base.

## Contenu
| Élément | Quantité | Fichier |
|---|---|---|
| Dragons | 93 (15/12/12/10/10/8/6/6/5/4/3/2) | DRAGON_DATABASE.json |
| Lézards | 60 | LIZARD_DATABASE.json |
| Biomes | 12 | WORLD_DESIGN.md |
| Œufs | 12 de biome + 3 d'événement (Or, Diamant, Arc-en-ciel) | EGG_DATABASE.json |
| Tailles | 5 (Petit → Gros, indépendantes de la rareté) | EGG_DATABASE.json |
| Mutations | 8 | MUTATIONS.json |

## Systèmes (section du brief → document)
Bases §7 → BASE_DESIGN.md · Production §8-10 → ECONOMY.md · Roll §11 · Incubation §15 · Poursuites §16 ·
Montures §17 · Améliorations §18 · Rebirth §19 · Hors ligne §20 · Index §21 · Classements §22 · Amis §23 ·
Cadeaux §24 · Passe §25 · Boutique §26 → MONETIZATION.md · Interfaces §27-29 → UI_DESIGN.md ·
Tutoriel §30 · Modélisation §32 → BLENDER_ASSETS.md · Animations §33 → ANIMATIONS.md ·
Optimisation §34 → OPTIMIZATION.md · Architecture §35 → ARCHITECTURE.md.

## Contraintes
- Serveur autoritaire, aucun achat requis pour le tutoriel ou le gameplay principal.
- Achats aléatoires payants : vérifier PolicyService (`ArePaidRandomItemsRestricted`) et afficher les probabilités.
- PC, mobile, tablette, console (navigation manette).
- Ne jamais publier sans validation.

## Tutoriel (16 étapes du brief)
`profile.tutorialStep` existe et avance déjà aux étapes 8 → 11 (amélioration, Roll, achat de lézard).
Flèches, textes et étapes 1-7 / 12-16 : phase 8.
````

### B. `REFERENCES/maquettes/LIRE_AVANT.txt`, copie exacte

> Les images sont des références visuelles, pas des plans techniques définitifs. Priorité au cahier des charges : 12 biomes physiques consécutifs, sans portails indépendants ; 4 bases, 21 places de production par base, sac 15 orbes, roll gratuit. Index et autres menus sans bâtiment inutile. Classements de performance au centre, sans classement de dépenses ni récompenses de longues sessions. Ignorer les prix, statistiques et libellés contradictoires des images. Adapter le HUD aux appareils.

---

## Annexe — contrôles qualité de l'utilisateur, copies exactes
Ces messages font partie des exigences : ils précisent ou modifient le brief.

### Message du 2026-12-09 21:36 (UTC)

````text
Oui, tu peux continuer les tests, mais je ne valide pas encore l'étape graphique ni le passage à la phase 6.
ChatGPT a également analysé mon enregistrement du jeu dans Roblox Studio.
Maintenant que la connexion locale fonctionne, je veux que tu exploites réellement cette connexion pour terminer les tests et les importations.
PRIORITÉ 1 — IMPORTATION DES MODÈLES
Importe les véritables modèles Blender disponibles :

* Les trois dragons de référence.
* Leurs textures.
* Leurs animations.
* Leurs parties lumineuses.
* Les modèles de décor.
* Les nouvelles icônes.

Automatise au maximum les opérations.
Vérifie que les modèles importés remplacent réellement les formes provisoires.
PRIORITÉ 2 — TESTS FONCTIONNELS
Continue les tests C à F ainsi que les 14 points de TESTS.md.
Vérifie notamment :

* Le démarrage avec un nouveau joueur.
* Le premier dragon producteur.
* La récupération d'une orbe dans le vortex.
* Le dépôt dans l'entonnoir.
* La récolte manuelle.
* Les orbes visibles dans le sac à dos.
* La limite de 15 orbes.
* La vente et l'augmentation de l'argent.
* Le Roll gratuit.
* L'acquisition du premier lézard.
* La récolte automatique.
* La récupération d'un œuf sauvage.
* La poursuite par le gardien.
* Le retour à la base.
* L'incubation réelle.
* L'éclosion réelle.
* Les améliorations.
* Le Rebirth.
* Le cycle jour/nuit.

Teste le véritable parcours d'un nouveau joueur sans lui ajouter artificiellement des ressources, afin de vérifier qu'il peut progresser normalement.
PRIORITÉ 3 — CORRECTIONS DES ÉCLOSIONS
Corrige les cinq défauts que tu as identifiés.
Masque le HUD pendant la cinématique, améliore le cadrage du dragon, corrige l'éclairage, réduis le flash Cosmique et utilise les véritables modèles 3D.
Conserve le bouton Passer.
Vérifie également la restauration complète de la caméra et du HUD après chaque éclosion.
PRIORITÉ 4 — INTERFACE
Corrige les chevauchements avec les éléments natifs de Roblox.
Les probabilités très faibles ne doivent pas apparaître comme nulles lorsqu'elles ne le sont pas.
Remplace les emojis et les éléments provisoires par les véritables icônes.
Améliore les boutons, les contrastes, la lisibilité et la cohérence avec nos maquettes.
PRIORITÉ 5 — COMPATIBILITÉ
Teste réellement les profils PC, téléphone, tablette et console.
Vérifie que rien ne gêne les déplacements, la caméra, le joystick, le saut et les interactions.
Mesure les performances avec plusieurs dragons et lézards actifs, puis avec quatre bases complètes.
L'émulation mobile ne remplace pas un test sur un véritable téléphone : distingue bien les deux résultats.
PRIORITÉ 6 — QUALITÉ GRAPHIQUE
Les gardiens sont encore des blocs, les arbres trop simples, les plateformes trop lumineuses et les décors insuffisamment détaillés.
Termine les corrections graphiques prévues dans notre précédent contrôle qualité V3, sans oublier les nouveaux lézards quadrupèdes.
PRIORITÉ 7 — SYNCHRONISATION
Coordonne le travail de la session locale et de la session cloud.
Évite les modifications contradictoires ou les pertes de code.
Utilise le même dépôt Git et documente les changements réellement effectués.
Vérifie également les trois avertissements d'assets signalés dans la console.
Une fois ces opérations terminées, présente-moi les résultats, les captures, les tests réussis, les problèmes restants et le fichier du jeu actualisé.
Réponds exclusivement en français.
Attends ma validation avant de commencer la phase 6.
````

### Message du 2026-12-09 22:42 (UTC)

````text
CONTRÔLE QUALITÉ — VALIDATION FONCTIONNELLE PARTIELLE

Nous avons analysé ton rapport avec ChatGPT.

Les progrès fonctionnels sont encourageants. Nous validons provisoirement les mécaniques testées, mais pas encore la phase complète ni la qualité graphique.

PRIORITÉ 1 — DÉBLOQUER LES IMPORTATIONS

Guide-moi précisément, étape par étape, pour :

* Redémarrer Roblox Studio.
* Accorder les permissions MCP nécessaires.
* Autoriser le dossier Blender du projet.
* Reconnecter Rojo.
* Résoudre l’authentification GitHub.
* Synchroniser les sessions locale et cloud.

Vérifie chaque connexion après mon intervention.

PRIORITÉ 2 — IMPORTER LES VÉRITABLES MODÈLES

Je veux maintenant voir les véritables modèles dans Roblox Studio :

* Braisillon.
* Orageante.
* Astreon.
* Leurs textures.
* Leurs animations.
* Leurs effets lumineux.
* Les nouveaux lézards quadrupèdes.
* Les véritables décors.
* Les icônes originales.

Termine les modèles manquants avant leur importation.

Remplace réellement les formes provisoires.

PRIORITÉ 3 — QUALITÉ GRAPHIQUE

Reprends toutes les corrections de notre précédent contrôle qualité V3.

Améliore la base, les gardiens, les arbres, les sols, les incubateurs, les socles, le vortex, l’entonnoir et les interfaces.

Corrige particulièrement la surexposition des zones de collecte et de vente.

Le dragon doit être parfaitement visible pendant l’éclosion. Sur la dernière capture, il ressemble à une silhouette blanche lumineuse.

Réduis les flashs et corrige les matériaux Neon trop intenses.

Respecte les nouvelles vidéos de référence et nos maquettes.

PRIORITÉ 4 — TESTS RESTANTS

* Tester un véritable Rebirth, et pas seulement son panneau.
* Retester l’achat des améliorations.
* Retester l’ordre du panneau Roll.
* Vérifier les sauvegardes réelles.
* Vérifier les revenus hors connexion.
* Vérifier l’incubation hors connexion.
* Terminer les 14 points de TESTS.md.
* Vérifier la fermeture de la zone sauvage la nuit.
* Vérifier les multiplicateurs nocturnes.
* Vérifier la chaîne complète de production en mouvement.

PRIORITÉ 5 — PERFORMANCES

Les 60 Hz du serveur avec une seule base sont encourageants, mais ils ne prouvent pas que le jeu est fluide côté joueur.

Teste quatre bases complètes avec 84 dragons producteurs, les lézards, les compagnons et les gardiens.

Mesure :

* FPS client.
* Temps de rendu.
* Mémoire.
* Performances serveur.
* Quantité de modèles affichés.
* Coût des particules.
* Fluidité des déplacements.

Distingue les tests réalisés dans le simulateur des tests sur de véritables appareils.

PRIORITÉ 6 — DOCUMENTATION

Synchronise tout sur GitHub.

Enregistre les captures de tests, les modifications et les résultats dans les fichiers de suivi.

Vérifie que la version locale correspond exactement à la version du dépôt.

PROCHAINE VALIDATION

Je veux voir une véritable vidéo de gameplay dans Roblox Studio avec les modèles importés, les animations, les effets, les interfaces et la production complète.

Ne considère pas les formes provisoires comme définitives.

Ne commence pas encore la phase 6.

Réponds uniquement en français et accompagne-moi pour résoudre les blocages techniques.
````

### Message du 2026-12-10 08:15 (UTC)

````text
CONTRÔLE QUALITÉ — PRIORITÉS SUIVANTES

Nous avons analysé ton rapport et les nouveaux lézards avec ChatGPT.

L’importation des modèles et le fonctionnement de la production constituent une avancée importante.

Passe d’abord aux corrections graphiques et aux animations avant de produire les neuf autres familles de dragons.

1. Lézards

La morphologie à quatre pattes correspond mieux à ma référence, mais il faut encore améliorer considérablement leur apparence.

* Corps plus compact et arrondi.
* Tête plus grosse et attachante.
* Yeux mieux intégrés au visage.
* Regard plus expressif.
* Écailles plus larges et arrondies.
* Moins d’épines pour les espèces communes.
* Pattes plus naturelles.
* Queue plus expressive.
* Matériaux plus colorés.
* Meilleure finition générale.

Recompare précisément le résultat à mon image de référence des petits reptiles noirs et blancs.

Je veux également que les différentes espèces possèdent de véritables différences morphologiques, et pas uniquement des couleurs différentes.

2. Animations — priorité importante

Résous le problème des animations Blender qui ne sont pas conservées lors de l’importation.

Étudie les méthodes d’importation compatibles avec les rigs, les os et les animations Roblox.

Je veux de véritables animations :

* Battements d’ailes.
* Décollage.
* Atterrissage.
* Vol.
* Respiration.
* Marche.
* Course.
* Mouvements de tête.
* Mouvements de queue.
* Clignements des yeux.
* Récolte.
* Transport des orbes.
* Vente.

Le déplacement calculé par le code doit être accompagné d’animations naturelles.

3. Corrections graphiques

Corrige en priorité :

* La surexposition de la collecte et de la vente.
* Les matériaux Neon trop lumineux.
* L’éclairage du village.
* Les couleurs des décors.
* Les textures.
* Les ombres.
* Les effets du vortex.
* Les socles.
* Les incubateurs.
* L’orientation des panneaux.

Compare le véritable résultat dans Studio avec les maquettes et les vidéos de référence.

4. Éclosions

Teste maintenant les éclosions avec les véritables dragons importés.

Vérifie le cadrage, les animations, les effets élémentaires, les particules, la visibilité du dragon et la fiche finale.

Le résultat doit se rapprocher de mes vidéos de référence.

5. Interface

Importe les 19 icônes restantes.

Vérifie leur qualité et leur lisibilité dans le véritable HUD.

Respecte les dispositions prévues pour PC, téléphone, tablette et console.

6. Performances

Teste quatre bases complètes avec 84 dragons producteurs, les lézards, les vortex et les effets.

Mesure les performances côté client et serveur.

Prépare des modèles et effets simplifiés pour les appareils moins puissants.

7. Tests et documentation

Installe les outils de vérification manquants si nécessaire et autorisé.

Relance l’ensemble des tests.

Conserve la synchronisation GitHub.

Ne supprime aucune mécanique validée.

8. Prochaine validation

Présente-moi une vidéo réelle dans Roblox Studio montrant :

* La base complète.
* Les dragons animés.
* Les nouveaux lézards.
* Le vortex.
* La production complète.
* Une éclosion avec un véritable dragon.
* Les interfaces.
* Les performances.

Ne commence pas encore la production massive du catalogue ni la phase 6.

Nous devons d’abord valider un véritable standard de qualité graphique et d’animation.

Réponds exclusivement en français.
````

### Message du 2026-12-10 09:45 (UTC)

````text
CONTRÔLE QUALITÉ GLOBAL V4 — CORRECTIONS DANS ROBLOX STUDIO

Nous avons analysé tes derniers rapports et les deux nouvelles vidéos de gameplay avec ChatGPT.

Les avancées techniques sont approuvées provisoirement :

* Importation des modèles Blender.
* Intégration des animations.
* Production des dragons.
* Transport des orbes par les lézards.
* Fonctionnement général du jeu.
* Disposition linéaire des biomes.

Cependant, la qualité graphique générale n’est toujours pas validée.

Ne commence pas la phase 6.

1. Références permanentes

Relis obligatoirement :

* Les six maquettes initiales.
* Les vidéos de Shoot a Bug.
* Les nouvelles vidéos de dragons premium.
* Les vidéos d’éclosion.
* Les références des petits lézards quadrupèdes.
* Les derniers contrôles qualité.
* Le cahier des charges complet.

Compare chaque modification à ces références.

2. Éclairage et surexposition

Priorité absolue.

Les dernières vidéos montrent une zone de collecte jaune extrêmement lumineuse et une zone de vente verte fluorescente.

Corrige :

* Bloom.
* Intensité des matériaux Neon.
* Éclairage.
* Contrastes.
* Saturation.
* Particules.
* Luminosité des orbes.
* Surfaces lumineuses.

Les effets doivent mettre en valeur les objets, et non masquer leurs formes.

Ne transforme pas simplement toutes les surfaces en matériaux lumineux.

3. Récolte et vente

Supprime l’apparence provisoire des grandes plateformes jaunes et vertes.

Crée une véritable zone de collecte intégrée à la base :

* Réceptacle magique.
* Orbes visibles individuellement.
* Effets lumineux maîtrisés.
* Bordures décoratives.
* Indications d’interaction lisibles.

Crée une véritable zone de vente intégrée au stand.

Conserve le fonctionnement actuel.

Le dragon rapporte une seule orbe, la dépose dans l’entonnoir et le lézard vient la récupérer pour la vendre.

Le joueur peut également transporter jusqu’à 15 orbes dans son sac à dos.

4. Lézards

Conserve les quatre morphologies quadrupèdes.

Améliore :

* Leur taille en jeu.
* Leurs proportions.
* Leurs expressions.
* Leurs yeux.
* Leurs écailles.
* Leurs couleurs.
* Leurs textures.
* Leurs queues.
* Leurs animations.

Les lézards doivent être suffisamment visibles pour que les joueurs puissent reconnaître leur espèce.

Vérifie que leurs pattes touchent naturellement le sol et que leur déplacement ne ressemble pas à du glissement.

Vérifie également la position de l’orbe sur leur dos.

Ajoute des différences visuelles entre les espèces d’une même famille.

5. Dragons

Conserve les trois nouvelles références artistiques.

Améliore leur lisibilité en jeu et vérifie leur échelle par rapport au joueur.

Les joueurs doivent pouvoir apprécier leurs silhouettes, leurs ailes, leurs détails et leurs mutations.

Vérifie visuellement :

* Décollage.
* Vol.
* Battements d’ailes.
* Plané.
* Atterrissage.
* Repos.
* Transport d’orbe.
* Transitions.
* Mouvements des queues.

Évite les téléportations visuelles et les changements brusques de position.

Ne produis pas encore les neuf autres familles avant validation du standard actuel.

6. Vortex

Retravaille la tornade magique.

Je veux :

* Un véritable effet de volume.
* Des spirales fluides.
* Des couleurs cohérentes.
* Des particules.
* Des mouvements naturels.
* Une transition propre avec l’entonnoir.
* Une évolution visible à chaque Rebirth.

Vérifie le résultat en mouvement dans Roblox Studio.

7. Base personnelle

La base actuelle est trop vide et trop répétitive.

Conserve sa structure, mais améliore :

* Sols.
* Chemins.
* Socles.
* Clôtures.
* Lanternes.
* Cristaux.
* Végétation.
* Incubateurs.
* Stations Roll.
* Stand de vente.
* Panneau d’améliorations.
* Entonnoir.
* Décorations.

Respecte les 21 emplacements maximum.

Crée une évolution visuelle importante selon le Rebirth.

Ne surcharge pas les zones de circulation.

8. Village central

La place centrale doit se rapprocher de notre maquette validée.

Ajoute une véritable architecture fantastique, des chemins détaillés, des décorations, des arbres, des cristaux, une statue travaillée et des panneaux de classement lisibles.

Conserve les quatre bases par serveur.

Pas de bâtiments inutiles pour les menus.

9. Biomes et gardiens

Conserve les douze biomes physiquement successifs.

Le gardien représenté par un bloc rose doit rester uniquement un élément provisoire.

Prépare un premier véritable gardien dragon avec son modèle, ses animations et ses effets.

Chaque biome devra progressivement recevoir sa propre identité graphique.

Ne modifie pas les mécaniques de poursuite déjà fonctionnelles.

10. Interfaces

Importe les 19 icônes restantes.

Retravaille les boutons, menus, contours, dégradés, textes et animations d’interface.

Je veux une interface proche du niveau graphique de nos maquettes, pas une succession de rectangles violets.

Améliore particulièrement :

* Accueil.
* Sauvage.
* Roll des lézards.
* Améliorations.
* Inventaire.
* Statistiques.
* Sac à dos.
* Compteur jour/nuit.

Conserve le Roll gratuit.

Vérifie la lisibilité sur PC, téléphone, tablette et console.

11. Éclosions

Teste les cinématiques avec les véritables modèles de dragons importés.

Applique les corrections du contrôle qualité V3.

Les œufs, effets et révélations doivent correspondre à leur élément et leur rareté.

Le dragon doit être parfaitement visible.

Évite les flashs excessifs.

Conserve le bouton Passer et restaure correctement la caméra et le HUD.

12. Performances

Teste quatre bases complètes :

* 84 dragons producteurs.
* Lézards actifs.
* Vortex.
* Orbes.
* Compagnons.
* Animations.
* Effets spéciaux.

Mesure les performances côté client et serveur.

Prévois des niveaux de détail et des effets réduits pour mobile.

Ne considère pas les 60 Hz du serveur comme une preuve de fluidité graphique côté joueur.

13. Présentation finale

Je veux une véritable démonstration dans Roblox Studio montrant :

1. La base complète.
2. Les dragons en gros plan.
3. Leurs animations de production.
4. Le vortex.
5. Le dépôt des orbes.
6. Les lézards en gros plan.
7. Le transport des orbes.
8. La vente.
9. La récolte manuelle.
10. Les menus.
11. Une véritable éclosion.
12. Le village central.
13. Le premier gardien.
14. Les performances.

Effectue les corrections directement dans Roblox Studio et Blender lorsque tes connexions le permettent.

Conserve le travail existant et synchronise GitHub.

Mets à jour les fichiers de mémoire et de suivi.

Ne supprime aucune fonctionnalité précédemment validée.

Réponds exclusivement en français.

Attends notre validation avant de commencer la phase 6.
````

### Message du 2026-12-10 13:36 (UTC)

````text
Continue de le m'envoyer des vidéo pour mieux voir comme tu as fait la

CONTRÔLE QUALITÉ V5 — FINITIONS CIBLÉES

Nous avons analysé les trois vidéos de démonstration du contrôle qualité V4 avec ChatGPT.

Les améliorations sont nettement visibles. Nous approuvons provisoirement la nouvelle direction des dragons, des lézards, de la collecte, de la vente et du vortex.

Ne recommence pas ces systèmes depuis zéro.

Il faut maintenant améliorer les détails et terminer les éléments encore insuffisants.

1. Lézards

Conserve les quatre morphologies et leurs nouvelles couleurs.

Corrige :

* Les chevauchements entre les lézards.
* Les accumulations devant la vente.
* Les collisions visuelles.
* Les éventuels glissements.
* Les transitions entre la marche, la récolte et la vente.

Crée des positions d’attente individuelles et un système de circulation fluide.

Ajoute davantage de personnalité dans les animations : mouvements de tête, queue, respiration et clignements.

2. Dragons

Conserve la direction artistique actuelle.

Vérifie la lisibilité des dragons en plein jour et pendant la nuit.

Réduis les effets lumineux lorsqu’ils masquent les détails du modèle.

Continue à améliorer naturellement les transitions entre les animations.

3. Vortex

Le nouveau vortex est bien meilleur.

Conserve son fonctionnement et son volume.

Corrige le stade Céleste trop blanc.

Améliore légèrement la fluidité des spirales et la transparence des effets.

Chaque stade de Rebirth doit rester visuellement reconnaissable.

4. Base personnelle

Conserve la nouvelle organisation de la collecte et de la vente.

Ajoute davantage de différences entre les royaumes selon le Rebirth.

Travaille les matériaux, les motifs des sols, les socles, les incubateurs et les stations Roll.

Les bases doivent sembler évoluer réellement avec la progression du joueur.

Ne gêne jamais les déplacements.

5. Village central

La structure actuelle est approuvée provisoirement.

Améliore sa qualité artistique :

* Statue dorée plus détaillée.
* Socle mieux travaillé.
* Allées plus belles.
* Végétation variée.
* Massifs de fleurs.
* Cristaux.
* Lanternes.
* Architecture fantastique.
* Panneaux de classement plus élégants.

Conserve les quatre bases et l’entrée principale des zones sauvages.

Les classements actuels concernent les joueurs présents sur le serveur. Conserve dans le cahier des charges les futurs classements mondiaux, régionaux et entre amis.

6. Gardiens

Le premier véritable gardien constitue une bonne avancée.

Il doit cependant être beaucoup plus imposant qu’un dragon ordinaire.

Améliore :

* Sa taille.
* Sa silhouette.
* Ses animations.
* Ses effets élémentaires.
* Son nid.
* Sa présentation.

Teste une véritable récupération d’œuf suivie d’une poursuite.

Vérifie que la hitbox correspond à son apparence et que le joueur peut réellement lui échapper.

Chaque biome devra posséder son propre gardien identifiable.

7. Biomes

La disposition linéaire est validée.

En revanche, la qualité des environnements reste insuffisante.

Les biomes ressemblent encore à des couloirs simples avec quelques éléments de décoration.

Travaille davantage :

* Les reliefs.
* Les arbres.
* Les plantes.
* Les rochers.
* Les cristaux.
* Les ruines.
* Les nids.
* Les transitions entre les biomes.
* L’éclairage.
* Les particularités de chaque environnement.

Commence par finaliser les trois premiers biomes avant de reproduire ce niveau de qualité sur les autres.

Respecte les douze biomes successifs et conserve des chemins suffisamment larges pour les poursuites.

8. Modèles des œufs

Les œufs doivent devenir de véritables objets de collection.

L’œuf blanc actuellement utilisé dans l’éclosion est trop simple.

Crée plusieurs familles visuelles :

* Feu.
* Glace.
* Nature.
* Électricité.
* Cristal.
* Lumière.
* Ténèbres.
* Cosmique.

Ajoute des textures, des motifs, des fissures naturelles et des effets adaptés.

Respecte les cinq tailles validées : petit, moyen, demi-grand, grand et gros.

9. Animation d’éclosion

Recompare les cinématiques actuelles à mes vidéos de référence.

Améliore :

* Le modèle de l’œuf.
* Le socle magique.
* Le décor de la scène.
* Les runes.
* Les mouvements de caméra.
* Les fissures.
* Les fragments de coquille.
* Les particules.
* Les effets élémentaires.
* Les animations de présentation.
* Les effets sonores originaux.

Les grands rayons jaunes actuels sont trop géométriques.

Je veux des effets plus naturels, fluides et mieux intégrés.

Le dragon doit rester parfaitement visible.

Retravaille la fiche finale avec de véritables icônes de statistiques, la couleur de rareté, la taille et la mutation.

Conserve le bouton Passer et les options de réduction des effets.

10. Interface

Les nouvelles icônes sont une amélioration.

Travaille maintenant la finition des menus :

* Meilleurs contours.
* Dégradés.
* Typographie lisible.
* Contrastes.
* Animations d’ouverture et fermeture.
* Cartes de dragons.
* Cartes de lézards.
* Panneaux d’améliorations.
* Menu Roll.
* Inventaire.

Conserve une interface légère et adaptée à toutes les plateformes.

Aucun élément ne doit gêner le joueur.

11. Performances

L’amélioration de 18,9 FPS à 34–38 FPS dans Studio est encourageante.

Continue l’optimisation sans sacrifier inutilement la qualité graphique.

Vérifie :

* Les FPS client.
* La fréquence serveur.
* La mémoire.
* Les particules.
* Les animations.
* Les collisions.
* Les quatre bases pleines.
* Les poursuites de gardiens.

Distingue les résultats Studio des véritables performances sur téléphone et console.

12. Validation

Présente-moi les corrections avec des vidéos réelles dans Roblox Studio.

Montre particulièrement :

1. Les lézards sans chevauchement.
2. La production des dragons.
3. Le nouveau village.
4. Les trois premiers biomes travaillés.
5. Une véritable poursuite du gardien.
6. Les nouveaux œufs.
7. Une éclosion complète améliorée.
8. Les menus.
9. Les performances.

Conserve toutes les mécaniques précédemment validées.

Synchronise GitHub et mets à jour la documentation.

Ne publie rien sans mon autorisation.

Réponds exclusivement en français et attends notre validation avant de commencer la phase 6.
````

### Message du 2026-12-10 16:26 (UTC)

````text
CONTRÔLE QUALITÉ V5 — VALIDÉ AVEC RÉSERVES

Nous avons analysé les sept vidéos et ton rapport complet avec ChatGPT.

Nous validons le contrôle qualité V5 comme standard graphique et fonctionnel provisoire.

Tu es désormais autorisé à commencer la phase 6.

Éléments approuvés

* Direction artistique des dragons.
* Morphologie et animations des lézards.
* Circulation des lézards.
* Production et vente des orbes.
* Vortex.
* Huit familles d’œufs.
* Cinq tailles d’œufs.
* Éclosions fonctionnelles.
* Gardiens.
* Disposition linéaire des biomes.
* Direction artistique des trois premiers biomes.
* Évolution des bases selon le Rebirth.
* Structure du village.
* Direction graphique des interfaces.

Ne recommence pas ces systèmes depuis zéro.

Améliorations à conserver dans la liste des finitions

* Créer de véritables nids d’œufs adaptés aux biomes, au lieu de simples plateformes rondes.
* Enrichir les décors des biomes.
* Améliorer les montagnes et les transitions.
* Enrichir le décor des cinématiques d’éclosion.
* Ajouter des effets élémentaires plus personnalisés.
* Créer de véritables cartes de dragons et de lézards dans les menus.
* Améliorer progressivement les portraits, les icônes et les statistiques.
* Terminer les neuf biomes restants.
* Terminer les familles de dragons encore provisoires.
* Implémenter les futurs classements mondiaux, régionaux et entre amis.
* Vérifier les performances sur de véritables appareils.
* Corriger les éventuels ralentissements du streaming.

Ces améliorations restent obligatoires pour la version finale, mais elles ne doivent pas empêcher de poursuivre le développement des fonctionnalités.

PHASE 6 — PROGRESSION, AMÉLIORATIONS ET REBIRTH

Reprends maintenant le cahier des charges original et termine intégralement la phase 6.

Vérifie et développe :

* L’économie du jeu.
* La valeur des orbes.
* La vitesse de récolte des lézards.
* Le nombre de lézards actifs.
* La force du joueur.
* La vitesse du joueur et des dragons.
* Les améliorations individuelles des dragons.
* Les 21 emplacements de production.
* La chance du Roll gratuit.
* Les emplacements supplémentaires de Roll.
* Les conditions du Rebirth.
* Les coûts croissants des Rebirth.
* Les multiplicateurs permanents.
* La réinitialisation de l’argent et des emplacements achetés.
* La conservation des dragons et des éléments validés.
* L’évolution graphique du royaume et du vortex.
* L’équilibrage des revenus et des prix.
* La progression hors connexion.

Le début du jeu doit être accessible et permettre de comprendre rapidement toutes les mécaniques. La difficulté doit ensuite augmenter progressivement, tout en conservant une progression gratuite viable.

Les statistiques, coûts, probabilités et avantages doivent être clairement affichés.

Teste un véritable parcours de progression, depuis un nouveau compte jusqu’à plusieurs Rebirth.

Conserve toutes les fonctionnalités précédemment validées.

Continue d’utiliser Blender, Roblox Studio, Rojo et les outils de vérification installés.

Relance les tests automatiques après chaque modification importante.

Synchronise GitHub et mets à jour la documentation permanente.

Ne publie jamais le jeu sans mon autorisation.

À la fin de la phase 6, arrête-toi et présente-moi les résultats, les vidéos, les tests et les problèmes restants pour notre prochain contrôle qualité.

Réponds exclusivement en français.
````

### Message du 2026-12-10 17:36 (UTC)

````text
CONTRÔLE QUALITÉ — PHASE 6

Nous avons analysé ton rapport et la vidéo complète avec ChatGPT.

Nous approuvons provisoirement le fonctionnement des améliorations, du Roll, de la production et du Rebirth.

Cependant, plusieurs corrections sont nécessaires avant la validation définitive.

1. BUG IMPORTANT DU REBIRTH

La formule actuelle demande 5 + 2r emplacements.

Or, le maximum validé est de 21 emplacements de dragons producteurs.

À partir du dixième Rebirth, la condition devient impossible à satisfaire.

Corrige cette formule pour plafonner les emplacements nécessaires à 21.

Teste les Rebirth au-delà du neuvième, notamment les niveaux 10, 12, 25 et 50.

Vérifie également la précision des grandes valeurs numériques.

2. ÉQUILIBRAGE ÉCONOMIQUE

Le multiplicateur de prix ×12 reste provisoire.

Effectue plusieurs simulations complètes en prenant en compte :

* Les mutations.
* Les tailles des dragons.
* Les raretés.
* Les améliorations individuelles.
* La vitesse des lézards.
* Le nombre de lézards actifs.
* Les bonus d’amis.
* La production nocturne.
* Les revenus hors connexion.
* Les bonus de l’Index.
* Les multiplicateurs permanents.

Simule plusieurs comportements de joueurs gratuits, avec différentes stratégies de progression.

Vérifie la possibilité d’atteindre les douze biomes et les Rebirth avancés sans achat obligatoire.

Évite les blocages économiques et les augmentations de difficulté excessivement brutales.

Ne considère pas les chiffres actuels comme définitifs.

3. STATISTIQUES

Vérifie la cohérence entre :

* Valeur par orbe.
* Orbes par minute.
* Argent par minute.
* Durée du trajet.
* Vitesse de vol.
* Puissance.
* Multiplicateurs actifs.

Le rapport indique parfois une valeur en pièces par minute, puis en orbes par minute pour des chiffres similaires.

Chaque statistique doit être correctement nommée et calculée.

4. PROGRESSION HORS CONNEXION

Effectue un véritable test de déconnexion et de reconnexion dans un environnement de test autorisé.

Vérifie :

* La sauvegarde des dragons.
* Les niveaux des dragons.
* Les améliorations.
* Les lézards.
* L’argent.
* Les emplacements.
* Les Rebirth.
* Les mutations.
* Les œufs en incubation.
* Les revenus générés pendant l’absence.

Teste également les risques de duplication lors des reconnexions.

Les calculs seuls ne suffisent pas pour valider cette fonctionnalité.

5. INTERFACE DES DRAGONS

Conserve les améliorations individuelles actuelles.

Inscris dans la liste des finitions la création de véritables cartes de dragons avec :

* Portrait ou aperçu 3D.
* Nom.
* Rareté.
* Taille.
* Mutation.
* Niveau.
* Production.
* Force.
* Vitesse.
* Boutons d’amélioration.

Cette finition pourra être réalisée pendant la phase dédiée aux interfaces.

6. DOCUMENTATION

Tu as indiqué que le cahier des charges original n’était pas présent dans le dépôt.

Il faut corriger ce problème.

Reconstitue et centralise toutes les décisions validées dans GAME_DESIGN.md et DECISIONS.md à partir des documents existants et du prompt maître que je t’ai transmis.

Identifie explicitement les informations manquantes au lieu d’inventer des règles.

Conserve également la liste de toutes les finitions graphiques du CQ V5.

7. VALIDATION

Présente les nouvelles simulations, les corrections du Rebirth et les résultats des tests de sauvegarde.

Relance les vérifications automatiques.

Synchronise GitHub.

Ne publie rien.

Ne commence pas encore la phase 7 avant notre validation définitive.

Réponds exclusivement en français.
````

### Message du 2026-12-10 18:19 (UTC)

````text
CONTRÔLE QUALITÉ PHASE 6 — DERNIÈRES CORRECTIONS

Nous approuvons les corrections réalisées et les résultats des 509 assertions.

Avant de commencer la phase 7, termine les points suivants.

1. DataStore

Je t’autorise à tester le véritable DataStore Roblox dans une expérience privée de test séparée du jeu principal.

Active Enable Studio Access to API Services uniquement dans cette expérience de test.

Vérifie :

* Sauvegarde réelle.
* Déconnexion et reconnexion.
* Redémarrage du serveur.
* Conservation des dragons.
* Conservation des mutations et améliorations.
* Incubation hors connexion.
* Revenus hors connexion.
* Protection contre les duplications.
* Verrouillage entre deux serveurs réels.
* Gestion des erreurs de sauvegarde.
* Récupération après une fermeture inattendue du serveur.

Ne modifie pas les données du jeu principal.

2. Économie

Nous choisissons provisoirement le multiplicateur minimal ×1,15.

Vérifie également le coût du premier Rebirth : il était prévu à 15 000 pièces, mais ton nouveau tableau indique 150 000.

Corrige cette incohérence et conserve une progression initiale accessible.

Les valeurs économiques devront rester facilement modifiables lorsque toutes les fonctionnalités seront intégrées.

3. Cahier des charges original

Je vais te retransmettre le prompt maître original contenant les 37 sections.

Crée un fichier CAHIER_DES_CHARGES_ORIGINAL.md et conserve-le intégralement.

Compare-le avec GAME_DESIGN.md et DECISIONS.md.

Identifie toutes les fonctionnalités manquantes, modifiées ou oubliées.

Ne supprime aucune décision validée.

4. Validation

Relance les vérifications automatiques, synchronise GitHub et présente les résultats du véritable DataStore.

Ne commence pas encore la phase 7.

Réponds exclusivement en français.
````
