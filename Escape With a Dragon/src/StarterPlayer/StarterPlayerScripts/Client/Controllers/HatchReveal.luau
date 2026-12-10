--!strict
-- Cinématique d'éclosion (client, purement visuelle : le serveur a déjà créé le dragon et envoie HatchReveal).
-- Séquence (REFERENCES/DIRECTION_ARTISTIQUE_V2.md) :
--  1 l'œuf apparaît sur un socle magique · 2 la caméra se place · 3 l'œuf tourne et vacille · 4 les runes s'allument ·
--  5 l'énergie se concentre · 6 fissures lumineuses · 7 la coquille s'ouvre · 8 explosion de particules ·
--  9 le dragon apparaît · 10 présentation · 11 fiche nom / rareté / taille / mutation / stats.
-- Paliers de rareté (ordre du catalogue) : 1-2 sobre ; 3-4 + liens d'énergie ; 5-7 + rayons, secousse, flash doré ;
-- 8+ + ciel étoilé, double onde de choc, teinte d'écran. Bouton « Passer » ; profil allégé sur téléphone.
-- Effets : ParticleEmitter, Beam, Neon, PointLight — textures de particules par défaut de Roblox tant que les
-- textures originales (REFERENCES) ne sont pas importées (ids à renseigner dans TEXTURES).
-- ÉCRIT, NON TESTÉ EN JEU (aucun accès Studio depuis l'environnement de développement).

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local StarterGui = game:GetService("StarterGui")

local Shared = game.ReplicatedStorage.Shared
local Catalog = require(Shared.Catalog)
local Net = require(Shared.Net)
local Economy = require(Shared.Logic.Economy)
local ModelFactory = require(Shared.Util.ModelFactory)
local EggFamilies = require(game.ReplicatedStorage.Shared.Logic.EggFamilies)
local GraphicsProfile = require(script.Parent.GraphicsProfile)
local Icons = require(Shared.Config.Icons)

local player = Players.LocalPlayer
local HatchReveal = {}

-- Textures originales à importer (Asset Manager) ; vide = texture par défaut de ParticleEmitter.
local TEXTURES = { spark = "", shard = "", glow = "", rune = "" }
local ORIGIN = Vector3.new(0, 2400, 0) -- scène isolée, hors du monde

-- CQ V5 : sons originaux synthétisés (tools/synth_hatch_sounds.py, assets Audio du compte créateur)
local SOUNDS = {
	charge = "rbxassetid://123037261274957",
	fissure = "rbxassetid://139364148020472",
	eclat = "rbxassetid://97446277468249",
	revelation = "rbxassetid://124694982710558",
}

-- CQ V5 : couleurs de chaque famille d'œuf (coquille = éclats, lueur = fissures, runes, énergie)
local FAMILY_COLORS: { [string]: { shell: Color3, glow: Color3 } } = {
	Feu = { shell = Color3.fromRGB(125, 35, 22), glow = Color3.fromRGB(255, 150, 50) },
	Glace = { shell = Color3.fromRGB(150, 205, 255), glow = Color3.fromRGB(200, 240, 255) },
	Nature = { shell = Color3.fromRGB(95, 170, 75), glow = Color3.fromRGB(175, 245, 115) },
	Electricite = { shell = Color3.fromRGB(45, 55, 150), glow = Color3.fromRGB(255, 230, 90) },
	Cristal = { shell = Color3.fromRGB(185, 125, 235), glow = Color3.fromRGB(255, 175, 250) },
	Lumiere = { shell = Color3.fromRGB(250, 238, 200), glow = Color3.fromRGB(255, 210, 120) },
	Tenebres = { shell = Color3.fromRGB(45, 28, 65), glow = Color3.fromRGB(175, 95, 245) },
	Cosmique = { shell = Color3.fromRGB(35, 35, 95), glow = Color3.fromRGB(185, 165, 255) },
}

local MUTATION_COLORS: { [string]: Color3 } = {
	Normal = Color3.fromRGB(190, 190, 210),
	Or = Color3.fromRGB(255, 200, 60),
	Diamant = Color3.fromRGB(130, 230, 255),
	ArcEnCiel = Color3.fromRGB(255, 120, 200),
	Radioactif = Color3.fromRGB(120, 255, 90),
	Galactique = Color3.fromRGB(160, 110, 255),
	Spectral = Color3.fromRGB(200, 225, 255),
	Astral = Color3.fromRGB(255, 240, 190),
}

local function sfx(parent: Instance, key: string, volume: number, pitch: number?)
	local id = (SOUNDS :: any)[key] :: string
	if string.find(id, "__") then
		return -- son non importé
	end
	local snd = Instance.new("Sound")
	snd.SoundId = id
	snd.Volume = volume
	snd.PlaybackSpeed = pitch or 1
	snd.Parent = parent
	snd:Play()
	snd.Ended:Once(function()
		snd:Destroy()
	end)
end

export type Reveal = {
	species: string,
	size: string,
	mutation: string,
	power: number,
	orbValue: number,
	index: number?,
}

local queue: { Reveal } = {}
local playing = false
local skipRequested = false

-- ---------- HUD du jeu masqué pendant la cinématique (retour Studio du 2026-12-09) ----------
local hiddenGuis: { ScreenGui } = {}
local function hideHud()
	for _, g in player:WaitForChild("PlayerGui"):GetChildren() do
		if g:IsA("ScreenGui") and g.Name ~= "Eclosion" and g.Enabled then
			g.Enabled = false
			table.insert(hiddenGuis, g)
		end
	end
	pcall(function()
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false)
	end)
