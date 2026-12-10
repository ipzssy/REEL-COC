--!strict
-- Panneau d'améliorations (prix et effets calculés serveur ; le client n'envoie que l'id).

local Shared = game.ReplicatedStorage.Shared
local GameConfig = require(Shared.Config.GameConfig)
local Economy = require(Shared.Logic.Economy)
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
	return Economy.upgradeCost(u.Base, u.Growth, Session.upgradeLevel(profile, id))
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

	Guard.on("BuyUpgrade", { { kind = "string", oneOf = IDS } }, function(player, id: string)
		local profile = Session.profile(player)
		if not profile then
			return
		end
		local u = GameConfig.Upgrades[id]
		if id == "ProductionSlots" then
			-- Délègue au même chemin que BuySlot (règles et prix uniques)
			if profile.productionSlots >= GameConfig.Base.MaxProductionSlots then
				return
			end
			if not Session.spend(player, BaseService.slotPrice(profile)) then
				Session.notify(player, "Error", "Pas assez d'argent")
				return
			end
			profile.productionSlots += 1
			profile.upgrades.ProductionSlots = profile.productionSlots - GameConfig.Base.StartingProductionSlots
			BaseService.refreshSlots(player)
			Session.sync(player)
			return
		end
		local level = Session.upgradeLevel(profile, id)
		if level >= u.Max then
			return
		end
		local cost = Economy.upgradeCost(u.Base, u.Growth, level)
		if not Session.spend(player, cost) then
			Session.notify(player, "Error", "Pas assez d'argent")
			return
		end
		profile.upgrades[id] = level + 1
		if id == "Speed" then
			local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
			if hum then
				hum.WalkSpeed = GameConfig.Player.BaseWalkSpeed + Session.speedBonus(profile)
			end
		end
		if profile.tutorialStep == 8 then
			profile.tutorialStep = 9
		end
		Session.sync(player)
	end)
end

return UpgradeService
