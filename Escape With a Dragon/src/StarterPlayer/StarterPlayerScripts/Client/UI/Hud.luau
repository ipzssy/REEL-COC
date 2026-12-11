--!strict
-- HUD fidèle aux maquettes 03 (mobile), 04 (PC) et 06 (production), contraint par le cahier des charges §27 :
--   haut : monnaie · ACCUEIL / SAUVAGE · Jour / Nuit · bandeau de notifications
--   gauche : Rebirth, Index (+ Boutique, Avis, Cadeaux en phase 10)   droite : Dragons, Paramètres (+ Stats sur téléphone)
--   bas : sac x/15 au centre, barre rapide, statistiques (argent, force, vitesse, Rebirth, amis)
-- Profils d'appareil : PC, Tablette, Téléphone, Console. Le centre de l'écran, le joystick (bas-gauche)
-- et le saut (bas-droite) ne sont jamais recouverts. Aucun bouton sans fonction réelle.

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")

local Shared = game.ReplicatedStorage.Shared
local GameConfig = require(Shared.Config.GameConfig)
local Catalog = require(Shared.Catalog)
local Economy = require(Shared.Logic.Economy)
local MutationStats = require(Shared.Logic.MutationStats)
local Fusion = require(Shared.Logic.Fusion)
local DragonRoles = require(Shared.Logic.DragonRoles)
local DayNight = require(Shared.Logic.DayNight)
local Net = require(Shared.Net)
local ModelFactory = require(Shared.Util.ModelFactory)
local Theme = require(script.Parent.Theme)
local Apercu = require(script.Parent.Apercu)
local State = require(script.Parent.Parent.Controllers.State)
local Visuals = require(script.Parent.Parent.Controllers.Visuals)
local GraphicsProfile = require(script.Parent.Parent.Controllers.GraphicsProfile)

local Hud = {}
local player = Players.LocalPlayer
local C = Theme.Colors
local fmt = Economy.format

-- Probabilité lisible : jamais « 0.00 % » pour une chance réelle mais très faible.
local function fmtChance(p: number): string
	if p <= 0 then
		return "0 %"
	end
	local pct = p * 100
	if pct >= 0.1 then
		return string.format("%.2f %%", pct)
	elseif pct >= 0.001 then
		return string.format("%.3f %%", pct)
	end
	return "1 sur " .. fmt(math.floor(1 / p + 0.5))
end

export type Profile = "PC" | "Tablet" | "Phone" | "Console"

local gui: ScreenGui
local uiScale: UIScale
local profile: Profile = "PC"
local panels: { [string]: Frame } = {}
local bodies: { [string]: ScrollingFrame } = {}
local badges: { [string]: TextLabel } = {}
local refreshers: { [string]: ({ [string]: any }) -> () } = {}
local dynamic: { [string]: TextLabel } = {}
local statsPanel: Frame
local banner: TextLabel
local bannerFrame: Frame

function Hud.deviceProfile(): Profile
	if GuiService:IsTenFootInterface() then
		return "Console"
	end
	if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
		local cam = Workspace.CurrentCamera
		local v = if cam then cam.ViewportSize else Vector2.new(800, 400)
		return if math.min(v.X, v.Y) < 600 then "Phone" else "Tablet"
	end
	return "PC"
end

-- ===== Ouverture des menus =====
local function open(name: string)
	local p = panels[name]
	-- s'ouvre s'il est masqué ou en train de se refermer (Theme.closePanel)
	local opening = if p then (not p.Visible or p:GetAttribute("Fermeture") == true) else false
	for n, q in panels do
		if n ~= name then
			Theme.closePanel(q)
		end
	end
	if not p then
		return
	end
	if opening then
		Theme.openPanel(p)
		local s = State.Current
		if s and refreshers[name] then
			refreshers[name](s)
		end
		if profile == "Console" then
			local close = p:FindFirstChild("Fermer")
			GuiService.SelectedObject = if close and close:IsA("GuiObject") then close else nil
		end
	else
		Theme.closePanel(p)
		if profile == "Console" then
			GuiService.SelectedObject = nil
		end
	end
end
Hud.open = open

local function clear(f: Instance)
	Apercu.detacher(f)
	for _, c in f:GetChildren() do
		if not c:IsA("UIListLayout") and not c:IsA("UIGridLayout") then
			c:Destroy()
		end
	end
end

local function row(body: Instance, order: number, height: number): Frame
	local r = Instance.new("Frame")
	r.Size = UDim2.new(1, -12, 0, height)
	r.BackgroundColor3 = Color3.new(1, 1, 1)
	r.LayoutOrder = order
	Theme.corner(r, 12)
	Theme.stroke(r, 2)
	Theme.gradient(r, C.PanelLight, C.PanelTop)
	r.Parent = body
	return r
end

local function vlist(parent: Instance, padding: number)
	local l = Instance.new("UIListLayout")
	l.Padding = UDim.new(0, padding)
	l.SortOrder = Enum.SortOrder.LayoutOrder
	l.HorizontalAlignment = Enum.HorizontalAlignment.Center
	l.Parent = parent
end

local function hlist(parent: Instance, padding: number)
	local l = Instance.new("UIListLayout")
	l.FillDirection = Enum.FillDirection.Horizontal
	l.HorizontalAlignment = Enum.HorizontalAlignment.Center
	l.VerticalAlignment = Enum.VerticalAlignment.Center
	l.Padding = UDim.new(padding, 0)
	l.SortOrder = Enum.SortOrder.LayoutOrder
	l.Parent = parent
end

local function frame(name: string, size: UDim2, pos: UDim2, anchor: Vector2?): Frame
	local f = Instance.new("Frame")
	f.Name = name
	f.BackgroundTransparency = 1
	f.Size = size
	f.Position = pos
	f.AnchorPoint = anchor or Vector2.zero
	f.Parent = gui
	return f
end

local function leftAlign(l: TextLabel): TextLabel
	l.TextXAlignment = Enum.TextXAlignment.Left
	return l
end

-- Marge « zone sûre » des téléviseurs : jusqu'à 5 % de chaque bord peut être rogné (overscan).
-- Vu au simulateur Xbox : colonnes à 8 px du bord.
local function tvMargin(): (number, number)
	if profile == "Console" then
		return 0.045, 0.04
	end
	return 0, 0
end

-- ===== Barre du haut (maquettes 03/04) =====
local function buildTop()
	local phone = profile == "Phone"
	-- Une seule monnaie de jeu (cahier des charges) : pas de gemmes ni d'orbes-monnaie comme sur la maquette 04.
	local _, coin = Theme.pill(
		gui,
		"🪙 0",
		UDim2.fromScale(if phone then 0.17 else 0.15, 0.065),
		UDim2.fromScale(0.01 + tvMargin(), 0.012)
	)
	dynamic.Coins = coin
	-- ACCUEIL (bleu, maison) / SAUVAGE (vert, arbre)
	local nav = frame(
		"Navigation",
		-- Téléphone : au moins ~44 px de haut pour le pouce (test Galaxy A06 : 22 px avant)
		UDim2.fromScale(if phone then 0.44 else 0.34, if phone then 0.13 else 0.085),
		UDim2.fromScale(0.5, 0.012),
		Vector2.new(0.5, 0)
	)
	hlist(nav, 0.03)
	local home = Theme.button(nav, "🏠 ACCUEIL", C.BlueTop, UDim2.fromScale(0.48, 1), nil, function()
		Net.event("Teleport"):FireServer("Home")
	end, C.BlueBottom)
	home.LayoutOrder = 1
	local wild = Theme.button(nav, "🌲 SAUVAGE", C.GreenTop, UDim2.fromScale(0.48, 1), nil, function()
		Net.event("Teleport"):FireServer("Wild")
	end, C.GreenBottom)
	wild.LayoutOrder = 2
	-- Jour / Nuit : deux pilules sur PC/tablette/console comme la maquette 04, une seule sur téléphone
	local dn = frame(
		"JourNuit",
		UDim2.fromScale(if phone then 0.17 else 0.27, 0.065),
		UDim2.fromScale(0.99 - tvMargin(), 0.012),
		Vector2.new(1, 0)
	)
	hlist(dn, 0.03)
	local _, day = Theme.pill(dn, "☀️ Jour 5:00", UDim2.fromScale(if phone then 1 else 0.48, 1))
	dynamic.Day = day
	if not phone then
		local nf, night = Theme.pill(dn, "🌙 Nuit 1:00", UDim2.fromScale(0.48, 1))
		nf.LayoutOrder = 2
		dynamic.Night = night
	end
	-- Bandeau « Œufs rares découverts ! » (maquette 04) réutilisé pour toutes les notifications
	bannerFrame = Instance.new("Frame")
	bannerFrame.Name = "Bandeau"
	bannerFrame.AnchorPoint = Vector2.new(0.5, 0)
	bannerFrame.Position = UDim2.fromScale(0.5, if phone then 0.16 else 0.11)
	bannerFrame.Size = UDim2.fromScale(if phone then 0.42 else 0.34, 0.055)
	bannerFrame.BackgroundColor3 = Color3.new(1, 1, 1)
	bannerFrame.Visible = false
	Theme.corner(bannerFrame, 100)
	Theme.stroke(bannerFrame, 3, C.Border)
	Theme.gradient(bannerFrame, C.Purple, C.PanelTop)
	bannerFrame.Parent = gui
	banner = Theme.label(bannerFrame, "", UDim2.fromScale(0.92, 0.76), UDim2.fromScale(0.04, 0.12), C.Gold)
end

local ICONS: { [string]: string } = {
	RareEgg = "🥚 ",
	Error = "⛔ ",
	Warning = "⚠️ ",
	Reward = "✨ ",
	Money = "🪙 ",
	Night = "🌙 ",
	Day = "☀️ ",
	Info = "",
}

