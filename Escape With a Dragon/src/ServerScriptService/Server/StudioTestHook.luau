--!strict
-- Crochet de TEST réservé à Roblox Studio (jamais actif en jeu publié : Main ne le démarre que si RunService:IsStudio()).
-- Sert aux tests de charge : un script lancé depuis Studio ne partage pas l'état des modules du serveur,
-- il passe donc par cette BindableFunction (ServerStorage.StudioTest).
--   Invoke("fillBase", userId?) : 21 emplacements, 21 dragons variés, 10 lézards actifs.
--   Invoke("stats")             : nombre d'instances par base.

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

local function fillBase(player: Player): string
	local profile = Session.profile(player)
	if not profile then
		return "pas de profil"
	end
	profile.productionSlots = GameConfig.Base.MaxProductionSlots
	local species = sortedKeys(Catalog.Dragons)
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
		elseif command == "stats" then
			return stats()
		end
		return "commande inconnue"
	end
	fn.Parent = ServerStorage
	warn("[StudioTestHook] actif (Studio uniquement)")
end

return StudioTestHook
