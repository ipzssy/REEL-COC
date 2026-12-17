# Brindeflamme « Braise malicieuse » — version jouable v1

**Statut : PROPOSITION PROVISOIRE.** Le propriétaire n'a pas encore choisi la variante du dragon de départ. Le modèle
actuel (Brindeflamme v4, `Assets.Dragons.Brindeflamme`) est **conservé tel quel** ; rien n'est branché dans le jeu.
Rendus Blender 4.5 EEVEE : **un rendu Blender n'est pas une preuve de fonctionnement dans Roblox** (rien n'a été
testé dans Studio).

## À regarder
| Fichier | Contenu |
|---|---|
| `rendus/planche_vues.jpg` | face, profil, 3/4, dessus à côté d'un personnage Roblox de 5 studs et du Brindeflamme v4 actuel ; gros plans tête, ailes ouvertes, vol |
| `rendus/planche_chronologique.jpg` | 16 images : repos → accroupi → décollage → battements → récupération de l'orbe → transport → dépôt → retour → atterrissage → repos |
| `rendus/cycle_complet.mp4` | le même cycle en vidéo rapprochée (14,25 s, 24 i/s, caméra qui suit le dragon) |
| `rendus/cycle/` · `rendus/vues/` | images sources |

## Chiffres
- **6 538 triangles** (corps 6 386 + braise de queue 152) ; limite demandée 8 000, Roblox 20 000 par MeshPart.
- **37 os, mêmes noms ET mêmes directions** que la famille `Dragon_Quadrupede` (Braisillon / Draconet v4) : Racine,
  Bassin, Ventre, Torse, Cou1, Cou2, Tete, Machoire, Queue1–5, Epaule/AvantBras/Main, Cuisse/Tibia/Pied,
  AileBras/AileAvantBras/Doigt1–4 (.L/.R). Seules les longueurs changent (tête ×1,28, cou ×0,42, pattes ×0,76, ailes
  ×0,7…) : les rotations locales des pistes existantes donnent donc les mêmes mouvements.
- Taille : plus grande dimension 10,96 unités Blender → mise à **9 studs** par l'installeur comme les v4, soit
  **12,15 studs en jeu** (× `DragonScale` 1,35, taille Moyen). Personnage : 5 studs.
- Texture palette 256 × 256 : bande de dégradé du corps (ventre crème → flancs orange → dos braise) + 12 cases
  (cornes ivoire, anneaux, membrane, os d'aile, blanc des yeux, pupille, iris émeraude, griffes, flammes). Carte de
  rugosité 0,72–0,75 sur la peau (peu brillant), 0,22–0,3 sur les yeux. Aucune carte de métal (0).
- **Une seule surface lumineuse** : la petite braise du bout de la queue (maillage `Neon`, 152 triangles). Toupet,
  crête et yeux sont des couleurs vives **non émissives** (demande « réduire les effets lumineux sur les dragons »).
  Le Brindeflamme v4 actuel a, lui, des veines et une crête entièrement en Neon.

## Pistes d'animation
Mesure (amplitude maximale de rotation sur la piste, en degrés ; `stats.json`) :

| Piste | Origine | Ailes | Pattes | Tête/cou | Queue | Corps | Remarque |
|---|---|---|---|---|---|---|---|
| Repos | **refaite** | 6 | 3 | 20 | 18 | 5 | respiration visible du poitrail, regard, frisson d'ailes, mâchoire ; la famille : ailes 0, pattes 0, corps 3 |
| Vol | **refaite** | 110 | 24 | 14 | 20 | 12 | battements amples (famille : 84), corps qui monte au coup bas, pattes pendantes qui balancent (famille : 0) |
| Plane | **refaite** | 18 | 12 | 19 | 14 | 16 | roulis doux, tête qui contre-roule et regarde, queue gouvernail, pattes qui bougent (famille : ailes 8, pattes 0, tête 0) |
| Decollage, Atterrissage, Collecte, Depot, Marche, Course, Rugissement, Presentation, Regard, Etirement, Secoue, Toilettage, Sommeil, Content, Baillement, Caresse, Salut, Gratte, Flaire | famille `Dragon_Quadrupede` (identifiants déjà en ligne) | | | | | | réutilisées sans changement ; vérifiées sur ce maillage dans la planche et la vidéo |

Il n'existe pas de piste « Respiration » séparée dans la famille : la respiration est dans **Repos** (refait).
Fichiers : `Brindeflamme_BraiseMalicieuse.blend` (toutes les pistes ; celles de la famille portent le suffixe
`_famille`) ; `anims/Repos.rbxmx`, `anims/Vol.rbxmx`, `anims/Plane.rbxmx` (KeyframeSequence, `export_anims.py`).

## Différences avec le concept (`CONCEPTS/dragon_depart/`)
- 6 538 triangles au lieu de 39 100 : corps en un seul volume lissé, yeux en 5 pièces (blanc, liseré, iris,
  pupille fendue, reflet) + paupière haute inclinée (regard malicieux), cornes à 2 anneaux, toupet de 4 flammes,
  13 épines de crête, 12 griffes, ailes à 4 doigts + pouce griffu, membrane festonnée double face.
- Pas d'écailles en relief ni de motif d'écailles (couleurs en dégradé seulement), pas de contour sombre (la coque
  inversée doublerait les triangles), pas d'os de paupière (pas de clignement ni d'expressions), membrane opaque.
