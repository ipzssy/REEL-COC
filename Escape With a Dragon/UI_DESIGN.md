# UI_DESIGN.md

Code : `StarterPlayerScripts/Client/UI/` (Theme.luau = kit visuel, Hud.luau = HUD + menus).
Style : boutons arrondis, contour sombre épais, dégradé, police FredokaOne. Aucune référence n'a encore été transmise
(dossier REFERENCES vide) : la disposition suit le texte du brief §27.

| Zone | Contenu | État |
|---|---|---|
| Haut-centre | ACCUEIL · compte à rebours JOUR/NUIT · SAUVAGE + bandeau de notifications | Écrit |
| Gauche | Rebirth, Index, Améliorer, Œufs, Roll | Écrit (Boutique, Avis, Cadeaux : phase 10) |
| Haut-gauche | Passe de saison, niveau, XP | Non commencé (XP déjà comptée côté serveur) |
| Droite | Inventaire, Calendrier, Paramètres, Équipe, Boosts | Non commencé |
| Bas | Sac x/15, argent, force, vitesse, Rebirth, bonus amis | Écrit |

Menus écrits : Améliorations (niveau, bénéfice exact, prix), Roll (rareté, stats, probabilité, achat),
Index dragons (silhouettes « ??? » + progression), Œufs/incubation (compte à rebours, tout éclore),
Rebirth (pertes/gains avant confirmation), Récapitulatif de retour.
Mobile : centre de l'écran libre, aucun élément sur les zones joystick/saut. Console : boutons `Selectable`.
À faire : regroupement mobile des boutons secondaires, navigation manette testée, UIScale par taille d'écran.