end
local function restoreHud()
	for _, g in hiddenGuis do
		if g.Parent then
			g.Enabled = true
		end
	end
	table.clear(hiddenGuis)
	pcall(function()
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, true)
	end)
end

-- ---------- utilitaires ----------
local function tween(
	inst: Instance,
	t: number,
	props: { [string]: any },
	style: Enum.EasingStyle?,
	dir: Enum.EasingDirection?
)
	local tw = TweenService:Create(
		inst,
		TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out),
		props
	)
	tw:Play()
	return tw
end

local function part(parent: Instance, props: { [string]: any }): BasePart
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	for k, v in props do
		(p :: any)[k] = v
	end
	p.Parent = parent
	return p
end

local function emitter(parent: Instance, color: Color3, props: { [string]: any }): ParticleEmitter
	local e = Instance.new("ParticleEmitter")
	e.Color = ColorSequence.new(Color3.new(1, 1, 1), color)
	e.LightEmission = 1
	e.LightInfluence = 0
	e.Enabled = false
	e.Texture = if TEXTURES.spark ~= "" then TEXTURES.spark else e.Texture
	for k, v in props do
		(e :: any)[k] = v
	end
	e.Parent = parent
	return e
end

-- Attente interruptible par « Passer »
local function wait_(t: number, speed: number): boolean
	local deadline = os.clock() + t / speed
	while os.clock() < deadline do
		if skipRequested then
			return false
		end
		RunService.Heartbeat:Wait()
	end
	return not skipRequested
end

local function tierOf(rarity: string): number
	local r = Catalog.Rarities[rarity]
	local order = if r then r.order else 1
	if order >= 8 then
		return 4
	elseif order >= 5 then
		return 3
	elseif order >= 3 then
		return 2
	end
	return 1
end

-- ---------- interface : bouton Passer, flash, fiche ----------
local function buildGui(): (ScreenGui, TextButton, Frame)
	local gui = Instance.new("ScreenGui")
	gui.Name = "Eclosion"
	gui.IgnoreGuiInset = true
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 50
	local flash = Instance.new("Frame")
	flash.Name = "Flash"
	flash.Size = UDim2.fromScale(1, 1)
	flash.BackgroundColor3 = Color3.new(1, 1, 1)
	flash.BackgroundTransparency = 1
	flash.BorderSizePixel = 0
	flash.Parent = gui
	local skip = Instance.new("TextButton")
	skip.Name = "Passer"
	skip.AnchorPoint = Vector2.new(1, 1)
	skip.Position = UDim2.new(1, -24, 1, -24)
	skip.Size = UDim2.fromOffset(150, 54)
	skip.BackgroundColor3 = Color3.fromRGB(30, 24, 48)
	skip.BackgroundTransparency = 0.15
	skip.Font = Enum.Font.FredokaOne
	skip.TextScaled = true
	skip.TextColor3 = Color3.new(1, 1, 1)
	skip.Text = "Passer ⏭"
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 14)
	c.Parent = skip
	local pad = Instance.new("UIPadding")
	pad.PaddingTop, pad.PaddingBottom = UDim.new(0, 10), UDim.new(0, 10)
	pad.Parent = skip
	skip.Parent = gui
	gui.Parent = player:WaitForChild("PlayerGui")
	return gui, skip, flash
end

local function iconImage(parent: Instance, key: string, size: number): ImageLabel
	local ic = Icons[key]
	local im = Instance.new("ImageLabel")
	im.Name = "Icone"
	im.BackgroundTransparency = 1
	im.Size = UDim2.fromOffset(size, size)
	im.Image = ic and ic.id or ""
	if ic and ic.rect then
		im.ImageRectOffset = Vector2.new(ic.rect[1], ic.rect[2])
		im.ImageRectSize = Vector2.new(ic.rect[3], ic.rect[3])
	end
	im.Parent = parent
	return im
end

-- ligne de statistique : icône réelle + libellé + valeur alignée à droite
local function statLine(parent: Instance, order: number, icon: string, label: string, value: string)
	local row = Instance.new("Frame")
	row.Name = "Stat"
	row.LayoutOrder = order
	row.Size = UDim2.new(1, 0, 0, 30)
	row.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	row.BackgroundTransparency = 0.94
	local rc = Instance.new("UICorner")
	rc.CornerRadius = UDim.new(0, 8)
	rc.Parent = row
	local im = iconImage(row, icon, 24)
	im.Position = UDim2.new(0, 6, 0.5, -12)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Position = UDim2.fromOffset(38, 3)
	l.Size = UDim2.new(1, -46, 1, -6)
	l.Font = Enum.Font.GothamBold
	l.TextScaled = true
	l.TextColor3 = Color3.fromRGB(200, 200, 225)
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.Text = label
	l.Parent = row
	local v = l:Clone()
	v.TextXAlignment = Enum.TextXAlignment.Right
	v.TextColor3 = Color3.new(1, 1, 1)
	v.Font = Enum.Font.FredokaOne
	v.Text = value
	v.Parent = row
	row.Parent = parent
end

-- puce colorée (taille, mutation)
local function chip(parent: Instance, icon: string, text: string, color: Color3)
	local c = Instance.new("Frame")
	c.Name = "Puce"
	c.AutomaticSize = Enum.AutomaticSize.X
	c.Size = UDim2.fromOffset(0, 28)
	c.BackgroundColor3 = color:Lerp(Color3.new(0, 0, 0), 0.55)
	local cc = Instance.new("UICorner")
	cc.CornerRadius = UDim.new(1, 0)
	cc.Parent = c
	local st = Instance.new("UIStroke")
	st.Color = color
	st.Thickness = 1.5
	st.Parent = c
	local lay = Instance.new("UIListLayout")
	lay.FillDirection = Enum.FillDirection.Horizontal
	lay.VerticalAlignment = Enum.VerticalAlignment.Center
	lay.Padding = UDim.new(0, 4)
	lay.Parent = c
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 6), UDim.new(0, 10)
	pad.Parent = c
	iconImage(c, icon, 20)
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.AutomaticSize = Enum.AutomaticSize.X
	t.Size = UDim2.fromOffset(0, 20)
	t.Font = Enum.Font.FredokaOne
	t.TextSize = 18
	t.TextColor3 = Color3.new(1, 1, 1)
	t.Text = text
	t.Parent = c
	c.Parent = parent
