--!strict
-- Interface rangée pendant une scène plein écran (éclosion, fusion, Rebirth), puis rendue telle qu'elle était.
-- Chaque scène avait sa propre liste. Celle du Rebirth n'y mettait que le HUD : le panneau du Roll, le cadeau et le
-- joystick restaient par-dessus (audit F186). À la fin des autres, le chat revenait au téléphone sur la fenêtre encore
-- ouverte, où le HUD l'avait caché (audit F187).
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local StarterGui = game:GetService("StarterGui")

local Scene = {}
local caches: { LayerCollector } = {}
local roblox: { Enum.CoreGuiType } = {} -- chat, liste des joueurs...
-- Lot 24 (F436) : « Fusionner » restait affiché au milieu de la fusion, et les pancartes des lézards à adopter passaient en
-- gros plan devant la caméra du Rebirth. `Enabled` appartient aux fenêtres (Hud) : les scènes passent par le nombre
-- d'invites montrées à la fois.
local invites: number? = nil

local function ecrans(): Instance
	return Players.LocalPlayer:WaitForChild("PlayerGui")
end

-- `sauf` : nom de l'écran de la scène
function Scene.cacher(sauf: string)
	for _, g in ecrans():GetChildren() do
		if
			(g:IsA("ScreenGui") and g.Name ~= sauf or g:IsA("SurfaceGui") and g.Name == "InfoLezard")
			and (g :: LayerCollector).Enabled
		then
			(g :: LayerCollector).Enabled = false
			table.insert(caches, g :: LayerCollector)
		end
	end
	if not invites then
		invites = ProximityPromptService.MaxPromptsVisible
		ProximityPromptService.MaxPromptsVisible = 0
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
	if invites then
		ProximityPromptService.MaxPromptsVisible = invites
		invites = nil
	end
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

-- Lot 23 : l'éclosion, la fusion et la Renaissance prennent chacune la caméra et tout l'écran. Un œuf arrivé à terme
-- pendant une fusion lançait sa scène par-dessus, et la première finie rendait la vue et le HUD au milieu de l'autre.
local SCENES = { "Eclosion", "FusionFx", "Renaissance" } -- nom de leur écran
local PATIENCE = 40 -- s ; aucune ne dure autant quand une autre l'attend. Au-delà la suivante part quand même
local attente: { {} } = {} -- celles qui attendent, dans l'ordre : trois œufs à la suite laissent passer une fusion

function Scene.enCours(): Instance?
	for _, nom in SCENES do
		local ecran = ecrans():FindFirstChild(nom)
		if ecran then
			return ecran
		end
	end
	return nil
end

function Scene.attendue(): boolean
	return #attente > 0
end

-- Rend la main quand vient le tour de la scène : à appeler juste avant de créer son écran, sans autre attente entre les deux.
-- La patience vaut pour une seule scène : elle repart quand celle de devant laisse la place à une autre, et après un duel,
-- qui finit toujours, parfois au bout de plusieurs manches (audit F195).
function Scene.attendre()
	local moi = {}
	table.insert(attente, moi)
	local reste, premier, ecran = PATIENCE, attente[1], Scene.enCours()
	while Scene.duel() or (reste > 0 and (attente[1] ~= moi or Scene.enCours())) do
		reste -= task.wait(0.2)
		if Scene.duel() or attente[1] ~= premier or Scene.enCours() ~= ecran then
			reste, premier, ecran = PATIENCE, attente[1], Scene.enCours()
		end
	end
	table.remove(attente, table.find(attente, moi))
end

return Scene
