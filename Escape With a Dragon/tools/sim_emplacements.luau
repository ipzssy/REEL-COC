--!nocheck
-- Bases compactes (décision du propriétaire, 2026-12-17) : compare l'ancien modèle à 21 emplacements et un réglage
-- d'emplacements, sur plusieurs graines (stratégie « actif », médianes).
-- lune run tools/sim_emplacements <réglage> [max prixBase croissance exigésBase exigésPar bonusRenaissance prixLezard]
-- Réglages : « avant » (21 emplacements, valeurs du 2026-12-16) ; « actuel » (GameConfig tel quel) ;
-- « plafond6 » (GameConfig avec 6 emplacements au plus). Arguments numériques facultatifs : remplacent les valeurs.
local Sim = require("../tests/progression_sim")
local GC = require("../src/ReplicatedStorage/Shared/Config/GameConfig")
local E = require("../src/ReplicatedStorage/Shared/Logic/Economy")
local a = require("@lune/process").args
local nom = a[1] or "actuel"
if nom == "avant" then
	GC.Base.MaxProductionSlots = 21
	GC.Base.SlotBasePrice = 150
	GC.Base.SlotPriceGrowth = 1.55
	GC.Rebirth.MultiplierPerRebirth = 0.5
	GC.Rebirth.RequiredSlotsBase = 6
	GC.Rebirth.RequiredSlotsPerRebirth = 2
elseif nom == "plafond6" then
	GC.Base.MaxProductionSlots = 6
end
local function n(i, cle, tab)
	local v = tonumber(a[i])
	if v then
		tab[cle] = v
	end
end
n(2, "MaxProductionSlots", GC.Base)
n(3, "SlotBasePrice", GC.Base)
n(4, "SlotPriceGrowth", GC.Base)
n(5, "RequiredSlotsBase", GC.Rebirth)
n(6, "RequiredSlotsPerRebirth", GC.Rebirth)
n(7, "MultiplierPerRebirth", GC.Rebirth)
n(8, "Base", GC.Upgrades.LizardSlots) -- V248 : prix du 1er lézard actif supplémentaire (essai « première expérience »)

local SNAP = { 10 * 60, 30 * 60, 3600, 3 * 3600, 10 * 3600, 24 * 3600 }
local SEEDS = { 7, 3, 11, 29, 41, 57 }
local inc, rbt, rb24, m5, m4 = {}, {}, {}, {}, {}
for _, seed in SEEDS do
	local r = Sim.run({
		seed = seed,
		strategy = Sim.STRATEGIES.actif,
		maxHours = 24.1,
		targetRebirths = 60,
		snapshots = SNAP,
	})
	for i, s in r.snapshots do
		inc[i] = inc[i] or {}
		table.insert(inc[i], s.incomePerMin)
		if i == #SNAP then
			table.insert(rb24, s.rebirths)
		end
	end
	for i = 1, 12 do
		rbt[i] = rbt[i] or {}
		table.insert(rbt[i], (r.rebirthTimes[i] or math.huge) / 3600)
	end
	table.insert(m5, (r.milestones["5_emplacements"] or math.huge) / 60)
	table.insert(m4, (r.milestones["emplacement 4"] or math.huge) / 60)
end
local function med(l)
	table.sort(l)
	local k = #l
	return if k % 2 == 1 then l[(k + 1) // 2] else (l[k // 2] + l[k // 2 + 1]) / 2
end
local b = GC.Base
print(
	string.format(
		"RÉGLAGE %s : max %d · prix %g × %g^(n-%d) · exigés %d + %d r · Renaissance +%g",
		nom,
		b.MaxProductionSlots,
		b.SlotBasePrice,
		b.SlotPriceGrowth,
		b.StartingProductionSlots + 1,
		GC.Rebirth.RequiredSlotsBase,
		GC.Rebirth.RequiredSlotsPerRebirth,
		GC.Rebirth.MultiplierPerRebirth
	)
)
local cols = {}
for i, t in SNAP do
	table.insert(
		cols,
		string.format("%s %s", if t < 3600 then (t // 60) .. " min" else (t // 3600) .. " h", E.format(med(inc[i])))
	)
end
print("Revenu médian (pièces/min) : " .. table.concat(cols, " · "))
local rs = {}
for _, i in { 1, 2, 3, 5, 8, 10, 12 } do
	table.insert(rs, string.format("R%d %.2f h", i, med(rbt[i])))
end
print("Renaissances (médiane, heures de jeu) : " .. table.concat(rs, " · "))
print(
	string.format(
		"4e emplacement : %.1f min · 5 emplacements : %.1f min (médianes) · Renaissances à 24 h : %g",
		med(m4),
		med(m5),
		med(rb24)
	)
)
local prix = {}
for k = b.StartingProductionSlots + 1, b.MaxProductionSlots do
	table.insert(
		prix,
		string.format(
			"%d:%s",
			k,
			E.format(
				E.slotPrice(
					k,
					b.StartingProductionSlots,
					b.SlotBasePrice,
					b.SlotPriceGrowth,
					0,
					b.SlotRebirthPriceIncrease
				)
			)
		)
	)
end
print("Prix (R0) : " .. table.concat(prix, " "))
