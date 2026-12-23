--!strict
-- Interface rangée pendant une scène plein écran (éclosion, fusion, Rebirth), puis rendue telle qu'elle était.
-- Chaque scène avait sa propre liste. Celle du Rebirth n'y mettait que le HUD : le panneau du Roll, le cadeau et le
-- joystick restaient par-dessus (audit F186). À la fin des autres, le chat revenait au téléphone sur la fenêtre encore
-- ouverte, où le HUD l'avait caché (audit F187).
local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")

local Scene = {}
local caches: { ScreenGui } = {}
local roblox: { Enum.CoreGuiType } = {} -- chat, liste des joueurs...

local function ecrans(): Instance
	return Players.LocalPlayer:WaitForChild("PlayerGui")
end

-- `sauf` : nom de l'écran de la scène
function Scene.cacher(sauf: string)
	for _, g in ecrans():GetChildren() do
		if g:IsA("ScreenGui") and g.Name ~= sauf and g.Enabled then
			g.Enabled = false
			table.insert(caches, g)
		end
	end
	for _, t in Enum.CoreGuiType:GetEnumItems() do
		pcall(function()
			if t ~= Enum.CoreGuiType.All and StarterGui:GetCoreGuiEnabled(t) then
				StarterGui:SetCoreGuiEnabled(t, false)
				table.insert(roblox, t)
			end
		end)
	end
end

function Scene.rendre()
	for _, g in caches do
		if g.Parent then
			g.Enabled = true
		end
	end
	table.clear(caches)
	for _, t in roblox do
		pcall(function()
			StarterGui:SetCoreGuiEnabled(t, true)
		end)
	end
	table.clear(roblox)
end

-- Une fenêtre, une scène ou un duel a tout l'écran (le HUD est éteint pendant une scène ou un duel).
-- F321 : « Dialogue » aussi. Le panneau du Roll restait par-dessus les cadeaux du jour, et un doigt y lançait un tirage.
function Scene.occupe(): boolean
	local hud = ecrans():FindFirstChild("HUD") :: ScreenGui?
	return hud ~= nil
		and (not hud.Enabled or hud:FindFirstChild("Fenetre") ~= nil or hud:FindFirstChild("Dialogue") ~= nil)
end

-- Duel en cours, ou son résultat encore à l'écran (il y reste jusqu'à 12 s après la fin du duel, avec SA caméra) :
-- une éclosion partait dessous, puis perdait la vue (audit F195).
function Scene.duel(): boolean
	return Players.LocalPlayer:GetAttribute("EnDuel") == true or ecrans():FindFirstChild("AreneCombat") ~= nil
end

return Scene
