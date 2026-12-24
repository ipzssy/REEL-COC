--!strict
-- Phase 7 : fioles de mutation. Une fiole GARANTIT sa mutation : sur un dragon possédé (immédiat) ou sur un œuf
-- possédé (inventaire ou incubation : la mutation est garantie à l'éclosion). Serveur autoritaire : possession de la
-- fiole et de la cible vérifiées, fiole consommée seulement si l'application réussit.
local Shared = game.ReplicatedStorage.Shared
local Catalog = require(Shared.Catalog)
local MutationStats = require(Shared.Logic.MutationStats)
local Guard = require(script.Parent.Guard)
local Session = require(script.Parent.Session)
local BaseService = require(script.Parent.BaseService)

local MutationService = {}

function MutationService.itemCount(profile: { [string]: any }, itemId: string): number
	return (profile.items and profile.items[itemId]) or 0
end

function MutationService.grantItem(profile: { [string]: any }, itemId: string, n: number)
	if not Catalog.MutationItems[itemId] or n <= 0 then
		return
	end
	profile.items = profile.items or {}
	profile.items[itemId] = MutationService.itemCount(profile, itemId) + math.floor(n)
end

-- Renvoie (succès, message)
function MutationService.apply(player: Player, itemId: string, targetKind: string, uid: string): (boolean, string)
	local profile = Session.profile(player)
	local item = Catalog.MutationItems[itemId]
	if not profile or not item then
		return false, "Objet inconnu"
	end
	if MutationService.itemCount(profile, itemId) < 1 then
		return false, "Tu n'as pas cette fiole"
	end
	local mutName = Catalog.Mutations[item.applies].name
	if targetKind == "dragon" then
		local d = profile.dragons[uid]
		if not d then
			return false, "Dragon introuvable"
		end
		if player:GetAttribute("EnVol") and BaseService.enSelle(player, uid) then -- audit F349 : le joueur tombait
			return false, BaseService.DESCENDS
		end
		local ok, why = MutationStats.canApply(d.mutation, item.applies, Catalog.mutationRank)
		if not ok then
			return false, why :: string
		end
		d.mutation = item.applies
		Session.discover(profile, "mutations", item.applies)
		BaseService.RolesChanged:Fire(player) -- monture ou compagnon : bonus et apparence à jour
	elseif targetKind == "egg" then
		local e = profile.eggs[uid]
		if not e then
			return false, "Œuf introuvable"
		end
		local ok, why = MutationStats.canApply(e.mutation, item.applies, Catalog.mutationRank)
		if not ok then
			return false, (why :: string):gsub("Ce dragon", "Cet œuf")
		end
		e.mutation = item.applies -- garantie à l'éclosion (EggService lit e.mutation)
		e.guaranteedMutation = item.applies -- visible dans l'inventaire (sinon le contenu reste secret)
	else
		return false, "Cible invalide"
	end
	profile.items[itemId] -= 1
	if profile.items[itemId] <= 0 then
		profile.items[itemId] = nil
	end
	Session.sync(player)
	return true, `{item.name} utilisée : mutation {mutName} garantie !`
end

function MutationService.start()
	Guard.on("UseMutationItem", {
		{ kind = "string", maxLen = 24 },
		{ kind = "string", oneOf = { "dragon", "egg" } },
		{ kind = "string", maxLen = 12 },
	}, function(player, itemId: string, targetKind: string, uid: string)
		local ok, msg = MutationService.apply(player, itemId, targetKind, uid)
		Session.notify(player, if ok then "Success" else "Error", msg)
	end)
end

return MutationService
