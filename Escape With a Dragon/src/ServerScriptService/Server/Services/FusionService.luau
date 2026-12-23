--!strict
-- Phase 7 : fusion de deux dragons (serveur autoritaire). Le client affiche un aperçu calculé avec la même logique
-- (Shared/Logic/Fusion) mais le serveur REJOUE tout : possession, protection, compatibilité, coût, confirmation des
-- dragons importants. Les deux dragons sont consommés, le dragon obtenu est enregistré dans l'Index (« fusions »).
local Shared = game.ReplicatedStorage.Shared
local GameConfig = require(Shared.Config.GameConfig)
local Catalog = require(Shared.Catalog)
local Fusion = require(Shared.Logic.Fusion)
local Economy = require(Shared.Logic.Economy)
local Layout = require(Shared.Config.Layout)
local Net = require(Shared.Net)
local Guard = require(script.Parent.Guard)
local Session = require(script.Parent.Session)
local DataService = require(script.Parent.DataService)
local BaseService = require(script.Parent.BaseService)

local FusionService = {}

local SIZE_RANK: { [string]: number } = {}
for i, s in Catalog.SizeList do
	SIZE_RANK[s.id] = i
end
local MUT_RANK: { [string]: number } = {}
for i, m in Catalog.MutationList do
	MUT_RANK[m.id] = i - 1
end

function FusionService.costFor(speciesId: string, resultMutation: string): number
	local sp = Catalog.Dragons[speciesId]
	local rarity = sp and Catalog.Rarities[sp.rarity]
	local mut = Catalog.Mutations[resultMutation]
	return Fusion.cost(GameConfig.Fusion, if rarity then rarity.productionMult else 1, if mut then mut.mult else 1)
end

function FusionService.isImportant(d: { [string]: any }): boolean
	local sp = Catalog.Dragons[d.species]
	return Fusion.isImportant(
		if sp then Catalog.rarityRank(sp.rarity) else 0,
		MUT_RANK[d.mutation] or 0,
		GameConfig.Fusion
	)
end

-- Renvoie (succès, message, uid du dragon obtenu)
function FusionService.fuse(player: Player, uidA: string, uidB: string, confirmed: boolean): (boolean, string, string?)
	local profile = Session.profile(player)
	if not profile then
		return false, "Profil indisponible", nil
	end
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	if root and Layout.biomeAt(root.Position) ~= 0 then
		return false, "Reviens au village pour fusionner tes dragons", nil
	end
	if BaseService.enSelle(player, uidA) or BaseService.enSelle(player, uidB) then
		return false, BaseService.DESCENDS, nil
	end
	local a, b = profile.dragons[uidA], profile.dragons[uidB]
	local ok, why, ri = Fusion.check(a, b, uidA == uidB, Catalog.FusionRecipes)
	if not ok or not ri then
		return false, why or "Fusion impossible", nil
	end
	if (FusionService.isImportant(a) or FusionService.isImportant(b)) and not confirmed then
		return false, "Dragon important : confirme la fusion", nil
	end
	local recipe = Catalog.FusionRecipes[ri]
	local res = Fusion.result(a, b, recipe, SIZE_RANK)
	local cost = FusionService.costFor(a.species, res.mutation)
	if not Session.spend(player, cost) then
		return false, "Pas assez d'argent (" .. Economy.texte(cost) .. " pièces)", nil
	end
	-- transaction : les deux dragons partent, le nouveau arrive (aucun état intermédiaire sauvegardé entre les deux)
	profile.dragons[uidA] = nil
	profile.dragons[uidB] = nil
	local uid = DataService.newUid(profile)
	profile.dragons[uid] = {
		species = res.species,
		level = res.level,
		speedLevel = res.speedLevel,
		size = res.size,
		mutation = res.mutation,
		power = res.power,
		slot = res.slot,
		obtainedAt = os.time(),
		fusedFrom = { a.mutation, b.mutation },
		-- audit F74 : fusionner son premier dragon ne fait perdre ni son apparence exclusive ni sa monture gratuite
		depart = if a.depart or b.depart then true else nil,
	}
	Session.discover(profile, "mutations", res.mutation)
	Session.discover(profile, "sizes", res.size)
	Session.discover(profile, "fusions", Catalog.fusionId(ri))
	if not res.slot then
		BaseService.autoAssign(profile, uid, BaseService.perchoirReserve(player))
	end
	BaseService.refreshSlots(player)
	BaseService.RolesChanged:Fire(player) -- un compagnon ou la monture a pu être consommé
	Session.sync(player)
	Session.fact(player, "dragon_fused")
	local v = Session.Volatile[player]
	-- tous les joueurs : la scène se joue sur la station de la base (les voisins la voient, sans caméra)
	Net.event("FusionReveal"):FireAllClients({
		userId = player.UserId,
		base = v and v.baseIndex,
		species = res.species,
		mutation = res.mutation,
		size = res.size,
		inputs = { a.mutation, b.mutation },
		cost = cost,
		dragons = { a, b, profile.dragons[uid] }, -- comparaison avant / après sur la carte de résultat
	})
	local m = Catalog.Mutations[res.mutation]
	return true, `Fusion réussie : {Catalog.Dragons[res.species].name} {m.name} !`, uid
end

function FusionService.start()
	Guard.on("FuseDragons", {
		{ kind = "string", maxLen = 12 },
		{ kind = "string", maxLen = 12 },
		{ kind = "boolean" },
	}, function(player, uidA: string, uidB: string, confirmed: boolean)
		local ok, msg = FusionService.fuse(player, uidA, uidB, confirmed)
		Session.notify(player, if ok then "Reward" else "Error", msg)
	end)
	-- Protection contre la suppression accidentelle (cadenas) : un dragon protégé ne peut pas être fusionné.
	Guard.on("ToggleDragonLock", { { kind = "string", maxLen = 12 } }, function(player, uid: string)
		local profile = Session.profile(player)
		local d = profile and profile.dragons[uid]
		if not d then
			return
		end
		d.locked = not d.locked or nil
		Session.sync(player)
	end)
end

return FusionService
