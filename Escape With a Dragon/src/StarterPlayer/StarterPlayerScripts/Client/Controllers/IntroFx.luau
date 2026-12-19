--!strict
-- V324 (brief §1 et §3) : INTRODUCTION guidée, côté client. Le serveur (IntroService) décide de l'étape et la publie
-- dans l'attribut « IntroEtape » ; ce client ne fait que montrer le chemin, UNE aide à la fois, sans grande fenêtre :
--   oeuf / fuite / couveuse : chemin de lumière (Beam) + halo sur la cible (nid lumineux, couveuse de la base) ;
--   monter                   : halo sur le bouton « Monter » du HUD (aucune fenêtre) ;
--   envol                    : trois anneaux lumineux devant la base ; les traverser sur sa monture envoie
--                              Intro("anneaux") (le serveur vérifie la monture) ;
--   piste                    : chemin de lumière vers la piste d'entraînement.
-- Petite bulle discrète en haut (une phrase), bouton « Passer » (donne aussi le dragon, une seule fois, côté serveur),
-- bouton « Aides » qui masque les repères visuels. ÉCRIT, NON TESTÉ EN JEU.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = game.ReplicatedStorage:WaitForChild("Shared")
local Net = require(Shared.Net)
local Layout = require(Shared.Config.Layout)

local IntroFx = {}

local lp = Players.LocalPlayer
local OR = Color3.fromRGB(255, 214, 90)
local SON_ETAPE = "rbxassetid://121247814490694" -- son ORIGINAL déjà téléversé (passage de niveau)

local TEXTES: { [string]: string } = {
	oeuf = "Un œuf brille dans les nids ! Va le prendre.",
	fuite = "Le gardien se réveille ! Rapporte l'œuf dans ta base.",
	couveuse = "Dépose l'œuf dans la couveuse.",
	incubation = "L'œuf va éclore…",
	monter = "Ton dragon est né ! Monte sur son dos.",
	envol = "Envole-toi et traverse les anneaux de lumière !",
	piste = "Cours sur la piste d'entraînement : chaque tour te rend plus rapide.",
}

local etat = {
	etape = nil :: string?,
	aides = true,
	gui = nil :: ScreenGui?,
	bulle = nil :: TextLabel?,
	cadre = nil :: Frame?,
	repere = nil :: Instance?, -- dossier des repères de l'étape (détruit à chaque changement)
	cible = nil :: BasePart?,
	anneaux = {} :: { BasePart },
	prochain = 1,
	envoye = false,
}

local function dossier(): Folder
	local f = Instance.new("Folder")
	f.Name = "IntroReperes"
	f.Parent = Workspace.CurrentCamera
	return f
end

local function nettoyer()
	if etat.repere then
		etat.repere:Destroy()
		etat.repere = nil
	end
	etat.cible = nil
	table.clear(etat.anneaux)
	etat.prochain = 1
	etat.envoye = false
end

local function baseCf(): CFrame?
	local i = lp:GetAttribute("BaseIndex") :: number?
	return if i and Layout.Bases[i] then Layout.Bases[i] else nil
end

-- point invisible servant d'ancre au chemin de lumière et au halo
local function ancre(parent: Instance, pos: Vector3): BasePart
	local p = Instance.new("Part")
	p.Name = "Cible"
	p.Size = Vector3.new(1, 1, 1)
	p.Transparency = 1
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
	p.Position = pos
	p.Parent = parent
	return p
end

-- chemin de lumière : faisceau animé du joueur à la cible + colonne de lumière sur la cible
local function chemin(parent: Instance, cible: BasePart)
	local root = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then
		return
	end
	local a0 = Instance.new("Attachment")
	a0.Name = "IntroA0"
	a0.Position = Vector3.new(0, -2.6, 0)
	a0.Parent = root
	local a1 = Instance.new("Attachment")
	a1.Parent = cible
	local b = Instance.new("Beam")
	b.Attachment0, b.Attachment1 = a0, a1
	b.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	b.TextureMode = Enum.TextureMode.Wrap
	b.TextureLength = 3
	b.TextureSpeed = 2.2
	b.Width0, b.Width1 = 1.6, 1.6
	b.FaceCamera = true
	b.LightEmission = 1
	b.Color = ColorSequence.new(OR)
	b.Transparency = NumberSequence.new(0.15)
	b.Parent = cible
	-- l'attache du personnage part avec le dossier des repères
	cible.Destroying:Connect(function()
		a0:Destroy()
	end)
	local col = Instance.new("Part")
	col.Name = "Colonne"
	col.Shape = Enum.PartType.Cylinder
	col.Size = Vector3.new(40, 3.2, 3.2)
	col.CFrame = CFrame.new(cible.Position + Vector3.new(0, 20, 0)) * CFrame.Angles(0, 0, math.pi / 2)
	col.Material = Enum.Material.Neon
	col.Color = OR
	col.Transparency = 0.7
	col.Anchored, col.CanCollide, col.CanQuery, col.CanTouch, col.CastShadow = true, false, false, false, false
	col.Parent = parent
