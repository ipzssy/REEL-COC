-- CQ V10 final : informations de progression du menu Améliorer (même règle que le simulateur F4).
local P = require("../src/ReplicatedStorage/Shared/Logic/ProgressionInfo")
local E = require("../src/ReplicatedStorage/Shared/Logic/Economy")
return function(T)
	local cfg = {
		PenaltyPerKg = 0.035,
		MinFactor = 0.45,
		MaxStrengthLevel = 50,
		Relief = 0.5,
		GuardianBase = 14,
		GuardianPerBiome = 1.5,
		Marge = 0.9,
		Biomes = 12,
	}
	T.eq(P.gardien(1, cfg), 14, "gardien du biome 1")
	T.eq(P.gardien(12, cfg), 30.5, "gardien du biome 12")
	-- à pied sans œuf, 18 studs/s : 18 >= 0,9 × (14 + 1,5(b−1)) jusqu'au biome 5 (0,9 × 20 = 18)
	T.eq(P.biomeMax(18, cfg), 5, "18 studs/s : biome 5")
	T.eq(P.biomeMax(10, cfg), 0, "trop lent : aucun biome")
	T.eq(P.biomeMax(99, cfg), 12, "plafond 12")
	-- petit œuf, force 5 (2,5 kg sans ralentir) : seul le plancher (0) joue → facteur 1
	T.eq(P.facteur(2, 0, 5, 0, cfg), 1, "petit œuf, force de départ : aucun ralentissement")
	-- gros œuf sans force : 16 − 2,5 = 13,5 kg en trop × 0,035 = 0,4725 → 0,5275, plancher 0,18 → min(0,5275, 0,82)
	T.ok(math.abs(P.facteur(16, 0.18, 5, 0, cfg) - 0.5275) < 1e-9, "gros œuf sans force")
	-- plus de force = facteur jamais plus bas
	T.ok(P.facteur(11, 0.13, 25, 10, cfg) >= P.facteur(11, 0.13, 5, 0, cfg), "la force aide les gros œufs")
	-- vitesse requise : cohérente avec biomeMax
	local f = P.facteur(4, 0.04, 5, 0, cfg)
	local v = P.vitesseRequise(10, f, cfg)
	T.ok(P.biomeMax(v * f, cfg) >= 10 and P.biomeMax((v - 0.1) * f, cfg) < 10, "vitesse requise exacte")
	T.eq(P.poidsSansRalentir(5), 2.5, "force 5 : 2,5 kg")
	-- mêmes formules que le jeu (Economy)
	for _, c in { { 2, 0, 5, 0 }, { 7, 0.08, 9, 2 }, { 16, 0.18, 25, 10 }, { 11, 0.13, 105, 50 } } do
		T.ok(
			math.abs(
				P.facteur(c[1], c[2], c[3], c[4], cfg)
					- E.carrySpeedFactorF(c[1], c[3], 0.035, 0.45, c[2], c[4], 50, 0.5)
			) < 1e-12,
			"facteur identique au jeu"
		)
	end
	T.eq(P.gardien(7, cfg), E.guardianSpeed(14, 1.5, 7), "gardien identique au jeu")
	-- CQ final phase 1 : indicateur avant le vol (écart = portage − gardien ; nid 1 plus dur)
	local seuils = { Accessible = 0, Risque = -1.5, Nid1Malus = 1.5 }
	T.eq(P.risque(14, 1, 3, cfg, seuils), "Accessible", "portage = gardien : accessible")
	T.eq(P.risque(13, 1, 3, cfg, seuils), "Risque", "1 de moins : risqué")
	T.eq(P.risque(12.5, 1, 3, cfg, seuils), "Risque", "gardien − 1,5 : encore risqué (échappée mesurée)")
	T.eq(P.risque(12.4, 1, 3, cfg, seuils), "TresDifficile", "au-delà : très difficile")
	T.eq(P.risque(14, 1, 1, cfg, seuils), "Risque", "nid 1 : un cran plus dur")
	T.eq(P.risque(12.5, 1, 1, cfg, seuils), "TresDifficile", "nid 1 à gardien − 1,5 : très difficile")
	-- plus de vitesse ne rend jamais l'œuf plus dangereux
	local rang = { Accessible = 3, Risque = 2, TresDifficile = 1 }
	for b = 1, 12 do
		for nid = 1, 3 do
			local prev = 0
			for v = 8, 40 do
				local r = rang[P.risque(v, b, nid, cfg, seuils)]
				T.ok(r >= prev, "monotone en vitesse")
				prev = r
			end
		end
	end
	T.eq(P.LibelleRisque.TresDifficile, "Très difficile", "libellé affiché")
	-- Validation conditionnelle phase 1 : le menu Améliorer et le mot sur l'œuf disent la même chose
	local cfgJeu = table.clone(cfg)
	cfgJeu.Seuils = seuils
	for v10 = 80, 400 do
		local v = v10 / 10
		local bm = P.biomeMax(v, cfgJeu)
		for b = 1, 12 do
			local acc = P.risque(v, b, 2, cfgJeu, seuils) == "Accessible"
			T.ok(acc == (b <= bm), "menu et indicateur cohérents (biome " .. b .. ", vitesse " .. v .. ")")
		end
	end
	local fj = P.facteur(4, 0.04, 5, 0, cfgJeu)
	local vj = P.vitesseRequise(10, fj, cfgJeu)
	T.ok(P.risque(vj * fj, 10, 2, cfgJeu, seuils) == "Accessible", "vitesse requise affichée = Accessible")
	T.ok(P.risque((vj - 0.1) * fj, 10, 2, cfgJeu, seuils) ~= "Accessible", "juste en dessous : pas Accessible")
end