end

local function showCard(gui: ScreenGui, r: Reveal, species: any, rarityColor: Color3)
	local card = Instance.new("Frame")
	card.Name = "Fiche"
	-- fiche sur le côté droit : le dragon révélé reste entièrement visible au centre
	card.AnchorPoint = Vector2.new(1, 0.5)
	card.Position = UDim2.new(1.5, 0, 0.5, 0)
	card.Size = UDim2.new(0.3, 0, 0, 0)
	card.AutomaticSize = Enum.AutomaticSize.Y
	card.BackgroundColor3 = Color3.new(1, 1, 1)
	local cons = Instance.new("UISizeConstraint")
	cons.MinSize = Vector2.new(290, 300)
	cons.MaxSize = Vector2.new(420, 460)
	cons.Parent = card
	local grad = Instance.new("UIGradient")
	grad.Color = ColorSequence.new(rarityColor:Lerp(Color3.fromRGB(18, 14, 32), 0.62), Color3.fromRGB(16, 12, 28))
	grad.Rotation = 90
	grad.Parent = card
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 18)
	corner.Parent = card
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 3
	stroke.Color = rarityColor
	stroke.Parent = card
	local list = Instance.new("UIListLayout")
	list.Padding = UDim.new(0, 6)
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.HorizontalAlignment = Enum.HorizontalAlignment.Center
	list.Parent = card
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 16), UDim.new(0, 16)
	pad.PaddingTop, pad.PaddingBottom = UDim.new(0, 12), UDim.new(0, 12)
	pad.Parent = card
	-- bandeau de rareté
	local rarity = Catalog.Rarities[species.rarity]
	local band = Instance.new("TextLabel")
	band.LayoutOrder = 1
	band.Size = UDim2.new(0.8, 0, 0, 26)
	band.BackgroundColor3 = rarityColor
	band.Font = Enum.Font.FredokaOne
	band.TextScaled = true
	band.TextColor3 = Color3.fromRGB(20, 14, 30)
	-- string.upper ne gère pas les lettres accentuées (UTF-8) : « LéGENDAIRE » -> corrigé
	local up = string.upper(if rarity then rarity.name else species.rarity)
	up = string.gsub(string.gsub(string.gsub(up, "é", "É"), "è", "È"), "ê", "Ê")
	band.Text = `✦ {up} ✦`
	local bc = Instance.new("UICorner")
	bc.CornerRadius = UDim.new(1, 0)
	bc.Parent = band
	band.Parent = card
	local name = Instance.new("TextLabel")
	name.LayoutOrder = 2
	name.Size = UDim2.new(1, 0, 0, 46)
	name.BackgroundTransparency = 1
	name.Font = Enum.Font.FredokaOne
	name.TextScaled = true
	name.TextColor3 = Color3.new(1, 1, 1)
	name.Text = species.name
	local ns = Instance.new("UIStroke")
	ns.Thickness = 3
	ns.Color = rarityColor:Lerp(Color3.new(0, 0, 0), 0.4)
	ns.Parent = name
	name.Parent = card
	-- puces : taille et mutation
	local chips = Instance.new("Frame")
	chips.LayoutOrder = 3
	chips.BackgroundTransparency = 1
	chips.Size = UDim2.new(1, 0, 0, 28)
	local cl = Instance.new("UIListLayout")
	cl.FillDirection = Enum.FillDirection.Horizontal
	cl.HorizontalAlignment = Enum.HorizontalAlignment.Center
	cl.Padding = UDim.new(0, 8)
	cl.Parent = chips
	chips.Parent = card
	local size = Catalog.Sizes[r.size]
	local mut = Catalog.Mutations[r.mutation]
	chip(chips, "egg", if size then size.name else r.size, Color3.fromRGB(150, 200, 255))
	local mutColor = MUTATION_COLORS[r.mutation] or Color3.fromRGB(190, 190, 210)
	chip(chips, "sparkle", if mut then mut.name else r.mutation, mutColor)
	statLine(card, 5, "strength", "Puissance", tostring(r.power))
	statLine(card, 6, "orb", "Pièces par orbe (de base)", Economy.format(r.orbValue))
	statLine(card, 7, "speed", "Vitesse de vol", tostring(species.baseStats.speed))
	statLine(card, 8, "dragon", "Élément", tostring(species.element))
	card.Parent = gui
	tween(card, 0.5, { Position = UDim2.new(0.97, 0, 0.5, 0) }, Enum.EasingStyle.Back)
	return card
end

-- ---------- construction de la scène ----------
local function octagonRing(
	parent: Instance,
	center: Vector3,
	radius: number,
	thick: number,
	color: Color3,
	neon: boolean
): { BasePart }
	local out = {}
	local side = 2 * radius * math.tan(math.pi / 8)
	for i = 0, 7 do
		local a = i * math.pi / 4
		local cf = CFrame.new(center) * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, -radius)
		table.insert(
			out,
			part(parent, {
				Name = "Bord",
				Size = Vector3.new(side + 0.05, thick, 0.45),
				CFrame = cf,
				Color = color,
				Material = if neon then Enum.Material.Neon else Enum.Material.Slate,
			})
		)
	end
	return out