end

-- V324 (corrections) : le PREMIER œuf est spectaculaire et reconnaissable de loin, de jour comme de nuit :
-- grande lumière dorée, gerbe d'étincelles, anneau lumineux qui tourne, rayons qui montent vers le ciel
local function premierOeuf(parent: Instance, c: BasePart)
	local l = Instance.new("PointLight")
	l.Color = OR
	l.Brightness = 5
	l.Range = 30
	l.Shadows = false
	l.Parent = c
	TweenService:Create(l, TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
		Brightness = 2,
		Range = 22,
	}):Play()
	local pe = Instance.new("ParticleEmitter")
	pe.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	pe.Color = ColorSequence.new(OR, Color3.new(1, 1, 1))
	pe.LightEmission = 1
	pe.Rate = 30
	pe.Lifetime = NumberRange.new(1, 1.8)
	pe.Speed = NumberRange.new(3, 7)
	pe.SpreadAngle = Vector2.new(35, 35)
	pe.EmissionDirection = Enum.NormalId.Top
	pe.Acceleration = Vector3.new(0, -3, 0)
	pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.9), NumberSequenceKeypoint.new(1, 0) })
	pe.Parent = c
	local anneau = Instance.new("Part")
	anneau.Name = "AnneauPremierOeuf"
	anneau.Shape = Enum.PartType.Cylinder
	anneau.Size = Vector3.new(0.25, 7, 7)
	anneau.Material = Enum.Material.Neon
	anneau.Color = OR
	anneau.Transparency = 0.35
	anneau.Anchored, anneau.CanCollide, anneau.CanQuery, anneau.CanTouch, anneau.CastShadow =
		true, false, false, false, false
	anneau.CFrame = CFrame.new(c.Position - Vector3.new(0, 0.6, 0)) * CFrame.Angles(0, 0, math.pi / 2)
	anneau.Parent = parent
	local trou = anneau:Clone()
	trou.Name = "AnneauInterieur"
	trou.Size = Vector3.new(0.3, 5.6, 5.6)
	trou.Color = Color3.new(1, 1, 1)
	trou.Transparency = 0.75
	trou.Parent = parent
	local t0 = os.clock()
	local con
	con = RunService.RenderStepped:Connect(function()
		if not anneau.Parent then
			con:Disconnect()
			return
		end
		local k = os.clock() - t0
		local s = 1 + 0.12 * math.sin(k * 4)
		anneau.Size = Vector3.new(0.25, 7 * s, 7 * s)
		anneau.CFrame = CFrame.new(c.Position + Vector3.new(0, -0.6 + 0.3 * math.sin(k * 2), 0))
			* CFrame.Angles(0, k * 1.5, math.pi / 2)
		trou.CFrame = anneau.CFrame
	end)
	local rayons = Instance.new("ParticleEmitter")
	rayons.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	rayons.Color = ColorSequence.new(OR)
	rayons.LightEmission = 1
	rayons.Rate = 6
	rayons.Lifetime = NumberRange.new(2.2, 2.6)
	rayons.Speed = NumberRange.new(10, 14)
	rayons.SpreadAngle = Vector2.new(4, 4)
	rayons.EmissionDirection = Enum.NormalId.Top
	rayons.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.6), NumberSequenceKeypoint.new(1, 0.2) })
	rayons.Parent = c
end

