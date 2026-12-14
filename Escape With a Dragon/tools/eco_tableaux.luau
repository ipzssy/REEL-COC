--!nocheck
-- CQ phase 1 (refonte V2) : tableaux complets des revenus et des coûts, calculés avec les VRAIES formules du jeu
-- (Shared/Logic/Economy, MutationStats) et les vraies valeurs (GameConfig, catalogues JSON). Aucune valeur modifiée.
-- Usage : lune run tools/eco_tableaux.luau  -> CAPTURES/refonte_v2_phase1_cq/economie/*.csv + TABLEAUX_ECONOMIE.md
local fs = require("@lune/fs")
local serde = require("@lune/serde")
local GC = require("../src/ReplicatedStorage/Shared/Config/GameConfig")
local E = require("../src/ReplicatedStorage/Shared/Logic/Economy")
local MS = require("../src/ReplicatedStorage/Shared/Logic/MutationStats")
local OUT = "CAPTURES/refonte_v2_phase1_cq/economie"
local function load(f)
	return serde.decode("json", fs.readFile(f))
end
local D, L, EG, MU =
	load("DRAGON_DATABASE.json"), load("LIZARD_DATABASE.json"), load("EGG_DATABASE.json"), load("MUTATIONS.json")
local RAR, RORDER, RNAME = {}, {}, {}
for i, r in D.rarities do
	RAR[r.id] = r.productionMult
	RORDER[i] = r.id
	RNAME[r.id] = r.name
end
local SIZE = {}
for _, s in EG.sizes do
	SIZE[s.id] = s
end
local MUT = {}
for _, m in MU.mutations do
	MUT[m.id] = m
end
local DU, U, P = GC.DragonUpgrades, GC.Upgrades, GC.Production

local function fmt(n)
	return E.format(n)
end
-- revenu d'un dragon en pièces/min, de jour, sans bonus globaux (vente, Renaissance, amis, Index)
local function perMin(sp, o)
	o = o or {}
	local mut = MUT[o.mut or "Normal"]
	local v = E.orbValue(
		{
			species = sp.id,
			level = o.level or 1,
			sizeMult = SIZE[o.size or "Petit"].powerMult,
			mutation = "",
			power = MS.power(sp.baseStats.power, mut),
		},
		{
			rarityMult = RAR[sp.rarity],
			mutationMult = MS.productionMult(mut),
			baseProduction = sp.baseStats.baseProduction,
			sellUpgradeLevel = o.sell or 0,
			sellPerLevel = U.OrbSellValue.PerLevel,
			rebirths = o.rb or 0,
			rebirthPerLevel = GC.Rebirth.MultiplierPerRebirth,
			friendBonus = 0,
			boostMult = 1,
			indexBonus = 0,
		}
	)
	local speed = E.dragonSpeed(MS.speed(sp.baseStats.speed, mut), o.speedLevel or 0, DU.Speed.PerLevel)
	local t = E.tripSeconds(
		sp.baseStats.tripSeconds,
		speed,
		P.ReferenceSpeed,
		o.night == true,
		GC.DayNight.NightProductionMult
	)
	return v / t * 60, v, t
end
local function upCost(kind, idx, sp, size)
	local u = DU[kind]
	return E.dragonUpgradeCost(u.Base, u.Growth, idx, RAR[sp.rarity], SIZE[size or "Petit"].powerMult)
end
local function totalUp(kind, n, sp, size)
	local c = 0
	for i = 0, n - 1 do
		c += upCost(kind, i, sp, size)
	end
	return c
end

-- biomes où chaque rareté sort d'un œuf
local where = {}
for _, egg in EG.eggs do
	for r in egg.rarityWeights do
		where[r] = where[r] or {}
		table.insert(where[r], egg.biomeIndex)
	end
end

-- 1. par espèce
local csv = {
	"espece,rarete,biome_origine,production_base,trajet_s,puissance,orbe_niv1,pieces_min_niv1,pieces_min_niv30_vit12,cout_niv30,cout_vit12",
}
for _, sp in D.dragons do
	local m1, v1, t1 = perMin(sp)
	local m30 = perMin(sp, { level = 30, speedLevel = 12 })
	table.insert(
		csv,
		string.format(
			"%s,%s,%s,%.2f,%.1f,%d,%d,%.0f,%.0f,%d,%d",
			sp.id,
			sp.rarity,
			sp.homeBiome,
			sp.baseStats.baseProduction,
			t1,
			sp.baseStats.power,
			v1,
			m1,
			m30,
			totalUp("Level", 29, sp),
			totalUp("Speed", 12, sp)
		)
	)
end
fs.writeFile(OUT .. "/revenus_par_espece.csv", table.concat(csv, "\n") .. "\n")

local md = {
	"# Tableaux économiques (CQ phase 1) — valeurs actuelles, toutes PROVISOIRES",
	"",
	"Calculés par `tools/eco_tableaux.luau` avec les formules du jeu. Revenus **de jour** (la nuit, les trajets sont 2 fois plus courts : revenu ×2), **avant** les bonus globaux (valeur de vente, Renaissance, amis, Index), sauf mention.",
	"",
	"**Emplacement :** la position d'un dragon dans la base n'a aucun effet sur son revenu (la durée du trajet dépend de l'espèce et de sa vitesse, pas de la dalle). Seul le **nombre** d'emplacements compte : 21 au maximum produisent.",
	"",
}
local function T(head, rows)
	table.insert(md, "| " .. table.concat(head, " | ") .. " |")
	local sep = {}
	for i = 1, #head do
		sep[i] = "---"
	end
	table.insert(md, "|" .. table.concat(sep, "|") .. "|")
	for _, r in rows do
		table.insert(md, "| " .. table.concat(r, " | ") .. " |")
	end
	table.insert(md, "")
end

-- 2. par rareté (moyenne des espèces)
table.insert(md, "## 1. Revenu par rareté de dragon (moyenne des espèces, œuf Petit, mutation Normale)")
table.insert(md, "")
local rows = {}
for _, r in RORDER do
	local n, a, b, c1, c2, tr = 0, 0, 0, 0, 0, 0
	for _, sp in D.dragons do
		if sp.rarity == r then
			n += 1
			local m1, _, t1 = perMin(sp)
			a += m1
			tr += t1
			b += perMin(sp, { level = 30, speedLevel = 12 })
			c1 += totalUp("Level", 29, sp)
			c2 += totalUp("Speed", 12, sp)
		end
	end
	if n > 0 then
		local w = where[r] or {}
		table.insert(
			rows,
			{
				RNAME[r],
				tostring(n),
				"×" .. RAR[r],
				string.format("%.1f s", tr / n),
				fmt(a / n),
				fmt(b / n),
				string.format("×%.1f", (b / n) / (a / n)),
				fmt(c1 / n),
				fmt(c2 / n),
				string.format("%.0f min", (c1 + c2) / n / ((b - a) / n)),
				(#w > 0 and (w[1] .. "–" .. w[#w]) or "—"),
			}
		)
	end
end
T(
	{
		"Rareté",
		"Espèces",
		"Mult.",
		"Trajet",
		"Pièces/min niv. 1",
		"Niv. 30 + vitesse 12",
		"Gain",
		"Coût niv. 30",
		"Coût vitesse 12",
		"Rentabilité des améliorations",
		"Biomes (œufs)",
	},
	rows
)
table.insert(
	md,
	"Les améliorations individuelles coûtent proportionnellement à la rareté : leur durée de rentabilité est **la même pour toutes les raretés**. Un dragon Commun amélioré (×"
		.. string.format("%.1f", (perMin(D.dragons[1], { level = 30, speedLevel = 12 })) / perMin(D.dragons[1]))
		.. ") reste loin d'un dragon de rareté supérieure non amélioré (×2,5 à ×40 par rang)."
)
table.insert(md, "")

-- 3. multiplicateurs
local ref = D.dragons[1]
local base = perMin(ref)
table.insert(md, "## 2. Multiplicateurs (dragon de référence : " .. ref.name .. ", " .. fmt(base) .. " pièces/min)")
table.insert(md, "")
rows = {}
for _, s in EG.sizes do
	table.insert(
		rows,
		{
			"Taille " .. s.id,
			string.format("×%.2f", perMin(ref, { size = s.id }) / base),
			s.spawnPercent .. " % des œufs",
		}
	)
end
for _, m in MU.mutations do
	table.insert(
		rows,
		{
			"Mutation " .. m.id,
			string.format("×%.2f", perMin(ref, { mut = m.id }) / base),
			string.format(
				"prod ×%s, vol ×%s, puissance +%s ; %s %%",
				m.mult,
				m.speedMult or 1,
				m.powerBonus or 0,
				m.naturalChancePercent or "—"
			),
		}
	)
end
for _, lv in { 5, 10, 20, 30 } do
	table.insert(
		rows,
		{
			"Niveau " .. lv,
			string.format("×%.2f", perMin(ref, { level = lv }) / base),
			"coût cumulé " .. fmt(totalUp("Level", lv - 1, ref)) .. " (Commun Petit)",
		}
	)
end
for _, lv in { 4, 8, 12 } do
	table.insert(
		rows,
		{
			"Vitesse de vol " .. lv,
			string.format("×%.2f", perMin(ref, { speedLevel = lv }) / base),
			"coût cumulé " .. fmt(totalUp("Speed", lv, ref)),
		}
	)
end
for _, lv in { 10, 20, 40 } do
	table.insert(
		rows,
		{ "Valeur des orbes niv. " .. lv, string.format("×%.2f", perMin(ref, { sell = lv }) / base), "global" }
	)
end
for _, rb in { 1, 5, 12, 24, 46 } do
	table.insert(
		rows,
		{ "Renaissance " .. rb, string.format("×%.2f", perMin(ref, { rb = rb }) / base), "global, permanent" }
	)
end
table.insert(rows, { "Nuit", string.format("×%.2f", perMin(ref, { night = true }) / base), "1 min sur 6" })
table.insert(rows, { "Amis (3)", string.format("×%.2f", 1 + GC.Friends.MaxBonus), "global" })
T({ "Facteur", "Effet sur le revenu", "Remarque" }, rows)

-- 4. lézards
table.insert(md, "## 3. Lézards par rareté (transport des orbes vers la vente)")
table.insert(md, "")
local PATH = 34
local LZ, LO = {}, {}
local totalW = 0
for _, l in L.lizards do
	local s = LZ[l.rarity]
	if not s then
		s = { n = 0, sp = 0, cap = 0, price = 0, w = 0 }
		LZ[l.rarity] = s
	end
	s.n += 1
	s.sp += l.moveSpeed
	s.cap += l.capacity
	s.price += l.price
	s.w += l.rollWeight
	totalW += l.rollWeight
end
rows = {}
for _, r in RORDER do
	local s = LZ[r]
	if s then
		local sp, cap = s.sp / s.n, s.cap / s.n
		local rate = cap / (2 * PATH / sp + 0.5) * 60
		local dragonsServis = rate / (60 / ref.baseStats.tripSeconds)
		table.insert(
			rows,
			{
				RNAME[r],
				tostring(s.n),
				string.format("%.1f", sp),
				string.format("%.1f", cap),
				string.format("%.0f orbes/min", rate),
				string.format("%.1f", dragonsServis),
				fmt(s.price / s.n),
				string.format("%.3g %%", 100 * s.w / totalW),
			}
		)
	end
end
T(
	{
		"Rareté",
		"Espèces",
		"Vitesse",
		"Capacité",
		"Débit (sans amélioration)",
		"Dragons servis (trajet 9 s)",
		"Prix moyen",
		"Chance au Roll (niv. 0)",
	},
	rows
)
table.insert(
	md,
	"Le revenu réel est **le plus petit** entre la production des dragons et le débit des lézards (plus la vente à la main). Débit ×(1 + 8 % × niveau « Vitesse des lézards », max "
		.. U.LizardHarvestSpeed.Max
		.. ")."
)
table.insert(md, "")

-- 5. coûts
table.insert(md, "## 4. Coûts")
table.insert(md, "")
rows = {}
for n = 3, GC.Base.MaxProductionSlots, 3 do
	local r = { "Emplacement " .. n }
	for _, rb in { 0, 5, 10, 20 } do
		table.insert(
			r,
			fmt(
				E.slotPrice(
					n,
					GC.Base.StartingProductionSlots,
					GC.Base.SlotBasePrice,
					GC.Base.SlotPriceGrowth,
					rb,
					GC.Base.SlotRebirthPriceIncrease
				)
			)
		)
	end
	table.insert(rows, r)
end
T({ "Emplacement", "R0", "R5", "R10", "R20" }, rows)
rows = {}
for id, u in U do
	if u.Base and u.Growth and not u.UsesSlotPricing then
		local tot = 0
		for i = 0, u.Max - 1 do
			tot += E.upgradeCost(u.Base, u.Growth, i)
		end
		table.insert(
			rows,
			{
				u.Name or id,
				fmt(E.upgradeCost(u.Base, u.Growth, 0)),
				fmt(E.upgradeCost(u.Base, u.Growth, math.min(9, u.Max - 1)))
					.. (if u.Max < 10 then " (niv. " .. u.Max .. ")" else ""),
				fmt(E.upgradeCost(u.Base, u.Growth, u.Max - 1)),
				tostring(u.Max),
				fmt(tot),
			}
		)
	end
end
table.sort(rows, function(a, b)
	return a[1] < b[1]
end)
T({ "Amélioration globale", "Niv. 1", "Niv. 10", "Dernier niveau", "Max", "Total" }, rows)
rows = {}
local cum = 0
local RB = GC.Rebirth
for r = 0, 24 do
	local c = E.rebirthCost(r, RB.BaseCost, RB.CostGrowth, RB.MinCostGrowth, RB.CostGrowthDecay)
	cum += c
	if r < 12 or r % 4 == 3 then
		table.insert(
			rows,
			{
				"R" .. (r + 1),
				fmt(c),
				fmt(cum),
				tostring(
					E.rebirthRequiredSlots(
						r,
						RB.RequiredSlotsBase,
						RB.RequiredSlotsPerRebirth,
						GC.Base.MaxProductionSlots
					)
				),
				string.format("×%.1f", 1 + (r + 1) * RB.MultiplierPerRebirth),
			}
		)
	end
end
T({ "Renaissance", "Coût", "Cumul", "Emplacements exigés", "Multiplicateur après" }, rows)
fs.writeFile(OUT .. "/TABLEAUX_ECONOMIE.md", table.concat(md, "\n"))
print("ok", #D.dragons, "espèces")