end

local function buildPedestal(scene: Model, color: Color3)
	-- éclairage propre à la scène (indépendant de l'heure du monde) : clé chaude de face + contre-jour de rareté
	local key = part(scene, {
		Name = "Cle",
		Size = Vector3.new(0.2, 0.2, 0.2),
		Transparency = 1,
		CFrame = CFrame.new(ORIGIN + Vector3.new(-6, 12, -12)),
	})
	local kl = Instance.new("PointLight")
	kl.Color = Color3.fromRGB(255, 240, 220)
	kl.Brightness = 3
	kl.Range = 34
	kl.Shadows = false
	kl.Parent = key
	local rim = part(scene, {
		Name = "Contre",
		Size = Vector3.new(0.2, 0.2, 0.2),
		Transparency = 1,
		CFrame = CFrame.new(ORIGIN + Vector3.new(4, 8, 10)),
	})
	local rl = Instance.new("PointLight")
	rl.Color = color
	rl.Brightness = 2.5
	rl.Range = 26
	rl.Parent = rim
	part(scene, {
		Name = "Socle",
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(1.6, 15, 15),
		CFrame = CFrame.new(ORIGIN + Vector3.new(0, -0.8, 0)) * CFrame.Angles(0, 0, math.rad(90)),
		Color = Color3.fromRGB(20, 18, 30),
		Material = Enum.Material.Slate,
	})
	part(scene, {
		Name = "SocleBas",
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(1.0, 17.5, 17.5),
		CFrame = CFrame.new(ORIGIN + Vector3.new(0, -1.9, 0)) * CFrame.Angles(0, 0, math.rad(90)),
		Color = Color3.fromRGB(12, 10, 20),
		Material = Enum.Material.Slate,
	})
	for _, b in
		octagonRing(scene, ORIGIN + Vector3.new(0, -1.45, 0), 8.05, 0.25, color:Lerp(Color3.new(0, 0, 0), 0.55), false)
	do
		b.Material = Enum.Material.Marble
	end
	-- plateau de marbre gravé et cercle de runes intérieur
	part(scene, {
		Name = "Plateau",
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(0.2, 11.5, 11.5),
		CFrame = CFrame.new(ORIGIN + Vector3.new(0, 0.02, 0)) * CFrame.Angles(0, 0, math.rad(90)),
		Color = Color3.fromRGB(58, 52, 78),
		Material = Enum.Material.Marble,
	})
	for _, b in octagonRing(scene, ORIGIN + Vector3.new(0, 0.08, 0), 4.6, 0.04, color, true) do
		b.Size = Vector3.new(b.Size.X, b.Size.Y, 0.12)
		b.Transparency = 0.45
	end
	-- brume basse autour du socle et poussière lumineuse en suspension
	local mist = emitter(scene:FindFirstChild("Socle") :: BasePart, Color3.fromRGB(120, 110, 160), {
		Shape = Enum.ParticleEmitterShape.Cylinder,
		Speed = NumberRange.new(0.3, 0.8),
		Lifetime = NumberRange.new(3, 5),
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 2), NumberSequenceKeypoint.new(1, 5) }),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.4, 0.82),
			NumberSequenceKeypoint.new(1, 1),
		}),
		LightEmission = 0.15,
		Rate = 6,
		Enabled = true,
	})
	mist.Color = ColorSequence.new(Color3.fromRGB(120, 110, 160))
	emitter(scene:FindFirstChild("Socle") :: BasePart, color, {
		Shape = Enum.ParticleEmitterShape.Box,
		Speed = NumberRange.new(0.2, 0.6),
		Lifetime = NumberRange.new(3, 4),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.5, 0.12),
			NumberSequenceKeypoint.new(1, 0),
		}),
		Acceleration = Vector3.new(0, 0.6, 0),
		Rate = 10,
		Enabled = true,
	})
	-- fond sombre : enceinte de murs (les faces internes d'une sphère ne sont pas rendues par Roblox)
	local dark = Color3.fromRGB(10, 8, 18)
	for i = 0, 7 do
		part(scene, {
			Name = "Fond",
			Size = Vector3.new(44, 80, 2),
			CFrame = CFrame.new(ORIGIN) * CFrame.Angles(0, i * math.pi / 4, 0) * CFrame.new(0, 10, -52),
			Color = dark,
			Material = Enum.Material.SmoothPlastic,
		})
	end
	part(scene, {
		Name = "Fond",
		Size = Vector3.new(120, 2, 120),
		CFrame = CFrame.new(ORIGIN + Vector3.new(0, -3.4, 0)),
		Color = dark,
	})
	part(scene, {
		Name = "Fond",
		Size = Vector3.new(120, 2, 120),
		CFrame = CFrame.new(ORIGIN + Vector3.new(0, 48, 0)),
		Color = dark,
	})
end

local function buildEgg(scene: Model, color: Color3, family: string): BasePart
	-- CQ V5 : œuf de la famille de l'élément du dragon (Assets.Oeufs.<Famille>), hauteur fixe de présentation
	local assets = game.ReplicatedStorage:FindFirstChild("Assets")
	local folder = assets and assets:FindFirstChild("Oeufs")
	local src = folder and folder:FindFirstChild(family)
	local custom = src and src:FindFirstChildWhichIsA("MeshPart", true)
	local egg: BasePart
	if custom then
		egg = (custom :: MeshPart):Clone()
		egg.Size = egg.Size * (4.2 / egg.Size.Y)
		egg.Name = "Oeuf"
		egg.Anchored = true
		egg.CanCollide = false
		egg.Parent = scene
	else
		egg = part(scene, {
			Name = "Oeuf",
			Shape = Enum.PartType.Ball,
			Size = Vector3.new(3.2, 3.2, 3.2),
			Color = color,
			Material = Enum.Material.SmoothPlastic,
		})
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Scale = Vector3.new(1, 1.3, 1)
		mesh.Parent = egg
	end
	egg.CFrame = CFrame.new(ORIGIN + Vector3.new(0, -3, 0))
	return egg
end

-- fissure : ligne brisée de segments Neon collés à la surface de l'ellipsoïde de l'œuf
local function crack(scene: Model, egg: BasePart, color: Color3, rnd: Random): { BasePart }
	local segs = {}
	local a = rnd:NextNumber(0, 2 * math.pi)
	local y = rnd:NextNumber(-0.6, 0.6)
	local function surf(ang: number, yy: number): Vector3
		local r = math.sqrt(math.max(0.05, 1 - yy * yy))
		return Vector3.new(math.cos(ang) * r * 1.62, yy * 2.1, math.sin(ang) * r * 1.62)
	end
	local prev = surf(a, y)
	for _ = 1, 4 do
		a += rnd:NextNumber(-0.45, 0.45)
		y = math.clamp(y + rnd:NextNumber(-0.35, 0.35), -0.92, 0.92)
		local nxt = surf(a, y)
		local len = (nxt - prev).Magnitude
		local mid = (prev + nxt) / 2
		local seg = part(scene, {
			Name = "Fissure",
			Size = Vector3.new(0.09, 0.09, len),
			CFrame = egg.CFrame * CFrame.lookAt(mid * 1.02, nxt * 1.02),
			Color = color,
			Material = Enum.Material.Neon,
			Transparency = 1,
		})
		table.insert(segs, seg)
		prev = nxt
	end
	return segs
end

-- onde de choc naturelle : anneau de poussière lumineuse émis à l'horizontale (plus de disque Neon)
local function shockwave(scene: Model, color: Color3, speed: number, amount: number)
	local socle = scene:FindFirstChild("Socle") :: BasePart
	local at = Instance.new("Attachment")
	at.Parent = socle
	at.WorldPosition = ORIGIN + Vector3.new(0, 0.3, 0)
	local e = emitter(at, color, {
		Speed = NumberRange.new(16 * speed, 22 * speed),
		Drag = 4,
		Lifetime = NumberRange.new(0.5, 0.9),
		SpreadAngle = Vector2.new(4, 4),
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.2), NumberSequenceKeypoint.new(1, 0) }),
		Transparency = NumberSequence.new(0.35, 1),
		LightEmission = 0.6,
	})
	local n = math.max(12, math.floor(36 * amount))
	for k = 1, n do
		at.WorldCFrame = CFrame.new(at.WorldPosition)
			* CFrame.Angles(0, k / n * 2 * math.pi, 0)
			* CFrame.Angles(math.rad(-90), 0, 0)
		e:Emit(2)
	end