-- V324 corrections : couveuse SPECTACULAIRE pendant les 5 s d'incubation du premier œuf (aucun texte à lire) :
-- lumière qui enfle, colonne dorée qui monte, tourbillon d'étincelles qui s'accélère, gros chiffres 5…1 au centre.
local function couveuseSpectacle(parent: Instance, inc: Instance)
	local p = if inc:IsA("BasePart") then inc else inc:FindFirstChildWhichIsA("BasePart", true)
	if not p then
		return
	end
	local pret = (inc:GetAttribute("ReadyAt") or p:GetAttribute("ReadyAt")) :: number?
	local fin = if type(pret) == "number" then pret else Workspace:GetServerTimeNow() + 5
	local duree = math.max(0.5, fin - Workspace:GetServerTimeNow())
	local base = p.Position + Vector3.new(0, p.Size.Y / 2, 0)
	local a = Instance.new("Part")
	a.Name = "CouveuseLumiere"
	a.Size = Vector3.one * 0.2
	a.Transparency = 1
	a.Anchored, a.CanCollide, a.CanQuery, a.CanTouch, a.CastShadow = true, false, false, false, false
	a.CFrame = CFrame.new(base + Vector3.new(0, 1.5, 0))
	a.Parent = parent
	local l = Instance.new("PointLight")
	l.Color = OR
	l.Brightness = 1
	l.Range = 12
	l.Shadows = false
	l.Parent = a
	TweenService:Create(l, TweenInfo.new(duree, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		Brightness = 9,
		Range = 34,
	}):Play()
	local col = Instance.new("Part")
	col.Name = "CouveuseColonne"
	col.Shape = Enum.PartType.Cylinder
	col.Material = Enum.Material.Neon
	col.Color = OR
	col.Transparency = 0.55
	col.Anchored, col.CanCollide, col.CanQuery, col.CanTouch, col.CastShadow = true, false, false, false, false
	col.Size = Vector3.new(0.5, 2.2, 2.2)
	col.CFrame = CFrame.new(base) * CFrame.Angles(0, 0, math.pi / 2)
	col.Parent = parent
	local pe = Instance.new("ParticleEmitter")
	pe.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	pe.Color = ColorSequence.new(OR, Color3.new(1, 1, 1))
	pe.LightEmission = 1
	pe.Rate = 15
	pe.Lifetime = NumberRange.new(0.8, 1.4)
	pe.Speed = NumberRange.new(4, 8)
	pe.RotSpeed = NumberRange.new(-180, 180)
	pe.SpreadAngle = Vector2.new(180, 180)
	pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.7), NumberSequenceKeypoint.new(1, 0) })
	pe.Parent = a
	-- gros chiffres au centre de l'écran (ScreenGui, détruit avec le repère)
	local g = Instance.new("ScreenGui")
	g.Name = "CompteCouveuse"
	g.ResetOnSpawn = false
	g.DisplayOrder = 7
	g.IgnoreGuiInset = true
	local chiffre = Instance.new("TextLabel")
	chiffre.AnchorPoint = Vector2.new(0.5, 0.5)
	chiffre.Position = UDim2.fromScale(0.5, 0.38)
	chiffre.Size = UDim2.fromOffset(220, 220)
	chiffre.BackgroundTransparency = 1
	chiffre.Font = Enum.Font.FredokaOne
	chiffre.TextScaled = true
	chiffre.TextColor3 = OR
	chiffre.Text = ""
	chiffre.Parent = g
	local trait = Instance.new("UIStroke")
	trait.Color = Color3.fromRGB(60, 30, 0)
	trait.Thickness = 5
	trait.Parent = chiffre
	g.Parent = lp:WaitForChild("PlayerGui")
	parent.Destroying:Connect(function()
		g:Destroy()
	end)
	local dernier = -1
	local t0 = os.clock()
	local con
	con = RunService.RenderStepped:Connect(function()
		if not col.Parent then
			con:Disconnect()
			g:Destroy()
			return
		end
		local reste = fin - Workspace:GetServerTimeNow()
		local k = math.clamp(1 - reste / duree, 0, 1)
		local h = 2 + 40 * k
		col.Size = Vector3.new(h, 2.2 + 1.5 * k, 2.2 + 1.5 * k)
		col.CFrame = CFrame.new(base + Vector3.new(0, h / 2, 0)) * CFrame.Angles(0, os.clock() - t0, math.pi / 2)
		col.Transparency = 0.55 - 0.3 * k
		pe.Rate = 15 + 120 * k
		local n = math.max(0, math.ceil(reste))
		if n ~= dernier then
			dernier = n
			chiffre.Text = if n > 0 then tostring(n) else ""
			chiffre.Size = UDim2.fromOffset(300, 300)
			TweenService:Create(chiffre, TweenInfo.new(0.35, Enum.EasingStyle.Back), {
				Size = UDim2.fromOffset(200, 200),
			}):Play()
		end
	end)
end

local function halo(parent: Instance, objet: Instance)
	local h = Instance.new("Highlight")
	h.FillColor = OR
	h.FillTransparency = 0.6
	h.OutlineColor = Color3.new(1, 1, 1)
	h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	h.Adornee = objet
	h.Parent = parent
	TweenService:Create(
		h,
		TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
		{ FillTransparency = 0.9 }
	):Play()
end

