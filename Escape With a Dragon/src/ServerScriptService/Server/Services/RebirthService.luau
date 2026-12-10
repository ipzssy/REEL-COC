--!strict
-- Rebirth : réinitialise argent + emplacements achetés ; conserve dragons, mutations, collection, Index.
-- L'aperçu (pertes/gains) est calculé serveur et affiché avant confirmation.

local Shared = game.ReplicatedStorage.Shared
local GameConfig = require(Shared.Config.GameConfig)
local Economy = require(Shared.Logic.Economy)
local Net = require(Shared.Net)
local Session = require(script.Parent.Session)
local Guard = require(script.Parent.Guard)
local BaseService = require(script.Parent.BaseService)

local RebirthService = {}

function RebirthService.cost(profile: { [string]: any }): number
	local r = GameConfig.Rebirth
	return Economy.rebirthCost(profile.rebirths, r.BaseCost, r.CostGrowth, r.MinCostGrowth, r.CostGrowthDecay)
end

function RebirthService.requiredSlots(profile: { [string]: any }): number
	local r = GameConfig.Rebirth
	return Economy.rebirthRequiredSlots(
		profile.rebirths,
		r.RequiredSlotsBase,
		r.RequiredSlotsPerRebirth,
		GameConfig.Base.MaxProductionSlots
	)
end

function RebirthService.preview(profile: { [string]: any })
	local r = GameConfig.Rebirth
	return {
		cost = RebirthService.cost(profile),
		canAfford = profile.money >= RebirthService.cost(profile)
			and profile.productionSlots >= RebirthService.requiredSlots(profile),
		money = profile.money,
		requiredSlots = RebirthService.requiredSlots(profile),
		slots = profile.productionSlots,
		lose = {
			money = profile.money,
			productionSlots = profile.productionSlots - GameConfig.Base.StartingProductionSlots,
		},
		keep = {
			"Dragons (niveaux compris)",
			"Mutations",
			"Collection",
			"Index",
			"Lézards",
			"Œufs",
			"Améliorations du panneau",
		},
		multiplierBefore = 1 + profile.rebirths * r.MultiplierPerRebirth,
		multiplierAfter = 1 + (profile.rebirths + 1) * r.MultiplierPerRebirth,
		slotPriceIncrease = GameConfig.Base.SlotRebirthPriceIncrease,
	}
end

function RebirthService.start()
	Net.func("PreviewRebirth").OnServerInvoke = function(player: Player)
		local profile = Session.profile(player)
		return if profile then RebirthService.preview(profile) else nil
	end
	Guard.on("Rebirth", {}, function(player)
		local profile = Session.profile(player)
		if not profile then
			return
		end
		if profile.productionSlots < RebirthService.requiredSlots(profile) then
			Session.notify(
				player,
				"Error",
				string.format(
					"Il faut %d emplacements de production débloqués",
					RebirthService.requiredSlots(profile)
				)
			)
			return
		end
		if not Session.spend(player, RebirthService.cost(profile)) then
			Session.notify(player, "Error", "Pas assez d'argent pour la Renaissance")
			return
		end
		profile.money = 0
		profile.productionSlots = GameConfig.Base.StartingProductionSlots
		profile.upgrades.ProductionSlots = 0
		profile.rebirths += 1
		for _, d in profile.dragons do
			if d.slot and d.slot > profile.productionSlots then
				d.slot = nil
			end
		end
		local base = BaseService.baseOf(player)
		if base then
			base.model:SetAttribute("Rebirths", profile.rebirths) -- le client fait évoluer vortex/couleurs
		end
		local ls = player:FindFirstChild("leaderstats")
		if ls then
			(ls:FindFirstChild("Rebirth") :: IntValue).Value = profile.rebirths;
			(ls:FindFirstChild("Argent") :: NumberValue).Value = 0
		end
		BaseService.refreshSlots(player)
		Session.notifyAll("Reward", player.DisplayName .. " a atteint la Renaissance " .. profile.rebirths .. " !")
		Session.sync(player)
	end)
end

return RebirthService
