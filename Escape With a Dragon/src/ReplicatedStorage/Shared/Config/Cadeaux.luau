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
	-- V324 (corrections) : illustrations des cartes. Les dessins V324 (UI/cadeaux_v324) remplacent ces icônes dès
	-- qu'ils sont envoyés sur Roblox (id vide = repli sur l'icône V2 indiquée en second).
	Images = {
		cadeau = { "", "rbxassetid://95915305014134" },
		pieces = { "", "rbxassetid://99702567255056" },
		coffre = { "", "rbxassetid://95915305014134" },
	},
	-- illustration et couleur de chaque carte (jour 1 à 7)
	Cartes = {
		{ image = "pieces", couleur = { 72, 170, 255 } },
		{ image = "cadeau", couleur = { 90, 200, 120 } },
		{ image = "pieces", couleur = { 255, 170, 60 } },
		{ image = "coffre", couleur = { 236, 90, 140 } },
		{ image = "cadeau", couleur = { 150, 110, 240 } },
		{ image = "pieces", couleur = { 40, 200, 200 } },
		{ image = "coffre", couleur = { 255, 196, 40 } },
	},
}
