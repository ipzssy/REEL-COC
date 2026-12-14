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
	-- équité : chaque voleur d'un même biome a son gardien
	local cibles, attente = G.assign({ false }, { "A", "B" })
	T.eq(cibles[1], "A", "le gardien du biome prend le 1er voleur")
	T.eq(#attente, 1, "le 2e voleur attend un renfort")
	T.eq(attente[1], "B", "renfort pour B")
	cibles, attente = G.assign({ "A", "B" }, { "B", "A" })
	T.ok(cibles[1] == "A" and cibles[2] == "B" and #attente == 0, "les poursuites en cours ne changent pas de cible")
	cibles, attente = G.assign({ "A", "B" }, { "B" })
	T.ok(cibles[1] == false and cibles[2] == "B" and #attente == 0, "A au village : B reste poursuivi par le sien")
	cibles, attente = G.assign({ false, "B" }, { "B", "C" })
	T.ok(cibles[1] == "C" and #attente == 0, "un gardien libre est réutilisé avant d'appeler un renfort")
	cibles, attente = G.assign({ false }, { "A", "B", "C", "D" })
	T.eq(#attente, 3, "4 voleurs : 3 renforts")
	-- un seul corps par biome (CQ gardiens V3)
	T.eq(G.pickSingle(nil, {}, {}), nil, "aucun voleur : au repos")
	T.eq(G.pickSingle(nil, { "A", "B" }, { 30, 12 }), "B", "le plus proche d'abord")
	T.eq(G.pickSingle("A", { "A", "B" }, { 30, 12 }), "A", "ne change jamais de cible en cours de poursuite")
	T.eq(G.pickSingle("A", { "B", "C" }, { 50, 20 }), "C", "cible perdue (capturée, village) : voleur suivant")
	T.eq(G.pickSingle("A", {}, {}), nil, "plus de voleur : retour au repaire")

	-- Refonte V2 : variantes hors biome (aucune appliquée par défaut)
	local function o(rule, extra)
		local t = {
			rule = rule,
			freeSpeed = 18,
			carrySpeed = 17.55,
			outsideFactor = 0.9,
			carryFactor = 1.2,
			enduranceSeconds = 40,
			secondsOutside = 0,
			speedOfBiome = function(k)
				return 14 + 1.5 * (k - 1)
			end,
		}
		for k, v in extra or {} do
			t[k] = v
		end
		return t
	end
	T.eq(G.outsideSpeed(27.5, 10, 10, o("porte")), 27.5, "dans son biome : pleine vitesse, toutes règles")
	T.eq(G.outsideSpeed(27.5, 10, 5, o("actuelle")), 16.2, "actuelle : 0,9 × vitesse sans œuf")
	T.eq(G.outsideSpeed(27.5, 10, 5, o("actuelle")), G.speed(27.5, 10, 5, 18, 0.9), "actuelle = ancienne fonction")
	T.near(G.outsideSpeed(27.5, 10, 5, o("porte")), 21.06, 1e-9, "porte : 1,2 × vitesse avec l'œuf")
	T.eq(G.outsideSpeed(27.5, 10, 5, o("degressif")), 20, "dégressif : vitesse du gardien du biome 5")
	T.eq(G.outsideSpeed(27.5, 10, 5, o("endurance", { secondsOutside = 10 })), 27.5, "endurance : pleine vitesse")
	T.eq(G.outsideSpeed(27.5, 10, 5, o("endurance", { secondsOutside = 41 })), 0, "endurance : abandon après 40 s")
	T.eq(G.outsideSpeed(27.5, 10, 5, o("inconnue")), 16.2, "règle inconnue : règle actuelle")
end
