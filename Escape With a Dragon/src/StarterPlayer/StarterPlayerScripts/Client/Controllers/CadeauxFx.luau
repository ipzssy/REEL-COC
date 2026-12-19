--!strict
-- V324 (brief §9) : fenêtre des cadeaux quotidiens. S'ouvre SEULE à la connexion quand un cadeau attend, et
-- seulement APRÈS l'introduction (jamais par-dessus le premier œuf). 7 cartes, la carte du jour brille ; « Récupérer »
-- envoie Cadeau("reclamer") : c'est le SERVEUR qui vérifie le jour et paie (CadeauxService). ÉCRIT, NON TESTÉ EN JEU.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = game.ReplicatedStorage:WaitForChild("Shared")
local Net = require(Shared.Net)
local CFG = require(Shared.Config.Cadeaux)
local Cadeaux = require(Shared.Logic.Cadeaux)
local State = require(script.Parent.State)

local CadeauxFx = {}

local lp = Players.LocalPlayer
local OR = Color3.fromRGB(255, 204, 70)
local FONT = Enum.Font.FredokaOne

local gui: ScreenGui? = nil
local cartes: { Frame } = {}
local bouton: TextButton? = nil
local dejaOuvert = false

local function etat(): Cadeaux.Etat
	local s = State.Current
	local c = s and s.cadeaux
	return if type(c) == "table" then c :: any else Cadeaux.nouveau()
end

local function introFinie(): boolean
	local e = lp:GetAttribute("IntroEtape")
	return e == nil or e == "libre"
end

local function maj()
	if not gui then
		return
	end
	local s = State.Current
	local e = etat()
	local dispo = Cadeaux.disponible(e, Workspace:GetServerTimeNow(), CFG)
	local suivant = Cadeaux.prochain(e, CFG)
	for i, c in cartes do
		local pris = i < suivant
		local aujourdhui = dispo and i == suivant
		c.BackgroundColor3 = if aujourdhui
			then Color3.fromRGB(255, 226, 140)
			elseif i < suivant then Color3.fromRGB(120, 190, 120)
			else Color3.fromRGB(92, 64, 44)
		local t = c:FindFirstChild("Montant") :: TextLabel?
		if t then
			t.Text = "🪙 " .. Cadeaux.montant(i, if s then s.rebirths or 0 else 0, CFG)
			t.TextColor3 = if aujourdhui then Color3.fromRGB(60, 36, 10) else Color3.new(1, 1, 1)
		end
		local v = c:FindFirstChild("Pris") :: TextLabel?
		if v then
			v.Visible = pris
		end
		local st = c:FindFirstChildOfClass("UIStroke")
		if st then
			st.Thickness = if aujourdhui then 4 else 2
		end
	end
	if bouton then
		bouton.Text = if dispo then "Récupérer" else "Reviens demain !"
		bouton.AutoButtonColor = dispo
		bouton.BackgroundColor3 = if dispo then Color3.fromRGB(70, 180, 90) else Color3.fromRGB(110, 100, 90)
	end
end

local function ouvrir(oui: boolean)
	if gui then
		gui.Enabled = oui
		if oui then
			maj()
		end
	end
end