end

-- éclats de coquille : coins (WedgePart) à la couleur de la famille, trajectoire balistique, rebond sur le socle
local function shellShards(scene: Model, center: Vector3, color: Color3, count: number, speed: number, rnd: Random)
	local shards = {}
	for i = 1, count do
		local a = i / count * 2 * math.pi + rnd:NextNumber(-0.2, 0.2)
		local w = Instance.new("WedgePart")
		w.Name = "Coquille"
		w.Anchored = true
		w.CanCollide, w.CanQuery, w.CanTouch, w.CastShadow = false, false, false, true
		w.Size = Vector3.new(rnd:NextNumber(0.12, 0.2), rnd:NextNumber(0.6, 1.3), rnd:NextNumber(0.5, 1.1))
		w.Color = color:Lerp(Color3.new(1, 1, 1), rnd:NextNumber(0, 0.15))
		w.Material = Enum.Material.SmoothPlastic
		local start = center + Vector3.new(math.cos(a) * 1.2, rnd:NextNumber(-1, 1.6), math.sin(a) * 1.2)
		w.CFrame = CFrame.new(start) * CFrame.Angles(rnd:NextNumber(0, 6), rnd:NextNumber(0, 6), 0)
		w.Parent = scene
		table.insert(shards, {
			part = w,
			pos = start,
			vel = Vector3.new(math.cos(a), 0, math.sin(a)) * rnd:NextNumber(5, 10)
				+ Vector3.new(0, rnd:NextNumber(6, 11), 0),
			spin = Vector3.new(rnd:NextNumber(-8, 8), rnd:NextNumber(-8, 8), rnd:NextNumber(-8, 8)),
			rot = w.CFrame.Rotation,
		})
	end
	task.spawn(function()
		local t0 = os.clock()
		local last = t0
		local floor = ORIGIN.Y + 0.1
		while os.clock() - t0 < 2.4 / speed do
			local now = os.clock()
			local dt = math.min(0.05, now - last) * speed
			last = now
			local fade = math.clamp((now - t0) * speed - 1.6, 0, 1)
			for _, sh in shards do
				sh.vel += Vector3.new(0, -30, 0) * dt
				sh.pos += sh.vel * dt
				if sh.pos.Y < floor and math.abs(sh.pos.X - ORIGIN.X) < 7.5 and math.abs(sh.pos.Z - ORIGIN.Z) < 7.5 then
					sh.pos = Vector3.new(sh.pos.X, floor, sh.pos.Z)
					sh.vel = Vector3.new(sh.vel.X * 0.5, -sh.vel.Y * 0.3, sh.vel.Z * 0.5)
					sh.spin *= 0.5
				end
				sh.rot = sh.rot * CFrame.Angles(sh.spin.X * dt, sh.spin.Y * dt, sh.spin.Z * dt)
				sh.part.CFrame = CFrame.new(sh.pos) * sh.rot
				sh.part.Transparency = fade
			end
			RunService.RenderStepped:Wait()
		end
		for _, sh in shards do
			sh.part:Destroy()
		end
	end)
