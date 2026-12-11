-- Phase 7 : poursuite jusqu'à l'entrée du village, vitesse plafonnée hors du biome du gardien.
local G = require("../src/ReplicatedStorage/Shared/Logic/GuardianChase")
return function(T)
	T.eq(G.speed(31.6, 12, 12, 18, 0.9), 31.6, "dans son biome : vitesse pleine")
	T.ok(math.abs(G.speed(31.6, 12, 5, 18, 0.9) - 16.2) < 1e-9, "hors biome : 0,9 × 18 = 16,2")
	T.eq(G.speed(14, 1, 0, 18, 0.9), 14, "plafond jamais au-dessus de sa vitesse")
	T.ok(G.speed(31.6, 12, 3, 30, 0.9) < 30, "joueur rapide sans charge : le gardien reste plus lent")
	T.ok(G.keepsTarget(true, 7), "biome 7 : poursuite continue")
	T.ok(G.keepsTarget(true, 1), "biome 1 : poursuite continue")
	T.ok(not G.keepsTarget(true, 0), "entrée du village : abandon")
	T.ok(not G.keepsTarget(false, 5), "œuf lâché : abandon")
	T.ok(G.canAcquire(4, 4, 4), "œuf de son biome : il poursuit")
	T.ok(G.canAcquire(4, 4, 2), "porteur déjà sorti du biome : il poursuit quand même")
	T.ok(not G.canAcquire(4, 4, 0), "village : abandon")
	-- un seul gardien par joueur : porteur d'un œuf du biome 12 à travers tous les biomes
	for traverse = 1, 12 do
		local n = 0
		for gardien = 1, 12 do
			n += if G.canAcquire(gardien, 12, traverse) then 1 else 0
		end
		T.eq(n, 1, "biome " .. traverse .. " : un seul gardien")
	end
	-- poursuite depuis le biome 12 : un porteur non ralenti (facteur 1) distance le gardien hors du biome 12
	local playerCarry = 18 * 1.0
	T.ok(G.speed(31.6, 12, 11, 18, 0.9) < playerCarry, "porteur non ralenti : distance le gardien")
	-- porteur très chargé (facteur 0,45) : rattrapé
	T.ok(G.speed(31.6, 12, 11, 18, 0.9) > 18 * 0.45, "porteur trop chargé : rattrapé")
end
