--!nocheck
-- Simulation de progression d'un joueur GRATUIT (phase 6), déterministe, avec les VRAIES formules (Economy) et les
-- VRAIES valeurs (GameConfig, catalogues JSON). Utilisée par tests/progression.spec.luau (assertions sur la courbe)
-- et par tools/sim_progression.luau (rapport lisible). Hypothèses (toutes PROVISOIRES, voir ECONOMY.md) :
--  * jeu actif ; le joueur alterne chasse aux œufs et vente manuelle quand ses incubateurs sont pleins ;
--  * un vol d'œuf dans le biome b prend 30 + 22·b s ; biome atteignable si la vitesse de portage dépasse
--    90 % de la vitesse du gardien (le rugissement de réveil donne l'avance) ;
--  * incubation selon EGG_DATABASE (interpolation géométrique petit -> gros), 3 incubateurs, jour/nuit moyennés ;
--  * achats gloutons par délai de rentabilité ; Renaissance dès que coût et emplacements sont réunis.
local fs = require("@lune/fs")
local serde = require("@lune/serde")
local GC = require("../src/ReplicatedStorage/Shared/Config/GameConfig")
local E = require("../src/ReplicatedStorage/Shared/Logic/Economy")

local function load(f)
	return serde.decode("json", fs.readFile(f))
end
local D, L, EG = load("DRAGON_DATABASE.json"), load("LIZARD_DATABASE.json"), load("EGG_DATABASE.json")

local RAR = {}
for i, r in D.rarities do
	RAR[r.id] = { mult = r.productionMult, rank = i }
end
-- moyenne des statistiques par rareté (dragons et lézards)
local DSTAT, LSTAT = {}, {}
for _, d in D.dragons do
	local s = DSTAT[d.rarity] or { n = 0, prod = 0, power = 0, speed = 0, trip = 0 }
	s.n += 1
	s.prod += d.baseStats.baseProduction
	s.power += d.baseStats.power
	s.speed += d.baseStats.speed
	s.trip += d.baseStats.tripSeconds
	DSTAT[d.rarity] = s
end
for _, s in DSTAT do
	s.prod /= s.n
	s.power /= s.n
	s.speed /= s.n
	s.trip /= s.n
end
for _, l in L.lizards do
	local s = LSTAT[l.rarity] or { n = 0, speed = 0, cap = 0, price = l.price, weight = l.rollWeight }
	s.n += 1
	s.speed += l.moveSpeed
	s.cap += l.capacity
	LSTAT[l.rarity] = s
end
local LORDER = {}
for _, r in D.rarities do
	local s = LSTAT[r.id]
	if s then
		s.speed /= s.n
		s.cap /= s.n
		table.insert(LORDER, r.id)
	end
end
local totalW = 0
for _, id in LORDER do
	totalW += LSTAT[id].weight * LSTAT[id].n
end

local PATH = 34 -- studs entre collecteur et vente (Layout)
local SIZES = EG.sizes

-- générateur congruentiel (déterministe, indépendant de la plateforme)
local function rng(seed)
	local x = seed
	return function()
		x = (x * 1103515245 + 12345) % 2147483648
		return x / 2147483648
	end
end

local function pickWeighted(weights, r)
	local total = 0
	for _, w in weights do
		total += w
	end
	local acc = r * total
	for k, w in weights do
		acc -= w
		if acc <= 0 then
			return k
		end
	end
	local last
	for k in weights do
		last = k
	end
	return last
end

local Sim = {}

function Sim.run(opts)
	opts = opts or {}
	local maxHours = opts.maxHours or 40
	local targetRebirths = opts.targetRebirths or 5
	local rand = rng(opts.seed or 7)
	local U = GC.Upgrades
	local st = {
		money = 0,
		slots = GC.Base.StartingProductionSlots,
		rebirths = 0,
		up = {},
		dragons = {},
		lizards = { { rarity = "Commun" } }, -- lézard de départ
		incub = {}, -- fins d'incubation
		eggTimer = 0,
	}
	local function lvl(id)
		return st.up[id] or 0
	end
	local function newDragon(rarity, sizeIdx)
		local s = DSTAT[rarity]
		return {
			rarity = rarity,
			size = SIZES[sizeIdx].powerMult,
			prod = s.prod,
			power = s.power,
			speed = s.speed,
			trip = s.trip,
			level = 1,
			speedLevel = 0,
		}
	end
	table.insert(st.dragons, newDragon("Commun", 1)) -- dragon de départ
	local function orbValue(d)
		return E.orbValue({ species = "", level = d.level, sizeMult = d.size, mutation = "Normal", power = d.power }, {
			rarityMult = RAR[d.rarity].mult,
			mutationMult = 1,
			baseProduction = d.prod,
			sellUpgradeLevel = lvl("OrbSellValue"),
			sellPerLevel = U.OrbSellValue.PerLevel,
			rebirths = st.rebirths,
			rebirthPerLevel = GC.Rebirth.MultiplierPerRebirth,
			friendBonus = 0,
			boostMult = 1,
			indexBonus = 0,
		})
	end
	local function tripOf(d)
		local sp = E.dragonSpeed(d.speed, d.speedLevel, GC.DragonUpgrades.Speed.PerLevel)
		-- jour/nuit moyennés : 5 min ×1 et 1 min ×2 -> facteur 6/7 sur la durée
		return E.tripSeconds(d.trip, sp, GC.Production.ReferenceSpeed, false, 1) * 6 / 7
	end
	-- tri mis en cache : refait seulement quand la liste des dragons change (dirty)
	local dirty = true
	local function placed()
		if dirty then
			dirty = false
			table.sort(st.dragons, function(a, b)
				return orbValue(a) / tripOf(a) > orbValue(b) / tripOf(b)
			end)
		end
		local out = {}
		for i = 1, math.min(st.slots, #st.dragons) do
			out[i] = st.dragons[i]
		end
		return out
	end
	local function lizardRate()
		local bonus = 1 + lvl("LizardHarvestSpeed") * U.LizardHarvestSpeed.PerLevel
		local active = math.min(#st.lizards, GC.Lizards.StartingActiveSlots + lvl("LizardSlots"))
		local total = 0
		for i = 1, active do
			local s = LSTAT[st.lizards[i].rarity]
			total += s.cap / (2 * PATH / (s.speed * bonus) + 0.5)
		end
		return total
	end
	local function sortLizards()
		table.sort(st.lizards, function(a, b)
			return RAR[a.rarity].rank > RAR[b.rarity].rank
		end)
	end
	local function income()
		local prod, valueRate = 0, 0
		for _, d in placed() do
			local t = tripOf(d)
			prod += 1 / t
			valueRate += orbValue(d) / t
		end
		local hunting = #st.incub < GC.Eggs.MaxIncubators
		-- vente manuelle : sac de 15 en ~45 s quand le joueur reste à la base, ~1/5 sinon
		local manual = if hunting then 15 / 45 / 5 else 15 / 45
		local delivered = math.min(prod, lizardRate() + manual)
		local avg = if prod > 0 then valueRate / prod else 0
		return delivered * avg, prod, delivered
	end
	local function strength()
		return 5 + lvl("Strength") * U.Strength.PerLevel
	end
	local function bestBiome()
		local walk = GC.Player.BaseWalkSpeed + lvl("Speed") * U.Speed.PerLevel
		local best = 1
		for b = 1, 12 do
			local g = GC.Guardian.BaseSpeed + GC.Guardian.SpeedPerBiome * (b - 1)
			-- œuf moyen pondéré par les tailles (≈ 4,6 kg)
			local f = E.carrySpeedFactor(4.6, strength(), GC.Eggs.CarrySpeedPenaltyPerKg, GC.Eggs.MinCarrySpeedFactor)
			if walk * f >= g * 0.9 then
				best = b
			end
		end
		return best
	end
	local function incubSeconds(rarity, sizeIdx)
		local t = EG.incubationSeconds[rarity]
		local k = SIZES[sizeIdx].incubationT
		return t.small * (t.big / t.small) ^ k * 6 / 7 -- nuit ×2 moyennée
	end

	local log, milestones = {}, {}
	local function mark(key, t)
		if not milestones[key] then
			milestones[key] = t
		end
	end
	local rebirthTimes = {}
	local t, dt = 0, 2
	local maxT = maxHours * 3600
	local nextBuy = 0
	while t < maxT and st.rebirths < targetRebirths do
		-- œufs
		for i = #st.incub, 1, -1 do
			local e = st.incub[i]
			if e.done <= t then
				table.insert(st.dragons, newDragon(e.rarity, e.size))
				dirty = true
				table.remove(st.incub, i)
				-- le joueur garde ses meilleurs dragons (au-delà de 24, le surplus ne produit jamais)
				if #st.dragons > 24 then
					placed()
					table.remove(st.dragons, #st.dragons)
					dirty = true
				end
				mark("dragon_" .. e.rarity, t)
			end
		end
		if #st.incub < GC.Eggs.MaxIncubators then
			st.eggTimer += dt
			local b = bestBiome()
			if st.eggTimer >= 30 + 22 * b then
				st.eggTimer = 0
				local egg = EG.eggs[b]
				local rarity = pickWeighted(egg.rarityWeights, rand())
				local sw = {}
				for i, s in SIZES do
					sw[i] = s.spawnPercent
				end
				local size = pickWeighted(sw, rand())
				table.insert(st.incub, { rarity = rarity, size = size, done = t + incubSeconds(rarity, size) })
				mark("biome_" .. b, t)
			end
		end
		local inc, prod = income()
		st.money += inc * dt
		-- achats (toutes les 5 s)
		if t >= nextBuy then
			nextBuy = t + 20
			local reqSlots = E.rebirthRequiredSlots(
				st.rebirths,
				GC.Rebirth.RequiredSlotsBase,
				GC.Rebirth.RequiredSlotsPerRebirth,
				21
			)
			local rCost = E.rebirthCost(st.rebirths, GC.Rebirth.BaseCost, GC.Rebirth.CostGrowth)
			if st.slots >= reqSlots and st.money >= rCost then
				st.money = 0
				st.slots = GC.Base.StartingProductionSlots
				st.rebirths += 1
				table.insert(rebirthTimes, t)
				table.insert(
					log,
					string.format("%6.1f min  RENAISSANCE %d (coût %s)", t / 60, st.rebirths, E.format(rCost))
				)
			else
				local savingForRebirth = st.slots >= reqSlots
				local opts2 = {}
				local function option(name, cost, gain, apply)
					if cost and gain and gain > 0 and cost > 0 then
						table.insert(opts2, { name = name, cost = cost, payback = cost / gain, apply = apply })
					end
				end
				-- emplacement de production
				if st.slots < 21 then
					local price = E.slotPrice(
						st.slots + 1,
						GC.Base.StartingProductionSlots,
						GC.Base.SlotBasePrice,
						GC.Base.SlotPriceGrowth,
						st.rebirths,
						GC.Base.SlotRebirthPriceIncrease
					)
					local gain
					if #st.dragons > st.slots then
						st.slots += 1
						gain = income() - inc
						st.slots -= 1
					end
					-- au-delà de la condition de Renaissance, un emplacement vide reste utile pour l'atteindre
					if (not gain or gain <= 0) and st.slots < reqSlots then
						gain = math.max(inc, 1) * 0.05
					end
					option("emplacement " .. (st.slots + 1), price, gain, function()
						st.slots += 1
					end)
				end
				local function tryUpgrade(id)
					local u = U[id]
					if lvl(id) >= u.Max then
						return
					end
					local cost = E.upgradeCost(u.Base, u.Growth, lvl(id))
					st.up[id] = lvl(id) + 1
					local gain = income() - inc
					st.up[id] -= 1
					option(id, cost, gain, function()
						st.up[id] = lvl(id) + 1
					end)
				end
				tryUpgrade("OrbSellValue")
				tryUpgrade("LizardHarvestSpeed")
				-- lézard actif supplémentaire (+ un lézard commun à acheter)
				if lvl("LizardSlots") < U.LizardSlots.Max then
					local cost = E.upgradeCost(U.LizardSlots.Base, U.LizardSlots.Growth, lvl("LizardSlots"))
						+ LSTAT.Commun.price
					st.up.LizardSlots = lvl("LizardSlots") + 1
					table.insert(st.lizards, { rarity = "Commun" })
					local gain = income() - inc
					table.remove(st.lizards, #st.lizards)
					st.up.LizardSlots -= 1
					option("lézard actif", cost, gain, function()
						st.up.LizardSlots = lvl("LizardSlots") + 1
						table.insert(st.lizards, { rarity = "Commun" })
					end)
				end
				-- meilleur lézard obtenu au Roll gratuit (raretés atteignables en ~10 min de Roll)
				for _, rid in LORDER do
					local p = LSTAT[rid].weight * LSTAT[rid].n / totalW
					local worst = st.lizards[#st.lizards]
					if p >= 1 / 50 and worst and RAR[rid].rank > RAR[worst.rarity].rank then
						local old = worst.rarity
						worst.rarity = rid
						local gain = income() - inc
						worst.rarity = old
						option("lézard " .. rid, LSTAT[rid].price, gain, function()
							st.lizards[#st.lizards].rarity = rid
						end)
					end
				end
				-- améliorations individuelles des dragons placés
				for _, d in placed() do
					for _, kind in { "Level", "Speed" } do
						local u = GC.DragonUpgrades[kind]
						local idx = if kind == "Level" then d.level - 1 else d.speedLevel
						if idx < u.Max then
							local cost = E.dragonUpgradeCost(u.Base, u.Growth, idx, RAR[d.rarity].mult, d.size)
							if kind == "Level" then
								d.level += 1
							else
								d.speedLevel += 1
							end
							local gain = income() - inc
							if kind == "Level" then
								d.level -= 1
							else
								d.speedLevel -= 1
							end
							option(kind .. " dragon", cost, gain, function()
								if kind == "Level" then
									d.level += 1
								else
									d.speedLevel += 1
								end
							end)
						end
					end
				end
				-- force / vitesse : valent par le biome qu'elles débloquent ; on évalue le paquet de niveaux
				-- nécessaire pour atteindre le biome suivant (un seul niveau suffit rarement)
				for _, id in { "Strength", "Speed" } do
					local u = U[id]
					local before, base = bestBiome(), lvl(id)
					local cost, k = 0, 0
					while base + k < u.Max and k < 8 do
						cost += E.upgradeCost(u.Base, u.Growth, base + k)
						k += 1
						st.up[id] = base + k
						if bestBiome() > before then
							break
						end
					end
					local after = bestBiome()
					st.up[id] = base
					if after > before and before < 12 then
						local kk = k
						-- un biome plus profond vaut ~30 min du revenu actuel (raretés supérieures)
						option(id .. " ×" .. kk, cost, math.max(inc, 0.2) / 1800, function()
							st.up[id] = lvl(id) + kk
						end)
					end
				end
				table.sort(opts2, function(a, b)
					return a.payback < b.payback
				end)
				local horizon = if savingForRebirth then 300 else 3600
				local best = opts2[1]
				if best and best.payback <= horizon and st.money >= best.cost then
					st.money -= best.cost
					best.apply()
					dirty = true
					sortLizards()
					if #log < 400 and (best.name:sub(1, 11) == "emplacement" or best.name:sub(1, 6) == "lézard") then
						table.insert(log, string.format("%6.1f min  %s (%s)", t / 60, best.name, E.format(best.cost)))
					end
					mark("achat_1", t)
					mark(best.name, t)
				end
			end
		end
		if st.slots >= 5 then
			mark("5_emplacements", t)
		end
		t += dt
	end
	local finalInc = income()
	return {
		rebirthTimes = rebirthTimes,
		milestones = milestones,
		log = log,
		endTime = t,
		incomePerMin = finalInc * 60,
		dragons = #st.dragons,
		biome = bestBiome(),
		upgrades = st.up,
	}
end

return Sim
