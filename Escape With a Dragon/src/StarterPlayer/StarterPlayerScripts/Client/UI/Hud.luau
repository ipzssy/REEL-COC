--!strict
-- HUD principal et menus du prototype. Disposition validée :
--   haut-centre : ACCUEIL / compte à rebours jour-nuit / SAUVAGE + notifications
--   gauche : Rebirth, Index, Améliorations, Œufs   |   bas : sac, argent, force, vitesse, Rebirth, bonus d'amis
-- Seuls les menus réellement fonctionnels sont affichés (pas de bouton décoratif).

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local GuiService = game:GetService("GuiService")
local TweenService = game:GetService("TweenService")

local Shared = game.ReplicatedStorage.Shared
local GameConfig = require(Shared.Config.GameConfig)
local Catalog = require(Shared.Catalog)
local Economy = require(Shared.Logic.Economy)
local DayNight = require(Shared.Logic.DayNight)
local Net = require(Shared.Net)
local Theme = require(script.Parent.Theme)
local State = require(script.Parent.Parent.Controllers.State)

local Hud = {}
local player = Players.LocalPlayer
local C = Theme.Colors
local fmt = Economy.format

local gui: ScreenGui
local panels: { [string]: Frame } = {}
local bodies: { [string]: Frame } = {}

local function open(name: string)
	for n, p in panels do
		p.Visible = n == name and not p.Visible
	end
	local p = panels[name]
	if p and p.Visible then
		local scale = p:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
		scale.Parent = p;
		(scale :: UIScale).Scale = 0.85
		TweenService:Create(scale, TweenInfo.new(0.18, Enum.EasingStyle.Back), { Scale = 1 }):Play()
		Hud.refresh()
	end
end
Hud.open = open

local function clear(f: Instance)
	for _, c in f:GetChildren() do
		if not c:IsA("UIListLayout") and not c:IsA("UIGridLayout") then
			c:Destroy()
		end
	end
end

local function list(body: Instance, padding: number?)
	local l = Instance.new("UIListLayout")
	l.Padding = UDim.new(0, padding or 8)
	l.SortOrder = Enum.SortOrder.LayoutOrder
	l.Parent = body
end

local function row(body: Instance, order: number, height: number): Frame
	local r = Instance.new("Frame")
	r.Size = UDim2.new(1, -10, 0, height)
	r.BackgroundColor3 = C.PanelLight
	r.LayoutOrder = order
	Theme.corner(r, 10)
	Theme.stroke(r, 2)
	r.Parent = body
	return r
end

-- ===== Barre du haut =====
local timerLabel: TextLabel
local banner: TextLabel
local function buildTop()
	local top = Instance.new("Frame")
	top.BackgroundTransparency = 1
	top.AnchorPoint = Vector2.new(0.5, 0)
	top.Position = UDim2.new(0.5, 0, 0, 6)
	top.Size = UDim2.fromScale(0.46, 0.08)
	top.Parent = gui
	Theme.button(top, "ACCUEIL", C.Green, UDim2.fromScale(0.3, 1), UDim2.fromScale(0, 0), function()
		Net.event("Teleport"):FireServer("Home")
	end)
	local mid = Instance.new("Frame")
	mid.Size = UDim2.fromScale(0.36, 1)
	mid.Position = UDim2.fromScale(0.32, 0)
	mid.BackgroundColor3 = C.Panel
	Theme.corner(mid, 12)
	Theme.stroke(mid, 3)
	mid.Parent = top
	timerLabel = Theme.label(mid, "JOUR 5:00", UDim2.fromScale(0.92, 0.8), UDim2.fromScale(0.04, 0.1))
	Theme.button(top, "SAUVAGE", C.Orange, UDim2.fromScale(0.3, 1), UDim2.fromScale(0.7, 0), function()
		Net.event("Teleport"):FireServer("Wild")
	end)
	banner = Theme.label(gui, "", UDim2.fromScale(0.5, 0.045), UDim2.fromScale(0.25, 0.1), C.Gold)
	banner.TextTransparency = 1
end

local bannerToken = 0
function Hud.notify(kind: string, text: string)
	bannerToken += 1
	local token = bannerToken
	banner.Text = text
	banner.TextColor3 = if kind == "Error"
		then C.Red
		elseif kind == "Reward" or kind == "Money" then C.Green
		elseif kind == "RareEgg" then C.Pink
		else C.Gold
	banner.TextTransparency = 0
	task.delay(3.5, function()
		if token == bannerToken then
			TweenService:Create(banner, TweenInfo.new(0.5), { TextTransparency = 1 }):Play()
		end
	end)