local bannerToken = 0
function Hud.notify(kind: string, text: string)
	bannerToken += 1
	local token = bannerToken
	banner.Text = (ICONS[kind] or "") .. text
	banner.TextColor3 = if kind == "Error"
		then Color3.fromRGB(255, 150, 150)
		elseif kind == "Money" or kind == "Reward" then C.GreenTop
		elseif kind == "RareEgg" then C.Pink
		else C.Gold
	bannerFrame.Visible = true
	task.delay(if kind == "RareEgg" then 6 else 3.5, function()
		if token == bannerToken then
			bannerFrame.Visible = false
		end
	end)
end

-- ===== Colonnes latérales (maquettes 03/04) =====
local function column(name: string, side: number, buttons: { { any } })
	local phone = profile == "Phone"
	local mx = tvMargin()
	local col = frame(
		name,
		UDim2.fromScale(0.09, if phone then 0.5 else 0.6),
		UDim2.new(if side < 0 then mx else 1 - mx, if side < 0 then 8 else -8, if phone then 0.15 else 0.16, 0),
		Vector2.new(if side < 0 then 0 else 1, 0)
	)
	local l = Instance.new("UIListLayout")
	l.Padding = UDim.new(0.02, 0)
	l.HorizontalAlignment = if side < 0 then Enum.HorizontalAlignment.Left else Enum.HorizontalAlignment.Right
	l.SortOrder = Enum.SortOrder.LayoutOrder
	l.Parent = col
	-- téléphone : 4 boutons (phase 7, « Monture ») tiennent dans la colonne sans descendre sur le bouton de saut
	local h = if phone then math.min(0.28, 0.98 / #buttons - 0.02) else 0.17
	for i, def in buttons do
		local b = Theme.iconButton(col, def[1], def[2], UDim2.fromScale(1, h), def[3])
		local ar = Instance.new("UIAspectRatioConstraint")
		ar.Parent = b
		b.LayoutOrder = i
		if def[4] then
			badges[def[4]] = Theme.badge(b)
		end
	end
end

-- ===== Bas : sac + barre rapide + statistiques =====
local function buildBottom()
	local phone = profile == "Phone"
	-- Téléphone : la barre reste dans les 44 % centraux, joystick (gauche) et saut (droite) restent libres.
	local hot = frame(
		"BarreRapide",
		UDim2.fromScale(if phone then 0.46 else 0.36, if phone then 0.16 else 0.115),
		UDim2.new(0.5, 0, 1 - select(2, tvMargin()), -6),
		Vector2.new(0.5, 1)
	)
	hlist(hot, 0.015)
	local hotDefs: { { any } } = {
		{ "🥚", "Œufs", "Oeufs", "Oeufs" },
		{ "🐉", "Dragons", "Dragons", nil },
		{ "🦎", "Lézards", "Roll", nil },
		{ "⬆️", "Améliorer", "Ameliorations", nil },
	}
	for i, d in hotDefs do
		local b = Theme.iconButton(hot, d[1], d[2], UDim2.fromScale(0.23, 1), function()
			open(d[3])
		end)
		b.LayoutOrder = i
		if d[4] then
			badges["hot" .. d[4]] = Theme.badge(b)
		end
	end
	-- Sac à dos centré juste au-dessus de la barre (maquettes 03/04)
	local sacFrame, sac = Theme.pill(
		gui,
		"🎒 Sac à dos 0/15",
		UDim2.fromScale(if phone then 0.26 else 0.2, if phone then 0.07 else 0.06)
	)
	sacFrame.Name = "Sac"
	sacFrame.AnchorPoint = Vector2.new(0.5, 1)
	sacFrame.Position = UDim2.new(0.5, 0, (if phone then 0.83 else 0.875) - select(2, tvMargin()), -10)
	dynamic.Sac = sac
	-- Statistiques bas-gauche (maquette 04). Téléphone : repliées derrière le bouton « Stats » (joystick libre).
	statsPanel = Instance.new("Frame")
	statsPanel.Name = "Statistiques"
	statsPanel.BackgroundColor3 = Color3.new(1, 1, 1)
	-- Tout écran tactile (téléphone, tablette, même avec clavier) : le joystick occupe le bas-gauche.
	-- Vu au simulateur iPad : le panneau recouvrait le joystick.
	if phone or UserInputService.TouchEnabled then
		statsPanel.AnchorPoint = Vector2.new(1, 0)
		statsPanel.Position = UDim2.fromScale(0.88, 0.16)
		statsPanel.Size = UDim2.fromScale(if phone then 0.3 else 0.22, if phone then 0.34 else 0.24)
		statsPanel.Visible = false
	else
		statsPanel.AnchorPoint = Vector2.new(0, 1)
		local mx, my = tvMargin()
		statsPanel.Position = UDim2.new(mx, 8, 1 - my, -8)
		statsPanel.Size = UDim2.fromScale(0.2, 0.22)
	end
	Theme.corner(statsPanel, 16)
	Theme.stroke(statsPanel, 3, C.Border)
	Theme.gradient(statsPanel, C.PanelTop, C.PanelBottom)
	statsPanel.Parent = gui
	local l = Instance.new("UIListLayout")
	l.Padding = UDim.new(0.02, 0)
	l.SortOrder = Enum.SortOrder.LayoutOrder
	l.HorizontalAlignment = Enum.HorizontalAlignment.Center
	l.VerticalAlignment = Enum.VerticalAlignment.Center
	l.Parent = statsPanel
	for i, key in { "Argent", "Force", "Vitesse", "Rebirth", "Amis" } do
		local lab = leftAlign(Theme.label(statsPanel, key, UDim2.fromScale(0.9, 0.17)))
		lab.LayoutOrder = i
		dynamic[key] = lab
	end
end

-- ===== Menus =====
local UPGRADE_ORDER = {
	"OrbSellValue",
	"LizardHarvestSpeed",
	"LizardSlots",
	"ProductionSlots",
	"Strength",
	"Speed",
	"RollLuck",
	"RollSlots",
}

local function refreshUpgrades(s: { [string]: any })
	local body = bodies.Ameliorations
	clear(body)
	for i, id in UPGRADE_ORDER do
		local u = GameConfig.Upgrades[id]
		local level = if id == "ProductionSlots"
			then s.productionSlots - GameConfig.Base.StartingProductionSlots
			else (s.upgrades[id] or 0)
		local r = row(body, i, 66)
		local maxed = level >= u.Max
		local benefit = if u.Unit == "%"
			then string.format(
				"+%d%% → +%d%%",
				math.floor(level * u.PerLevel * 100 + 0.5),
				math.floor((level + 1) * u.PerLevel * 100 + 0.5)
			)
			else string.format("%s → %s", tostring(level * u.PerLevel), tostring((level + 1) * u.PerLevel))
		-- phase 6 : l'avantage concret, pas seulement le niveau
		if id == "Strength" then
			local f0, f1 = 5 + level * u.PerLevel, 5 + (level + 1) * u.PerLevel
			benefit = string.format("Force %d → %d · œuf porté sans ralentir jusqu'à %.1f kg", f0, f1, f1 * 0.5)
		elseif id == "Speed" then
			local w = GameConfig.Player.BaseWalkSpeed
			benefit = string.format(
				"Vitesse %.1f → %.1f · pour semer les gardiens",
				w + level * u.PerLevel,
				w + (level + 1) * u.PerLevel
			)
		elseif id == "LizardSlots" then
			local n = GameConfig.Lizards.StartingActiveSlots + level
			benefit = string.format("Lézards au travail : %d → %d", n, n + 1)
		elseif id == "ProductionSlots" then
			benefit = string.format("Emplacements : %d → %d", s.productionSlots, s.productionSlots + 1)
		elseif id == "RollSlots" then
			local n = GameConfig.Roll.StartingRollSlots + level
			benefit = string.format("Emplacements de Roll : %d → %d", n, n + 1)
		elseif id == "RollLuck" then
			benefit = string.format(
				"Chance %d → %d · raretés supérieures +%d %% chacune",
				level,
				level + 1,
				math.floor((level + 1) * GameConfig.Roll.LuckPerLevel * 100 + 0.5)
			)
		end
		local cost: number
		if id == "ProductionSlots" then
			local b = GameConfig.Base
			cost = Economy.slotPrice(
				s.productionSlots + 1,
				b.StartingProductionSlots,
				b.SlotBasePrice,
				b.SlotPriceGrowth,
				s.rebirths,
				b.SlotRebirthPriceIncrease
			)
		else
			cost = Economy.upgradeCost(u.Base, u.Growth, level)
		end
		leftAlign(
			Theme.label(
				r,
				string.format("%s  (niv. %d/%d)", u.Name, level, u.Max),
				UDim2.fromScale(0.62, 0.46),
				UDim2.fromScale(0.03, 0.06)
			)
		)
		leftAlign(
			Theme.label(
				r,
				if maxed then "MAX" else benefit,
				UDim2.fromScale(0.62, 0.36),
				UDim2.fromScale(0.03, 0.56),
				C.Gold
			)
		)
		Theme.button(
			r,
			if maxed then "MAX" else "🪙 " .. fmt(cost),
			if maxed then C.Grey elseif s.money >= cost then C.GreenTop else C.Red,
			UDim2.fromScale(0.3, 0.78),
			UDim2.fromScale(0.68, 0.11),
			function()
				if maxed then
					return
				end
				if id == "ProductionSlots" then
					Net.event("BuySlot"):FireServer()
				else
					Net.event("BuyUpgrade"):FireServer(id)
				end
			end
		)
	end
end

local oddsCache: { [string]: number }? = nil
local oddsLuck = -1
-- Aperçu 3D du lézard proposé par le Roll (un modèle par emplacement, aucun objet ajouté au monde).
local function lizardPreview(parent: GuiObject, slot: number, sp: any)
	local color = Catalog.rarityColor(sp.rarity)
	Apercu.montrer(parent, UDim2.fromOffset(6, 4), UDim2.new(0, 110, 1, -8), {
		cle = "Roll" .. slot,
		contenu = sp.id,
		fond = color:Lerp(Color3.fromRGB(28, 22, 60), 0.65),
		modele = function()
			return ModelFactory.lizard(sp, color)
		end,
	})
end

-- Aperçu 3D d'un dragon (menu Fusion) ; sans dragon : cadre vide avec un point d'interrogation.
local function dragonPreview(parent: GuiObject, cle: string, d: any, x: number)
	local pos, size = UDim2.fromScale(x, 0.13), UDim2.fromScale(0.26, 0.4)
	if not d then
		local f = Instance.new("Frame")
		f.Position, f.Size = pos, size
		f.BackgroundColor3 = Color3.fromRGB(28, 22, 60)
		Theme.corner(f, 10)
		Theme.label(f, "?", UDim2.fromScale(0.6, 0.6), UDim2.fromScale(0.2, 0.2), C.Grey)
		f.Parent = parent
		return
	end
	Apercu.montrer(parent, pos, size, {
		cle = cle,
		contenu = d.species .. "|" .. d.mutation,
		fond = Catalog.mutationColor(d.mutation):Lerp(Color3.fromRGB(28, 22, 60), 0.72),
		recul = 0.8,
		modele = function()
			return ModelFactory.dragon(Catalog.Dragons[d.species] :: any, d.mutation)
		end,
	})
end

local function refreshRoll(s: { [string]: any })
	local body = bodies.Roll
	clear(body)
	-- Les chances dépendent du niveau de Chance de Roll : recalculées par le serveur quand il change.
	local luck = s.upgrades.RollLuck or 0
	if luck ~= oddsLuck then
		oddsLuck = luck
		oddsCache = nil
		task.spawn(function()
			local ok, odds = pcall(function()
				return Net.func("GetCatalogOdds"):InvokeServer("Lizards")
			end)
			if ok and type(odds) == "table" then
				oddsCache = odds
				if panels.Roll.Visible and State.Current then
					refreshRoll(State.Current)
				end
			end
		end)
	end
	-- Table des chances par rareté (maquette 05), couleurs de rareté
	local byRarity: { [string]: number } = {}
	local odds = oddsCache
	if odds then
		for id, p in odds do
			local l = Catalog.Lizards[id]
			if l then
				byRarity[l.rarity] = (byRarity[l.rarity] or 0) + p
			end
		end
	end
	local shown: { any } = {}
	for _, r in Catalog.RarityList do
		if byRarity[r.id] then
			table.insert(shown, r)
		end
	end
	-- Les emplacements (bouton ROLL) d'abord, les probabilités ensuite : sinon le bouton était coupé
	-- en bas du panneau et il fallait faire défiler pour le voir (test Studio 2026-12-09).
	local oddsRow = row(body, 100, 40 + 32 * math.max(1, #shown))
	Theme.label(
		oddsRow,
		if odds then "Chances par rareté (ta chance incluse)" else "Chargement des chances…",
		UDim2.new(0.96, 0, 0, 30),
		UDim2.new(0.02, 0, 0, 4),
		C.Gold
	)
	for n, r in shown do
		local bar = Instance.new("Frame")
		bar.Size = UDim2.new(0.96, 0, 0, 26)
		bar.Position = UDim2.new(0.02, 0, 0, 38 + (n - 1) * 32)
		bar.BackgroundColor3 = Catalog.rarityColor(r.id)
		Theme.corner(bar, 8)
		Theme.stroke(bar, 2)
		bar.Parent = oddsRow
		leftAlign(Theme.label(bar, r.name, UDim2.fromScale(0.6, 0.8), UDim2.fromScale(0.03, 0.1)))
		Theme.label(bar, fmtChance(byRarity[r.id] or 0), UDim2.fromScale(0.3, 0.8), UDim2.fromScale(0.67, 0.1)).TextXAlignment =
			Enum.TextXAlignment.Right
	end
	local slots =
		math.min(GameConfig.Roll.MaxRollSlots, GameConfig.Roll.StartingRollSlots + (s.upgrades.RollSlots or 0))
	for i = 1, slots do
		local r = row(body, i, 96)
		local cur = s.rollSlots[tostring(i)]
		local sp = cur and Catalog.Lizards[cur.lizard]
		if sp then
			lizardPreview(r, i, sp)
			local p = if odds then odds[sp.id] or 0 else 0
			leftAlign(
				Theme.label(
					r,
					"🦎 " .. sp.name,
					UDim2.new(0.62, -118, 0.3, 0),
					UDim2.new(0.03, 108, 0.02, 0),
					Catalog.rarityColor(sp.rarity)
				)
			)
			leftAlign(
				Theme.label(
					r,
					string.format(
						"%s · vitesse %.1f · capacité %d",
						Catalog.Rarities[sp.rarity].name,
						sp.moveSpeed,
						sp.capacity
					),
					UDim2.new(0.62, -118, 0.22, 0),
					UDim2.new(0.03, 108, 0.54, 0)
				)
			)
			leftAlign(
				Theme.label(
					r,
					"Chance : " .. fmtChance(p),
					UDim2.new(0.62, -118, 0.2, 0),
					UDim2.new(0.03, 108, 0.77, 0),
					C.Gold
				)
			)
			leftAlign(
				Theme.label(
					r,
					sp.description,
					UDim2.new(0.62, -118, 0.2, 0),
					UDim2.new(0.03, 108, 0.33, 0),
					Color3.fromRGB(200, 196, 235)
				)
			)
			Theme.button(
				r,
				"🪙 " .. fmt(sp.price) .. " · Acheter",
				if s.money >= sp.price then C.GreenTop else C.Red,
				UDim2.fromScale(0.32, 0.42),
				UDim2.fromScale(0.66, 0.05),
				function()
					Net.event("BuyRolledLizard"):FireServer(i)
				end
			)
		else
			leftAlign(
				Theme.label(r, "Emplacement de Roll " .. i, UDim2.fromScale(0.6, 0.4), UDim2.fromScale(0.03, 0.3))
			)
		end
		Theme.button(
			r,
			"🎲 ROLL (gratuit)",
			C.BlueTop,
			UDim2.fromScale(0.32, 0.42),
			UDim2.fromScale(0.66, 0.53),
			function()
				Net.event("RollLizard"):FireServer(i)
			end,
			C.BlueBottom
		)
	end
end

-- Phase 6 : statistiques d'un dragon affichées au joueur (mêmes formules que le serveur, Economy partagé).
type DragonView = {
	value: number,
	trip: number,
	speed: number,
	orbsPerMin: number,
	perMin: number,
	levelCost: number?,
	speedCost: number?,
}
local function dragonView(s: { [string]: any }, d: { [string]: any }): DragonView
	local sp = Catalog.Dragons[d.species]
	local size = Catalog.Sizes[d.size]
	local mutation = Catalog.Mutations[d.mutation]
	local rarityMult = Catalog.Rarities[sp.rarity].productionMult
	local sizeMult = if size then size.powerMult else 1
	local raw = Economy.orbValue({
		species = d.species,
		level = d.level or 1,
		sizeMult = sizeMult,
		mutation = d.mutation,
		power = MutationStats.power(d.power or 0, mutation),
	}, {
		rarityMult = rarityMult,
		mutationMult = if mutation then mutation.mult else 1,
		baseProduction = sp.baseStats.baseProduction,
		sellUpgradeLevel = 0,
		sellPerLevel = 0,
		rebirths = 0,
		rebirthPerLevel = 0,
		friendBonus = 0,
		boostMult = 1,
		indexBonus = 0,
	})
	local sell = (1 + (s.upgrades.OrbSellValue or 0) * GameConfig.Upgrades.OrbSellValue.PerLevel)
		* (1 + s.rebirths * GameConfig.Rebirth.MultiplierPerRebirth)
		* (1 + (s.friendBonus or 0))
		* (1 + (if s.indexBonus then s.indexBonus.money + 0 else 0))
		* (1 + (if s.indexBonus then s.indexBonus.production + 0 else 0))
	local du = GameConfig.DragonUpgrades
	local speed =
		Economy.dragonSpeed(MutationStats.speed(sp.baseStats.speed, mutation), d.speedLevel or 0, du.Speed.PerLevel)
	local trip = Economy.tripSeconds(sp.baseStats.tripSeconds, speed, GameConfig.Production.ReferenceSpeed, false, 1)
	local li, si = (d.level or 1) - 1, d.speedLevel or 0
	return {
		value = raw * sell, -- pièces par orbe, multiplicateurs de vente compris
		trip = trip, -- secondes par aller-retour (de jour)
		speed = speed, -- vitesse de vol (amélioration comprise)
		orbsPerMin = 60 / trip, -- 1 orbe par aller-retour
		perMin = raw * sell * 60 / trip, -- pièces par minute
		levelCost = if li < du.Level.Max
			then Economy.dragonUpgradeCost(du.Level.Base, du.Level.Growth, li, rarityMult, sizeMult)
			else nil,
		speedCost = if si < du.Speed.Max
			then Economy.dragonUpgradeCost(du.Speed.Base, du.Speed.Growth, si, rarityMult, sizeMult)
			else nil,
	}
end

-- Phase 7 : fioles de mutation possédées. Choisir une fiole puis « Appliquer » sur un dragon ou un œuf.
local selectedVial: string? = nil
local function vialBar(body: Instance, s: { [string]: any }, order: number, target: string)
	local owned = {}
	for _, it in Catalog.MutationItemList do
		local n = (s.items or {})[it.id] or 0
		if n > 0 then
			table.insert(owned, { it = it, n = n })
		end
	end
	if selectedVial and not (s.items or {})[selectedVial or ""] then
		selectedVial = nil
	end
	if #owned == 0 then
		return
	end
	local r = row(body, order, 50)
	hlist(r, 0.01)
	local hint = Theme.label(
		r,
		if selectedVial then "Choisis " .. target .. " :" else "Fioles :",
		UDim2.fromScale(0.16, 0.8),
		nil,
		C.Gold
	)
	hint.LayoutOrder = 0
	for i, o in owned do
		local sel = selectedVial == o.it.id
		local b = Theme.button(
			r,
			string.format("%s ×%d", o.it.name, o.n),
			if sel then C.GreenTop else Catalog.mutationColor(o.it.applies):Lerp(Color3.new(0, 0, 0), 0.35),
			UDim2.fromScale(0.16, 0.8),
			nil,
			function()
				selectedVial = if sel then nil else o.it.id
				Hud.refresh()
			end
		)
		b.LayoutOrder = i
	end
end

local function refreshDragons(s: { [string]: any })
	local body = bodies.Dragons
	clear(body)
	local used: { [number]: boolean } = {}
	local placed = 0
	for _, d in s.dragons do
		if d.slot then
			used[d.slot] = true
			placed += 1
		end
	end
	local total, totalOrbs = 0, 0
	for _, d in s.dragons do
		if d.slot and Catalog.Dragons[d.species] then
			local v = dragonView(s, d)
			total += v.perMin
			totalOrbs += v.orbsPerMin
		end
	end
	local rbMult = 1 + s.rebirths * GameConfig.Rebirth.MultiplierPerRebirth
	local sellMult = 1 + (s.upgrades.OrbSellValue or 0) * GameConfig.Upgrades.OrbSellValue.PerLevel
	local friendMult = 1 + (s.friendBonus or 0)
	local head = row(body, 0, 92)
	Theme.label(
		head,
		string.format(
			"En production : %d / %d emplacements débloqués (max %d)",
			placed,
			s.productionSlots,
			GameConfig.Base.MaxProductionSlots
		),
		UDim2.fromScale(0.96, 0.34),
		UDim2.fromScale(0.02, 0.03),
		C.Gold
	)
	Theme.label(
		head,
		string.format(
			"De jour : %.1f orbes/min · 🪙 %s pièces/min (nuit : x2) · à condition que les lézards suivent",
			totalOrbs,
			fmt(total)
		),
		UDim2.fromScale(0.96, 0.27),
		UDim2.fromScale(0.02, 0.38)
	)
	Theme.label(
		head,
		string.format(
			"Multiplicateurs de vente : x%.2f (Renaissance x%.1f · Valeur des orbes x%.2f · Amis x%.2f)",
			rbMult * sellMult * friendMult,
			rbMult,
			sellMult,
			friendMult
		),
		UDim2.fromScale(0.96, 0.25),
		UDim2.fromScale(0.02, 0.69)
	)
	local fr = row(body, 1, 46)
	fr.BackgroundTransparency = 1
	Theme.button(fr, "⚗ Fusion de dragons", C.Purple, UDim2.fromScale(0.49, 1), UDim2.fromScale(0, 0), function()
		open("Fusion")
	end)
	Theme.button(fr, "Monture et compagnons", C.BlueTop, UDim2.fromScale(0.49, 1), UDim2.fromScale(0.51, 0), function()
		open("Equipe")
	end)
	vialBar(body, s, 1, "un dragon")
	local list: { { uid: string, d: any } } = {}
	for uid, d in s.dragons do
		if Catalog.Dragons[d.species] then
			table.insert(list, { uid = uid, d = d })
		end
	end
	table.sort(list, function(a, b)
		local ra = Catalog.rarityRank(Catalog.Dragons[a.d.species].rarity)
		local rb = Catalog.rarityRank(Catalog.Dragons[b.d.species].rarity)
		return if ra ~= rb then ra > rb else a.uid < b.uid
	end)
	local free: number? = nil
	for slot = 1, s.productionSlots do
		if not used[slot] then
			free = slot
			break
		end
	end
	for i, e in list do
		local d = e.d
		local sp = Catalog.Dragons[d.species]
		local r = row(body, i + 1, 112)
		local v = dragonView(s, d)
		leftAlign(
			Theme.label(
				r,
				string.format("%s %s  · niv. %d", if d.locked then "🔒" else "🐉", sp.name, d.level or 1),
				UDim2.fromScale(0.62, 0.27),
				UDim2.fromScale(0.03, 0.04),
				Catalog.rarityColor(sp.rarity)
			)
		)
		leftAlign(
			Theme.label(
				r,
				string.format(
					"🪙 %s pièces/orbe × %.1f orbes/min = %s pièces/min",
					fmt(v.value),
					v.orbsPerMin,
					fmt(v.perMin)
				),
				UDim2.fromScale(0.62, 0.2),
				UDim2.fromScale(0.03, 0.56),
				C.Gold
			)
		)
		leftAlign(
			Theme.label(
				r,
				string.format(
					"Vitesse de vol %.1f (niv. %d/%d) · aller-retour %.1f s",
					v.speed,
					d.speedLevel or 0,
					GameConfig.DragonUpgrades.Speed.Max,
					v.trip
				),
				UDim2.fromScale(0.62, 0.17),
				UDim2.fromScale(0.03, 0.79)
			)
		)
		local size = Catalog.Sizes[d.size]
		local mutation = Catalog.Mutations[d.mutation]
		local power = MutationStats.power(d.power or 0, mutation)
		leftAlign(
			Theme.label(
				r,
				string.format(
					"%s · %s · Puissance %d (+%d %%/orbe)",
					Catalog.Rarities[sp.rarity].name,
					if size then size.name else d.size,
					power,
					power
				),
				UDim2.fromScale(0.44, 0.2),
				UDim2.fromScale(0.03, 0.33)
			)
		)
		-- mutation visible dans l'inventaire : pastille colorée + effet sur les stats
		local mutLabel = Theme.label(
			r,
			if mutation and d.mutation ~= "Normal"
				then string.format("✦ %s x%.1f", mutation.name, mutation.mult)
				else "Normal",
			UDim2.fromScale(0.18, 0.2),
			UDim2.fromScale(0.47, 0.33),
			Catalog.mutationColor(d.mutation)
		)
		mutLabel.TextXAlignment = Enum.TextXAlignment.Left
		local du = GameConfig.DragonUpgrades
		local function upButton(kind: string, label: string, cost: number?, x: number)
			Theme.button(
				r,
				if cost then string.format("%s 🪙%s", label, fmt(cost)) else label .. " MAX",
				if not cost then C.Grey elseif s.money >= cost then C.BlueTop else C.Red,
				UDim2.fromScale(0.155, 0.36),
				UDim2.fromScale(x, 0.56),
				function()
					if cost then
						Net.event("UpgradeDragon"):FireServer(e.uid, kind)
					end
				end
			)
		end
		upButton("Level", string.format("+%d%%", math.floor(du.Level.PerLevel * 100 + 0.5)), v.levelCost, 0.66)
		upButton("Speed", string.format("Vol +%d%%", math.floor(du.Speed.PerLevel * 100 + 0.5)), v.speedCost, 0.825)
		if selectedVial then
			local vial = Catalog.MutationItems[selectedVial :: string]
			local same = vial and vial.applies == d.mutation
			Theme.button(
				r,
				if same then "Déjà " .. Catalog.Mutations[vial.applies].name else "Appliquer " .. vial.name,
				if same then C.Grey else C.GreenTop,
				UDim2.fromScale(0.32, 0.4),
				UDim2.fromScale(0.66, 0.08),
				function()
					if not same then
						Net.event("UseMutationItem"):FireServer(selectedVial, "dragon", e.uid)
						selectedVial = nil
					end
				end
			)
		elseif d.slot then
			Theme.button(
				r,
				"Retirer · n°" .. d.slot,
				C.Orange,
				UDim2.fromScale(0.32, 0.4),
				UDim2.fromScale(0.66, 0.08),
				function()
					Net.event("AssignDragon"):FireServer(e.uid, 0)
				end
			)
		else
			Theme.button(
				r,
				if not free
					then "Aucun emplacement libre"
					elseif d.role == "mount" then "Monture → Placer"
					elseif d.role == "companion" then "Compagnon → Placer"
					else "Placer",
				if free then C.GreenTop else C.Grey,
				UDim2.fromScale(0.32, 0.4),
				UDim2.fromScale(0.66, 0.08),
				function()
					if free then
						Net.event("AssignDragon"):FireServer(e.uid, free)
					end
				end
			)
		end
	end
end

-- ===== Phase 7 : monture, selles et compagnons =====
local FAMILY_NAMES: { [string]: string } = {
	Quadrupede = "Quadrupède",
	Behemoth = "Béhémoth",
	Amphiptere = "Amphiptère",
	Plume = "Plumé",
}
local function familyName(id: string): string
	return FAMILY_NAMES[id] or id
end
local STAT_NAMES = { strength = "force", speed = "vitesse", luck = "chance" }
local function pct(x: number): string
	return string.format("%.4g %%", x * 100)
end

local function companionInfo(d: { [string]: any }): (string, number)
	local sp = Catalog.Dragons[d.species]
	local cfg = GameConfig.Companions
	return cfg.Stat[sp.archetype] or "luck",
		DragonRoles.companionValue(Catalog.rarityRank(sp.rarity), Catalog.mutationRank(d.mutation), cfg)
end

local function refreshTeam(s: { [string]: any })
	local body = bodies.Equipe
	clear(body)
	local owned = s.saddles or {}
	local saddle: any = nil
	for _, z in GameConfig.Saddles do
		if z.id == s.saddle and owned[z.id] then
			saddle = z
		end
	end
	local mountD: any, count = nil, 0
	for _, d in s.dragons do
		local role = DragonRoles.roleOf(d)
		if role == "mount" then
			mountD = d
		elseif role == "companion" then
			count += 1
		end
	end
	-- Résumé : monture + bonus des compagnons
	local head = row(body, 0, 96)
	local mountName = if mountD then Catalog.Dragons[mountD.species].name else "aucune"
	leftAlign(
		Theme.label(
			head,
			string.format("Monture : %s · %s", mountName, if saddle then saddle.name else "sans selle"),
			UDim2.fromScale(0.64, 0.3),
			UDim2.fromScale(0.02, 0.05),
			C.Gold
		)
	)
	local b = s.companionBonus or { strength = 0, speed = 0, luck = 0 }
	leftAlign(
		Theme.label(
			head,
			string.format(
				"Compagnons %d/%d : force +%s · vitesse +%s · chance +%s",
				count,
				GameConfig.Companions.Max,
				pct(b.strength),
				pct(b.speed),
				pct(b.luck)
			),
			UDim2.fromScale(0.64, 0.25),
			UDim2.fromScale(0.02, 0.38)
		)
	)
	leftAlign(
		Theme.label(
			head,
			"Un seul rôle par dragon. Avec un œuf : vitesse de monture réduite.",
			UDim2.fromScale(0.64, 0.22),
			UDim2.fromScale(0.02, 0.7)
		)
	)
	local fits = mountD and (DragonRoles.canRide(true, Catalog.Dragons[mountD.species].archetype, saddle))
	Theme.button(
		head,
		if s.mounted
			then "Descendre"
			elseif fits then "Monter"
			elseif not mountD then "Choisis une monture"
			elseif saddle then "Selle incompatible"
			else "Achète une selle",
		if s.mounted then C.Orange elseif fits then C.GreenTop else C.Grey,
		UDim2.fromScale(0.3, 0.72),
		UDim2.fromScale(0.68, 0.14),
		function()
			if s.mounted or fits then
				Net.event("ToggleMount"):FireServer()
			end
		end
	)
	-- Selles
	for i, z in GameConfig.Saddles do
		local r = row(body, i, 62)
		local names = {}
		for _, f in z.archetypes do
			table.insert(names, familyName(f))
		end
		leftAlign(
			Theme.label(
				r,
				string.format(
					"%s : vitesse +%s%s%s",
					z.name,
					pct(z.speed),
					if z.strength > 0 then " · force +" .. pct(z.strength) else "",
					if z.glide then " · plané" else ""
				),
				UDim2.fromScale(0.64, 0.45),
				UDim2.fromScale(0.02, 0.06)
			)
		)
		leftAlign(
			Theme.label(
				r,
				"Pour : "
					.. (if z.archetypes[1] == "*" then "tous les dragons montables" else table.concat(names, ", ")),
				UDim2.fromScale(0.64, 0.32),
				UDim2.fromScale(0.02, 0.56),
				if mountD and DragonRoles.fits(z :: any, Catalog.Dragons[mountD.species].archetype)
					then C.GreenTop
					else C.White
			)
		)
		local has = owned[z.id] == true
		local equipped = has and s.saddle == z.id
		Theme.button(
			r,
			if equipped then "Équipée" elseif has then "Équiper" else "🪙 " .. fmt(z.price),
			if equipped then C.Grey elseif has then C.BlueTop elseif s.money >= z.price then C.GreenTop else C.Red,
			UDim2.fromScale(0.3, 0.76),
			UDim2.fromScale(0.68, 0.12),
			function()
				if not has then
					Net.event("BuySaddle"):FireServer(z.id)
				elseif not equipped then
					Net.event("EquipSaddle"):FireServer(z.id)
				end
			end
		)
	end
	-- Dragons
	local list = {}
	for uid, d in s.dragons do
		if Catalog.Dragons[d.species] then
			table.insert(list, { uid = uid, d = d, rank = Catalog.rarityRank(Catalog.Dragons[d.species].rarity) })
		end
	end
	table.sort(list, function(x, y)
		return if x.rank ~= y.rank then x.rank > y.rank else x.uid < y.uid
	end)
	for i, e in list do
		local sp = Catalog.Dragons[e.d.species]
		local role = DragonRoles.roleOf(e.d)
		local r = row(body, 10 + i, 62)
		local stat, value = companionInfo(e.d)
		leftAlign(
			Theme.label(
				r,
				sp.name
					.. (if e.d.mutation ~= "Normal" then " ✦ " .. Catalog.Mutations[e.d.mutation].name else "")
					.. (if role == "producer" then " · en production" else ""),
				UDim2.fromScale(0.5, 0.45),
				UDim2.fromScale(0.02, 0.06),
				Catalog.rarityColor(sp.rarity)
			)
		)
		leftAlign(
			Theme.label(
				r,
				string.format("Compagnon : %s +%s · %s", STAT_NAMES[stat], pct(value), familyName(sp.archetype)),
				UDim2.fromScale(0.5, 0.32),
				UDim2.fromScale(0.02, 0.56)
			)
		)
		Theme.button(
			r,
			if role == "companion" then "Rappeler" else "Compagnon",
			if role == "companion" then C.Orange else C.BlueTop,
			UDim2.fromScale(0.21, 0.76),
			UDim2.fromScale(0.54, 0.12),
			function()
				Net.event("SetDragonRole"):FireServer(e.uid, if role == "companion" then "none" else "companion")
			end
		)
		Theme.button(
			r,
			if role == "mount" then "Desseller" elseif sp.saddleCompatible then "Monture" else "Trop petit",
			if role == "mount" then C.Orange elseif sp.saddleCompatible then C.GreenTop else C.Grey,
			UDim2.fromScale(0.21, 0.76),
			UDim2.fromScale(0.77, 0.12),
			function()
				if sp.saddleCompatible then
					Net.event("SetDragonRole"):FireServer(e.uid, if role == "mount" then "none" else "mount")
				end
			end
		)
	end
end

-- ===== Phase 7 : fusion de dragons =====
-- Aperçu calculé avec la logique partagée (Shared/Logic/Fusion) ; le serveur rejoue tout à la confirmation.
local fuseA: string? = nil
local fuseB: string? = nil
local fuseConfirm = false
local SIZE_RANK: { [string]: number } = {}
for i, z in Catalog.SizeList do
	SIZE_RANK[z.id] = i
end
local function mutRank(id: string): number
	for i, m in Catalog.MutationList do
		if m.id == id then
			return i - 1
		end
	end
	return 0
end

local function refreshFusion(s: { [string]: any })
	local body = bodies.Fusion
	clear(body)
	if fuseA and not s.dragons[fuseA :: string] then
		fuseA = nil
	end
	if fuseB and not s.dragons[fuseB :: string] then
		fuseB = nil
	end
	local a = fuseA and s.dragons[fuseA :: string]
	local b = fuseB and s.dragons[fuseB :: string]
	local function dname(d: any): string
		if not d then
			return "— choisis un dragon —"
		end
		local m = Catalog.Mutations[d.mutation]
		return string.format(
			"%s%s · %s · niv. %d",
			if d.locked then "🔒 " else "",
			Catalog.Dragons[d.species].name,
			if m then m.name else d.mutation,
			d.level or 1
		)
	end
	local head = row(body, 0, 300)
	Theme.label(
		head,
		"Deux dragons de la même espèce et de la même mutation → mutation supérieure",
		UDim2.fromScale(0.96, 0.09),
		UDim2.fromScale(0.02, 0.02),
		C.Gold
	)
	for k = 1, 2 do
		local d = if k == 1 then a else b
		local l = Theme.label(
			head,
			(if k == 1 then "A : " else "B : ") .. dname(d),
			UDim2.fromScale(0.3, 0.07),
			UDim2.fromScale(if k == 1 then 0.02 else 0.35, 0.54),
			if d then Catalog.mutationColor(d.mutation) else C.White
		)
		l.TextXAlignment = Enum.TextXAlignment.Center
		dragonPreview(head, if k == 1 then "FusionA" else "FusionB", d, if k == 1 then 0.04 else 0.37)
	end
	Theme.label(head, "+", UDim2.fromScale(0.06, 0.16), UDim2.fromScale(0.305, 0.25), C.Gold)
	Theme.label(head, "=", UDim2.fromScale(0.06, 0.16), UDim2.fromScale(0.635, 0.25), C.Gold)
	local ok, why, ri = Fusion.check(a, b, fuseA ~= nil and fuseA == fuseB, Catalog.FusionRecipes)
	if ok and ri and a and b then
		local recipe = Catalog.FusionRecipes[ri]
		local res = Fusion.result(a, b, recipe, SIZE_RANK)
		local sp = Catalog.Dragons[res.species]
		local mut = Catalog.Mutations[res.mutation]
		local cost = Fusion.cost(GameConfig.Fusion, Catalog.Rarities[sp.rarity].productionMult, mut.mult)
		local va, vr = dragonView(s, a), dragonView(s, res)
		local pa = MutationStats.power(a.power or 0, Catalog.Mutations[a.mutation])
		local pr = MutationStats.power(res.power or 0, mut)
		dragonPreview(head, "FusionR", res, 0.7)
		Theme.label(
			head,
			string.format("%s %s (%s)", sp.name, mut.name, Catalog.Sizes[res.size].name),
			UDim2.fromScale(0.3, 0.07),
			UDim2.fromScale(0.68, 0.54),
			Catalog.mutationColor(res.mutation)
		)
		Theme.label(
			head,
			string.format(
				"Avant → après : %s → %s pièces/orbe · vol %.1f → %.1f · puissance %d → %d",
				fmt(va.value),
				fmt(vr.value),
				va.speed,
				vr.speed,
				pa,
				pr
			),
			UDim2.fromScale(0.96, 0.08),
			UDim2.fromScale(0.02, 0.61)
		)
		-- bilan de production (CQ phase 7) : une fusion peut faire baisser la production cumulée, il faut le dire
		local placed = 0
		for _, d in s.dragons do
			placed += if d.slot then 1 else 0
		end
		local bal = Fusion.balance(
			dragonView(s, a).perMin,
			dragonView(s, b).perMin,
			vr.perMin,
			a.slot ~= nil,
			b.slot ~= nil,
			res.slot ~= nil or placed < s.productionSlots -- le serveur place le dragon obtenu s'il reste une place
		)
		Theme.label(
			head,
			string.format(
				"Production cumulée : %s + %s = %s → %s pièces/min (%s %d %%)",
				fmt(dragonView(s, a).perMin),
				fmt(dragonView(s, b).perMin),
				fmt(bal.before),
				fmt(bal.after),
				if bal.change < 0 then "PERTE" else "GAIN",
				math.floor(math.abs(bal.change) * 100 + 0.5)
			),
			UDim2.fromScale(0.96, 0.08),
			UDim2.fromScale(0.02, 0.69),
			if bal.change < 0 then C.Orange else C.GreenTop
		)
		Theme.label(
			head,
			string.format(
				"Par emplacement : %+d %% · ta base maintenant : %s → %s pièces/min%s",
				math.floor(bal.perSlot * 100 + 0.5),
				fmt(bal.baseBefore),
				fmt(bal.baseAfter),
				if a.slot and b.slot then " · 1 emplacement libéré" else ""
			),
			UDim2.fromScale(0.96, 0.08),
			UDim2.fromScale(0.02, 0.77)
		)
		local important = Fusion.isImportant(Catalog.rarityRank(sp.rarity), mutRank(a.mutation), GameConfig.Fusion)
		local canPay = s.money >= cost
		local label = if not canPay
			then string.format("Pas assez d'argent : il faut %s pièces", fmt(cost))
			elseif important and not fuseConfirm then string.format(
				"Dragons importants : confirmer (%s pièces)",
				fmt(cost)
			)
			else string.format("✨ FUSIONNER · %s pièces — les 2 dragons seront consommés", fmt(cost))
		Theme.button(
			head,
			label,
			if not canPay then C.Grey elseif important and not fuseConfirm then C.Orange else C.GreenTop,
			UDim2.fromScale(0.96, 0.13),
			UDim2.fromScale(0.02, 0.86),
			function()
				if not canPay then
					return
				end
				if important and not fuseConfirm then
					fuseConfirm = true -- deuxième clic obligatoire pour un dragon important
					Hud.refresh()
					return
				end
				Net.event("FuseDragons"):FireServer(fuseA, fuseB, true)
				fuseA, fuseB, fuseConfirm = nil, nil, false
			end
		)
	else
		Theme.label(
			head,
			if a or b then "✖ " .. (why or "") else "Choisis deux dragons dans la liste",
			UDim2.fromScale(0.96, 0.12),
			UDim2.fromScale(0.02, 0.7),
			if a and b then C.Red else C.White
		)
		dragonPreview(head, "FusionR", nil, 0.7)
	end
	local list = {}
	for uid, d in s.dragons do
		if Catalog.Dragons[d.species] then
			table.insert(list, { uid = uid, d = d })
		end
	end
	table.sort(list, function(x, y)
		if x.d.species ~= y.d.species then
			return x.d.species < y.d.species
		end
		return mutRank(x.d.mutation) > mutRank(y.d.mutation)
	end)
	for i, e in list do
		local r = row(body, i, 50)
		local picked = e.uid == fuseA or e.uid == fuseB
		local l = Theme.label(
			r,
			dname(e.d) .. (if e.d.slot then " · en production" else ""),
			UDim2.fromScale(0.58, 0.8),
			UDim2.fromScale(0.02, 0.1),
			Catalog.mutationColor(e.d.mutation)
		)
		l.TextXAlignment = Enum.TextXAlignment.Left
		Theme.button(
			r,
			if e.d.locked then "🔒 Protégé" else "Protéger",
			if e.d.locked then C.Orange else C.Grey,
			UDim2.fromScale(0.17, 0.8),
			UDim2.fromScale(0.61, 0.1),
			function()
				Net.event("ToggleDragonLock"):FireServer(e.uid)
			end
		)
		Theme.button(
			r,
			if picked then "Retirer" elseif e.d.locked then "—" else "Choisir",
			if picked then C.Red elseif e.d.locked then C.Grey else C.BlueTop,
			UDim2.fromScale(0.19, 0.8),
			UDim2.fromScale(0.79, 0.1),
			function()
				fuseConfirm = false
				if picked then
					if fuseA == e.uid then
						fuseA = nil
					else
						fuseB = nil
					end
				elseif not e.d.locked then
					if not fuseA then
						fuseA = e.uid
					else
						fuseB = e.uid
						body.CanvasPosition = Vector2.zero -- montre le résultat et le bouton « Fusionner »
					end
				end
				Hud.refresh()
			end
		)
	end
end

-- Couleur de rareté lisible sur fond sombre (ex. Secret, presque noir) : éclaircie si trop sombre.
local function readable(c: Color3): Color3
	local lum = 0.299 * c.R + 0.587 * c.G + 0.114 * c.B
	return if lum < 0.35 then c:Lerp(Color3.new(1, 1, 1), 0.6) else c
end

local function refreshIndex(s: { [string]: any })
	local body = bodies.Index
	clear(body)
	local found, total = 0, #Catalog.DragonList
	for _ in s.index.dragons do
		found += 1
	end
	local head = row(body, 0, 44)
	Theme.label(
		head,
		string.format("Dragons découverts : %d / %d", found, total),
		UDim2.fromScale(0.96, 0.75),
		UDim2.fromScale(0.02, 0.05),
		C.Gold
	)
	local bar = Instance.new("Frame")
	bar.Size = UDim2.new(found / total, 0, 0.14, 0)
	bar.Position = UDim2.fromScale(0, 0.86)
	bar.BackgroundColor3 = C.GreenTop
	bar.BorderSizePixel = 0
	bar.Parent = head
	-- Phase 7 : bonus permanents par catégorie terminée (calculés par le serveur)
	local STAT = {
		money = "argent",
		speed = "vitesse",
		luck = "chance",
		strength = "force",
		incubation = "vitesse d'incubation",
		harvest = "vitesse de récolte",
		production = "production",
	}
	local KIND = { lizards = "Lézards", mutations = "Mutations", sizes = "Tailles", fusions = "Fusions" }
	local cats = Instance.new("Frame")
	cats.LayoutOrder = 1
	cats.BackgroundTransparency = 1
	cats.Size = UDim2.new(1, -12, 0, 0)
	cats.AutomaticSize = Enum.AutomaticSize.Y
	cats.Parent = body
	local cg = Instance.new("UIGridLayout")
	cg.CellSize = UDim2.new(if profile == "Phone" then 0.49 else 0.245, 0, 0, 40)
	cg.CellPadding = UDim2.new(0.005, 0, 0, 4)
	cg.SortOrder = Enum.SortOrder.LayoutOrder
	cg.Parent = cats
	for i, c in s.indexProgress or {} do
		local cell = Instance.new("Frame")
		cell.LayoutOrder = i
		cell.BackgroundColor3 = if c.done then C.GreenTop else Color3.fromRGB(40, 32, 84)
		Theme.corner(cell, 8)
		Theme.stroke(cell, 2)
		cell.Parent = cats
		local name = KIND[c.label] or (Catalog.Rarities[c.label] and Catalog.Rarities[c.label].name) or c.label
		Theme.label(
			cell,
			string.format("%s%s  %d/%d", if c.done then "✔ " else "", name, c.found, c.total),
			UDim2.fromScale(0.94, 0.5),
			UDim2.fromScale(0.03, 0.04),
			if c.done then C.White else readable(Catalog.rarityColor(c.label))
		)
		Theme.label(
			cell,
			string.format("+%d %% %s", math.floor(c.reward.value * 100 + 0.5), STAT[c.reward.stat] or c.reward.stat),
			UDim2.fromScale(0.94, 0.4),
			UDim2.fromScale(0.03, 0.56),
			C.Gold
		)
	end
	local grid = Instance.new("Frame")
	grid.LayoutOrder = 2
	grid.BackgroundTransparency = 1
	grid.Size = UDim2.new(1, -12, 0, 0)
	grid.AutomaticSize = Enum.AutomaticSize.Y
	grid.Parent = body
	local g = Instance.new("UIGridLayout")
	g.CellSize = UDim2.new(if profile == "Phone" then 0.32 else 0.19, 0, 0, 58)
	g.CellPadding = UDim2.new(0.01, 0, 0, 6)
	g.SortOrder = Enum.SortOrder.LayoutOrder
	g.Parent = grid
	local function case(order: number, d: any, known: boolean, icon: string)
		local cell = Instance.new("Frame")
		cell.LayoutOrder = order
		cell.BackgroundColor3 = if known then Catalog.rarityColor(d.rarity) else Color3.fromRGB(28, 22, 60)
		Theme.corner(cell, 10)
		Theme.stroke(cell, 2)
		cell.Parent = grid
		Theme.label(
			cell,
			if known then icon .. d.name else icon .. "???",
			UDim2.fromScale(0.92, 0.58),
			UDim2.fromScale(0.04, 0.05),
			if known then C.White else Color3.fromRGB(120, 110, 160)
		)
		Theme.label(cell, Catalog.Rarities[d.rarity].name, UDim2.fromScale(0.92, 0.3), UDim2.fromScale(0.04, 0.66))
	end
	for i, d in Catalog.DragonList do
		case(i, d, s.index.dragons[d.id] == true, "")
	end
	-- puis les 60 lézards, du plus commun au plus rare
	for i, l in Catalog.LizardList do
		case(1000 + i, l, s.index.lizards[l.id] == true, "🦎 ")
	end
end

local function refreshEggs(s: { [string]: any })
	local body = bodies.Oeufs
	clear(body)
	local now = Workspace:GetServerTimeNow()
	local top = row(body, 0, 52)
	Theme.button(top, "✨ Éclore les œufs prêts", C.GreenTop, UDim2.fromScale(1, 1), nil, function()
		Net.event("HatchReady"):FireServer()
	end, C.GreenBottom)
	vialBar(body, s, 1, "un œuf")
	local i = 2
	for uid, e in s.eggs do
		local r = row(body, i, 58)
		i += 1
		local egg = Catalog.Eggs[e.eggId]
		local size = Catalog.Sizes[e.size]
		local rarity = Catalog.Rarities[e.rarityHint]
		leftAlign(
			Theme.label(
				r,
				string.format(
					"🥚 %s · %s · %s",
					if egg then egg.name else e.eggId,
					if rarity then rarity.name else "?",
					if size then size.name else e.size
				)
					.. (
						if e.guaranteedMutation
							then " · ✦ " .. Catalog.Mutations[e.guaranteedMutation].name .. " garanti"
							else ""
					),
				UDim2.fromScale(0.62, 0.8),
				UDim2.fromScale(0.03, 0.1),
				Catalog.rarityColor(e.rarityHint)
			)
		)
		if selectedVial then
			local vial = Catalog.MutationItems[selectedVial :: string]
			Theme.button(
				r,
				"Appliquer " .. vial.name,
				C.GreenTop,
				UDim2.fromScale(0.3, 0.8),
				UDim2.fromScale(0.67, 0.1),
				function()
					Net.event("UseMutationItem"):FireServer(selectedVial, "egg", uid)
					selectedVial = nil
				end
			)
		elseif e.state == "incubating" then
			local left = math.max(0, math.floor((e.readyAt or now) - now))
			Theme.label(
				r,
				if left <= 0
					then "PRÊT !"
					else string.format("%d:%02d:%02d", left // 3600, (left % 3600) // 60, left % 60),
				UDim2.fromScale(0.3, 0.8),
				UDim2.fromScale(0.67, 0.1),
				if left <= 0 then C.GreenTop else C.Gold
			)
		else
			Theme.button(r, "Incuber", C.Orange, UDim2.fromScale(0.3, 0.8), UDim2.fromScale(0.67, 0.1), function()
				Net.event("PlaceEgg"):FireServer(uid)
			end)
		end
	end
end

local function refreshRebirth(_s: { [string]: any })
	task.spawn(function()
		local body = bodies.Rebirth
		local ok, preview = pcall(function()
			return Net.func("PreviewRebirth"):InvokeServer()
		end)
		clear(body)
		if not ok or type(preview) ~= "table" then
			return
		end
		local moneyOk = (preview.money or 0) >= preview.cost
		local slotsOk = (preview.slots or 0) >= (preview.requiredSlots or 0)
		local lines: { { any } } = {
			{
				string.format(
					"%s Argent : %s / %s   %s Emplacements : %d / %d",
					if moneyOk then "✅" else "❌",
					fmt(preview.money or 0),
					fmt(preview.cost),
					if slotsOk then "✅" else "❌",
					preview.slots or 0,
					preview.requiredSlots or 0
				),
				if moneyOk and slotsOk then C.GreenTop else C.Orange,
			},
			{ string.format("🪙 Coût : %s", fmt(preview.cost)), C.Gold },
			{
				string.format(
					"🪙 PERDU : %s et %d emplacement(s) de production achetés",
					fmt(preview.lose.money),
					preview.lose.productionSlots
				),
				Color3.fromRGB(255, 140, 140),
			},
			{ "CONSERVÉ : " .. table.concat(preview.keep, ", "), C.GreenTop },
			{
				string.format(
					"Multiplicateur permanent : x%.1f → x%.1f",
					preview.multiplierBefore,
					preview.multiplierAfter
				),
				C.Gold,
			},
			{
				string.format("Les emplacements coûteront +%d %%", math.floor(preview.slotPriceIncrease * 100 + 0.5)),
				C.White,
			},
		}
		for i, l in lines do
			local lab =
				Theme.label(row(body, i, 46), l[1], UDim2.fromScale(0.96, 0.8), UDim2.fromScale(0.02, 0.1), l[2])
			lab.TextWrapped = true
		end
		local confirm = row(body, 10, 62)
		Theme.button(
			confirm,
			if preview.canAfford
				then "🔄 CONFIRMER LA RENAISSANCE"
				elseif not slotsOk then string.format("Débloque %d emplacements", preview.requiredSlots or 0)
				else "Fonds insuffisants",
			if preview.canAfford then C.Purple else C.Grey,
			UDim2.fromScale(1, 1),
			nil,
			function()
				if preview.canAfford then
					Net.event("Rebirth"):FireServer()
					Theme.closePanel(panels.Rebirth)
				end
			end
		)
	end)
end

local function applySettings(settings: { [string]: any })
	Visuals.Settings.hideOthers = settings.hideOthers == true
	Visuals.Settings.reducedEffects = settings.reducedEffects == true
	GraphicsProfile.reducedEffects = Visuals.Settings.reducedEffects
	local base = if profile == "Console" then 1.15 else 1
	uiScale.Scale = base * (if type(settings.uiScale) == "number" then settings.uiScale else 1)
end

local function refreshSettings(s: { [string]: any })
	local body = bodies.Parametres
	clear(body)
	local settings = s.settings or {}
	local toggles: { { string } } = {
		{ "hideOthers", "Masquer les dragons des autres joueurs" },
		{ "reducedEffects", "Réduire les effets (particules)" },
	}
	for i, t in toggles do
		local r = row(body, i, 56)
		leftAlign(Theme.label(r, t[2], UDim2.fromScale(0.62, 0.7), UDim2.fromScale(0.03, 0.15)))
		local on = settings[t[1]] == true
		Theme.button(
			r,
			if on then "ACTIVÉ" else "DÉSACTIVÉ",
			if on then C.GreenTop else C.Grey,
			UDim2.fromScale(0.3, 0.75),
			UDim2.fromScale(0.68, 0.12),
			function()
				Net.event("SetSetting"):FireServer(t[1], not on)
			end
		)
	end
	local r = row(body, 10, 56)
	leftAlign(Theme.label(r, "Taille de l'interface", UDim2.fromScale(0.4, 0.7), UDim2.fromScale(0.03, 0.15)))
	local options: { { any } } = { { 0.85, "Petite" }, { 1, "Normale" }, { 1.15, "Grande" } }
	for j, opt in options do
		local value: number = opt[1]
		Theme.button(
			r,
			opt[2],
			if (settings.uiScale or 1) == value then C.BlueTop else C.Grey,
			UDim2.fromScale(0.17, 0.75),
			UDim2.fromScale(0.44 + (j - 1) * 0.185, 0.12),
			function()
				Net.event("SetSetting"):FireServer("uiScale", value)
			end
		)
	end
end

local pointerDown = false
local refreshPending = false

function Hud.refresh()
	local s = State.Current
	if not s then
		return
	end
	dynamic.Coins.Text = "🪙 " .. fmt(s.money)
	dynamic.Sac.Text = string.format("🎒 Sac à dos %d/%d", s.backpack, s.backpackCapacity)
	dynamic.Sac.TextColor3 = if s.backpack >= s.backpackCapacity then C.Orange else C.White
	dynamic.Argent.Text = "🪙 Argent : " .. fmt(s.money)
	dynamic.Force.Text = string.format("💪 Force : %.4g", s.strength)
	dynamic.Vitesse.Text = string.format("⚡ Vitesse : %.0f", s.speed)
	dynamic.Rebirth.Text = "🔄 Rebirth : " .. tostring(s.rebirths)
	dynamic.Amis.Text = string.format("👥 Amis : +%d %%", math.floor(s.friendBonus * 100 + 0.5))
	-- Pastilles « ! » : œuf prêt, Rebirth abordable
	local now = Workspace:GetServerTimeNow()
	local ready = false
	for _, e in s.eggs do
		if e.state == "incubating" and (e.readyAt or math.huge) <= now then
			ready = true
		end
	end
	if badges.hotOeufs then
		badges.hotOeufs.Visible = ready
	end
	if badges.Rebirth then
		local rb = GameConfig.Rebirth
		badges.Rebirth.Visible = s.money
				>= Economy.rebirthCost(s.rebirths, rb.BaseCost, rb.CostGrowth, rb.MinCostGrowth, rb.CostGrowthDecay)
			and s.productionSlots
				>= Economy.rebirthRequiredSlots(
					s.rebirths,
					rb.RequiredSlotsBase,
					rb.RequiredSlotsPerRebirth,
					GameConfig.Base.MaxProductionSlots
				)
	end
	applySettings(s.settings or {})
	-- Reconstruire un panneau pendant qu'un doigt ou un bouton de souris est appuyé détruit le bouton visé :
	-- le clic était perdu (vu en Studio : achat d'amélioration ignoré pendant les ventes d'un lézard).
	-- On reporte la reconstruction au relâchement.
	if pointerDown then
		refreshPending = true
		return
	end
	refreshPending = false
	for name, p in panels do
		if p.Visible and refreshers[name] and name ~= "Rebirth" then
			refreshers[name](s)
		end
	end
end

UserInputService.InputBegan:Connect(function(input)
	local t = input.UserInputType
	if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then
		pointerDown = true
	end
end)
UserInputService.InputEnded:Connect(function(input)
	local t = input.UserInputType
	if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then
		pointerDown = false
		if refreshPending then
			-- laisse d'abord le bouton recevoir son Activated
			task.delay(0.1, Hud.refresh)
		end
	end
end)

local function showOffline(summary: { [string]: any })
	local f, body = Theme.panel(gui, "BON RETOUR !", UDim2.fromScale(0.42, 0.5))
	-- suivi comme les autres menus : ouvrir un menu (touche E, HUD) ferme cette fenêtre au lieu de rester caché dessous
	panels.BonRetour = f
	vlist(body, 8)
	local secs = summary.awaySeconds
	local lines = {
		string.format("⏱️ Absence : %dh %02dmin", secs // 3600, (secs % 3600) // 60),
		string.format("🪙 Argent gagné : %s", fmt(summary.money)),
		string.format("🔮 Orbes produites : %s (vendues : %s)", fmt(summary.orbs), fmt(summary.orbsSold)),
		string.format("🥚 Œufs prêts : %d · en incubation : %d", summary.eggsReady, summary.eggsPending),
	}
	if summary.countedSeconds < secs then
		table.insert(lines, string.format("(production plafonnée à %dh)", summary.countedSeconds // 3600))
	end
	for i, t in lines do
		Theme.label(row(body, i, 44), t, UDim2.fromScale(0.96, 0.8), UDim2.fromScale(0.02, 0.1))
	end
	f.Visible = true
end

-- Invites de proximité LOCALES sur la base du joueur (panneau physique, stations de Roll)
local function bindBasePrompts(baseIndex: number)
	local base = Workspace:WaitForChild("Monde"):WaitForChild("Base" .. baseIndex)
	local function prompt(part: Instance, action: string, panel: string)
		if part:FindFirstChild("InviteLocale") then
			return
		end
		local p = Instance.new("ProximityPrompt")
		p.Name = "InviteLocale"
		p.ActionText = action
		p.MaxActivationDistance = 14
		p.RequiresLineOfSight = false
		p.Triggered:Connect(function()
			open(panel)
		end)
		p.Parent = part
	end
	-- StreamingEnabled : les pièces arrivent (et repartent) au fil du streaming. On ne bloque jamais sur
	-- WaitForChild (rendement infini vu en Studio) et on recrée l'invite à chaque retour de la pièce.
	local targets: { [string]: { string } } = {
		PanneauAmeliorations = { "Améliorations", "Ameliorations" },
	}
	for i = 1, GameConfig.Roll.MaxRollSlots do
		targets["Roll" .. i] = { "Roll des lézards", "Roll" }
	end
	local function try(child: Instance)
		local t = targets[child.Name]
		if t then
			prompt(child, t[1], t[2])
		end
	end
	for _, child in base:GetChildren() do
		try(child)
	end
	base.ChildAdded:Connect(try)
end

-- Monte ou descend directement si tout est prêt, sinon ouvre le menu pour choisir monture et selle.
local function toggleMount()
	local s = State.Current
	if not s then
		return
	end
	local ready = s.mounted
	for _, d in s.dragons do
		if DragonRoles.roleOf(d) == "mount" and (s.saddles or {})[s.saddle] then
			ready = true
		end
	end
	if ready then
		Net.event("ToggleMount"):FireServer()
	else
		open("Equipe")
	end
end

function Hud.start()
	-- Au tout premier frame la caméra n'a pas encore la taille réelle de l'écran : une tablette était classée
	-- « Phone » (test simulateur iPad 10e gén., 2026-12-09). On attend une taille plausible (10 s max ; 1x1 pendant plus de 2 s vu en simulateur).
	local t0 = os.clock()
	while (not Workspace.CurrentCamera or Workspace.CurrentCamera.ViewportSize.Y < 100) and os.clock() - t0 < 10 do
		task.wait()
	end
	profile = Hud.deviceProfile()
	gui = Instance.new("ScreenGui")
	gui.Name = "HUD"
	gui.ResetOnSpawn = false
	gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets -- jamais sous les boutons Roblox ni l'encoche
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	uiScale = Instance.new("UIScale")
	uiScale.Scale = if profile == "Console" then 1.15 else 1
	uiScale.Parent = gui
	gui:SetAttribute("Profile", profile)
	gui:SetAttribute("ProfileViewport", Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize)
	gui.Parent = player:WaitForChild("PlayerGui")

	buildTop()
	buildBottom()
	column("Gauche", -1, {
		{
			"🔄",
			"Rebirth",
			function()
				open("Rebirth")
			end,
			"Rebirth",
		},
		{
			"📖",
			"Index",
			function()
				open("Index")
			end,
			nil,
		},
	})
	local right: { { any } } = {
		{
			"🐉",
			"Dragons",
			function()
				open("Dragons")
			end,
			nil,
		},
		{
			"🐎",
			"Monture",
			toggleMount,
			nil,
		},
		{
			"⚙️",
			"Paramètres",
			function()
				open("Parametres")
			end,
			nil,
		},
	}
	if profile == "Phone" or UserInputService.TouchEnabled then
		local stats: { any } = {
			"📊",
			"Stats",
			function()
				statsPanel.Visible = not statsPanel.Visible
			end,
		}
		table.insert(right, stats)
	end
	column("Droite", 1, right)

	local panelDefs: { { any } } = {
		{ "Ameliorations", "AMÉLIORATIONS", refreshUpgrades },
		{ "Roll", "ROLL DE LÉZARDS", refreshRoll },
		{ "Dragons", "MES DRAGONS", refreshDragons },
		{ "Fusion", "FUSION DE DRAGONS", refreshFusion },
		{ "Equipe", "MONTURE & COMPAGNONS", refreshTeam },
		{ "Index", "INDEX", refreshIndex },
		{ "Oeufs", "ŒUFS & INCUBATION", refreshEggs },
		{ "Rebirth", "RENAISSANCE", refreshRebirth },
		{ "Parametres", "PARAMÈTRES", refreshSettings },
	}
	-- Menus : ~52 % de l'écran sur PC, 80 % sur téléphone ; le bouton X reste toujours visible.
	local size = if profile == "Phone" then UDim2.fromScale(0.8, 0.8) else UDim2.fromScale(0.52, 0.72)
	for _, def in panelDefs do
		local f, body = Theme.panel(gui, def[2], size)
		vlist(body, 8)
		panels[def[1]] = f
		bodies[def[1]] = body
		refreshers[def[1]] = def[3]
	end

	-- Monter / descendre : touche G, bouton Y de la manette, bouton « Monture » à l'écran (tactile compris)
	ContextActionService:BindAction("Monture", function(_, inputState)
		if inputState == Enum.UserInputState.Begin then
			toggleMount()
		end
		return Enum.ContextActionResult.Pass
	end, false, Enum.KeyCode.G, Enum.KeyCode.ButtonY)

	-- Manette : B ferme le menu ouvert
	ContextActionService:BindAction("FermerMenu", function(_, inputState)
		if inputState == Enum.UserInputState.Begin then
			for _, p in panels do
				if p.Visible then
					Theme.closePanel(p)
					GuiService.SelectedObject = nil
					return Enum.ContextActionResult.Sink
				end
			end
		end
		return Enum.ContextActionResult.Pass
	end, false, Enum.KeyCode.ButtonB)

	State.Changed.Event:Connect(Hud.refresh)
	Net.event("Notify").OnClientEvent:Connect(Hud.notify)
	Net.event("OfflineSummary").OnClientEvent:Connect(showOffline)
	task.spawn(function()
		local idx = player:GetAttribute("BaseIndex")
		while not idx do
			player:GetAttributeChangedSignal("BaseIndex"):Wait()
			idx = player:GetAttribute("BaseIndex")
		end
		bindBasePrompts(idx :: number)
	end)
	-- Compte à rebours jour/nuit calculé localement sur l'heure serveur synchronisée
	task.spawn(function()
		local dn = GameConfig.DayNight
		local dayLen = dn.DaySeconds
		local nightLen = dn.CycleSeconds - dn.DaySeconds
		local function mmss(x: number): string
			return string.format("%d:%02d", x // 60, x % 60)
		end
		while true do
			local st = DayNight.state(Workspace:GetServerTimeNow(), dn.CycleSeconds, dn.DaySeconds)
			local left = math.ceil(st.timeLeft)
			local night = dynamic.Night
			if night then
				dynamic.Day.Text = "☀️ Jour " .. (if st.isNight then mmss(dayLen) else mmss(left))
				night.Text = "🌙 Nuit " .. (if st.isNight then mmss(left) else mmss(nightLen))
				dynamic.Day.TextColor3 = if st.isNight then C.Grey else C.Gold
				night.TextColor3 = if st.isNight then Color3.fromRGB(190, 180, 255) else C.Grey
			else
				dynamic.Day.Text = (if st.isNight then "🌙 " else "☀️ ") .. mmss(left)
			end
			if panels.Oeufs.Visible and State.Current then
				refreshEggs(State.Current)
			end
			task.wait(1)
		end
	end)
end

return Hud
