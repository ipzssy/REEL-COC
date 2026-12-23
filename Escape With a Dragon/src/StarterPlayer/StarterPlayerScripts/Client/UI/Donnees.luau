--!strict
-- Tout ce que l'interface affiche, calculé avec les mêmes formules que le serveur (Economy, MutationStats, DragonRoles).
-- Aucun chiffre n'est inventé ici ; le serveur reste seul à décider.
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local Shared = game.ReplicatedStorage.Shared
local GameConfig = require(Shared.Config.GameConfig)
local Catalog = require(Shared.Catalog)
local SpeedBonus = require(game.ReplicatedStorage.Shared.Logic.SpeedBonus)
local RollSocles = require(game.ReplicatedStorage.Shared.Logic.RollSocles)
local PisteDraconique = require(game.ReplicatedStorage.Shared.Logic.PisteDraconique)
local CFG_PISTE = require(game.ReplicatedStorage.Shared.Config.PisteDraconique) :: any
local DayNight = require(Shared.Logic.DayNight)
local DragonRoles = require(Shared.Logic.DragonRoles)
local Assistance = require(Shared.Logic.Assistance)
local ProductionMonture = require(Shared.Logic.ProductionMonture)
local Economy = require(Shared.Logic.Economy)
local EconomieActive = require(Shared.EconomieActive)
local EggFamilies = require(Shared.Logic.EggFamilies)
local MutationStats = require(Shared.Logic.MutationStats)
local Transport = require(Shared.Logic.Transport)
local Sensations = require(Shared.Config.Sensations)

local Donnees = {}

-- ===== écriture française =====
function Donnees.virgule(v: any): string
	return (string.gsub(tostring(v), "%.", ","))
end
-- « 53,5 K »
function Donnees.fmt(n: number): string
	return Economy.texte(n)
end
function Donnees.dec(n: number, d: number): string
	return Donnees.virgule(string.format("%." .. d .. "f", n))
end
-- « 12 500 » : nombre entier écrit en entier, milliers séparés
function Donnees.milliers(n: number): string
	local s, k = string.format("%d", math.floor(n + 0.5)), 1
	while k > 0 do
		s, k = string.gsub(s, "^(-?%d+)(%d%d%d)", "%1 %2")
	end
	return s
end
-- sans zéro inutile : 22,8 · 48
function Donnees.net(n: number): string
	return Donnees.virgule(string.format("%.4g", math.floor(n * 10 + 0.5) / 10))
end
function Donnees.pct(x: number): string
	return Donnees.virgule(string.format("%.4g", x * 100)) .. " %"
end
-- jamais « 0 % » pour une chance réelle mais très faible
function Donnees.chance(p: number): string
	local v = p * 100
	if v <= 0 then
		return "0 %"
	elseif v >= 1 then
		return Donnees.dec(v, 1) .. " %"
	elseif v >= 0.01 then
		return Donnees.dec(v, 2) .. " %"
	end
	local n = 1 / p
	return "1 sur " .. (if n < 1e6 then Donnees.milliers(n) else Donnees.fmt(math.floor(n + 0.5)))
