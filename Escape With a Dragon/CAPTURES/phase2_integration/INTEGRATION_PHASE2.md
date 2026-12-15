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

## 4. Reste à faire avant de présenter la phase
1. Synchroniser la place privée v186 (avec le correctif SubscribeAsync du commit 48db115) — accès à Studio à demander.
2. Tester dans Studio : HUD, Antre (200 dragons), Forge ; émulateurs PC, téléphone, tablette, manette (ce sont des
   émulateurs, pas de vrais appareils) ; mesures de performance ; captures avant/après et vidéos.
3. Corriger ce que les tests montreront, puis seulement généraliser aux autres écrans.
4. Apparences de base, Rebirth sur téléphone, sons : après validation des trois premiers écrans.
