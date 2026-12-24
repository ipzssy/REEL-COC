# Charte de l'interface « Nuit draconique » (refonte du 2026-12-23)

Demande du propriétaire : des interfaces propres, dans l'esprit des jeux Roblox populaires de vol d'œufs, avec notre
identité. Rien n'est copié : ni image, ni icône, ni nom, ni texte. Seules les habitudes du genre sont reprises (fond
sombre, bandeau de couleur, gros chiffres, peu de mots). Tout est dessiné par le moteur : aucune image de cadre.

## Règles

1. **Un seul fond** : nuit (`Kit.FOND`). Une boîte posée dessus est `Kit.PANNEAU`, un creux est `Kit.PUITS`. Pas de
   parchemin, pas de cadre doré, pas de zone arc-en-ciel.
2. **Texte blanc** (`Kit.BLANC`), secondaire `Kit.SOURD`. Cerclé de `Kit.NOIR` dès qu'il est posé sur une couleur ou sur le jeu.
   Texte `Kit.NOIR` seulement sur l'or.
3. **La couleur a un sens** : vert = action principale et tout achat possible ; gris = impossible, avec la raison ; neutre =
   second choix ; bleu = aller ailleurs (un lieu, un autre menu) ; rouge = fermer, retirer, danger ; or (`Kit.OR`) = déjà choisi,
   titre de partie ; couleur de rareté = carte.
4. **Une couleur par menu** (`Kit.MENU`) : la même sur le bouton de l'écran de jeu et sur le bandeau de la fenêtre.
5. **Fenêtre** : bandeau plat à rayures de lumière, notre grosse icône qui dépasse en haut à gauche, titre à gauche,
   onglets accrochés au contenu, argent et croix rouge à droite.
6. **Carte de collection** : aplat de la rareté, grande image, bande sombre avec le nom et une seule valeur. Choisie : la bande
   du nom devient or, la valeur sombre. Place libre : l'icône éteinte de ce qu'elle attend.
7. **Peu de mots** : une idée par ligne, un chiffre en gros plutôt qu'une phrase, une image plutôt qu'une liste. Aucune consigne
   qui répète un bouton.
8. **Sur le jeu** : argent et vitesse sans boîte, gros et cerclés ; le reste sur un verre sombre, sans cadre.
9. Arrondis : fenêtre 1,1 rem, carte 0,9, bouton 0,75, étiquette 0,5. Trait noir : fenêtre 0,26, bouton et carte 0,17.
10. Au doigt, rien de ce qui se touche sous 30 pixels (`Kit.auDoigt`), recherche et filtres compris. À la manette, sélection
    visible et bande d'aide en bas.
11. **Boutons de Roblox** : aucun titre ni bouton dessous ; rien sur le bouton de saut. Un bouton de l'écran de jeu touché par une
    fenêtre ou un panneau s'efface en entier ; il n'est jamais coupé.
12. **Mouvement** : une fenêtre glisse (0,26 s), sort par le bas (0,15 s) ; elle ne grandit jamais, car chaque image recalculerait
    tous ses textes. Le zoom est réservé à la grande carte, à un bouton ou à un texte. Ce qui est fermé passe par `Kit.jeter`.
13. **Scènes** (éclosion, fusion, Rebirth, accueil) : Échap, retour arrière et B passent la scène, puis ferment la carte
    (`Resultat.passer`, `Resultat.montrer`). Pendant une scène ou un duel, rien ne réagit derrière.

## Couleurs

| Nom | Teinte | Usage |
|---|---|---|
| `NOIR` | `#0c0d17` | traits, ombres, voile |
| `PUITS` | `#171827` | jauge vide, champ de saisie |
| `FOND` | `#242639` | intérieur des fenêtres |
| `PANNEAU` | `#343753` | boîtes |
| `TRAIT` | `#565b85` | bord discret, place libre |
| `SOURD` | `#b9bedd` | texte secondaire |
| `OR` | `#ffc531` | choisi, titre de partie |
| `PLUS` / `MOINS` | `#7df25b` / `#ff7a70` | gain / perte |

## Briques (UI/Kit.luau, UI/Royaume.luau, UI/Fenetre.luau, UI/Cartes.luau, UI/Commun.luau)

`Kit.boite`, `Kit.puits`, `Kit.bande`, `Kit.section` (titre de partie), `Kit.bouton`, `Kit.puce`, `Kit.plaque`, `Kit.jauge`,
`Kit.stat`, `Kit.segments`, `Kit.interrupteur`, `Kit.rayures`, `Kit.ombre` ; `Royaume.case` (bouton de l'écran de jeu),
`Royaume.bandeau` (phrase et boutons) ; `Fenetre.creer`, `Fenetre.dialogue` ; `Cartes.carte`, `Cartes.grande`.