local function construire()
	local g = Instance.new("ScreenGui")
	g.Name = "CadeauxQuotidiens"
	g.ResetOnSpawn = false
	g.DisplayOrder = 8
	g.Enabled = false
	local f = Instance.new("Frame")
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Position = UDim2.fromScale(0.5, 0.5)
	f.Size = UDim2.fromOffset(640, 300)
	f.BackgroundColor3 = Color3.fromRGB(58, 38, 24)
	f.Parent = g
	local ech = Instance.new("UISizeConstraint")
	ech.MaxSize = Vector2.new(640, 300)
	ech.Parent = f
	local cam = Workspace.CurrentCamera
	local sc = Instance.new("UIScale")
	sc.Scale = if cam then math.clamp(cam.ViewportSize.X / 700, 0.5, 1) else 1
	sc.Parent = f
	local c0 = Instance.new("UICorner")
	c0.CornerRadius = UDim.new(0, 18)
	c0.Parent = f
	local s0 = Instance.new("UIStroke")
	s0.Color = OR
	s0.Thickness = 4
	s0.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s0.Parent = f
	local titre = Instance.new("TextLabel")
	titre.BackgroundTransparency = 1
	titre.Position, titre.Size = UDim2.fromOffset(0, 10), UDim2.new(1, 0, 0, 40)
	titre.Font = FONT
	titre.TextSize = 32
	titre.TextColor3 = OR
	titre.Text = "🎁 Cadeaux du jour"
	titre.Parent = f
	local fermer = Instance.new("TextButton")
	fermer.AnchorPoint = Vector2.new(1, 0)
	fermer.Position, fermer.Size = UDim2.new(1, -10, 0, 10), UDim2.fromOffset(40, 40)
	fermer.BackgroundColor3 = Color3.fromRGB(200, 70, 60)
	fermer.Font = FONT
	fermer.TextSize = 24
	fermer.Text = "✕"
	fermer.TextColor3 = Color3.new(1, 1, 1)
	fermer.Parent = f
	local cf = Instance.new("UICorner")
	cf.CornerRadius = UDim.new(0.5, 0)
	cf.Parent = fermer
	fermer.Activated:Connect(function()
		ouvrir(false)
	end)
	local rang = Instance.new("Frame")
	rang.BackgroundTransparency = 1
	rang.Position, rang.Size = UDim2.fromOffset(16, 64), UDim2.new(1, -32, 0, 140)
	rang.Parent = f
	local l = Instance.new("UIListLayout")
	l.FillDirection = Enum.FillDirection.Horizontal
	l.HorizontalAlignment = Enum.HorizontalAlignment.Center
	l.Padding = UDim.new(0, 8)
	l.Parent = rang
	for i, r in CFG.Recompenses do
		local c = Instance.new("Frame")
		c.Size = UDim2.fromOffset(if r.grand then 90 else 78, 130)
		c.LayoutOrder = i
		c.Parent = rang
		local cc = Instance.new("UICorner")
		cc.CornerRadius = UDim.new(0, 12)
		cc.Parent = c
		local cs = Instance.new("UIStroke")
		cs.Color = OR
		cs.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		cs.Parent = c
		local j = Instance.new("TextLabel")
		j.BackgroundTransparency = 1
		j.Size = UDim2.new(1, 0, 0, 28)
		j.Font = FONT
		j.TextSize = 18
		j.TextColor3 = Color3.new(1, 1, 1)
		j.Text = "Jour " .. i
		j.Parent = c
		local ico = Instance.new("TextLabel")
		ico.BackgroundTransparency = 1
		ico.Position, ico.Size = UDim2.fromOffset(0, 28), UDim2.new(1, 0, 0, 50)
		ico.Font = FONT
		ico.TextSize = if r.grand then 42 else 34
		ico.Text = if r.grand then "💰" else "🪙"
		ico.Parent = c
		local m = Instance.new("TextLabel")
		m.Name = "Montant"
		m.BackgroundTransparency = 1
		m.Position, m.Size = UDim2.fromOffset(0, 84), UDim2.new(1, 0, 0, 30)
		m.Font = FONT
		m.TextSize = 17
		m.Parent = c
		local p = Instance.new("TextLabel")
		p.Name = "Pris"
		p.BackgroundTransparency = 1
		p.AnchorPoint = Vector2.new(1, 0)
		p.Position, p.Size = UDim2.new(1, -4, 0, 2), UDim2.fromOffset(24, 24)
		p.Font = FONT
		p.TextSize = 20
		p.Text = "✔"
		p.TextColor3 = Color3.new(1, 1, 1)
		p.Visible = false
		p.Parent = c
		table.insert(cartes, c)
	end
	local b = Instance.new("TextButton")
	b.AnchorPoint = Vector2.new(0.5, 1)
	b.Position, b.Size = UDim2.new(0.5, 0, 1, -16), UDim2.fromOffset(240, 52)
	b.Font = FONT
	b.TextSize = 26
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Parent = f
	local cb = Instance.new("UICorner")
	cb.CornerRadius = UDim.new(0.5, 0)
	cb.Parent = b
	b.Activated:Connect(function()
		if Cadeaux.disponible(etat(), Workspace:GetServerTimeNow(), CFG) then
			Net.event("Cadeau"):FireServer("reclamer")
		else
			ouvrir(false)
		end
	end)
	bouton = b
	gui = g
	g.Parent = lp:WaitForChild("PlayerGui")
end

-- ouverture automatique : une fois par session, après l'introduction, si un cadeau attend
local function essayerOuvrir()
	if dejaOuvert or not State.Current or not introFinie() then
		return
	end
	if Cadeaux.disponible(etat(), Workspace:GetServerTimeNow(), CFG) then
		dejaOuvert = true
		task.delay(2, function()
			ouvrir(true)
		end)
	end
end

function CadeauxFx.ouvrir()
	ouvrir(true)
end

function CadeauxFx.start()
	construire()
	State.Changed.Event:Connect(function()
		maj()
		essayerOuvrir()
	end)
	lp:GetAttributeChangedSignal("IntroEtape"):Connect(essayerOuvrir)
	lp:GetAttributeChangedSignal("CadeauRecu"):Connect(function()
		local i = (lp:GetAttribute("CadeauRecu") :: number?) or 1
		local c = cartes[i]
		if c then
			local s = Instance.new("UIScale")
			s.Scale = 1.3
			s.Parent = c
			TweenService:Create(s, TweenInfo.new(0.4, Enum.EasingStyle.Back), { Scale = 1 }):Play()
		end
		task.delay(1.4, function()
			ouvrir(false)
		end)
	end)
	essayerOuvrir()
end

return CadeauxFx
