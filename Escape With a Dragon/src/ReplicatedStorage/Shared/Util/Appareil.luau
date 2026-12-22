--!strict
-- Sur quel appareil le joueur joue-t-il ? Une seule règle pour tout le client (audit F168). Avant, « aucun clavier »
-- servait de preuve : un téléphone ou une tablette avec un clavier branché recevait l'interface du PC, ses boutons sous
-- les commandes tactiles de Roblox.
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Appareil = {}

export type Format = "PC" | "Tablet" | "Phone" | "Console"

-- essais dans Studio uniquement : Workspace.FormatEssai = "PC" / "Phone" / "Tablet" / "Console" (sans effet en ligne)
local function essai(): Format?
	local e = if RunService:IsStudio() then Workspace:GetAttribute("FormatEssai") else nil
	return if e == "PC" or e == "Tablet" or e == "Phone" or e == "Console" then e :: Format else nil
end

local function petitCote(): number
	local cam = Workspace.CurrentCamera
	return if cam then math.min(cam.ViewportSize.X, cam.ViewportSize.Y) else 400
end

-- Joue-t-il au doigt en ce moment ? PreferredInput est la réponse de Roblox : seule commande présente, ou la dernière
-- utilisée (une manette branchée sur un téléphone répond « Gamepad »).
function Appareil.tactile(): boolean
	local e = essai()
	if e then
		return e == "Phone" or e == "Tablet"
	end
	local ok, prefere = pcall(function()
		return (UserInputService :: any).PreferredInput
	end)
	if ok and prefere ~= nil then
		return prefere == Enum.PreferredInput.Touch
	end
	return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
end

-- Téléphone ou tablette ? Un petit écran tactile en est toujours un, même avec un clavier ou une manette ; un grand
-- écran tactile avec clavier (tablette ou ordinateur portable) seulement tant que le joueur se sert du doigt.
function Appareil.mobile(): boolean
	local e = essai()
	if e then
		return e == "Phone" or e == "Tablet"
	end
	if GuiService:IsTenFootInterface() or not UserInputService.TouchEnabled then
		return false
	end
	return not UserInputService.KeyboardEnabled or petitCote() < 500 or Appareil.tactile()
end

function Appareil.format(): Format
	local e = essai()
	if e then
		return e :: Format
	elseif GuiService:IsTenFootInterface() then
		return "Console"
	elseif Appareil.mobile() then
		return (if petitCote() < 600 then "Phone" else "Tablet") :: Format
	end
	return "PC"
end

return Appareil