end
function Donnees.duree(s: number): string
	s = math.max(0, math.ceil(s))
	if s >= 3600 then
		return string.format("%d h %02d", s // 3600, (s % 3600) // 60)
	end
	return string.format("%d:%02d", s // 60, s % 60)
end
function Donnees.pluriel(n: number, mot: string): string
	return n .. " " .. mot .. (if n > 1 then "s" else "")
end

local ACCENTS: { [string]: string } = {
	Lumiere = "Lumière",
	Tenebres = "Ténèbres",
	Neant = "Néant",
	Metal = "Métal",
	Quadrupede = "Quadrupède",
	Behemoth = "Béhémoth",
	Amphiptere = "Amphiptère",
}
function Donnees.nom(id: string): string
	return ACCENTS[id] or id
end
function Donnees.rarete(id: string): string
	local r = Catalog.Rarities[id]
	return if r then r.name else id
end
function Donnees.mutation(id: string): string
	local m = Catalog.Mutations[id]
	return if m then m.name else id
end
function Donnees.taille(id: string): string
	local t = Catalog.Sizes[id]
	return if t then t.name else id
end
function Donnees.biome(id: string): string
	for _, b in Catalog.Biomes do
		if b.id == id then
			return b.name
		end
	end
	return id
end
-- « Royaume glacé » et image de la famille d'un œuf
function Donnees.oeuf(eggId: string): (string, string)
	local e = Catalog.Eggs[eggId]
	local biome = string.sub(eggId, 5)
	return if e and e.biome then Donnees.biome(e.biome) elseif e then e.name else eggId,
		"O_" .. EggFamilies.ofBiome(biome)
end
-- nom complet, avec l'article du biome : « Œuf de la Prairie enchantée »
local ARTICLES = { "de la", "de la", "du", "du", "du", "des", "de la", "des", "du", "des", "du", "de la" }
function Donnees.nomOeuf(eggId: string): string
	local e = Catalog.Eggs[eggId]
	local nom = Donnees.oeuf(eggId)
	local article = if e and e.biomeIndex then ARTICLES[e.biomeIndex] else nil
	return if article then `Œuf {article} {nom}` else nom
end
local numeros: { [string]: number } = {}
for i, d in Catalog.DragonList do
	numeros["D" .. d.id] = i
end
for i, l in Catalog.LizardList do
	numeros["L" .. l.id] = i
end
function Donnees.numero(genre: string, id: string): number
	return numeros[genre .. id] or 0
end
function Donnees.ordre(rarete: string): number
	local r = Catalog.Rarities[rarete]
	return if r then r.order else 1
end

-- ===== temps =====
function Donnees.maintenant(): number
	return Workspace:GetServerTimeNow()
end
function Donnees.jourNuit(): (boolean, number, number) -- nuit ?, secondes restantes, part écoulée
	local dn = GameConfig.DayNight
	local st = DayNight.forced( -- Admin (monde.cycle) : jour/nuit imposé
		DayNight.state(Donnees.maintenant(), dn.CycleSeconds, dn.DaySeconds),
		game.ReplicatedStorage:GetAttribute("AdminCycle")
	)
	local total = if st.isNight then dn.CycleSeconds - dn.DaySeconds else dn.DaySeconds
	return st.isNight, st.timeLeft, 1 - st.timeLeft / total
end

-- ===== dragons =====
export type Vue = {
	orbe: number,
	trajet: number,
	vitesse: number,
	parMin: number,
	orbesMin: number,
	puissance: number,
	coutNiveau: number?,
	coutVitesse: number?,
}
function Donnees.multiplicateurVente(s: { [string]: any }): number
	local b = s.indexBonus
	return (1 + (s.upgrades.OrbSellValue or 0) * GameConfig.Upgrades.OrbSellValue.PerLevel)
		* (1 + s.rebirths * GameConfig.Rebirth.MultiplierPerRebirth)
		* (1 + (s.friendBonus or 0))
		* (1 + (if b then b.money else 0))
		* (1 + (if b then b.production else 0))
end
-- de jour ; la nuit, la production est doublée
function Donnees.vue(s: { [string]: any }, d: { [string]: any }): Vue
	local sp = Catalog.Dragons[d.species]
	local size = Catalog.Sizes[d.size]
	local mutation = Catalog.Mutations[d.mutation]
	local rar = Catalog.Rarities[sp.rarity].productionMult
	local taille = if size then size.powerMult else 1
	local puissance = MutationStats.power(d.power or 0, mutation)
	local brut = Economy.orbValue({
		species = d.species,
		level = d.level or 1,
		sizeMult = taille,
		mutation = d.mutation,
		power = puissance,
	}, {
		rarityMult = rar,
		mutationMult = if mutation then mutation.mult else 1,
		baseProduction = sp.baseStats.baseProduction,
		sellUpgradeLevel = 0,
		sellPerLevel = 0,
		rebirths = 0,
		rebirthPerLevel = 0,
		friendBonus = 0,
		boostMult = 1,
		indexBonus = 0,
	})
	local du = GameConfig.DragonUpgrades
	local vitesse =
		Economy.dragonSpeed(MutationStats.speed(sp.baseStats.speed, mutation), d.speedLevel or 0, du.Speed.PerLevel)
	local trajet =
		Economy.tripSeconds(sp.baseStats.tripSeconds, vitesse, GameConfig.Production.ReferenceSpeed, false, 1)
	local orbe = brut * Donnees.multiplicateurVente(s)
	local ni, vi = (d.level or 1) - 1, d.speedLevel or 0
	return {
		orbe = orbe,
		trajet = trajet,
		vitesse = vitesse,
		parMin = orbe * 60 / trajet,
		orbesMin = 60 / trajet,
		puissance = puissance,
		coutNiveau = if ni < du.Level.Max
			then Economy.dragonUpgradeCost(du.Level.Base, du.Level.Growth, ni, rar, taille)
			else nil,
		coutVitesse = if vi < du.Speed.Max
			then Economy.dragonUpgradeCost(du.Speed.Base, du.Speed.Growth, vi, rar, taille)
			else nil,
	}
end
export type Dragon = { uid: string, d: any, sp: Catalog.Dragon, v: Vue, rang: number }
function Donnees.dragons(s: { [string]: any }): { Dragon }
	local l: { Dragon } = {}
	for uid, d in s.dragons do
		local sp = Catalog.Dragons[d.species]
		if sp then
			table.insert(l, { uid = uid, d = d, sp = sp, v = Donnees.vue(s, d), rang = Catalog.rarityRank(sp.rarity) })
		end
	end
	return l
end
-- part de sa production qu'un dragon donne en ce moment : 1 dans un habitat, moins pour la monture, 0 en réserve
-- (V324 corrections, même règle que le serveur : Shared/Logic/ProductionMonture)
function Donnees.partProduction(s: { [string]: any }): (Dragon) -> number
	local monte = if s.mounted then Players.LocalPlayer:GetAttribute("MontureDepart") else nil
	local uidM = ProductionMonture.uid(s.dragons, if type(monte) == "string" then monte else nil)
	return function(e: Dragon): number
		return if e.d.slot then 1 elseif e.uid == uidM then GameConfig.Production.MontureRatio else 0
	end
end
function Donnees.production(s: { [string]: any }): (number, number, number) -- pièces/min, orbes/min, dragons posés
	local t, o, n = 0, 0, 0
	local part = Donnees.partProduction(s)
	for _, e in Donnees.dragons(s) do
		local k = part(e)
		t += e.v.parMin * k
		o += e.v.orbesMin * k
		n += if e.d.slot then 1 else 0
	end
	return t, o, n
end
function Donnees.placeLibre(s: { [string]: any }): number?
	local pris = {}
	if s.perchoir then
		pris[s.perchoir] = true -- il attend le dragon de départ, en balade avec le joueur (F334)
	end
	for _, d in s.dragons do
		if d.slot then
			pris[d.slot] = true
		end
	end
	for i = 1, s.productionSlots do
		if not pris[i] then
			return i
		end
	end
	return nil
end

-- ===== compagnons et montures =====
Donnees.STATS = {
	strength = { "Force", "strength", Color3.fromHex("f2404f") },
	speed = { "Vitesse", "speedPlayer", Color3.fromHex("f2c200") },
	luck = { "Chance", "chance", Color3.fromHex("12a474") },
} :: { [string]: { any } }
function Donnees.compagnon(d: { [string]: any }): (string, number)
	local sp = Catalog.Dragons[d.species]
	local cfg = GameConfig.Companions
	return cfg.Stat[sp.archetype] or "luck",
		DragonRoles.companionValue(Catalog.rarityRank(sp.rarity), Catalog.mutationRank(d.mutation), cfg)
end
-- selle achetée et choisie (nil : aucune)
function Donnees.selleAchetee(s: { [string]: any }): any
	for _, z in GameConfig.Saddles do
		if z.id == s.saddle and (s.saddles or {})[z.id] then
			return z
		end
	end
	return nil
end
-- le harnais d'apprenti gratuit ne va qu'au dragon de départ (même règle que le serveur : Shared/Logic/MontureDepart)
function Donnees.harnaisVa(d: { [string]: any }): boolean
	-- V324 : drapeau du dragon de départ
	return Sensations.Monture.Depart.Actif and (d.depart == true or d.species == GameConfig.StarterDragon)
end
-- selle portée par la monture actuelle
function Donnees.selle(s: { [string]: any }): any
	local equipee = Donnees.selleAchetee(s)
	local _, d = Donnees.monture(s)
	local sp = d and Catalog.Dragons[d.species]
	if sp and Donnees.harnaisVa(d) and not (equipee and DragonRoles.fits(equipee, sp.archetype)) then
		return Sensations.Monture.Depart.Selle
	end
	return equipee
end
-- Monture choisie (rôle « mount ») ; sinon, V253 suite, le dragon de départ montable avec son harnais (attribut
-- serveur « MontureDepart », MountService.publierDepart).
function Donnees.monture(s: { [string]: any }): (string?, any)
	for uid, d in s.dragons do
		if DragonRoles.roleOf(d) == "mount" then
			return uid, d
		end
	end
	local uid = Players.LocalPlayer:GetAttribute("MontureDepart")
	if type(uid) == "string" and s.dragons[uid] then
		return uid, s.dragons[uid]
	end
	return nil, nil
end
-- Vrai si la monture actuelle est le dragon de départ monté sans rôle (balade : il quitte son habitat).
function Donnees.montureDepart(s: { [string]: any }): boolean
	local uid = Players.LocalPlayer:GetAttribute("MontureDepart")
	local d = if type(uid) == "string" then s.dragons[uid] else nil
	return d ~= nil and DragonRoles.roleOf(d) ~= "mount"
end
-- Image d'une selle (le harnais d'apprenti reprend celle de son modèle visuel).
function Donnees.imageSelle(z: any): string
	if z.id == Sensations.Monture.Depart.Selle.id then
		return "S_" .. Sensations.Monture.Depart.VisuelSelle
	end
	return "S_" .. z.id
end

-- vitesse à pied, hors monture (même calcul que Session.speedBonus)
-- V318 : bonus = max(vitesse achetée avant V318, vitesse de la Piste draconique), comme le serveur
local function bonusVitesse(s: { [string]: any }, niveauxPiste: number, avecOeuf: boolean): number
	local t = s.training
	local achetee = ((s.upgrades or {}).Speed or 0) * GameConfig.Upgrades.Speed.PerLevel
	local piste = PisteDraconique.vitesse(
		(if type(s.piste) == "table" then s.piste.level or 0 else 0) + niveauxPiste,
		if t then SpeedBonus.trainingFlat(t.level or 0, GameConfig.Training :: any) else 0,
		CFG_PISTE
	) * (if avecOeuf then CFG_PISTE.VitesseAvecOeuf else 1)
	return math.max(achetee, piste)
end
Donnees.bonusVitesse = bonusVitesse

function Donnees.vitesseAPied(s: { [string]: any }, avecOeuf: boolean?): number
	local plat = GameConfig.Player.BaseWalkSpeed + bonusVitesse(s, 0, avecOeuf == true)
	local i, c = s.indexBonus, s.companionBonus
	-- lézards explorateurs, comme le serveur (Session.freeSpeed) : bonus réduit avec un œuf
	local e = (s.explorerBonus or 0) * (if avecOeuf then (GameConfig.Explorers :: any).WithEgg else 1)
	return plat * (1 + (if i then i.speed else 0) + (if c then c.speed else 0)) * (1 + e)
end

-- ===== lézards =====
function Donnees.placesLezards(s: { [string]: any }): number
	local l = GameConfig.Lizards
	return math.min(l.MaxActiveSlots, l.StartingActiveSlots + (s.upgrades.LizardSlots or 0))
end
-- multiplicateur de vitesse des lézards (même calcul que LizardService.legSeconds)
function Donnees.bonusRecolte(s: { [string]: any }): number
	return 1
		+ (s.upgrades.LizardHarvestSpeed or 0) * GameConfig.Upgrades.LizardHarvestSpeed.PerLevel
		+ (if s.indexBonus then s.indexBonus.harvest else 0)
end
-- même choix que le serveur : les meilleurs débits travaillent, sauf ceux mis au repos par le joueur
function Donnees.lezards(s: { [string]: any }): ({ any }, { any }, { any })
	local l, explo = {}, {}
	for uid, e in s.lizards do
		local sp = Catalog.Lizards[e.species]
		if sp and e.role == "explorer" then -- phase 9 : explorateurs à part (jamais récolteurs)
			table.insert(explo, { uid = uid, sp = sp, niveau = e.level or 0 })
		elseif sp then
			table.insert(l, { uid = uid, sp = sp, repos = e.rest == true, score = sp.capacity * sp.moveSpeed })
		end
	end
	table.sort(l, function(a, b)
		return if a.score ~= b.score then a.score > b.score else a.uid < b.uid
	end)
	local actifs, repos, n = {}, {}, Donnees.placesLezards(s)
	for _, e in l do
		table.insert(if not e.repos and #actifs < n then actifs else repos, e)
	end
	table.sort(explo, function(a, b)
		return a.uid < b.uid
	end)
	return actifs, repos, explo
end

-- Phase 9 : explorateurs (mêmes formules que le serveur, Shared/Logic/SpeedBonus)
function Donnees.placesExplorateurs(s: { [string]: any }): number
	return SpeedBonus.explorerSlots(s.explorerSlots or 0, GameConfig.Explorers :: any)
end
function Donnees.bonusExplorateur(e: any): number
	return SpeedBonus.explorerValue(Catalog.rarityRank(e.sp.rarity), e.niveau, GameConfig.Explorers :: any)
end

-- ===== œufs =====
export type Oeuf = { uid: string, e: any }
-- prêts d'abord, puis en incubation, puis par rareté
function Donnees.oeufs(s: { [string]: any }): { Oeuf }
	local l: { Oeuf } = {}
	for uid, e in s.eggs do
		table.insert(l, { uid = uid, e = e })
	end
	table.sort(l, function(a, b)
		local ia, ib = a.e.state == "incubating", b.e.state == "incubating"
		if ia ~= ib then
			return ia
		elseif ia and a.e.readyAt ~= b.e.readyAt then
			return a.e.readyAt < b.e.readyAt
		end
		local ra, rb = Donnees.ordre(a.e.rarityHint), Donnees.ordre(b.e.rarityHint)
		return if ra ~= rb then ra > rb else a.uid < b.uid
	end)
	return l
end

-- ===== prix =====
-- niveau, maximum et coût de la prochaine amélioration du panneau
function Donnees.amelioration(s: { [string]: any }, id: string): (number, number, number)
	local u = GameConfig.Upgrades[id]
	local b = GameConfig.Base
	if id == "ProductionSlots" then
		return s.productionSlots - b.StartingProductionSlots,
			u.Max,
			Economy.slotPrice(
				s.productionSlots + 1,
				b.StartingProductionSlots,
				b.SlotBasePrice,
				b.SlotPriceGrowth,
				s.rebirths,
				b.SlotRebirthPriceIncrease
			)
	end
	local n = s.upgrades[id] or 0
	return n, u.Max, EconomieActive.coutAmelioration(id, u, n) -- CQ V3 : même formule que le serveur
end
-- achat par 1, par 5 ou au maximum (99) : nombre réellement achetable (au moins 1) et prix total
-- valeur affichée d'une amélioration au niveau n (écran « La forge » et panneaux physiques)
function Donnees.valeurAmelioration(id: string, n: number): string
	local u = (GameConfig.Upgrades :: any)[id]
	if id == "LizardSlots" then
		return tostring(GameConfig.Lizards.StartingActiveSlots + n)
	elseif id == "ProductionSlots" then
		return tostring(GameConfig.Base.StartingProductionSlots + n)
	elseif id == "RollSlots" then
		return tostring(GameConfig.Roll.StartingRollSlots + n)
	elseif id == "RollLuck" then -- 2026-12-18 nuit : multiplicateur de chance par rang de rareté (×1,08…)
		return RollSocles.texteChance(n * GameConfig.Roll.LuckPerLevel)
	elseif u.Unit == "%" then
		return "+" .. math.floor(n * u.PerLevel * 100 + 0.5) .. " %"
	end
	return "+" .. Donnees.net(n * u.PerLevel)
end

function Donnees.achats(s: { [string]: any }, id: string, voulu: number): (number, number)
	local n, max = Donnees.amelioration(s, id)
	local total, k = 0, 0
	local copie = table.clone(s)
	copie.upgrades = table.clone(s.upgrades)
	while k < voulu and n + k < max do
		copie.upgrades[id] = n + k
		copie.productionSlots = s.productionSlots + (if id == "ProductionSlots" then k else 0)
		local _, _, cout = Donnees.amelioration(copie, id)
		if voulu >= 99 and k > 0 and total + cout > s.money then -- « Max » : autant que l'argent le permet
			break
		end
		total += cout
		k += 1
	end
	return k, total
end
function Donnees.rebirth(s: { [string]: any }): (number, number) -- coût, places exigées
	local rb = GameConfig.Rebirth
	return Economy.rebirthCost(s.rebirths, rb.BaseCost, rb.CostGrowth, rb.MinCostGrowth, rb.CostGrowthDecay),
		Economy.rebirthRequiredSlots(
			s.rebirths,
			rb.RequiredSlotsBase,
			rb.RequiredSlotsPerRebirth,
			GameConfig.Base.MaxProductionSlots
		)
end

-- ===== Index =====
Donnees.BONUS = {
	money = "Argent",
	speed = "Vitesse",
	luck = "Chance",
	strength = "Force",
	incubation = "Incubation",
	harvest = "Récolte",
	production = "Production",
} :: { [string]: string }
function Donnees.bonus(r: { stat: string, value: number }): string
	return (Donnees.BONUS[r.stat] or r.stat) .. " +" .. Donnees.pct(r.value)
end
-- audit F53 : prochain achat utile (Assistance.achat), montré par l'objectif du HUD tant qu'il en reste un
function Donnees.prochainAchat(s: { [string]: any }): any
	local sansHabitat, occupes, lezards = 0, 0, 0
	for _, d in s.dragons do
		local role = DragonRoles.roleOf(d)
		if role == "producer" or (s.mounted and d.depart) then
			occupes += 1
		elseif role == "none" then
			sansHabitat += 1
		end
	end
	for _ in s.lizards do
		lezards += 1
	end
	local prix: { [string]: number } = {}
	for _, id in { "ProductionSlots", "OrbSellValue", "LizardHarvestSpeed", "LizardSlots", "RollSlots", "RollLuck" } do
		local n, max, cout = Donnees.amelioration(s, id)
		if n < max then
			prix[id] = cout
		end
	end
	local attendent, vides = Assistance.habitats(tonumber(s.productionSlots) or 0, occupes, sansHabitat)
	local etat, _, debit = Donnees.transport(s)
	local id, cout = Assistance.achat({
		sansHabitat = attendent,
		libres = vides,
		deborde = etat ~= "ok" and debit > 0, -- tous au repos : les rendre plus rapides ne changerait rien
		lezards = lezards,
		actifs = Donnees.placesLezards(s),
		prix = prix,
	})
	if not id then
		return nil
	end
	local nom = if id == "ProductionSlots" then "un habitat de plus" else (GameConfig.Upgrades :: any)[id].Name
	return { achat = id, nom = nom, cout = cout, argent = s.money }
end

-- prochaine rareté à compléter : objectif du HUD quand il n'y a plus rien à acheter
function Donnees.objectif(s: { [string]: any }): any
	local mieux, part = nil, -1
	for _, c in s.indexProgress or {} do
		if not c.done and Catalog.Rarities[c.label] and c.found / c.total > part then
			mieux, part = c, c.found / c.total
		end
	end
	return mieux
end

-- vitesse à pied AVEC un œuf (hors poids) et force, avec dv niveaux de PISTE (V318 ; avant : niveaux de Vitesse
-- achetés) et df niveaux de Force de plus (menu Améliorer, indicateur de vol)
function Donnees.mesuresPortage(s: any, dv: number, df: number): (number, number, number)
	local function bonus(stat: string): number
		return ((s.indexBonus or {})[stat] or 0) + ((s.companionBonus or {})[stat] or 0)
	end
	local nf = Donnees.amelioration(s, "Strength") + df
	local flat = bonusVitesse(s, dv, true) -- vitesse AVEC un œuf (Session.speedBonus)
	local v = (GameConfig.Player.BaseWalkSpeed + flat) * (1 + bonus("speed"))
	v *= 1 + (s.explorerBonus or 0) * (GameConfig.Explorers :: any).WithEgg
	local f = (5 + nf * GameConfig.Upgrades.Strength.PerLevel) * (1 + bonus("strength"))
	return v, f, nf
end

-- CQ final phase 1 : production (orbes/min, nuit comprise) et débit des lézards actifs (orbes/min) ; état du transport
local LONGUEUR = GameConfig.Lizards.TrajetReference
function Donnees.transport(s: { [string]: any }): (string, number, number)
	local _, orbes = Donnees.production(s)
	if Donnees.jourNuit() then
		orbes *= GameConfig.DayNight.NightProductionMult
	end
	local actifs = Donnees.lezards(s)
	local bonus = Donnees.bonusRecolte(s)
	local debit = 0
	for _, e in actifs do
		debit += Transport.debitMin(e.sp.capacity, e.sp.moveSpeed, bonus, LONGUEUR)
	end
	return Transport.etat(orbes, debit), orbes, debit
end

return Donnees
