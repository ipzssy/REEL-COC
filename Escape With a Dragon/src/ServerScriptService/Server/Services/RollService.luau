--!strict
-- Roll GRATUIT des lézards. Tirage côté serveur uniquement, probabilités publiques (affichées).
-- Distinction stricte : emplacements de Roll ≠ lézards actifs ≠ dragons producteurs.

local Shared = game.ReplicatedStorage.Shared
local GameConfig = require(Shared.Config.GameConfig)
local Catalog = require(Shared.Catalog)
local WeightedRoll = require(Shared.Logic.WeightedRoll)
local Tutorial = require(Shared.Logic.Tutorial)
local Assistance = require(Shared.Logic.Assistance)
local Net = require(Shared.Net)
local Session = require(script.Parent.Session)
local Guard = require(script.Parent.Guard)
local DataService = require(script.Parent.DataService)

local RollService = {}
local rng = Random.new()

function RollService.rollSlots(profile: { [string]: any }): number
	return math.min(
		GameConfig.Roll.MaxRollSlots,
		GameConfig.Roll.StartingRollSlots + Session.upgradeLevel(profile, "RollSlots")
	)
end

function RollService.entries(profile: { [string]: any }): { WeightedRoll.Entry }
	local base = {}
	for _, l in Catalog.LizardList do
		table.insert(base, { id = l.id, weight = l.rollWeight, rank = Catalog.rarityRank(l.rarity) })
	end
	local luck = Session.upgradeLevel(profile, "RollLuck") * GameConfig.Roll.LuckPerLevel
		+ Session.indexBonus(profile).luck
		+ Session.companionBonus(profile).luck
	return WeightedRoll.applyLuck(base, luck)
end

function RollService.start()
	local maxSlots = GameConfig.Roll.MaxRollSlots
	Guard.on("RollLizard", { { kind = "number", min = 1, max = maxSlots } }, function(player, slot: number)
		local profile = Session.profile(player)
		if not profile or slot ~= math.floor(slot) or slot > RollService.rollSlots(profile) then
			return
		end
		local current = profile.rollSlots[tostring(slot)]
		local now = os.time()
		if current and now - current.rolledAt < GameConfig.Roll.RerollCooldownSeconds then
			Session.notify(player, "Info", "Patiente avant de relancer")
			return
		end
		local id
		local nLizards = 0
		for _ in profile.lizards do
			nLizards += 1
		end
		if Assistance.guaranteedRoll(profile.tutoRollGaranti, nLizards) then
			-- CQ V10 : premier Roll garanti Commun (250 pièces), une seule fois par profil. Refonte V2 : premier Roll
			-- d'un joueur qui n'a que son lézard de départ, sans dépendre d'une étape du tutoriel.
			local communs = {}
			for _, l in Catalog.LizardList do
				if l.rarity == "Commun" then
					table.insert(communs, l.id)
				end
			end
			id = Tutorial.pickCommon(communs, rng:NextNumber())
			profile.tutoRollGaranti = true
		else
			id = WeightedRoll.pick(RollService.entries(profile), rng:NextNumber())
		end
		if not id then
			return
		end
		profile.rollSlots[tostring(slot)] = { lizard = id, rolledAt = now }
		Session.fact(player, "rolled")
		Session.sync(player)
	end)

	Guard.on("BuyRolledLizard", { { kind = "number", min = 1, max = maxSlots } }, function(player, slot: number)
		local profile = Session.profile(player)
		if not profile then
			return
		end
		local current = profile.rollSlots[tostring(slot)]
		local species = current and Catalog.Lizards[current.lizard]
		if not species then
			return
		end
		if not Session.spend(player, species.price) then
			Session.notify(player, "Error", "Pas assez d'argent")
			return
		end
		local uid = DataService.newUid(profile)
		profile.lizards[uid] = { species = species.id, obtainedAt = os.time() }
		profile.rollSlots[tostring(slot)] = nil
		Session.discover(profile, "lizards", species.id)
		Session.fact(player, "lizard_bought")
		Session.notify(player, "Reward", "Nouveau lézard : " .. species.name)
		Session.sync(player)
	end, GameConfig.RateLimits.Purchase)

	Net.func("GetCatalogOdds").OnServerInvoke = function(player: Player, kind: any)
		local profile = Session.profile(player)
		if not profile or kind ~= "Lizards" then
			return nil
		end
		return WeightedRoll.probabilities(RollService.entries(profile))
	end
end

return RollService
