# ANIMATIONS.md

## Écrit (procédural, côté client — Visuals.luau)
- Dragons : décollage, vol en courbe de Bézier vers le vortex, orbite de récolte, transport d'orbe visible, descente vers l'entonnoir, retour au perchoir, oscillation de vol. Attente si la collecte est pleine.
- Lézards : aller-retour collecte ↔ vente avec rebond de marche, file sur 3 voies.
- Vortex : rotation, couleur et taille par palier de Rebirth. Œufs rares : vibration de coquille + particules + lumière.
- Interface : apparition des menus (UIScale, easing Back).

## À faire (rigs Blender requis)
Dragons : marche, course, vol (battements réels), décollage, atterrissage, repos, récolte, transport, dépôt, monture, éclosion, transformation, mutation.
Lézards : marche, course, récolte, transport, vente, repos. Gardiens : repos, détection, poursuite, retour au nid.
Méthode : animations Blender exportées en FBX → Animation Editor/Importer → AnimationId, jouées via AnimationController.
