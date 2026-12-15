# Intégration phase 2 « Royaume draconique » — état au 2026-12-15

Consigne : `PHASE2_INTEGRATION_INSTRUCTIONS.md`. Point de restauration : tag `phase2-integration-point-de-restauration`
(commit 4060e7e). Intégration dans le DÉPÔT : commit 04f89b3.

**Statut : écrit, non testé en jeu.** `tools/check.sh` est vert (StyLua, types stricts, 27 798 assertions, `rojo build`).
Rien n'a encore été synchronisé dans la place privée ni vu dans Studio (Studio fermé, accès à demander).
Aucune capture réelle n'existe donc encore pour cette intégration.

## 1. Ce qui est intégré (dépôt)
| Domaine | Contenu |
|---|---|
| Composants (`UI/Royaume.luau`) | palette Royaume ; pierre + liseré d'or ; intérieurs par matière (antre, forge, parchemin, marché, autel) ; ruban de titre ; plaque violette ; écusson ; 12 cadres de rareté ; ornements de carte |
| Kit / Fenêtre | boutons en relief (reflet, lèvre, enfoncement à l'appui) ; le thème est capturé à la création de chaque bouton ; fenêtres et dialogues habillés si l'écran est en Royaume |
| HUD | écussons et plaques conservés ; plaque d'argent ; Accueil et Sauvage réintégrés, grisés + cadenas pendant le transport d'un œuf ; état de la monture ; difficulté de l'œuf ; objectif rétractable (téléphone : replié par défaut) ; HUD allégé en poursuite, en transport et à dos de monture |
| Inventaire (Antre) | « Équiper les meilleurs » : production, vitesse, puissance, général (serveur `EquipBest`, logique pure testée) ; favoris protégés ; recherche (nom, rareté, mutation, élément) ; tri par mutation ; filtre Favoris ; statistiques complètes sur téléphone (bouton Détails) ; aperçu 3D qui respire (désactivé par « Réduire les animations ») ; mutations Galactique, Astral et Spectral plus lisibles |
| Forge | ×1, ×5, ×10, Max ; coût total confirmé avant tout achat multiple ; « Max » s'arrête quand l'argent manque |

Règles de « Équiper les meilleurs » : un favori déjà posé garde sa dalle ; monture et compagnon jamais déplacés ;
aucun mouvement inutile ; rien n'est supprimé ni vendu. Testé en Lune avec 200 dragons, 21 dalles et 5 favoris.

## 2. Éléments PROVISOIRES
- `GameConfig.UI` (Theme = "Royaume") : seuls le HUD, l'Antre et la Forge sont en Royaume. `Theme = "GrandCiel"`
  rétablit entièrement l'ancien style.
- Couleurs de la palette Royaume, épaisseurs de pierre et d'or, tailles des rubans et écussons : à revoir sur captures.
- Critère « général » : moyenne des trois critères normalisés (choix de conception, à valider).
- Respiration de l'aperçu 3D (amplitude, période).
- Icônes : symboles du Kit existant ; les icônes illustrées des maquettes ne sont pas encore produites en images Roblox.

## 3. Différences avec les maquettes (signalées honnêtement)
- Ruban de titre aligné à gauche dans le bandeau, pas centré ni saillant au-dessus du panneau.
- Les contenus gardent un fond parchemin clair à l'intérieur des matières sombres (lisibilité des textes existants).
- Les autres onglets du groupe Dragons (Fusion, Montures, etc.), la Boutique, le Rebirth et les notifications restent
  en « Grand Ciel ».
- Pas de vraies textures (pierre, cuir) : dégradés et traits seulement.
- Pas d'animations d'ouverture ni de sons de menu (prévus par `ANIMATIONS_ET_SONS.md`, non intégrés).

## 4. Test dans Studio (2026-12-15, place privée 106636963352161, v188 puis v193)
Synchronisation : 15 fichiers envoyés par correctifs vérifiés (somme de contrôle avant et après chaque fichier).
Profil d'essai à part `ESSAI_phase2integ_<UserId>` (ProfilVierge) : la sauvegarde personnelle n'a été ni lue ni écrite.
Captures : `studio/01` à `studio/19` (les noms en `_DEFAUT` montrent un défaut avant correction).

| Essai | Résultat |
|---|---|
| Démarrage serveur | OK, aucune erreur (le correctif SubscribeAsync fonctionne) |
| Antre, 202 dragons | OK : 202 cartes construites (5 239 éléments), cadres de rareté et ornements visibles |
| « Équiper les meilleurs » → Production | OK : Alpha Draconis (242 M/min) en dalle 1, Omega Draconis (115 M/min) en dalle 2, vérifié côté serveur |
| Forge ×10 (Vitesse) | OK : confirmation « +10 niveaux, coût total 45,3 K », niveau 10 côté serveur |
| Forge Max (Force) | OK : confirmation « +36 niveaux, 3,23 B », niveau 36/50 côté serveur |
| HUD en transport d'œuf | OK : Accueil/Sauvage gris avec cadenas, colonne gauche masquée, message au clic |
| Formats (émulation Studio) | Téléphone, tablette, console : HUD et Antre/Forge reconstruits, voir défauts |

Défauts trouvés et CORRIGÉS (testés à nouveau dans Studio) :
1. Titre des fenêtres Royaume absent (bandeau rouge vide) : le liseré du ruban était rangé par la disposition automatique
   et poussait le titre hors de l'écran. Gemme et titre placés dans leur propre conteneur (`Royaume.ruban`).
2. Indicateur jour/nuit vide (même cause, liseré des plaques parchemin du HUD) : liseré posé par-dessus la plaque.
3. Pastille d'état de la monture qui cachait le nom « Monture » : placée à gauche de l'écusson.
4. Tablette/console : alerte « Lézards débordés » sous l'écusson Index (défaut ancien, même formule avant la phase 2) :
   colonne gauche descendue.
5. Message « Impossible / Impossible pendant… » répété : « Pas pendant le transport d'un œuf : rapporte-le d'abord ».
6. `tools/check.sh` n'était pas vert au commit 257fff7 (format du simulateur, variable masquée dans Cartes) : corrigé.

Défauts NON corrigés (signalés) :
- Portrait du panneau de détails bloqué sur « Chargement » (texte par-dessus « Voir l'image »), PC et tablette.
- Notification « 4 dragons déplacés » après « Équiper les meilleurs » (2 posés + 2 retirés) : formulation à préciser.
- Gemme du ruban affichée en carré au lieu d'un losange ; dernière ligne de la fenêtre « Équiper les meilleurs » collée au bord.
- Forge sur PC : la ligne d'effet sous chaque amélioration n'apparaît pas (elle apparaît en tablette).
- Notification « La nuit tombe » par-dessus l'en-tête de la Forge (ancien comportement).
- Avertissement console `rbxassetid://203785492` (type d'asset), présent avant la phase 2.

Limites (ne pas les prendre pour des validations) :
- Images par seconde : environ 15 dans tous les cas (HUD seul, Forge, Antre à 5 239 éléments). C'est le plafond de Studio
  en arrière-plan : Studio n'a pas été mis au premier plan (pour ne pas recouvrir l'écran de l'utilisateur). Mesure non valable.
- Vidéo : l'enregistrement a échoué (délai dépassé, fichier introuvable), sans doute pour la même raison. Aucune vidéo.
- Formats : émulation par `Workspace.FormatEssai` dans une fenêtre de 1736 × 801 ; aucun vrai téléphone, aucune tablette,
  aucune manette (la manette ne peut pas être émulée). Le format téléphone a le même rapport que cette fenêtre : rendu proche du PC.
- Avant/après : la comparaison « Grand Ciel » s'appuie sur les captures des phases précédentes ; pas de nouvelle capture avec
  `Theme = "GrandCiel"` dans cette séance. Non testés : favoris (cadenas), recherche, difficulté de l'œuf regardé, objectif replié.

## 5. Reste à faire avant de présenter la phase
1. Corriger les défauts non corrigés ci-dessus (portrait « Chargement » en priorité).
2. Avec Studio au premier plan (accord nécessaire) : images par seconde valables et vidéos.
3. Tester favoris, recherche, difficulté de l'œuf, objectif replié ; captures avant/après « Grand Ciel ».
4. Apparences de base, Rebirth sur téléphone, sons : après validation des trois premiers écrans.

## 5. Contrôle qualité « intégration V2 » (2026-12-15, soir)
Rapport complet : `CQ_INTEGRATION_V2_RAPPORT.md` ; captures `studio/cq2_*.jpg`. Place privée v202.
