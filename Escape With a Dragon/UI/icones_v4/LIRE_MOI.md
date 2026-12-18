# Icônes V4 — finalisation (2026-12-18)

**Statut : base PROVISOIRE** (examinée par ChatGPT). Pas de nouvelle refonte : les icônes principales seront
remplacées une à une par les créations premium validées avec ChatGPT (même clé, nouvel id dans `IconesV3.luau`).

Collection complète de **31 icônes**, une seule famille visuelle : celle des V3 (contour sombre épais #1a0b04, lumière
en haut à gauche, biseau et éclat spéculaire, ombre portée douce, halo réservé au magique, couleur dominante propre à
chaque fonction, pas de cadre doré autour du symbole). Le symbole occupe 76 à 98 % du carré.

## Ce qui change par rapport à la V3
- **Inchangées** : Argent (V3 validée avec ChatGPT, fichier identique octet pour octet), œuf, orbe, Renaissance, sac,
  dragons, lézards, améliorations, monture, index, accueil, zone sauvage, réglages, force, vitesses, roll, verrou,
  jour, nuit, étoile.
- **Redessinées** (V3 jugées génériques) : `friends` → cœur de rubis aux ailes de dragon (Compagnons) ; `stats` →
  parchemin scellé (Détails / quêtes) ; `fusion` → deux essences qui s'unissent en une gemme.
- **Nouvelles** (fonctions qui empruntaient l'icône d'une autre) : `arena` (bouclier et épées croisées, avant : poing
  de Force), `chance` (trèfle à gemme, avant : étoile), `production` (coupe d'où montent des orbes, avant : tête de
  dragon), `incubation` (œuf couvé dans son nid, avant : œuf), `medal` (médaille draconique), `reward` (coffre au trésor).
- `speedPlayer` et `speedLizard` (V3) sont enfin téléversées.

## Analyse rapide des références (sans reprise de ressources)
Les meilleurs simulateurs Roblox (Pet Simulator 99, Adopt Me, Dragon Adventures, Creatures of Sonaria) partagent :
un objet unique et grand par icône, un contour sombre épais, des couleurs saturées avec un dégradé clair → foncé, un
éclat blanc franc, très peu de détails internes (lisibles à 32 px), une couleur par fonction. La V3 suivait déjà ces
règles ; la V4 les applique aux icônes qui manquaient. Recherche limitée volontairement (consigne d'économie).

## Fichiers
- Sources : `source/_fabrique.py` (reprend les helpers et icônes V3, puis redessine / ajoute), `source/*.svg`, kit
  `source/_kit.svg`. Rendu : `python UI/icones_v4/source/_fabrique.py` puis `python tools/rendu_ui.py icones_v4`.
- PNG transparents : `export/icon_<clé>.png` (512 px, archive) et `export/icon_<clé>_256.png` (téléversée).
- Planches : `python tools/planches_icones.py` → `export/_collection_numerotee.png`, `_avant_apres.png`,
  `_lisibilite_32_48_64_128.png` (+ contrôle de transparence et de marges dans la console).

## Intégration (place privée seulement)
Ids dans `src/ReplicatedStorage/Shared/Config/IconesV3.luau` (anciens ids V3 notés en commentaire). Repli automatique
sur l'ancienne icône si un id est vide (`Kit.REPLI_ICONE`). Seules des clés d'icône changent : Hud (Arène), écrans
Arène, Incubateurs, Mes œufs (bouton Incuber), Améliorations et pupitres (Chance de Roll, Dragons producteurs),
statistique Chance des compagnons. `medal` et `reward` sont prêtes mais pas encore affichées (aucun emplacement
existant : pas de refonte d'interface).

## Revenir en arrière
Tag git `icones-v3-sauvegarde` (V3 complète) ; ou remettre les anciens ids notés dans `IconesV3.luau` ; place privée
v288 = point de restauration d'avant les icônes V4.
| Clé | id |
|---|---|
| arena | rbxassetid://73875871204008 |
| chance | rbxassetid://106894529507033 |
| production | rbxassetid://76097518009073 |
| incubation | rbxassetid://107932287373045 |
| medal | rbxassetid://90966371530801 |
| reward | rbxassetid://70556900679742 |
| friends | rbxassetid://86124048480579 |
| stats | rbxassetid://78132950296380 |
| fusion | rbxassetid://106574696404847 |
| speedPlayer | rbxassetid://110635432442540 |
| speedLizard | rbxassetid://105367370708880 |
