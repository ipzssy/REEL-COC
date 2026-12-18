-- Phase 9 (CQ V4) : entraînement de vitesse et lézards explorateurs.
local B = require("../src/ReplicatedStorage/Shared/Logic/SpeedBonus")
return function(T)
	local tc = { PerLevel = 0.25, MaxLevel = 12, SessionSeconds = 20, PriceBase = 1500, PriceGrowth = 1.6 }
	T.eq(B.trainingFlat(0, tc), 0, "aucun palier")
	T.eq(B.trainingFlat(4, tc), 1, "4 paliers = +1 stud/s")
	T.eq(B.trainingFlat(99, tc), 3, "plafond +3 studs/s")
	T.eq(B.trainingPrice(0, tc), 1500, "premier palier")
	T.eq(B.trainingPrice(1, tc), 2400, "prix croissant")
	T.ok(B.trainingPrice(12, tc) == nil, "rien à acheter au maximum")

	-- séance non payée : aucun gain
	local s, g = B.trainingAdvance({ level = 0, progress = 0, unlocked = 0 }, 30, tc)
	T.ok(g == 0 and s.progress == 0, "sans séance payée, pas de progression")
	-- interruption : la progression est conservée
	s, g = B.trainingAdvance({ level = 0, progress = 0, unlocked = 1 }, 12, tc)
	T.ok(g == 0 and s.progress == 12, "séance interrompue à 12 s : progression gardée")
	s, g = B.trainingAdvance(s, 9, tc)
	T.ok(g == 1 and s.level == 1 and s.progress == 0, "reprise : palier gagné, rien ne déborde")
	-- jamais plus de paliers que ceux payés
	s, g = B.trainingAdvance({ level = 2, progress = 0, unlocked = 3 }, 500, tc)
	T.ok(g == 1 and s.level == 3, "un seul palier payé = un seul palier gagné")
	s, g = B.trainingAdvance({ level = 12, progress = 0, unlocked = 13 }, 50, tc)
	T.ok(g == 0 and s.level == 12, "maximum respecté")
	s, g = B.trainingAdvance({ level = 1, progress = 5, unlocked = 2 }, -40, tc)
	T.ok(g == 0 and s.progress == 5, "durée négative ignorée")

	-- entraînement automatique (gratuit, sans limite de durée)
	local ac = { PerLevel = 0.25, MaxLevel = 12, AutoSecondsBase = 30, AutoGrowth = 1.25 }
	T.eq(B.trainingAutoSeconds(0, ac), 30, "premier palier : 30 s")
	T.eq(B.trainingAutoSeconds(1, ac), 38, "paliers de plus en plus longs")
	T.ok(B.trainingAutoSeconds(12, ac) == nil, "rien au maximum")
	local a, ga = B.trainingAutoAdvance({ level = 0, progress = 0, unlocked = 0 }, 29, ac)
	T.ok(ga == 0 and a.progress == 29, "progression conservée sous le palier")
	a, ga = B.trainingAutoAdvance(a, 1, ac)
	T.ok(ga == 1 and a.level == 1 and a.progress == 0, "palier gagné sans rien payer")
	a, ga = B.trainingAutoAdvance({ level = 0, progress = 0, unlocked = 0 }, 100000, ac)
	T.ok(a.level == 12 and a.progress == 0, "plafonné au maximum")
	a, ga = B.trainingAutoAdvance({ level = 2, progress = 5, unlocked = 3 }, -10, ac)
	T.ok(ga == 0 and a.progress == 5 and a.level == 2, "durée négative ignorée, ancienne sauvegarde lue")
	local total = 0
	for l = 0, 11 do
		total += B.trainingAutoSeconds(l, ac) :: number
	end
	T.ok(total > 20 * 60 and total < 40 * 60, "+3 studs/s en 20 à 40 minutes de présence")

	local ec = {
		Base = 0.01,
		PerRarity = 0.0027,
		PerLevel = 0.0015,
		MaxLevel = 20,
		Cap = 0.12,
		WithEgg = 0.5,
		StartingSlots = 1,
		MaxSlots = 3,
		SlotPrices = { 25000, 250000 },
		UpgradeBase = 400,
		UpgradeGrowth = 1.45,
	}
	T.near(B.explorerValue(0, 0, ec), 0.01, 1e-9, "commun niveau 0 : +1 %")
	T.near(B.explorerValue(2, 10, ec), 0.01 + 0.0054 + 0.015, 1e-9, "rareté et niveau")
	T.near(B.explorerValue(9, 99, ec), 0.01 + 0.0243 + 0.03, 1e-9, "niveau plafonné à 20")
	T.near(B.explorerTotal({ 0.05, 0.05, 0.05 }, false, ec), 0.12, 1e-9, "cumul plafonné à 12 %")
	T.near(B.explorerTotal({ 0.04, 0.02 }, true, ec), 0.03, 1e-9, "avec un œuf : moitié du bonus")
	T.eq(B.explorerSlots(0, ec), 1, "1 emplacement gratuit")
	T.eq(B.explorerSlots(5, ec), 3, "3 emplacements au maximum")
	T.eq(B.explorerSlotPrice(0, ec), 25000, "2e emplacement")
	T.ok(B.explorerSlotPrice(2, ec) == nil, "plus rien à débloquer")
	T.eq(B.explorerUpgradePrice(0, 0, ec), 400, "niveau 1 d'un commun")
	T.ok(B.explorerUpgradePrice(5, 3, ec) > B.explorerUpgradePrice(0, 3, ec), "rareté haute : niveau plus cher")
	T.ok(B.explorerUpgradePrice(0, 20, ec) == nil, "niveau maximum")

	local lz = { a = { species = "X" }, b = { species = "Y", rest = true }, c = { species = "Z" } }
	T.ok(B.setRole(lz, "a", "explorer", 2), "récolteur → explorateur")
	T.ok(B.setRole(lz, "b", "explorer", 2) and lz.b.rest == nil, "2e explorateur (quitte le repos)")
	local ok, why = B.setRole(lz, "c", "explorer", 2)
	T.ok(not ok and why ~= nil, "3e refusé : emplacements pleins")
	T.ok(B.setRole(lz, "a", "harvester", 2) and lz.a.role == nil, "retour à la récolte")
	T.ok(B.setRole(lz, "c", "explorer", 2), "emplacement libéré")
	T.ok(not B.setRole(lz, "zz", "explorer", 2), "lézard inexistant")
	T.ok(not B.setRole(lz, "a", "roi", 2), "rôle inconnu")
end