end

-- ===== Barre du bas =====
local stats: { [string]: TextLabel } = {}
local function buildBottom()
	local bar = Instance.new("Frame")
	bar.AnchorPoint = Vector2.new(0.5, 1)
	bar.Position = UDim2.new(0.5, 0, 1, -8)
	bar.Size = UDim2.fromScale(0.6, 0.06)
	bar.BackgroundTransparency = 1
	bar.Parent = gui
	local l = Instance.new("UIListLayout")
	l.FillDirection = Enum.FillDirection.Horizontal
	l.HorizontalAlignment = Enum.HorizontalAlignment.Center
	l.Padding = UDim.new(0.01, 0)
	l.Parent = bar
	local defs: { { any } } = {
		{ "Sac", "Sac 0/15", C.Orange, 0.2 },
		{ "Argent", "0", C.Green, 0.2 },
		{ "Force", "Force 5", C.Red, 0.13 },
		{ "Vitesse", "Vitesse 18", C.Blue, 0.14 },
		{ "Rebirth", "R 0", C.Purple, 0.1 },
		{ "Amis", "Amis +0%", C.Pink, 0.17 },
	}
	for i, d in defs do
		local f = Instance.new("Frame")
		f.LayoutOrder = i
		f.Size = UDim2.fromScale(d[4] :: number, 1)
		f.BackgroundColor3 = d[3] :: Color3
		Theme.corner(f, 10)
		Theme.stroke(f, 3)
		f.Parent = bar
		stats[d[1] :: string] = Theme.label(f, d[2] :: string, UDim2.fromScale(0.9, 0.8), UDim2.fromScale(0.05, 0.1))
	end
end

-- ===== Colonne gauche =====
local function buildLeft()
	local col = Instance.new("Frame")
	col.BackgroundTransparency = 1
	col.AnchorPoint = Vector2.new(0, 0.5)
	col.Position = UDim2.new(0, 8, 0.5, 0)
	col.Size = UDim2.fromScale(0.09, 0.42)
	col.Parent = gui
	local l = Instance.new("UIListLayout")
	l.Padding = UDim.new(0.02, 0)
	l.Parent = col
	for i, d in
		{
			{ "Rebirth", C.Purple, "Rebirth" },
			{ "Index", C.Blue, "Index" },
			{ "Améliorer", C.Green, "Ameliorations" },
			{ "Œufs", C.Orange, "Oeufs" },
			{ "Roll", C.Pink, "Roll" },
		} :: { { any } }
	do
		local b = Theme.button(col, d[1] :: string, d[2] :: Color3, UDim2.fromScale(1, 0.18), nil, function()
			open(d[3] :: string)
		end)
		b.LayoutOrder = i
	end
end

-- ===== Menus =====
local function refreshUpgrades(s: { [string]: any })
	local body = bodies.Ameliorations
	clear(body)
	local order = {
		"OrbSellValue",
		"LizardHarvestSpeed",
		"LizardSlots",
		"ProductionSlots",
		"Strength",
		"Speed",
		"RollLuck",
		"RollSlots",
	}
	for i, id in order do
		local u = GameConfig.Upgrades[id]
		local level = if id == "ProductionSlots"
			then s.productionSlots - GameConfig.Base.StartingProductionSlots
			else (s.upgrades[id] or 0)
		local r = row(body, i, 64)
		local maxed = level >= u.Max
		local benefit = if u.Unit == "%"
			then string.format(
				"+%d%% → +%d%%",
				math.floor(level * u.PerLevel * 100),
				math.floor((level + 1) * u.PerLevel * 100)
			)
			else string.format("%s → %s", tostring(level * u.PerLevel), tostring((level + 1) * u.PerLevel))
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
		Theme.label(
			r,
			string.format("%s  (niv. %d/%d)", u.Name, level, u.Max),
			UDim2.fromScale(0.55, 0.5),
			UDim2.fromScale(0.02, 0.05)
		)
		Theme.label(
			r,
			if maxed then "MAX" else benefit,
			UDim2.fromScale(0.55, 0.4),
			UDim2.fromScale(0.02, 0.55),
			C.Gold
		)
		local btn = Theme.button(
			r,
			if maxed then "MAX" else fmt(cost) .. " $",
			if maxed then Color3.fromRGB(120, 120, 120) elseif s.money >= cost then C.Green else C.Red,
			UDim2.fromScale(0.3, 0.8),
			UDim2.fromScale(0.68, 0.1),
			function()
				Net.event("BuyUpgrade"):FireServer(id)
			end
		)
		btn.Active = not maxed
	end
