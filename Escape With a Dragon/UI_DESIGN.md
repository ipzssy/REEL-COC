# UI_DESIGN.md

## Phase 8 — direction « Grand Ciel » (PROPOSÉE, NON intégrée ; remplace « Écailles & Or », jugée trop violette)
Planches : `REFERENCES/maquettes_phase8/` (3 PDF + images). Régénérer : `python tools/maquettes/donnees.py` puis
`node tools/maquettes/rendre.mjs <dossier> [ecran:format …]`. Valeurs tirées des catalogues et des formules du jeu ;
la collection montrée est un exemple ; décors = captures de nos tests.
- Panneaux clairs, texte et contours encre `#14233F`. Titres Fredoka One, textes Builder Sans (polices Roblox).
- **Une couleur par menu**, la même sur le bouton du HUD et sur le bandeau : Sac brun, Dragons rouge, Lézards vert d'eau, Index bleu,
  Roll orange, Fusion rose, Montures turquoise, Améliorations vert, Incubateurs jaune, Réglages ardoise. Violet = rareté Épique seulement.
- Signature : bandeau à écailles terminé par une frange d'écailles.
- **Carte de collection** : médaillon = élément (14 symboles) ; cadre et fond = rareté (nom toujours écrit) ; cadre doré, diamant,
  arc-en-ciel… = mutation ; écailles → rayons (Légendaire) → reflet irisé (Divin) → carte sombre (Secret) ; numéro d'Index sur la grande carte.
- La couleur du bouton dit l'action : vert acheter, bleu équiper, orange éclore, rose fusionner, rouge irréversible,
  gris indisponible avec la raison. Fusion et Rebirth : maintenir pour confirmer.
- 5 menus en bas (Sac, Dragons, Lézards, Œufs, Améliorer) ; Fusion, Montures, Selles, Compagnons = onglets de Dragons ;
  Roll = onglet de Lézards. Aperçu 3D seulement dans la fiche, l'éclosion, la fusion et la monture.
- Téléphone : joystick et saut libres. Console : marges de sécurité, barre d'aide, LB/RB = onglets, B = fermer.
- Réglages : réduire les animations, effets Aucun / Légers / Complets, secousses, cinématiques, taille.
- Tutoriel : 16 étapes dans l'ordre de `Logic/Tutorial.luau` : cible entourée, flèche, consigne, « pourquoi », avancement, « Plus tard » et
  « Passer ». Statistiques et objectif cachés pendant le tutoriel. Texte d'origine jamais transmis : les 16 textes sont PROPOSÉS.

## Interface actuelle du jeu (avant phase 8)

Code : `StarterPlayerScripts/Client/UI/` (Theme.luau = kit visuel, Hud.luau = HUD + menus).
Référence : maquettes 03 (mobile), 04 (PC), 05 (Roll), 06 (production) — `REFERENCES/ANALYSE_MAQUETTES.md`.
Style (maquettes) : panneaux dégradé marine #2D2286 → violet #7726AB, liseré doré, titre en pilule dorée,
boutons pilule à dégradé (ACCUEIL bleu + maison, SAUVAGE vert + arbre), pastilles rouges « ! », icônes emoji PROVISOIRES
(à remplacer par des images uploadées).

| Zone | Contenu | État |
|---|---|---|
| Haut-gauche | Pilule monnaie 🪙 (une seule monnaie : pas de gemmes) | Écrit |
| Haut-centre | ACCUEIL / SAUVAGE, bandeau de notifications (œufs rares…) | Écrit |
| Haut-droite | Pilules Jour / Nuit avec comptes à rebours (une seule sur téléphone) | Écrit |
| Gauche | Rebirth (pastille si abordable), Index | Écrit · Boutique, Avis, Cadeaux : phase 10 |
| Droite | Dragons, Paramètres (+ Stats sur téléphone) | Écrit · Calendrier, Boost d'amitié : phase 10 |
| Bas-centre | Sac à dos x/15, barre rapide Œufs / Dragons / Lézards / Améliorer | Écrit |
| Bas-gauche | Statistiques : argent, force, vitesse, Rebirth, amis | Écrit (repliées sur téléphone) |

Profils (`Hud.deviceProfile`) :
- PC : disposition complète de la maquette 04.
- Tablette : idem PC (écran tactile ≥ 600 px de petit côté).
- Téléphone : barre rapide limitée aux 44 % centraux (joystick et saut libres), statistiques derrière « Stats »,
  une pilule jour/nuit, menus à 80 % de l'écran.
- Console (`IsTenFootInterface`) : UIScale 1,15, sélection manette sur le bouton X à l'ouverture, B ferme le menu.
- Tous : `ScreenInsets = CoreUISafeInsets` (encoche, boutons Roblox), centre de l'écran toujours libre.
- Paramètres joueur : masquer les autres dragons, effets réduits, taille d'interface 0,85 / 1 / 1,15 (sauvegardés
  côté serveur via `SetSetting`, liste blanche).

Menus écrits : Améliorations, Roll (table des chances par rareté aux couleurs de rareté + chance exacte par lézard,
ROLL gratuit par emplacement), Mes dragons (placer / retirer de la production), Index, Œufs, Rebirth, Paramètres,
Récapitulatif de retour.
Écarts volontaires avec les maquettes : pas de gemmes ni d'orbes-monnaie, pas de Roll x1/x3/x10 payant, pas de boosts
Robux, pas de barre « Potions/Outils » (aucune mécanique validée derrière), pas de quêtes.
