# Phase 2 : trois directions artistiques originales (maquettes à valider)

**Rien n'est intégré dans le jeu.** Ce sont des maquettes, à comparer et à choisir. Les autres menus ne seront
dessinés qu'après votre sélection (et celle de ChatGPT).

- **Images :** `maquettes/D1_forge_royale/`, `maquettes/D2_grimoire_ecailles/`, `maquettes/D3_cristal_draconique/`.
  Chaque dossier contient 6 écrans PC (1600 × 900) et 2 écrans téléphone (844 × 390, densité ×2).
- **Planches :** `PLANCHE_D1…`, `PLANCHE_D2…`, `PLANCHE_D3…` et `COMPARAISON_3_DIRECTIONS.jpg`, qui montre côte à côte
  le HUD et l'inventaire.
- **Générateur :** `tools/maquettes_p2/` (page HTML et rendu sans fenêtre). Les contenus de la maquette sont réels :
  - portraits = vrais rendus Blender de nos 93 espèces ;
  - fond = vraie capture du jeu ;
  - raretés, noms, multiplicateur de Rebirth et règle d'accès aux biomes = données du jeu.
- **Aucun prix définitif** : les prix sont affichés « R$ — (à définir) ».
- **Contrôle automatique au rendu** (textes coupés, éléments hors cadre, images manquantes) : rien à signaler. La seule
  alerte restante concerne les rubans décoratifs du titre de la direction 2, qui dépassent volontairement.

Chaque direction contient :
- le HUD en situation de jeu ;
- l'inventaire des dragons ;
- la boutique (marché royal) ;
- le menu d'amélioration (forge), avec 4 panneaux physiques ;
- le menu Rebirth ;
- la version téléphone (HUD et inventaire) ;
- la charte : palette, typographie, icônes, boutons dans 7 états, animations et sons.

## Direction 1 : Forge royale
**Matières :**
- pierre taillée en blocs ;
- cadres de métal forgé ;
- rivets et coins d'or ;
- bandeau de titre en métal gravé ;
- lueur de braise.

**Palette :**

| Couleur | Code |
|---|---|
| Pierre | #3a3836 |
| Charbon | #1c1917 |
| Bronze | #6e4a1c |
| Or forgé | #c9973f |
| Braise | #ffb43c |
| Feu | #ff6a2a |
| Parchemin | #f4e9d4 |
| Mousse | #8fd46b |

**Typographie :**

| Usage | Police de la maquette | Équivalent Roblox |
|---|---|---|
| Titres | serif gravé (Constantia) | Garamond ou Merriweather |
| Texte | Segoe UI | Builder Sans |
| Chiffres | Bahnschrift | Builder Sans Bold |

**Sons :** enclume, métal, braise.

## Direction 2 : Grimoire des écailles
**Matières :**
- parchemin fibreux ;
- bordure de cuir cousue (piqûres) ;
- ruban de titre en cuir ;
- sceaux de cire (bouton fermer) ;
- encre sépia ;
- enluminures cuivre.

**Palette :**

| Couleur | Code |
|---|---|
| Parchemin | #efdcb4 |
| Vélin | #f6e8c8 |
| Cuir | #6a3f24 |
| Encre | #3a2414 |
| Cuivre | #b0784a |
| Sceau | #b0402a |
| Émeraude | #2f7a4f |

**Typographie :**

| Usage | Police de la maquette | Équivalent Roblox |
|---|---|---|
| Titres | Palatino italique | Garamond ou Fantasy |
| Texte | Palatino | Merriweather |
| Chiffres | Georgia | Merriweather |

**Sons :** page tournée, plume, sceau de cire.

## Direction 3 : Cristal draconique
**Matières :**
- écailles nacrées sur nuit cosmique ;
- bordures de cristal dégradées (givre vers améthyste) ;
- coins en gemmes ;
- boutons taillés en facettes ;
- runes lumineuses.

**Palette :**

| Couleur | Code |
|---|---|
| Nuit | #0b0f24 |
| Saphir | #2a3a8a |
| Améthyste | #5a3aa8 |
| Givre | #8fd8ff |
| Lueur | #7ef0ff |
| Or clair | #ffd66b |
| Nacre | #eef3ff |

**Typographie :**

