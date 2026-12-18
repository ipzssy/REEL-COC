--!strict
-- Corrections du propriétaire (2026-12-16) : entraînement de FORCE du PERSONNAGE (pas du dragon), gratuit et illimité.
-- Le niveau de Force reste le niveau « Strength » du profil (upgrades.Strength, 0 à GameConfig.Upgrades.Strength.Max) :
-- les niveaux déjà achetés sont conservés, et toutes les formules (portage d'œufs, plancher F4) restent inchangées.
-- Une répétition = un mouvement complet à la station, validé par le serveur (cadence maximale ci-dessous).
-- Répétitions pour passer du niveau L-1 au niveau L : arrondi(RepsBase + RepsPente × L ^ RepsExposant).
-- Équilibrage : tools/sim_force.luau (ENTRAINEMENT_FORCE.md). TOUTES LES VALEURS SONT PROVISOIRES.
return {
	RepIntervalSeconds = 0.8, -- PROVISOIRE : cadence maximale validée par le serveur (1 répétition / 0,8 s)
	RepBurst = 2, -- PROVISOIRE : crédit maximal (gigue réseau) ; jamais plus d'une répétition par message
	RepsBase = 10, -- PROVISOIRE : socle par niveau
	RepsPente = 0.22, -- PROVISOIRE
	RepsExposant = 2.5, -- PROVISOIRE : croissance douce
	-- 2026-12-18 (corrections du propriétaire) : entraînement AUTOMATIQUE. Le serveur compte seul une répétition toutes les
	-- AutoRepSeconds tant que le joueur reste dans le cercle (Reach) : aucun clic. Un peu plus lent que la cadence maximale
	-- au clic (0,8 s) puisqu'il ne demande plus d'effort : l'équilibrage reste proche (niveau 10 en ~7 min au lieu de ~6).
	AutoRepSeconds = 1.0, -- PROVISOIRE
	Reach = 12, -- distance max (studs) entre le joueur et le centre d'une station, vérifiée serveur
	IdleStopSeconds = 6, -- séance close sans répétition pendant ce temps
	-- Sons ORIGINAUX (tools/synth_force_sounds.py -> blender/force/*.wav) : identifiants à coller après téléversement
	-- par le propriétaire. Vides = silence (aucun son tiers).
	SonRepetition = "rbxassetid://138017947823073",
	SonNiveau = "rbxassetid://121247814490694",
	AnyBase = true, -- PROVISOIRE : on peut s'entraîner devant n'importe quelle base (voir ENTRAINEMENT_FORCE.md)
}
