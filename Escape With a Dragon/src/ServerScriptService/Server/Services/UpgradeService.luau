--!strict
-- Panneau d'améliorations (prix et effets calculés serveur ; le client n'envoie que l'id).

local Shared = game.ReplicatedStorage.Shared
local GameConfig = require(Shared.Config.GameConfig)
local Economy = require(Shared.Logic.Economy)
local EconomieActive = require(Shared.EconomieActive)
local Session = require(script.Parent.Session)
local Guard = require(script.Parent.Guard)
local BaseService = require(script.Parent.BaseService)
local Catalog = require(Shared.Catalog)

local UpgradeService = {}

local IDS = {}
for id in GameConfig.Upgrades do
	table.insert(IDS, id)
end

function UpgradeService.cost(profile: { [string]: any }, id: string): number?
	local u = GameConfig.Upgrades[id]
	if not u then
		return nil
	end
	if u.UsesSlotPricing then
		return BaseService.slotPrice(profile)
	end
	return EconomieActive.coutAmelioration(id, u, Session.upgradeLevel(profile, id)) -- CQ V3 : variante active
end

-- Phase 6 : coût de la prochaine amélioration individuelle d'un dragon (nil = maximum atteint).
function UpgradeService.dragonCost(dragon: { [string]: any }, kind: string): number?
	local u = GameConfig.DragonUpgrades[kind]
	local species = dragon and Catalog.Dragons[dragon.species]
	if not u or not species then
		return nil
	end
	local index = if kind == "Level" then (dragon.level or 1) - 1 else (dragon.speedLevel or 0)
	if index >= u.Max then
		return nil
	end
	local size = Catalog.Sizes[dragon.size]
	return Economy.dragonUpgradeCost(
		u.Base,
		u.Growth,
		index,
		Catalog.Rarities[species.rarity].productionMult,
		if size then size.powerMult else 1
	)
end

function UpgradeService.start()
	Guard.on(
		"UpgradeDragon",
		{ { kind = "string", maxLen = 12 }, { kind = "string", oneOf = { "Level", "Speed" } } },
		function(player, uid: string, kind: string)
			local profile = Session.profile(player)
			local dragon = profile and profile.dragons[uid]
			if not profile or not dragon then
				return
			end
			local cost = UpgradeService.dragonCost(dragon, kind)
			if not cost then
				Session.notify(player, "Info", "Niveau maximal atteint")
				return
			end
			if not Session.spend(player, cost) then
				Session.notify(player, "Error", "Pas assez d'argent")
				return
			end
			if kind == "Level" then
				dragon.level = (dragon.level or 1) + 1
			else
				dragon.speedLevel = (dragon.speedLevel or 0) + 1
			end
			Session.sync(player)
		end,
		GameConfig.RateLimits.Purchase
	)

	-- un niveau ; renvoie faux si le maximum est atteint ou si l'argent manque
	local function acheter(player: Player, profile: { [string]: any }, id: string, premier: boolean): boolean
		local u = GameConfig.Upgrades[id]
		if id == "ProductionSlots" then
			-- Délègue au même chemin que BuySlot (règles et prix uniques)
			if profile.productionSlots >= GameConfig.Base.MaxProductionSlots then
				return false
			end
			if not Session.spend(player, BaseService.slotPrice(profile)) then
				if premier then
					Session.notify(player, "Error", "Pas assez d'argent")
				end
				return false
			end
			profile.productionSlots += 1
			profile.upgrades.ProductionSlots = profile.productionSlots - GameConfig.Base.StartingProductionSlots
			BaseService.installerEnAttente(player, profile) -- audit C10 : comme l'achat depuis le menu
			BaseService.refreshSlots(player)
			return true
		end
		-- Corrections du propriétaire (2026-12-16) : la Force se gagne à la station d'entraînement, plus en pièces
		if (u :: any).Entrainement then
			if premier then
				Session.notify(
					player,
					"Info",
					"Force et vitesse s'entraînent gratuitement sur la Piste draconique de ta base."
				)
			end
			return false
		end
		local level = Session.upgradeLevel(profile, id)
		if level >= u.Max then
			return false
		end
		local cost = EconomieActive.coutAmelioration(id, u, level) -- CQ V3 : même prix que l'écran
		if not Session.spend(player, cost) then
			if premier then
				Session.notify(player, "Error", "Pas assez d'argent")
			end
			return false
		end
		profile.upgrades[id] = level + 1
		if id == "Speed" then
			Session.refreshWalkSpeed(player) -- jamais pendant un portage (la vitesse de portage reste prioritaire)
		end
		if id == "LizardHarvestSpeed" then
			Session.fact(player, "lizard_upgrade")
		end
		return true
	end

	-- quantité (phase 8) : 1 par défaut, 5 ou « Max » ; chaque niveau est payé à son propre prix
	Guard.on(
		"BuyUpgrade",
		{ { kind = "string", oneOf = IDS }, { kind = "number", min = 1, max = 99, optional = true } },
		function(player, id: string, quantite: number?)
			local profile = Session.profile(player)
			local n = quantite or 1
			if not profile or n ~= math.floor(n) then
				return
			end
			for i = 1, n do
				if not acheter(player, profile, id, i == 1) then
					break
				end
			end
			Session.sync(player)
		end
	)
end

return UpgradeService
