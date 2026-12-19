--!strict
-- V324 (brief §9) : cadeaux quotidiens, côté serveur. Logique pure : Shared/Logic/Cadeaux (tests/cadeaux.spec.luau).
-- Le client demande seulement « réclamer » ; le serveur vérifie le jour (horloge du SERVEUR), modifie l'état AVANT de
-- payer, et ne paie qu'en pièces du jeu. Deux demandes le même jour : une seule récompense.
local Shared = game.ReplicatedStorage.Shared
local GameConfig = require(Shared.Config.GameConfig)
local CFG = require(Shared.Config.Cadeaux)
local Cadeaux = require(Shared.Logic.Cadeaux)
local Session = require(script.Parent.Session)
local Guard = require(script.Parent.Guard)

local CadeauxService = {}

function CadeauxService.reclamer(player: Player)
	local profile = Session.profile(player)
	if not profile then
		return
	end
	if type(profile.cadeaux) ~= "table" then
		profile.cadeaux = Cadeaux.nouveau()
	end
	local rang, pieces = Cadeaux.reclamer(profile.cadeaux, os.time(), profile.rebirths or 0, CFG)
	if not rang or not pieces then
		Session.notify(player, "Info", "Cadeau déjà reçu aujourd'hui : reviens demain !")
		Session.sync(player)
		return
	end
	Session.addMoney(player, pieces, "CadeauQuotidien")
	player:SetAttribute("CadeauRecu", rang)
	Session.sync(player)
end

function CadeauxService.start()
	Guard.on("Cadeau", { { kind = "string", oneOf = { "reclamer" } } }, function(player)
		CadeauxService.reclamer(player)
	end, GameConfig.RateLimits.Purchase)
end

return CadeauxService