-- l'œuf de nid le plus proche (invite « Voler l'œuf » posée par EggService)
local function oeufProche(): Instance?
	local root = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then
		return nil
	end
	local meilleur, d = nil :: Instance?, math.huge
	for _, x in Workspace:GetDescendants() do
		if x:IsA("ProximityPrompt") and x.ActionText == "Voler l'œuf" and x.Enabled then
			local m = x.Parent
			local p = m and (if m:IsA("BasePart") then m elseif m:IsA("Model") then m.PrimaryPart else nil)
			if p then
				local dd = (p.Position - root.Position).Magnitude
				if dd < d then
					meilleur, d = m, dd
				end
			end
		end
	end
	return meilleur
end

local function construireAnneaux(parent: Instance)
	local root = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local b = baseCf()
	if not root or not b then
		return
	end
	-- devant la base, vers l'extérieur (le monde s'étend sur -Z local des bases), en montée douce
	local look = (b * CFrame.new(0, 0, -1)).Position - b.Position
	local depart = CFrame.lookAt(root.Position, root.Position + Vector3.new(look.X, 0, look.Z))
	for k, off in { Vector3.new(0, 22, -45), Vector3.new(-14, 34, -90), Vector3.new(8, 42, -135) } do
		local centre = depart * CFrame.new(off)
		local anneau = Instance.new("Model")
		anneau.Name = "Anneau" .. k
		local R = 9
		for s = 0, 15 do
			local a = s * math.pi / 8
			local p = Instance.new("Part")
			p.Size = Vector3.new(1.2, 1.2, 3.8)
			p.Material = Enum.Material.Neon
			p.Color = if k == 1 then OR else Color3.fromRGB(140, 220, 255)
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
			p.CFrame = centre
				* CFrame.new(math.cos(a) * R, math.sin(a) * R, 0)
				* CFrame.Angles(0, 0, a)
				* CFrame.Angles(math.pi / 2, 0, 0)
			p.Parent = anneau
		end
		local c = ancre(anneau, centre.Position)
		c.CFrame = centre
		anneau.PrimaryPart = c
		anneau.Parent = parent
		table.insert(etat.anneaux, c)
	end
end

local function colorerAnneau(k: number, couleur: Color3)
	local c = etat.anneaux[k]
	local m = c and c.Parent
	if not m then
		return
	end
	for _, p in m:GetChildren() do
		if p:IsA("BasePart") and p ~= c then
			p.Color = couleur
		end
	end
end

local function son()
	local s = Instance.new("Sound")
	s.SoundId = SON_ETAPE
	s.Volume = 0.45
	s.Parent = Workspace.CurrentCamera
	s:Play()
	task.delay(3, function()
		s:Destroy()
	end)
end

local function majRepere()
	nettoyer()
	local e = etat.etape
	if not e or e == "libre" or not etat.aides then
		return
	end
	local f = dossier()
	etat.repere = f
	local b = baseCf()
	if e == "oeuf" then
		local o = oeufProche()
		if o then
			local p = if o:IsA("Model") then o.PrimaryPart else o :: BasePart
			if p then
				halo(f, o)
				local c = ancre(f, p.Position)
				etat.cible = c
				chemin(f, c)
				premierOeuf(f, c)
			end
		end
	elseif (e == "fuite" or e == "couveuse" or e == "incubation") and b then
		local c = ancre(f, (b * CFrame.new(Layout.incubatorLocal(1))).Position + Vector3.new(0, 1, 0))
		etat.cible = c
		if e ~= "incubation" then
			chemin(f, c)
		end
		local monde = Workspace:FindFirstChild("Monde")
		local base = monde and monde:FindFirstChild("Base" .. tostring(lp:GetAttribute("BaseIndex")))
		local inc = base and base:FindFirstChild("Incubateur1", true)
		if inc then
			halo(f, inc)
			if e == "incubation" then
				couveuseSpectacle(f, inc)
			end
		end
	elseif e == "envol" then
		construireAnneaux(f)
	elseif e == "piste" and b then
		local c = ancre(f, (b * CFrame.new(Layout.Local.Piste)).Position + Vector3.new(0, 1, 0))
		etat.cible = c
		chemin(f, c)
	end
end