end

-- effet élémentaire de l'éclosion, propre à la famille (mêmes intentions que l'œuf de nid)
local function elementBurst(at: Attachment, family: string, color: Color3, amount: number)
	local accel = ({
		Feu = Vector3.new(0, 10, 0),
		Glace = Vector3.new(0, -6, 0),
		Nature = Vector3.new(0, -4, 0),
		Electricite = Vector3.zero,
		Cristal = Vector3.new(0, -2, 0),
		Lumiere = Vector3.new(0, 6, 0),
		Tenebres = Vector3.new(0, 4, 0),
		Cosmique = Vector3.zero,
	} :: any)[family] or Vector3.zero
	local e = emitter(at, color, {
		Speed = NumberRange.new(6, 16),
		SpreadAngle = Vector2.new(180, 180),
		Drag = 2.5,
		Acceleration = accel,
		Lifetime = NumberRange.new(0.9, 1.8),
		Rotation = NumberRange.new(0, 360),
		RotSpeed = NumberRange.new(-120, 120),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.15, if family == "Electricite" then 0.25 else 0.45),
			NumberSequenceKeypoint.new(1, 0),
		}),
		LightEmission = if family == "Tenebres" or family == "Nature" then 0.3 else 0.9,
	})
	e:Emit(math.floor(70 * amount))
end

local function cameraShake(cam: Camera, base: CFrame, amount: number, duration: number)
	task.spawn(function()
		local t0 = os.clock()
		while os.clock() - t0 < duration and not skipRequested do
			local k = 1 - (os.clock() - t0) / duration
			cam.CFrame = base
				* CFrame.new(
					math.noise(os.clock() * 20, 1) * amount * k,
					math.noise(os.clock() * 20, 2) * amount * k,
					0
				)
			RunService.RenderStepped:Wait()
		end
	end)
end