- Toupet et crête non lumineux (le concept les avait en émissif).
- Proportions identiques au concept (grosse tête, gros yeux, pattes courtes), squelette de la famille du jeu (le
  concept avait Cou2/Queue5/Paupières différents).

## Statistiques de jeu : INCHANGÉES
Commun · Feu · Draconet · puissance 11, vitesse 14, force 5, production 5,18, trajet 9,0 s, non montable. Aucun JSON,
aucune configuration, aucun script du jeu n'a été modifié.

## Installation dans la place privée (coordinateur)
1. Envoyer `Brindeflamme_BraiseMalicieuse.fbx` (Model), `textures/BraiseMalicieuse_Color.png` et
   `textures/BraiseMalicieuse_Roughness.png` (Image) ; facultatif : les 3 `anims/*.rbxmx` (Animation).
2. Reporter les identifiants dans `tools/studio/install_dragon_depart_v1.luau` (`MODELE`, `COULEUR`, `RUGOSITE`) et
   l'exécuter dans Studio, mode Édition, place privée. Résultat : `ReplicatedStorage.Assets.DragonsVariantes.Brindeflamme`
   (attributs `VarianteDepart = "BraiseMalicieuse"`, `AnimSetPropose = "Dragon_BraiseMalicieuse"`, `Provisoire = true`).

## Branchement (NON fait : décrit seulement, fichiers édités par d'autres agents)
- `GameConfig.luau` : `VarianteDepartProvisoire = nil -- PROVISOIRE : "BraiseMalicieuse" pour tester la variante`.
- `ModelFactory.dragon`, juste après `local propre = …` :
  ```lua
  local variantes = asset and asset:FindFirstChild("DragonsVariantes")
  local voulu = GameConfig.VarianteDepartProvisoire
  if voulu and variantes and species.id == GameConfig.StarterDragon then
      local v = variantes:FindFirstChild(species.id)
      if v and v:GetAttribute("VarianteDepart") == voulu then propre = v end
  end
  ```
  et pour le jeu d'animations : `m:SetAttribute("AnimSet", custom:GetAttribute("AnimSetPropose") and Animations.Sets[custom:GetAttribute("AnimSetPropose")] and custom:GetAttribute("AnimSetPropose") or ANIM_PAR_FAMILLE[species.archetype] or custom.Name)`.
- `Animations.luau` : `Dragon_BraiseMalicieuse` = copie de `Dragon_Quadrupede` dont `Repos`, `Vol`, `Plane` prennent
  les identifiants des 3 `.rbxmx` envoyés. Sans cette entrée, la variante joue simplement les pistes de la famille.
- `Accroches.luau` (ornements de mutation) : valeurs proposées pour la variante dans `accroches_proposees.txt`. Les
  textures de mutation actuelles suivent la palette v4 et **ne s'appliquent pas** à cette texture : le dragon de
  départ est donné en mutation Normal, mais une mutation ultérieure (fusion, roue) resterait à traiter.

## À valider par le propriétaire
1. Choix de la variante (Braise malicieuse / Petit protecteur / Éclaireur) et du style « mascotte lisse » face aux
   dragons v4 à facettes (le dragon de départ serait le seul lisse).
2. Le rendu réel dans Roblox (lumière, `SurfaceAppearance`, taille sur le perchoir et en vol, lisibilité sur téléphone).
3. Les 3 pistes refaites (amplitude des battements, respiration) : à comparer en jeu avec celles de la famille.
4. Défauts connus : pas de clignement ni d'expressions, pas d'écailles, pas de contour ; à la toute fin du repliement
   des ailes (piste de la famille), la membrane traverse un peu le dos ; la mâchoire n'a pas de dents du bas ni
   d'intérieur de gueule (visible pendant Rugissement / Baillement).

## Refaire
```
blender -b -P scripts/construire.py -- .
blender -b Brindeflamme_BraiseMalicieuse.blend -P scripts/rendre.py -- vues rendus/vues      (puis cycle, video)
python scripts/assembler.py vues rendus/vues rendus/planche_vues.jpg     (chrono, video)
blender -b Anims_BraiseMalicieuse.blend -P ../scripts/export_anims.py -- anims
```