end

local oddsCache: { [string]: number }? = nil
local function refreshRoll(s: { [string]: any })
	local body = bodies.Roll
	clear(body)
	local slots =
		math.min(GameConfig.Roll.MaxRollSlots, GameConfig.Roll.StartingRollSlots + (s.upgrades.RollSlots or 0))
	if not oddsCache then
		task.spawn(function()
			oddsCache = Net.func("GetCatalogOdds"):InvokeServer("Lizards")
			if panels.Roll.Visible then
				refreshRoll(s)
			end
		end)
	end
	for i = 1, slots do
		local r = row(body, i, 90)
		local cur = s.rollSlots[tostring(i)]
		local sp = cur and Catalog.Lizards[cur.lizard]
		if sp then
			local p = oddsCache and oddsCache[sp.id] or 0
			Theme.label(
				r,
				sp.name,
				UDim2.fromScale(0.5, 0.36),
				UDim2.fromScale(0.02, 0.04),
				Catalog.rarityColor(sp.rarity)
			)
			Theme.label(
				r,
				string.format(
					"%s · vitesse %.1f · capacité %d",
					Catalog.Rarities[sp.rarity].name,
					sp.moveSpeed,
					sp.capacity
				),
				UDim2.fromScale(0.55, 0.28),
				UDim2.fromScale(0.02, 0.4)
			)
			Theme.label(
				r,
				string.format("Chance : %.3f%%", p * 100),
				UDim2.fromScale(0.4, 0.26),
				UDim2.fromScale(0.02, 0.7),
				C.Gold
			)
			Theme.button(
				r,
				"Acheter " .. fmt(sp.price) .. " $",
				if s.money >= sp.price then C.Green else C.Red,
				UDim2.fromScale(0.27, 0.4),
				UDim2.fromScale(0.71, 0.06),
				function()
					Net.event("BuyRolledLizard"):FireServer(i)
				end
			)
		else
			Theme.label(r, "Emplacement de Roll " .. i, UDim2.fromScale(0.6, 0.4), UDim2.fromScale(0.02, 0.3))
		end
		Theme.button(r, "ROLL (gratuit)", C.Blue, UDim2.fromScale(0.27, 0.4), UDim2.fromScale(0.71, 0.54), function()
			Net.event("RollLizard"):FireServer(i)
		end)
	end
end

local function refreshIndex(s: { [string]: any })
	local body = bodies.Index
	clear(body)
	local found, total = 0, #Catalog.DragonList
	for _ in s.index.dragons do
		found += 1
	end
	local head = row(body, 0, 40)
	Theme.label(
		head,
		string.format("Dragons découverts : %d / %d", found, total),
		UDim2.fromScale(0.96, 0.8),
		UDim2.fromScale(0.02, 0.1),
		C.Gold
	)
	local bar = Instance.new("Frame")
	bar.Size = UDim2.new(found / total, 0, 0.12, 0)
	bar.Position = UDim2.fromScale(0, 0.88)
	bar.BackgroundColor3 = C.Green
	bar.BorderSizePixel = 0
	bar.Parent = head
	local grid = Instance.new("Frame")
	grid.LayoutOrder = 1
	grid.BackgroundTransparency = 1
	grid.Size = UDim2.new(1, -10, 0, 0)
	grid.AutomaticSize = Enum.AutomaticSize.Y
	grid.Parent = body
	local g = Instance.new("UIGridLayout")
	g.CellSize = UDim2.new(0.19, 0, 0, 56)
	g.CellPadding = UDim2.new(0.01, 0, 0, 6)
	g.SortOrder = Enum.SortOrder.LayoutOrder
	g.Parent = grid
	for i, d in Catalog.DragonList do
		local known = s.index.dragons[d.id] == true
		local cell = Instance.new("Frame")
		cell.LayoutOrder = i
		cell.BackgroundColor3 = if known then Catalog.rarityColor(d.rarity) else Color3.fromRGB(30, 26, 50)
		Theme.corner(cell, 8)
		Theme.stroke(cell, 2)
		cell.Parent = grid
		Theme.label(
			cell,
			if known then d.name else "???",
			UDim2.fromScale(0.92, 0.6),
			UDim2.fromScale(0.04, 0.05),
			if known then C.White else Color3.fromRGB(120, 110, 150)
		)
		Theme.label(cell, Catalog.Rarities[d.rarity].name, UDim2.fromScale(0.92, 0.3), UDim2.fromScale(0.04, 0.66))
	end