local function construireUi()
	local g = Instance.new("ScreenGui")
	g.Name = "Introduction"
	g.ResetOnSpawn = false
	g.DisplayOrder = 6
	g.Enabled = false
	local cadre = Instance.new("Frame")
	cadre.AnchorPoint = Vector2.new(0.5, 0)
	cadre.Position = UDim2.new(0.5, 0, 0, 58)
	cadre.Size = UDim2.fromOffset(0, 40)
	cadre.AutomaticSize = Enum.AutomaticSize.X
	cadre.BackgroundColor3 = Color3.fromRGB(40, 26, 16)
	cadre.BackgroundTransparency = 0.25
	cadre.Parent = g
	local coin = Instance.new("UICorner")
	coin.CornerRadius = UDim.new(0.5, 0)
	coin.Parent = cadre
	local trait = Instance.new("UIStroke")
	trait.Color = OR
	trait.Thickness = 2
	trait.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	trait.Parent = cadre
	local liste = Instance.new("UIListLayout")
	liste.FillDirection = Enum.FillDirection.Horizontal
	liste.VerticalAlignment = Enum.VerticalAlignment.Center
	liste.Padding = UDim.new(0, 10)
	liste.SortOrder = Enum.SortOrder.LayoutOrder
	liste.Parent = cadre
	local marge = Instance.new("UIPadding")
	marge.PaddingLeft, marge.PaddingRight = UDim.new(0, 16), UDim.new(0, 8)
	marge.Parent = cadre
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Size = UDim2.fromOffset(0, 40)
	t.AutomaticSize = Enum.AutomaticSize.X
	t.Font = Enum.Font.FredokaOne
	t.TextSize = 20
	t.TextColor3 = Color3.new(1, 1, 1)
	t.LayoutOrder = 0
	t.Parent = cadre
	local function bouton(texte: string, ordre: number, action: () -> ()): TextButton
		local bt = Instance.new("TextButton")
		bt.Size = UDim2.fromOffset(0, 30)
		bt.AutomaticSize = Enum.AutomaticSize.X
		bt.BackgroundColor3 = Color3.fromRGB(80, 56, 36)
		bt.Font = Enum.Font.FredokaOne
		bt.TextSize = 16
		bt.Text = texte
		bt.TextColor3 = Color3.fromRGB(255, 230, 190)
		bt.LayoutOrder = ordre
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0.5, 0)
		c.Parent = bt
		local m = Instance.new("UIPadding")
		m.PaddingLeft, m.PaddingRight = UDim.new(0, 10), UDim.new(0, 10)
		m.Parent = bt
		bt.Activated:Connect(action)
		bt.Parent = cadre
		return bt
	end
	local aides: TextButton
	aides = bouton("Aides : oui", 2, function()
		etat.aides = not etat.aides
		aides.Text = if etat.aides then "Aides : oui" else "Aides : non"
		majRepere()
	end)
	bouton("Passer ⏭", 3, function()
		Net.event("Intro"):FireServer("passer")
	end)
	etat.gui, etat.bulle, etat.cadre = g, t, cadre
	g.Parent = lp:WaitForChild("PlayerGui")
end

local function changer()
	local e = lp:GetAttribute("IntroEtape") :: string?
	if e == etat.etape then
		return
	end
	local avant = etat.etape
	etat.etape = e
	local actif = e ~= nil and e ~= "libre"
	if etat.gui then
		etat.gui.Enabled = actif
	end
	if etat.bulle and e then
		etat.bulle.Text = TEXTES[e] or ""
	end
	if avant ~= nil and actif then
		son()
	end
	if etat.cadre and actif then
		local s = etat.cadre:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
		s.Parent = etat.cadre
		s.Scale = 1.15
		TweenService:Create(s, TweenInfo.new(0.3, Enum.EasingStyle.Back), { Scale = 1 }):Play()
	end
	majRepere()
end

-- suivi : œuf le plus proche (il peut changer de nid), anneaux traversés sur la monture
local dernierScan = 0
local function suivre()
	local e = etat.etape
	if not e or e == "libre" or not etat.aides then
		return
	end
	local now = os.clock()
	if e == "oeuf" and now - dernierScan > 2 then
		dernierScan = now
		if not etat.cible or not etat.cible.Parent then
			majRepere()
		end
	end
	if e == "envol" and not etat.envoye then
		local root = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
		local c = etat.anneaux[etat.prochain]
		if root and c then
			local local_ = c.CFrame:PointToObjectSpace(root.Position)
			if math.abs(local_.Z) < 6 and Vector2.new(local_.X, local_.Y).Magnitude < 11 then
				colorerAnneau(etat.prochain, Color3.fromRGB(110, 255, 140))
				son()
				etat.prochain += 1
				colorerAnneau(etat.prochain, OR)
				if etat.prochain > #etat.anneaux then
					etat.envoye = true
					Net.event("Intro"):FireServer("anneaux")
				end
			end
		end
	end
end

function IntroFx.start()
	construireUi()
	lp:GetAttributeChangedSignal("IntroEtape"):Connect(changer)
	lp.CharacterAdded:Connect(function()
		task.wait(1)
		majRepere()
	end)
	RunService.Heartbeat:Connect(suivre)
	changer()
end

return IntroFx
