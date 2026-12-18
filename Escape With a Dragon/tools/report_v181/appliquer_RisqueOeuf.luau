-- Report v181 -> dépôt pour RisqueOeuf (généré par generer.py ; à exécuter en mode Edit dans la place PRIVÉE)
local function empreinte(s)
	s = string.gsub(s, "\r", "")
	local h = 0
	for i = 1, #s do
		h = (h * 131 + string.byte(s, i)) % 1000000007
	end
	return #s, h
end
local cible = game.StarterPlayer.StarterPlayerScripts.Client.Controllers.RisqueOeuf
local l, h = empreinte(cible.Source)
if l == 2868 and h == 20887583 then
	return "RisqueOeuf : déjà à jour, rien écrit"
end
if not (l == 2775 and h == 450406396) then
	return "RisqueOeuf : REFUS, le script de la place n'est pas la version v181 attendue (" .. l .. " octets)"
end
cible.Source = [=====[--!strict
-- CQ final phase 1 : indicateur simple AVANT de voler un œuf : « Accessible », « Risqué » ou « Très difficile ».
-- Calculé pour CE joueur (vitesse, force, monture comprise par la vitesse réelle du personnage) avec la règle de
-- poursuite « porte ×1,2 » appliquée par le serveur. Aucun chiffre affiché : un seul mot, dans le texte de l'invite.
-- Le serveur reste seul juge de la poursuite ; ceci n'est qu'une estimation, modifiée localement.
local ProximityPromptService = game:GetService("ProximityPromptService")
local Players = game:GetService("Players")

local GameConfig = require(game.ReplicatedStorage.Shared.Config.GameConfig)
local Catalog = require(game.ReplicatedStorage.Shared.Catalog)
local ProgressionInfo = require(game.ReplicatedStorage.Shared.Logic.ProgressionInfo)
local State = require(script.Parent.State)
local Donnees = require(script.Parent.Parent.UI.Donnees)

local RisqueOeuf = {}

local BAL = GameConfig.Balance.Profiles[GameConfig.Balance.Active] or GameConfig.Balance.Profiles.Ancien
local CFG: ProgressionInfo.Cfg = {
	PenaltyPerKg = GameConfig.Eggs.CarrySpeedPenaltyPerKg,
	MinFactor = GameConfig.Eggs.MinCarrySpeedFactor,
	MaxStrengthLevel = GameConfig.Upgrades.Strength.Max,
	Relief = BAL.FloorStrengthRelief,
	GuardianBase = GameConfig.Guardian.BaseSpeed,
	GuardianPerBiome = BAL.GuardianSpeedPerBiome,
	Marge = 0.9,
	Biomes = 12,
	Seuils = GameConfig.Guardian.RiskThresholds, -- même règle que le mot affiché sur l'œuf
}

-- mot affiché pour cette invite (nil si ce n'est pas un œuf de nid ou si l'état n'est pas encore reçu)
function RisqueOeuf.mot(prompt: ProximityPrompt): string?
	local biome, nid, taille =
		prompt:GetAttribute("OeufBiome"), prompt:GetAttribute("OeufNid"), prompt:GetAttribute("OeufTaille")
	local s = State.Current
	if type(biome) ~= "number" or type(nid) ~= "number" or type(taille) ~= "string" or not s then
		return nil
	end
	local sz = Catalog.Sizes[taille]
	if not sz then
		return nil
	end
	local v, f, nf = Donnees.mesuresPortage(s, 0, 0)
	-- monture ou bonus temporaires : la vitesse réelle du personnage (sans œuf) fait foi si elle est plus grande
	local char = Players.LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum and hum.WalkSpeed > v then
		v = hum.WalkSpeed
	end
	local k = ProgressionInfo.facteur(sz.weightKg, BAL.CarryFloor[taille] or 0, f, nf, CFG)
	local r = ProgressionInfo.risque(v * k, biome, nid, CFG, GameConfig.Guardian.RiskThresholds)
	return ProgressionInfo.LibelleRisque[r]
end

function RisqueOeuf.start()
	ProximityPromptService.PromptShown:Connect(function(prompt)
		local base = prompt:GetAttribute("OeufTexte")
		if type(base) ~= "string" then
			return
		end
		local mot = RisqueOeuf.mot(prompt)
		prompt.ObjectText = if mot then base .. " · " .. mot else base
	end)
end

return RisqueOeuf
]=====]
local l2, h2 = empreinte(cible.Source)
return "RisqueOeuf : "
	.. (if l2 == 2868 and h2 == 20887583 then "reporté et vérifié" else "ÉCHEC de vérification après écriture")