end

local function refreshEggs(s: { [string]: any })
	local body = bodies.Oeufs
	clear(body)
	local now = Workspace:GetServerTimeNow()
	Theme.button(row(body, 0, 50), "Éclore tous les œufs prêts", C.Green, UDim2.fromScale(1, 1), nil, function()
		Net.event("HatchReady"):FireServer()
	end)
	local i = 1
	for uid, e in s.eggs do
		local r = row(body, i, 56)
		i += 1
		local egg = Catalog.Eggs[e.eggId]
		local txt = string.format(
			"%s · %s · %s",
			egg and egg.name or e.eggId,
			Catalog.Rarities[e.rarityHint].name,
			Catalog.Sizes[e.size].name
		)
		Theme.label(r, txt, UDim2.fromScale(0.62, 0.8), UDim2.fromScale(0.02, 0.1), Catalog.rarityColor(e.rarityHint))
		if e.state == "incubating" then
			local left = math.max(0, (e.readyAt or now) - now)
			Theme.label(
				r,
				if left <= 0
					then "PRÊT !"
					else string.format("%d:%02d:%02d", left // 3600, (left % 3600) // 60, left % 60),
				UDim2.fromScale(0.3, 0.8),
				UDim2.fromScale(0.67, 0.1),
				if left <= 0 then C.Green else C.Gold
			)
		else
			Theme.button(r, "Incuber", C.Orange, UDim2.fromScale(0.3, 0.8), UDim2.fromScale(0.67, 0.1), function()
				Net.event("PlaceEgg"):FireServer(uid)
			end)
		end
	end
end

local function refreshRebirth()
	local body = bodies.Rebirth
	clear(body)
	local preview = Net.func("PreviewRebirth"):InvokeServer()
	if not preview then
		return
	end
	local lines: { { any } } = {
		{ string.format("Coût : %s $", fmt(preview.cost)), C.Gold },
		{
			string.format(
				"PERDU : %s $ et %d emplacement(s) de production achetés",
				fmt(preview.lose.money),
				preview.lose.productionSlots
			),
			C.Red,
		},
		{ "CONSERVÉ : " .. table.concat(preview.keep, ", "), C.Green },
		{
			string.format(
				"Multiplicateur permanent : x%.1f → x%.1f",
				preview.multiplierBefore,
				preview.multiplierAfter
			),
			C.Gold,
		},
		{ string.format("Les emplacements coûteront +%d%%", math.floor(preview.slotPriceIncrease * 100)), C.White },
	}
	for i, l in lines do
		Theme.label(
			row(body, i, 44),
			l[1] :: string,
			UDim2.fromScale(0.96, 0.8),
			UDim2.fromScale(0.02, 0.1),
			l[2] :: Color3
		)
	end
	local confirm = row(body, 10, 60)
	Theme.button(
		confirm,
		if preview.canAfford then "CONFIRMER LA RENAISSANCE" else "Fonds insuffisants",
		if preview.canAfford then C.Purple else Color3.fromRGB(110, 110, 110),
		UDim2.fromScale(1, 1),
		nil,
		function()
			if preview.canAfford then
				Net.event("Rebirth"):FireServer()
				panels.Rebirth.Visible = false
			end
		end
	)
end

function Hud.refresh()
	local s = State.Current
	if not s then
		return
	end
	stats.Sac.Text = string.format("Sac %d/%d", s.backpack, s.backpackCapacity)
	stats.Argent.Text = fmt(s.money) .. " $"
	stats.Force.Text = "Force " .. tostring(s.strength)
	stats.Vitesse.Text = string.format("Vitesse %.0f", s.speed)
	stats.Rebirth.Text = "R " .. s.rebirths
	stats.Amis.Text = string.format("Amis +%d%%", math.floor(s.friendBonus * 100 + 0.5))
	if panels.Ameliorations.Visible then
		refreshUpgrades(s)
	end
	if panels.Roll.Visible then
		refreshRoll(s)
	end
	if panels.Index.Visible then
		refreshIndex(s)
	end
	if panels.Oeufs.Visible then
		refreshEggs(s)
	end
	if panels.Rebirth.Visible then
		task.spawn(refreshRebirth)
	end
end

local function showOffline(summary: { [string]: any })
	local f, body = Theme.panel(gui, "Bon retour !", UDim2.fromScale(0.42, 0.5))
	list(body)
	local secs = summary.awaySeconds
	local lines = {
		string.format("Absence : %dh %02dmin", secs // 3600, (secs % 3600) // 60),
		string.format("Argent gagné : %s $", fmt(summary.money)),
		string.format("Orbes produites : %s (vendues : %s)", fmt(summary.orbs), fmt(summary.orbsSold)),
		string.format("Œufs prêts : %d · en incubation : %d", summary.eggsReady, summary.eggsPending),
	}
	if summary.countedSeconds < secs then
		table.insert(lines, string.format("(production plafonnée à %dh)", summary.countedSeconds // 3600))
	end
	for i, t in lines do
		Theme.label(row(body, i, 42), t, UDim2.fromScale(0.96, 0.8), UDim2.fromScale(0.02, 0.1))
	end
	f.Visible = true
end

-- Invites de proximité LOCALES sur la base du joueur (panneau, stations de Roll, incubateurs)
local function bindBasePrompts(baseIndex: number)
	local base = Workspace:WaitForChild("Monde"):WaitForChild("Base" .. baseIndex)
	local function prompt(part: Instance, action: string, panel: string)
		local p = Instance.new("ProximityPrompt")
		p.ActionText = action
		p.MaxActivationDistance = 14
		p.RequiresLineOfSight = false
		p.Triggered:Connect(function()
			open(panel)
		end)
		p.Parent = part
	end
	prompt(base:WaitForChild("PanneauAmeliorations"), "Améliorations", "Ameliorations")
	for i = 1, GameConfig.Roll.MaxRollSlots do
		prompt(base:WaitForChild("Roll" .. i), "Roll des lézards", "Roll")
	end
end

function Hud.start()
	gui = Instance.new("ScreenGui")
	gui.Name = "HUD"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	local scale = Instance.new("UIScale")
	scale.Parent = gui
	gui.Parent = player:WaitForChild("PlayerGui")
	-- Échelle adaptée : mobile plus grand en proportion, jamais au centre de l'écran
	local function rescale()
		scale.Scale = if GuiService:IsTenFootInterface() then 1.15 else 1
	end
	rescale()
	buildTop()
	buildBottom()
	buildLeft()
	for _, def in
		{
			{ "Ameliorations", "AMÉLIORATIONS", 0.5, 0.7 },
			{ "Roll", "ROLL DES LÉZARDS", 0.5, 0.7 },
			{ "Index", "INDEX", 0.6, 0.75 },
			{ "Oeufs", "ŒUFS & INCUBATION", 0.45, 0.65 },
			{ "Rebirth", "RENAISSANCE", 0.45, 0.6 },
		} :: { { any } }
	do
		local f, body = Theme.panel(gui, def[2] :: string, UDim2.fromScale(def[3] :: number, def[4] :: number))
		list(body)
		panels[def[1] :: string] = f
		bodies[def[1] :: string] = body
	end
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
	-- Compte à rebours jour/nuit, calculé localement sur l'heure serveur synchronisée
	task.spawn(function()
		local dn = GameConfig.DayNight
		while true do
			local st = DayNight.state(Workspace:GetServerTimeNow(), dn.CycleSeconds, dn.DaySeconds)
			local left = math.ceil(st.timeLeft)
			timerLabel.Text = string.format("%s %d:%02d", if st.isNight then "NUIT" else "JOUR", left // 60, left % 60)
			timerLabel.TextColor3 = if st.isNight then Color3.fromRGB(170, 160, 255) else C.Gold
			if panels.Oeufs.Visible and State.Current then
				refreshEggs(State.Current)
			end
			task.wait(1)
		end
	end)
end

return Hud
