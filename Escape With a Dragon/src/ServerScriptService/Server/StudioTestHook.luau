--!strict
-- Crochet de TEST réservé à Roblox Studio (jamais actif en jeu publié : Main ne le démarre que si RunService:IsStudio()).
-- Sert aux tests de charge : un script lancé depuis Studio ne partage pas l'état des modules du serveur,
-- il passe donc par cette BindableFunction (ServerStorage.StudioTest).
--   Invoke("fillBase", userId?) : 21 emplacements, 21 dragons variés, 10 lézards actifs.
--   Invoke("fillOthers")        : remplit VISUELLEMENT les bases 2 à 4 (21 dragons en vol + 10 lézards chacune,
--                                  Rebirths variés) pour mesurer les performances « 4 bases pleines » à 1 joueur.
--   Invoke("stats")             : nombre d'instances par base.
--   Invoke("grant", amount)     : phase 6 — crédite `amount` (simule du temps de jeu entre deux étapes du parcours
--                                  de progression ; toutes les dépenses restent faites par les vrais menus).
--   Invoke("profile")           : résumé du profil (argent, emplacements, Rebirth, améliorations, dragons).

local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")

local Shared = game.ReplicatedStorage.Shared
local GameConfig = require(Shared.Config.GameConfig)
local Catalog = require(Shared.Catalog)
local Session = require(script.Parent.Services.Session)
local BaseService = require(script.Parent.Services.BaseService)

local StudioTestHook = {}

local function sortedKeys(t: { [string]: any }): { string }
	local keys = {}
	for k in t do
		table.insert(keys, k)
	end
	table.sort(keys)
	return keys
end

-- Espèces disposant d'un modèle Blender en priorité (les autres familles ne sont pas encore produites)
local function modeledFirst(keys: { string }): { string }
	local assets = game.ReplicatedStorage:FindFirstChild("Assets")
	local a, b = {}, {}
	for _, k in keys do
		local d = Catalog.Dragons[k] :: any
		if assets and d and d.model and assets:FindFirstChild(d.model) then
			table.insert(a, k)
		else
			table.insert(b, k)
		end
	end
	return if #a > 0 then a else b
end

local function fillBase(player: Player): string
	local profile = Session.profile(player)
	if not profile then
		return "pas de profil"
	end
	profile.productionSlots = GameConfig.Base.MaxProductionSlots
	local species = modeledFirst(sortedKeys(Catalog.Dragons))
	local sizes = sortedKeys(Catalog.Sizes)
	local mutations = sortedKeys(Catalog.Mutations)
	local n = 0
	for _ in profile.dragons do
		n += 1
	end
	local i = 0
	while n < GameConfig.Base.MaxProductionSlots do
		i += 1
		BaseService.createDragon(
			profile,
			species[(i - 1) % #species + 1],
			sizes[(i - 1) % #sizes + 1],
			mutations[(i - 1) % #mutations + 1]
		)
		n += 1
	end
	profile.upgrades.LizardSlots = GameConfig.Upgrades.LizardSlots.Max
	local lizards = sortedKeys(Catalog.Lizards)
	for k = 1, 10 do
		local uid = tostring(os.clock()) .. "_" .. k
		profile.lizards["test" .. k .. "_" .. string.sub(uid, -4)] =
			{ species = lizards[(k - 1) % #lizards + 1], obtainedAt = os.time() }
	end
	BaseService.refreshSlots(player)
	Session.sync(player)
	return ("base remplie : %d dragons, lézards actifs max"):format(n)
end

local function fillOthers(): string
	local monde = workspace:FindFirstChild("Monde")
	local species = modeledFirst(sortedKeys(Catalog.Dragons))
	local lizards = sortedKeys(Catalog.Lizards)
	local now = workspace:GetServerTimeNow()
	local filled = 0
	for b = 2, 4 do
		local base = monde and monde:FindFirstChild("Base" .. b)
		if not base or base:GetAttribute("OwnerUserId") then
			continue
		end
		base:SetAttribute("Rebirths", (b - 1) * 3)
		for i = 1, GameConfig.Base.MaxProductionSlots do
			local slot = base:FindFirstChild("Perchoir" .. i)
			if slot then
				slot:SetAttribute("Unlocked", true)
				slot:SetAttribute("DragonSpecies", species[(i + b * 5) % #species + 1])
				slot:SetAttribute("TripDuration", 8 + (i % 5))
				slot:SetAttribute("TripStart", now - (i * 0.7) % 8)
			end
		end
		local f = base:FindFirstChild("Travailleurs") or Instance.new("Folder")
		f.Name = "Travailleurs"
		f.Parent = base
		for k = 1, 10 do
			local obj = Instance.new("Configuration")
			obj.Name = "LezardTest" .. k
			obj:SetAttribute("Species", lizards[(k + b) % #lizards + 1])
			obj:SetAttribute("Phase", if k % 2 == 0 then "ToSell" else "ToCollector")
			obj:SetAttribute("PhaseStart", now - k * 0.4)
			obj:SetAttribute("PhaseDuration", 6)
			obj.Parent = f
		end
		filled += 1
	end
	return ("%d bases remplies visuellement"):format(filled)
end

local function stats(): string
	local out = {}
	local monde = workspace:FindFirstChild("Monde")
	for b = 1, 4 do
		local base = monde and monde:FindFirstChild("Base" .. b)
		if base then
			table.insert(out, ("Base%d=%d"):format(b, #base:GetDescendants()))
		end
	end
	table.insert(out, "workspace=" .. #workspace:GetDescendants())
	return table.concat(out, " ")
end

function StudioTestHook.start()
	local fn = Instance.new("BindableFunction")
	fn.Name = "StudioTest"
	fn.OnInvoke = function(command: string, userId: number?)
		if command == "fillBase" then
			local player = if userId then Players:GetPlayerByUserId(userId) else Players:GetPlayers()[1]
			return if player then fillBase(player) else "aucun joueur"
		elseif command == "fillOthers" then
			return fillOthers()
		elseif command == "stats" then
			return stats()
		elseif command == "grant" then
			local player = Players:GetPlayers()[1]
			if player and typeof(userId) == "number" then
				Session.addMoney(player, userId, "studio")
				Session.sync(player)
				return "crédité " .. tostring(userId)
			end
			return "aucun joueur"
		elseif command == "profile" then
			local player = Players:GetPlayers()[1]
			local profile = player and Session.profile(player)
			if not profile then
				return "pas de profil"
			end
			local ups = {}
			for k, v in profile.upgrades do
				table.insert(ups, k .. "=" .. tostring(v))
			end
			table.sort(ups)
			local ds = {}
			for _, d in profile.dragons do
				table.insert(
					ds,
					("%s(niv%d,vol%d,slot%s)"):format(d.species, d.level or 1, d.speedLevel or 0, tostring(d.slot))
				)
			end
			local liz = 0
			for _ in profile.lizards do
				liz += 1
			end
			return ("argent=%d emplacements=%d rebirths=%d lezards=%d | %s | %s"):format(
				profile.money,
				profile.productionSlots,
				profile.rebirths,
				liz,
				table.concat(ups, ","),
				table.concat(ds, " ")
			)
		end
		return "commande inconnue"
	end
	fn.Parent = ServerStorage
	warn("[StudioTestHook] actif (Studio uniquement)")
end

return StudioTestHook
