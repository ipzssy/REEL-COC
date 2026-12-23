--!strict
-- V324 (brief du propriétaire, §1) : INTRODUCTION des 90 premières secondes, côté serveur.
-- Logique pure : Shared/Logic/Introduction (tests/introduction.spec.luau). Ce service :
--   - initialise profile.intro (nouveau joueur : « oeuf » ; joueur d'avant la V324 : terminée, rien ne change) ;
--   - fait avancer l'étape sur les FAITS RÉELS du jeu (Session.fact) ; le client ne peut que demander « passer »
--     ou signaler les anneaux de vol (vérifié : il faut être sur sa monture) ;
--   - publie l'étape dans l'attribut joueur « IntroEtape » (le client suit cet état, il ne peut pas le rater) ;
--   - « passer » donne le dragon de départ s'il n'a pas encore éclos (drapeau dragonDonne : jamais deux fois).
-- Le dragon de départ RARE garanti naît de la première éclosion pendant l'introduction (EggService.hatchReady).
local Shared = game.ReplicatedStorage.Shared
local GameConfig = require(Shared.Config.GameConfig)
local Layout = require(Shared.Config.Layout)
local Introduction = require(Shared.Logic.Introduction)
local Session = require(script.Parent.Session)
local Guard = require(script.Parent.Guard)

local IntroService = {}

local function publier(player: Player, e: Introduction.Etat)
	player:SetAttribute("IntroEtape", e.etape)
end

-- Initialisation à l'arrivée (appelée par BaseService avant le don de départ)
function IntroService.init(player: Player, profile: { [string]: any })
	if type(profile.intro) ~= "table" then
		local neuf = next(profile.dragons) == nil and (profile.stats.eggsHatched or 0) == 0
		profile.intro = if neuf then Introduction.nouvelle(os.time()) else Introduction.terminee(os.time())
	end
	if not Introduction.active(profile.intro) then
		-- ancien profil : son Brindeflamme de départ (plus petit numéro) devient « le dragon de départ » (monture sans selle)
		local deja = false
		for _, d in profile.dragons do
			if d.depart then
				deja = true
			end
		end
		if not deja then
			local MontureDepart = require(Shared.Logic.MontureDepart)
			local uid = MontureDepart.dragonDepart(profile.dragons, GameConfig.AncienDragonDepart)
			if uid then
				profile.dragons[uid].depart = true
			end
		end
	elseif profile.intro.etape == "oeuf" then
		-- audit F1 : le décor du premier nid arrive tout de suite chez le joueur (plan d'ouverture sur l'œuf)
		task.spawn(function()
			pcall(function()
				player:RequestStreamAroundAsync(Layout.biomeCenter(1) + Layout.nestLocal(3), 6)
			end)
		end)
	end
	publier(player, profile.intro)
end

function IntroService.etat(player: Player): Introduction.Etat?
	local profile = Session.profile(player)
	return profile and profile.intro
end

-- Éclosion : le premier œuf éclos pendant l'introduction devient le dragon de départ (appelé par EggService).
-- Renvoie l'espèce à faire éclore à la place du contenu de l'œuf, ou nil.
function IntroService.especeEclosion(player: Player): string?
	local e = IntroService.etat(player)
	if e and Introduction.eclosionDepart(e) then
		e.dragonDonne = true
		return GameConfig.StarterDragon
	end
	return nil
end

function IntroService.fait(player: Player, event: string)
	local e = IntroService.etat(player)
	if e and Introduction.fait(e, event, os.time()) then
		publier(player, e)
		if e.etape == "libre" then
			player:SetAttribute("IntroDuree", Introduction.duree(e))
		end
	end
end

local function passer(player: Player)
	local profile = Session.profile(player)
	local e = profile and profile.intro
	if not profile or not e or not Introduction.active(e) then
		return
	end
	if Introduction.passer(e, os.time()) then
		local BaseService = require(script.Parent.BaseService) :: any
		local uid = BaseService.createDragon(profile, GameConfig.StarterDragon, "Moyen", "Normal")
		if uid then
			profile.dragons[uid].depart = true
			Session.notify(player, "Reward", "Ton premier dragon t'attend dans ta base !")
		end
		BaseService.refreshSlots(player)
		local MountService = require(script.Parent.MountService) :: any
		MountService.publierDepart(player) -- audit F10 : le bouton Monture fonctionne tout de suite
		Session.fact(player, "dragon_recu")
	end
	publier(player, e)
	Session.sync(player)
end

function IntroService.start()
	-- les faits du jeu passent aussi par l'introduction (en plus de l'assistance)
	Session.addFactListener(function(player: Player, event: string)
		IntroService.fait(player, event)
	end)
	Guard.on("Intro", { { kind = "string", oneOf = { "passer", "anneaux" } } }, function(player, quoi: string)
		if quoi == "passer" then
			passer(player)
		elseif quoi == "anneaux" then
			local v = Session.Volatile[player]
			if v and v.mount ~= nil then -- les anneaux se passent à dos de dragon
				IntroService.fait(player, "intro_anneaux")
			end
		end
	end, GameConfig.RateLimits.Purchase)
end

return IntroService