-- ---------- séquence ----------
local function play(r: Reveal)
	local species = Catalog.Dragons[r.species]
	if not species then
		return
	end
	local prof = GraphicsProfile.get()
	local speed = prof.cutsceneSpeed
	local tier = tierOf(species.rarity)
	local rcol = Catalog.rarityColor(species.rarity)
	local elemCol = (ModelFactory.ElementColors :: any)[species.element] or rcol
	local family = EggFamilies.ofElement(species.element)
	local fcol = FAMILY_COLORS[family] or FAMILY_COLORS.Nature
	local rnd = Random.new()
	skipRequested = false

	local cam = Workspace.CurrentCamera
	local oldType, oldCF, oldFov = cam.CameraType, cam.CFrame, cam.FieldOfView
	local oldLight = {
		Ambient = Lighting.Ambient,
		OutdoorAmbient = Lighting.OutdoorAmbient,
		Brightness = Lighting.Brightness,
		ClockTime = Lighting.ClockTime,
		ExposureCompensation = Lighting.ExposureCompensation,
	}
	Lighting.Ambient = Color3.fromRGB(95, 88, 120)
	Lighting.OutdoorAmbient = Color3.fromRGB(110, 104, 140)
	Lighting.Brightness = 1.4
	Lighting.ClockTime = 14
	Lighting.ExposureCompensation = 0
	local cc = Instance.new("ColorCorrectionEffect")
	cc.Name = "EclosionTeinte"
	cc.Parent = Lighting
	local scene = Instance.new("Model")
	scene.Name = "ScèneÉclosion"
	scene.Parent = Workspace
	local gui, skip, flash = buildGui()
	hideHud()
	local skipConn = skip.Activated:Connect(function()
		skipRequested = true
	end)

	-- 1. socle et œuf
	buildPedestal(scene, rcol)
	local egg = buildEgg(scene, Color3.fromRGB(255, 244, 215):Lerp(rcol, 0.22), family)
	local eggHome = CFrame.new(ORIGIN + Vector3.new(0, 2.2, 0))
	local light: PointLight? = nil
	if prof.lights then
		local l = Instance.new("PointLight")
		l.Color = rcol
		l.Range = 18
		l.Brightness = 0.5
		l.Parent = egg
		light = l
	end
	-- 2. caméra
	cam.CameraType = Enum.CameraType.Scriptable
	cam.FieldOfView = 50
	cam.CFrame = CFrame.lookAt(ORIGIN + Vector3.new(0, 9, -30), ORIGIN + Vector3.new(0, 2, 0))
	tween(egg, 0.9 / speed, { CFrame = eggHome }, Enum.EasingStyle.Back)
	tween(
		cam,
		1.6 / speed,
		{ CFrame = CFrame.lookAt(ORIGIN + Vector3.new(0, 4.5, -14), ORIGIN + Vector3.new(0, 2.4, 0)) },
		Enum.EasingStyle.Sine
	)
	local ok = wait_(1.6, speed)

	-- 3. rotation et vacillement
	if ok then
		for i = 1, 3 do
			local a = if i % 2 == 0 then -12 else 12
			tween(egg, 0.22 / speed, { CFrame = eggHome * CFrame.Angles(0, math.rad(60 * i), math.rad(a)) })
			ok = wait_(0.26, speed)
			if not ok then
				break
			end
		end
		tween(egg, 0.2 / speed, { CFrame = eggHome })
	end

	-- 4. runes : glyphes lumineux sur des pierres autour du socle, allumage en cercle
	local runes: { BasePart } = {}
	if ok then
		for i = 1, 8 do
			local a = (i - 1) * math.pi / 4
			local pos = ORIGIN + Vector3.new(math.cos(a) * 6.2, 0.6, math.sin(a) * 6.2)
			local stone = part(scene, {
				Name = "Rune",
				Size = Vector3.new(1.3, 1.9, 0.5),
				CFrame = CFrame.lookAt(pos, ORIGIN + Vector3.new(0, 0.6, 0)),
				Color = Color3.fromRGB(28, 24, 40),
				Material = Enum.Material.Slate,
			})
			-- incrustation lumineuse (losange + barre) sur les deux faces, éteinte au départ
			for _, zf in { -0.26, 0.26 } do
				part(stone, {
					Name = "Glyphe",
					Size = Vector3.new(0.5, 0.5, 0.05),
					CFrame = stone.CFrame * CFrame.new(0, 0.25, zf) * CFrame.Angles(0, 0, math.rad(45)),
					Color = fcol.glow,
					Material = Enum.Material.Neon,
					Transparency = 1,
				})
				part(stone, {
					Name = "Glyphe",
					Size = Vector3.new(0.12, 1.3, 0.05),
					CFrame = stone.CFrame * CFrame.new(0, -0.1, zf),
					Color = fcol.glow,
					Material = Enum.Material.Neon,
					Transparency = 1,
				})
			end
			table.insert(runes, stone)
		end
		for _, stone in runes do
			for _, g in stone:GetChildren() do
				if g.Name == "Glyphe" then
					tween(g, 0.25 / speed, { Transparency = 0 })
				end
			end
			ok = wait_(0.12, speed)
			if not ok then
				break
			end
		end
	end

	-- 5. charge d'énergie : particules aspirées vers l'œuf, liens runes → œuf, lumière qui monte
	local attract = emitter(egg, fcol.glow, {
		Shape = Enum.ParticleEmitterShape.Sphere,
		ShapeInOut = Enum.ParticleEmitterShapeInOut.Inward,
		ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
		Speed = NumberRange.new(6, 9),
		Lifetime = NumberRange.new(0.5, 0.8),
		Size = NumberSequence.new(0.35, 0),
		Rate = 60 * prof.particles * tier,
	})
	if ok then
		attract.Enabled = true
		sfx(gui, "charge", 0.55)
		if prof.beams and tier >= 2 then
			local a1 = Instance.new("Attachment")
			a1.Parent = egg
			for _, stone in runes do
				local a0 = Instance.new("Attachment")
				a0.Position = Vector3.new(0, 0.6, 0)
				a0.Parent = stone
				local b = Instance.new("Beam")
				b.Attachment0, b.Attachment1 = a0, a1
				b.Color = ColorSequence.new(fcol.glow)
				b.LightEmission = 1
				b.Width0, b.Width1 = 0.18, 0.05
				b.FaceCamera = true
				b.CurveSize0, b.CurveSize1 = rnd:NextNumber(-3, 3), rnd:NextNumber(2, 5)
				b.Transparency = NumberSequence.new(0.45, 0.85)
				b.TextureSpeed = 2
				b.Parent = stone
			end
		end
		if light then
			tween(light, 1.4 / speed, { Brightness = 4 })
		end
		tween(egg, 1.4 / speed, { CFrame = eggHome * CFrame.new(0, 0.6, 0) }, Enum.EasingStyle.Sine)
		ok = wait_(if tier >= 3 then 1.8 else 1.3, speed)
	end

	-- 6. fissures lumineuses (progressives)
	if ok then
		local cracks = {}
		for _ = 1, math.floor(prof.cracks * (0.6 + 0.2 * tier)) // 4 do
			for _, s in crack(scene, egg, fcol.glow, rnd) do
				table.insert(cracks, s)
			end
		end
		for i, s in cracks do
			s.Transparency = 0
			if i % 3 == 0 then
				if i % 6 == 0 then
					sfx(gui, "fissure", 0.5, rnd:NextNumber(0.85, 1.2))
				end
				egg.CFrame = eggHome * CFrame.new(0, 0.6, 0) * CFrame.Angles(0, 0, math.rad(rnd:NextNumber(-6, 6)))
				ok = wait_(0.05, speed)
				if not ok then
					break
				end
			end
		end
		if tier >= 3 then
			cameraShake(cam, cam.CFrame, 0.25, 0.8 / speed)
		end
		ok = ok and wait_(0.35, speed)
	end

	-- 7. ouverture de la coquille + 8. explosion
	attract.Enabled = false
	if ok then
		flash.BackgroundColor3 = Color3.new(1, 1, 1):Lerp(rcol, 0.15)
		flash.BackgroundTransparency = if tier >= 3 then 0.2 else 0.45
		tween(flash, 0.3 / speed, { BackgroundTransparency = 1 })
		local center = egg.Position
		sfx(gui, "eclat", 0.7)
		shellShards(scene, center, fcol.shell, math.floor(10 + 6 * prof.particles), speed, rnd)
		for _, d in scene:GetChildren() do
			if d.Name == "Fissure" then
				d:Destroy()
			end
		end
		egg.Transparency = 1
		local at = Instance.new("Attachment")
		at.Parent = scene:FindFirstChild("Socle")
		at.WorldPosition = center
		-- lueur douce (quelques grosses particules rondes qui s'éteignent : plus de rayons géométriques)
		local glow = emitter(at, fcol.glow, {
			Speed = NumberRange.new(0, 1),
			Lifetime = NumberRange.new(0.35, 0.6),
			Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 3), NumberSequenceKeypoint.new(1, 9) }),
			Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(1, 1) }),
			LightEmission = 0.8,
		})
		glow:Emit(if tier >= 3 then 4 else 2)
		-- étincelles et effet élémentaire de la famille
		local burst = emitter(at, rcol, {
			Speed = NumberRange.new(10, 22),
			SpreadAngle = Vector2.new(180, 180),
			Lifetime = NumberRange.new(0.5, 1.1),
			Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 0) }),
			Drag = 3,
			Acceleration = Vector3.new(0, -8, 0),
		})
		burst:Emit(math.floor(60 * prof.particles * (0.6 + 0.4 * tier)))
		elementBurst(at, family, fcol.glow, prof.particles * (0.6 + 0.3 * tier))
		shockwave(scene, fcol.glow, speed, prof.particles)
		if tier >= 4 then
			task.delay(0.25 / speed, shockwave, scene, rcol, speed, prof.particles)
			cc.TintColor = Color3.fromRGB(235, 228, 255)
		end
		if light then
			light.Brightness = 6
			light.Color = fcol.glow
			tween(light, 1.2 / speed, { Brightness = 0.8 })
		end
		ok = wait_(0.35, speed)
	end

	-- 9. le dragon apparaît (petit → taille réelle)
	local dragon = ModelFactory.dragon(species :: any, r.mutation)
	dragon.Parent = scene
	local full = dragon:GetScale()
	local box, ext = dragon:GetBoundingBox()
	local fit = math.clamp(9 / math.max(ext.X, ext.Y, ext.Z), 0.2, 3)
	-- pieds posés sur le socle quelle que soit l'origine du modèle (au sol pour les modèles Blender)
	local lift = (dragon:GetPivot().Position.Y - (box.Position.Y - ext.Y / 2)) * fit
	dragon:PivotTo(CFrame.new(ORIGIN + Vector3.new(0, 0.2 + lift, 0)))
	-- CQ V5 : la tête doit faire face à la caméra (côté -Z) ; vérification sur l'os ou la pièce « Tete »
	local headObj = dragon:FindFirstChild("Tete", true)
	local headPos = if headObj and headObj:IsA("Bone")
		then headObj.WorldPosition
		elseif headObj and headObj:IsA("BasePart") then headObj.Position
		else nil
	if headPos and headPos.Z > ORIGIN.Z then
		dragon:PivotTo(dragon:GetPivot() * CFrame.Angles(0, math.pi, 0))
	end
	local scaleVal = Instance.new("NumberValue")
	scaleVal.Value = full * fit * 0.1
	dragon:ScaleTo(scaleVal.Value)
	scaleVal.Changed:Connect(function(v)
		if dragon.Parent then
			dragon:ScaleTo(math.max(0.01, v))
		end
	end)
	tween(scaleVal, if ok then 0.6 / speed else 0.01, { Value = full * fit }, Enum.EasingStyle.Back)
	if ok then
		sfx(gui, "revelation", 0.6)
	end
	emitter(scene:FindFirstChild("Socle") :: BasePart, elemCol, {
		Speed = NumberRange.new(1, 3),
		Lifetime = NumberRange.new(1.2, 2),
		Size = NumberSequence.new(0.3, 0),
		SpreadAngle = Vector2.new(60, 60),
		Rate = 25 * prof.particles * tier,
		Enabled = true,
	})

	-- 10. présentation : rotation lente sur le socle, caméra qui recule et orbite
	if ok then
		local t0 = os.clock()
		local pivot = dragon:GetPivot()
		local dur = (if tier >= 3 then 3.2 else 2.4) / speed
		while os.clock() - t0 < dur and not skipRequested do
			local k = (os.clock() - t0) / dur
			dragon:PivotTo(pivot * CFrame.Angles(0, math.rad(40 * math.sin(k * math.pi)), 0))
			local a = math.rad(-90 + 50 * k)
			cam.CFrame = CFrame.lookAt(
				ORIGIN + Vector3.new(math.cos(a) * 17, 5 + 2 * k, math.sin(a) * 17),
				ORIGIN + Vector3.new(0, 3, 0)
			)
			RunService.RenderStepped:Wait()
		end
	end
	cam.CFrame = CFrame.lookAt(ORIGIN + Vector3.new(-5, 7, -20), ORIGIN + Vector3.new(0, 1.2, 0))

	-- 11. fiche
	skipRequested = false
	skip.Text = "Continuer ▶"
	showCard(gui, r, species, rcol)
	local t0 = os.clock()
	while not skipRequested and os.clock() - t0 < 12 do
		RunService.Heartbeat:Wait()
	end

	skipConn:Disconnect()
	gui:Destroy()
	scene:Destroy()
	cc:Destroy()
	cam.CameraType = oldType
	cam.CFrame = oldCF
	cam.FieldOfView = oldFov
	for k, v in oldLight do
		(Lighting :: any)[k] = v
	end
	restoreHud()
end

function HatchReveal.enqueue(r: Reveal)
	table.insert(queue, r)
	if playing then
		return
	end
	playing = true
	task.spawn(function()
		while #queue > 0 do
			local nxt = table.remove(queue, 1) :: Reveal
			local okRun, err = pcall(function()
				play(nxt)
			end)
			if not okRun then
				warn("[Éclosion] cinématique interrompue :", err)
				local cam = Workspace.CurrentCamera
				cam.CameraType = Enum.CameraType.Custom
				restoreHud()
			end
		end
		playing = false
	end)
end

function HatchReveal.start()
	Net.event("HatchReveal").OnClientEvent:Connect(function(r: any)
		if typeof(r) == "table" and typeof(r.species) == "string" then
			HatchReveal.enqueue(r :: Reveal)
		end
	end)
end

return HatchReveal
