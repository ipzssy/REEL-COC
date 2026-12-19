--!strict
-- ROLL DES LÉZARDS SUR SOCLES (2026-12-18 nuit, corrections groupées du propriétaire ; remplace le Roll gratuit +
-- adoption dans une fenêtre). Serveur autoritaire, probabilités publiques :
--   - un lancement (« LancerRoll ») active TOUS les socles débloqués (1 à 5), chacun tire INDÉPENDAMMENT ;
--   - le prix total (socles × prix d'un socle) est payé en pièces du jeu avant le tirage, jamais en Robux ;
--   - chaque lézard obtenu rejoint la collection ; au-delà de CopiesMax exemplaires, le doublon devient des pièces ;
--   - la chance (amélioration « RollLuck ») est indépendante du nombre de socles et s'applique à tous les socles.
-- Les résultats restent sur les socles (profile.rollSlots, marqués `obtenu`) jusqu'au lancement suivant.
-- Attributs : joueur « RollLancement » (compteur, déclenche l'animation), modèle de base « SoclesRoll » (socles visibles).
local Players = game:GetService("Players")

local Shared = game.ReplicatedStorage.Shared
local GameConfig = require(Shared.Config.GameConfig)
local Layout = require(Shared.Config.Layout)
local Catalog = require(Shared.Catalog)
local WeightedRoll = require(Shared.Logic.WeightedRoll)
local RollSocles = require(Shared.Logic.RollSocles)
local Tutorial = require(Shared.Logic.Tutorial)
local Assistance = require(Shared.Logic.Assistance)
local Session = require(script.Parent.Session)
local Guard = require(script.Parent.Guard)
local DataService = require(script.Parent.DataService)

local RollService = {}
local rng = Random.new()
local CFG = GameConfig.Roll :: any
local dernier: { [Player]: number } = {}

function RollService.rollSlots(profile: { [string]: any }): number
	return RollSocles.socles(Session.upgradeLevel(profile, "RollSlots"), CFG)
end

function RollService.luck(profile: { [string]: any }): number
	return Session.upgradeLevel(profile, "RollLuck") * CFG.LuckPerLevel
		+ Session.indexBonus(profile).luck
		+ Session.companionBonus(profile).luck
end

function RollService.entries(profile: { [string]: any }): { WeightedRoll.Entry }
	local base = {}
	for _, l in Catalog.LizardList do
		table.insert(base, { id = l.id, weight = l.rollWeight, rank = Catalog.rarityRank(l.rarity) })
	end
	return WeightedRoll.applyLuck(base, RollService.luck(profile))
end

function RollService.prix(profile: { [string]: any }): number
	return RollSocles.prixLancement(RollService.rollSlots(profile), profile.rebirths, CFG)
end

local function copies(profile: { [string]: any }, species: string): number
	local n = 0
	for _, l in profile.lizards do
		if l.species == species then
			n += 1
		end
	end
	return n
end

function RollService.lancer(player: Player): (boolean, string?)
	local profile = Session.profile(player)
	if not profile then
		return false, nil
	end
	local now = os.clock()
	if dernier[player] and now - dernier[player] < CFG.RerollCooldownSeconds then
		return false, nil -- animation en cours : ignoré sans message
	end
	local n = RollService.rollSlots(profile)
	local prix = RollService.prix(profile)
	if not Session.spend(player, prix) then
		return false, "Il te faut " .. prix .. " pièces pour lancer " .. n .. (if n > 1 then " socles." else " socle.")
	end
	dernier[player] = now
	local nLizards = 0
	for _ in profile.lizards do
		nLizards += 1
	end
	local entries = RollService.entries(profile)
	local resultats = {}
	local rembourse = 0
	for i = 1, n do
		local id
		if i == 1 and Assistance.guaranteedRoll(profile.tutoRollGaranti, nLizards) then
			-- premier lancement d'un joueur qui n'a que son lézard de départ : un Commun garanti (une seule fois)
			local communs = {}
			for _, l in Catalog.LizardList do
				if l.rarity == "Commun" then
					table.insert(communs, l.id)
				end
			end
			id = Tutorial.pickCommon(communs, rng:NextNumber())
			profile.tutoRollGaranti = true
		else
			id = WeightedRoll.pick(entries, rng:NextNumber()) -- tirage INDÉPENDANT par socle
		end
		local species = id and Catalog.Lizards[id]
		if species then
			local r = { lizard = species.id, rolledAt = os.time(), obtenu = true, doublon = false }
			if RollSocles.doublon(copies(profile, species.id), CFG) then
				r.doublon = true
				rembourse += RollSocles.remboursement(profile.rebirths, CFG)
			else
				profile.lizards[DataService.newUid(profile)] = { species = species.id, obtainedAt = os.time() }
				Session.discover(profile, "lizards", species.id)
			end
			resultats[tostring(i)] = r
		end
	end
	profile.rollSlots = resultats
	if rembourse > 0 then
		profile.money += rembourse
	end
	profile.stats.rolls = (profile.stats.rolls or 0) + 1
	player:SetAttribute("RollLancement", ((player:GetAttribute("RollLancement") :: number?) or 0) + 1)
	Session.fact(player, "rolled")
	Session.fact(player, "lizard_bought") -- l'étape « adopter » de l'aide est faite au même moment
	Session.sync(player)
	return true, nil
end

-- socles visibles dans la base du joueur (modèle de base « SoclesRoll »)
local function publierSocles()
	for _, player in Players:GetPlayers() do
		local profile = Session.profile(player)
		local idx = player:GetAttribute("BaseIndex") :: number?
		if not profile or not idx then
			continue
		end
		local monde = workspace:FindFirstChild("Monde")
		local base = monde and monde:FindFirstChild("Base" .. idx)
		local n = RollService.rollSlots(profile)
		if base and base:GetAttribute("SoclesRoll") ~= n then
			base:SetAttribute("SoclesRoll", n)
		end
	end
end

-- Vrai si le personnage se tient dans l'enceinte de SA base (marge de 6 studs pour le seuil de la porte).
function RollService.dansSaBase(player: Player): boolean
	local v = Session.Volatile[player]
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	local origine = v and v.baseIndex and Layout.Bases[v.baseIndex]
	if not root or not origine then
		return false
	end
	local rel = origine:PointToObjectSpace(root.Position)
	local demi = Layout.BaseSize.X / 2 + 6
	return math.abs(rel.X) <= demi and math.abs(rel.Z) <= demi
end

function RollService.start()
	Guard.on("LancerRoll", {}, function(player)
		-- V312 (2026-12-19) : permission SERVEUR. Les socles sont physiques : on ne lance le Roll que dans SA base.
		-- (Masquer le panneau côté client ne suffit pas : un client modifié pourrait envoyer la remote d'ailleurs.)
		if not RollService.dansSaBase(player) then
			Session.notify(player, "Info", "Reviens dans ta base pour lancer le Roll sur tes socles.")
			return
		end
		local _, msg = RollService.lancer(player)
		if msg then
			Session.notify(player, "Error", msg)
		end
	end, GameConfig.RateLimits.Purchase)

	Guard.func("GetCatalogOdds", { { kind = "string", oneOf = { "Lizards" } } }, function(player: Player, _kind: string)
		local profile = Session.profile(player)
		if not profile then
			return nil
		end
		return WeightedRoll.probabilities(RollService.entries(profile))
	end)

	Players.PlayerRemoving:Connect(function(p)
		dernier[p] = nil
	end)
	task.spawn(function()
		while true do
			task.wait(1)
			pcall(publierSocles)
		end
	end)
	-- les bases libérées repassent à 1 socle
	task.spawn(function()
		while true do
			task.wait(5)
			local monde = workspace:FindFirstChild("Monde")
			for i = 1, 4 do
				local base = monde and monde:FindFirstChild("Base" .. i)
				if base and base:GetAttribute("OwnerUserId") == nil and base:GetAttribute("SoclesRoll") ~= nil then
					base:SetAttribute("SoclesRoll", nil)
				end
			end
		end
	end)
end

return RollService
