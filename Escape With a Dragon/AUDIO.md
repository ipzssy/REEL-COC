# AUDIO.md — non commencé (phase 11)
Besoins : musique jour / nuit / poursuite, ambiances des 12 biomes, sons de vortex, dépôt d'orbe, vente (caisse),
Roll (roulement + révélation par rareté), éclosion, rugissements par archétype, alerte gardien, notifications.
Sources : sons originaux ou bibliothèque Roblox (Creator Store) avec licence compatible. Volumes réglables (Paramètres).
SFXMint (2026-12-17) : sélection candidate CC0 dans `SFXMINT_BIBLIOTHEQUE.md`, méthode dans `OUTILS_EXTERNES.md` ;
rien de téléchargé ni d'intégré.

## Sons de l'entraînement de Force (corrections du propriétaire, 2026-12-16) — ORIGINAUX
Synthétisés par `tools/synth_force_sounds.py` (aucun son tiers), joués par `Controllers/ForceFx` (groupe « Effets »).
- Répétition : rbxassetid://138017947823073 · Niveau gagné : rbxassetid://121247814490694 (en modération à l'envoi ;
  écoute en jeu non vérifiée).

## Sons des dragons (phase 3, lot 3, 2026-12-16) — ORIGINAUX
`tools/synth_creature_sounds.py` (numpy, aucun échantillon externe) → `blender/sons/dragon_{salut,ronron,reniflement,
grattement,battement}.wav`. Joués par `CreatureSons.luau` (groupe Effets, 3D, portée 70 studs). PROVISOIRE.
