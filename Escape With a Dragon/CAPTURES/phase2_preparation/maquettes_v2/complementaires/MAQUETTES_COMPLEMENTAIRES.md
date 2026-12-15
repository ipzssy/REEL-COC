# Maquettes complémentaires — direction « Royaume draconique »

Date : 2026-12-15. Statut : **maquettes statiques, NON intégrées dans le jeu**, non testées dans Roblox Studio.
Elles prolongent les 13 maquettes validées (RD_1 à RD_8) avec les mêmes composants (panneau, bannière à têtes
de dragon, gemmes, boutons en relief, cadres de rareté, icônes et ornements originaux, vrais portraits du jeu).

## Fichiers

- Code : `tools/maquettes_v2/complementaires.js` (nouveau). Branchements : `index.html` (une ligne `<script>`),
  `v2.js` (ligne 317, ajout de `window.ECRANS_SUP`), `rendre.mjs` (mode `complementaires`, contrôles en plus).
- Rendu : `node rendre.mjs "../../CAPTURES/phase2_preparation/maquettes_v2/complementaires" complementaires [écran]`
  (Edge en mode invisible `--headless=new`, PC 1600 × 900, téléphone 844 × 390 à l'échelle 2).
- 34 images PNG : `RC_01_lezards_PC.png` … `RC_17_assistance_Tel.png`.
- Les 13 maquettes d'origine se rendent à l'identique (comparaison octet par octet avant/après : 13 / 13 identiques).

## Contrôle automatique (dernier rendu, 34 images)

Pour chaque image : 0 texte coupé, 0 élément hors cadre, 0 image manquante, 0 exception, 0 texte trop petit
(seuil : 13 px sur PC, 11 px réels sur téléphone, légende du bas exclue). Contrôles ajoutés au mode
`complementaires` : textes trop petits, débordements internes, boîtes sorties du panneau.
Chaque image a aussi été regardée et corrigée (chevauchements, vides, lisibilité).

## Écrans et personnalité

| N° | Écran | Matière intérieure | Gemme / couleur | Particularité |
|---|---|---|---|---|
| 01 | Atelier des lézards | bois + lierre | vert feuille | cartes « AU TRAVAIL / ACTIF », fiche du lézard, forge |
| 02 | Roll des lézards | bois sombre, socle turquoise | turquoise | 5 stations, Roll **gratuit**, probabilités affichées |
| 03 | Sanctuaire des œufs (incubateurs) | cristal rose | rose | couveuses à dôme, vrais œufs du jeu, nuit ×2 |
| 04 | Éclosion ! | rayons dorés sur violet | or | fiche finale, 11 étapes de la révélation |
| 05 | Cercle de fusion | alchimie, runes | vert d'eau | Or + Or → Diamant, avant / après |
| 06 | Cabinet des mutations | verre et fioles | violet | 8 états d'un même dragon, silhouettes pour les non vus |
| 07 | Grimoire d'aide | cuir + pages de parchemin | ambre | chapitres, assistance Débutant / Autonome / Expert |
| 08 | Index de la collection | cuir bleu nuit + or | bleu | 12 raretés avec cimier, bonus, silhouettes |
| 09 | Apparences de base | velours royal bleu + or | or | 6 architectures différentes, aperçu, Équiper |
| 10 | Arène des blasons | rouge + or, blasons | rouge | **future** |
| 11 | Tableaux d'honneur (classements) | ardoise gravée | gris + or | podium, aucun classement de dépenses |
| 12 | Fêtes du royaume (événements) | nuit étoilée + lanterne | orange | **future** |
| 13 | Taverne des amis | bois chaud | cuivre | **future** |
| 14 | Pass de saison | parchemin + violet | violet | **future** |
| 15 | Carnet des secrets | encre et runes | turquoise | **future** |
| 16 | Réglages | acier bleuté + laiton | or | Musique / Effets / Interface séparés |
| 17 | Assistance contextuelle | bulle de parchemin sur le HUD réel | — | un seul conseil, zones joystick / saut évitées |

## Fonctionnalités futures

Arène, Événements, Activités entre amis, Pass de saison et Secrets portent à l'écran le ruban
« MAQUETTE — FONCTIONNALITÉ FUTURE » et la mention dans la légende. Rien de cela n'existe dans le jeu ;
règles, récompenses et équilibrage restent à définir.

## Prix et valeurs — tous provisoires

- Apparences de base (pièces du jeu, jamais de Robux) : Sanctuaire sylvestre 250 k, Palais de givre 1,2 M,
  Forge volcanique 4,5 M, Citadelle d'obsidienne 18 M, Temple céleste 60 M ; Bastion de pierre = base de départ.
  Mention « Conservée après Rebirth », décor seulement (ni production ni vitesse, 21 emplacements inchangés).
  Le vortex reste celui du stade de Rebirth (jamais vendu).
- Fusion : 250 000 pièces.
- Roll : 51,9 / 26 / 12 / 6 / 2,5 / 1 / 0,4 / 0,15 / 0,04 / 0,01 / ≈ 0,001 % (Commun → Secret ; aucun lézard
  Primordial dans les données).
- Mutations : multiplicateurs et chances naturelles repris des données du jeu (Or ×1,5 · 6 % … Astral ×12 · 0,02 %).
- Index : bonus par rareté (+5 % argent … +25 % production).
- Événement exemple : chance Astral ×2 la nuit.
- Pass de saison : voie royale facultative « R$ — prix provisoire » (aucun montant fixé).
- Aucune pression d'achat : pas de compte à rebours, pas de « dernière chance », boutons d'achat désactivés quand
  les pièces manquent.

## Limites et défauts restants (honnêtes)

- Images statiques : aucune animation, aucun son, rien n'est testé dans Roblox Studio.
- Confort téléphone estimé à l'échelle (844 × 390) ; non vérifié sur un vrai téléphone. La légende du bas des
  images téléphone est une annotation (environ 8 px), pas un élément du jeu.
- Pseudonymes des classements et des amis : fictifs. Noms de secrets, d'événements et de saisons : exemples.
- Quelques zones restent peu remplies : bas de la colonne gauche des Fêtes, bas du centre de l'Éclosion,
  bas de la boîte des probabilités du Roll (PC).
- Les portraits « Or » (Infernus, Géode Impériale) sont très clairs : le calque doré écrase un peu les détails.
- Les dessins d'architecture des apparences de base sont des vignettes vectorielles simplifiées, pas des rendus 3D.
- Format PNG (les 13 maquettes d'origine sont en JPG).
- La fiche d'Éclosion montre l'étape finale : le bouton « Passer » n'y figure pas (il est décrit dans le texte).