| Usage | Police de la maquette | Équivalent Roblox |
|---|---|---|
| Titres | capitales espacées (Bahnschrift) | Michroma ou Builder Sans ExtraBold |
| Texte | Segoe UI | Builder Sans |

**Sons :** carillon de cristal, souffle.

## Comparaison
| Critère | 1 Forge royale | 2 Grimoire des écailles | 3 Cristal draconique |
|---|---|---|---|
| Médiéval fantastique « premium » | ★★★ pierre, métal, or : exactement la demande | ★★★ très original, chaleureux | ★★ plus magique que médiéval |
| Centré sur les dragons | ★★ par les cartes et les braises | ★★ écailles de cuivre, enluminures | ★★★ écailles partout, très « dragon » |
| Lisibilité sur le jeu (fond coloré) | ★★★ panneaux sombres, texte clair | ★★ parchemin clair : fort contraste du texte, mais grandes surfaces claires sur l'écran | ★★★ très contrasté |
| Téléphone | ★★ ornements à réduire | ★★ texte serif plus fragile en petit | ★★★ le plus net en petit |
| Coût de production Roblox | moyen : textures en 9-slice (pierre, métal, coins) | élevé : parchemin, cuir et coutures en 9-slice, plus de variantes | faible : UIGradient + UIStroke, peu de textures |
| Performances | bonnes (quelques images réutilisées) | bonnes | les meilleures |
| Personnalité par menu possible | ★★★ (forge, marché, arène en pierre) | ★★★ (grimoire, inventaire de cuir) | ★★ (tout reste « cristal ») |
| Risque d'effet « générique » | faible | très faible | moyen : peut rappeler d'autres jeux « néon » |

**Recommandation (à vous de choisir) : direction 1, Forge royale, comme identité commune.** Elle reprend les
emprunts déjà prévus par votre liste d'identités de menus :
- le **Grimoire** (direction 2) pour l'Index et l'assistance ;
- les **Cristaux** (direction 3) pour les Œufs et le Rebirth.

Ces emprunts font exactement ce que vous demandez au point 6 : chaque menu a sa personnalité, dans un même univers.
Si le téléphone est la priorité absolue, la direction 3 est la plus sûre.

## Identité de chaque menu (application après le choix)
| Menu | Identité | Dans les maquettes |
|---|---|---|
| Boutique | marché royal : auvent rayé, étals, sceaux | auvent visible dans les 3 directions |
| Dragons | écailles, flammes, portraits, cadres de rareté | cartes avec couleur de rareté, pastilles |
| Lézards | bois, végétation, illustrations | à dessiner après le choix |
| Œufs | cristaux, nids, magie | à dessiner après le choix |
| Améliorations | forge médiévale | « La forge », lueur de braise (D1) |
| Inventaire | cuir et parchemin | filtres, réserve, capacité 137 / 200 |
| Index et assistance | vrai grimoire | à dessiner après le choix |
| Rebirth | runes, énergie cosmique, aperçu de transformation | cercle de 12 runes = 12 biomes, avant / après |
| Bases | catalogue royal avec aperçu 3D | encart « Apparence de base » de la boutique |
| Arène | pierre, bannières, trophées, emblèmes | **futur**, non programmé |

## Ce que les maquettes ne prouvent pas encore (honnêteté)
- **Polices.** Ce sont celles de Windows. Les équivalents Roblox sont à essayer dans Studio : le rendu changera
  légèrement.
- **Textures.** Pierre, parchemin, cuir et écailles sont dessinés en SVG pour la maquette. Dans Roblox, il faudra des
  images 9-slice originales, que je fabriquerais après le choix.
- **Icônes.** Ce sont les icônes actuelles du projet, dans le cadre propre à chaque direction. **Le jeu d'icônes
  original de la direction choisie sera dessiné après la sélection.**
- **Aperçus.** L'« aperçu 3D » des bases et l'aperçu « après la transformation » du Rebirth sont des images de la base
  actuelle (la seconde est recolorée). Les vrais rendus viendront avec les bases de chaque stade.
- **Interactions.** Les animations et les sons sont décrits dans la charte, pas encore produits.
- **Vérification.** Rien n'a été vu sur un vrai téléphone : les écrans « téléphone » sont simulés à 844 × 390.
