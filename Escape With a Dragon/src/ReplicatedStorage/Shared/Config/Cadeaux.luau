--!strict
-- V324 (brief §9) : CADEAUX QUOTIDIENS. 7 récompenses en pièces du jeu (aucun Robux), une par jour (jour UTC).
-- Un jour manqué ne fait RIEN perdre : on reprend simplement à la récompense suivante. Après la 7e, le cycle recommence.
-- Montant = Base × (1 + Renaissances × ParRenaissance), pour rester utile plus tard dans la partie. TOUT EST PROVISOIRE.
return {
	Recompenses = {
		{ pieces = 150 },
		{ pieces = 250 },
		{ pieces = 400 },
		{ pieces = 600, grand = true },
		{ pieces = 800 },
		{ pieces = 1100 },
		{ pieces = 2000, grand = true },
	},
	ParRenaissance = 0.5, -- PROVISOIRE
	DureeJour = 86400, -- secondes (jour UTC)
}
