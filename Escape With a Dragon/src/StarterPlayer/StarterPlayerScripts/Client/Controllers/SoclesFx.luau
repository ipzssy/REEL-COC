--!strict
-- SOCLES DE ROLL EN 3D (2026-12-18 nuit, corrections groupées du propriétaire). Visuel et confort seulement : le serveur
-- (RollService) tire, encaisse et donne les lézards. Ce contrôleur :
--   - construit dans chaque base les AUTELS draconiques achetés (attribut de base « SoclesRoll », 1 à 5), à la place
--     réservée dès le départ pour les cinq (Layout.rollLocal) : pierre sculptée, griffes, tête de dragon, cristaux et
--     runes de la couleur de la dernière rareté obtenue ;
--   - joue la révélation dans le monde (le joueur reste libre de tourner autour) : socles qui s'illuminent, silhouettes,
--     vrais modèles animés, couleur de rareté, informations au-dessus de chaque lézard ; « Passer » la raccourcit ;
--   - affiche, près des socles, le panneau de lancement : socles actifs sur 5, chance, prix total, probabilités réelles
--     par rareté, résultats. Bouton LANCER (clic, toucher) et invite (E / bouton X).
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = game.ReplicatedStorage.Shared
local GameConfig = require(Shared.Config.GameConfig)
local Layout = require(Shared.Config.Layout)
local Catalog = require(Shared.Catalog)
local RollSocles = require(Shared.Logic.RollSocles)
local ModelFactory = require(Shared.Util.ModelFactory)
local Net = require(Shared.Net)
local State = require(script.Parent.State)
local CreatureAnim = require(script.Parent.CreatureAnim)
local GraphicsProfile = require(script.Parent.GraphicsProfile)
local Donnees = require(script.Parent.Parent.UI.Donnees)

local SoclesFx = {}
local lp = Players.LocalPlayer
local CFG = GameConfig.Roll :: any
local FONT = Enum.Font.FredokaOne
local PIERRE = Color3.fromRGB(122, 114, 104)
local PIERRE_SOMBRE = Color3.fromRGB(78, 72, 68)
local OS_IVOIRE = Color3.fromRGB(232, 222, 196)
local NEUTRE = Color3.fromRGB(120, 200, 255)
local SONS = { -- sons ORIGINAUX déjà téléversés (révélation des éclosions)
	charge = "rbxassetid://123037261274957",
	eclat = "rbxassetid://97446277468249",
	revelation = "rbxassetid://124694982710558",
}

type Autel = { modele: Model, runes: { BasePart }, cristaux: { BasePart }, lumiere: PointLight, dessus: CFrame }
local autels: { [number]: { [number]: Autel } } = {} -- [base][socle]
local dossier = Instance.new("Folder")
dossier.Name = "SoclesRoll"
local resultats: { [number]: { modele: Model, info: BillboardGui } } = {}
local passer = false
local animEnCours = false
local odds: { [string]: number } = {}

local function son(id: string, volume: number)
	local s = Instance.new("Sound")
	s.SoundId = id
	s.Volume = volume
	s.SoundGroup = SoundService:FindFirstChild("Effets") :: SoundGroup?
	s.Parent = SoundService
	s:Play()
	s.Ended:Once(function()
		s:Destroy()
	end)
end

local function part(
	m: Instance,
	nom: string,
	taille: Vector3,
	cf: CFrame,
	c: Color3,
	mat: Enum.Material,
	forme: Enum.PartType?
)
	local p = Instance.new("Part")
	p.Name = nom
	p.Anchored = true
	p.Size = taille
	p.CFrame = cf
	p.Color = c
	p.Material = mat
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if forme then
		p.Shape = forme
	end
	p.Parent = m
	return p
end

local function cylindre(m: Instance, nom: string, r: number, h: number, cf: CFrame, c: Color3, mat: Enum.Material)
	return part(
		m,
		nom,
		Vector3.new(h, 2 * r, 2 * r),
		cf * CFrame.Angles(0, 0, math.pi / 2),
		c,
		mat,
		Enum.PartType.Cylinder
	)
end

-- repère d'un socle : origine au sol, -Z tourné vers la cour (le joueur)
local function repere(base: number, i: number): CFrame
	local o = Layout.Bases[base]
	local p = Layout.rollLocal(i)
	local centre = Vector3.new(0, 0, p.Z)
	return o * CFrame.lookAt(Vector3.new(p.X, 0, p.Z), centre)
end

-- Autel draconique (pièces Roblox, modèle original)
local function construireAutel(base: number, i: number): Autel
	local m = Instance.new("Model")
	m.Name = "Socle" .. i
	local o = repere(base, i)
	cylindre(m, "Base", 2.7, 0.7, o * CFrame.new(0, 0.35, 0), PIERRE_SOMBRE, Enum.Material.Slate)
	cylindre(m, "Fut", 2.15, 0.9, o * CFrame.new(0, 1.1, 0), PIERRE, Enum.Material.Slate)
	cylindre(m, "Plateau", 2.45, 0.35, o * CFrame.new(0, 1.72, 0), PIERRE_SOMBRE, Enum.Material.Slate)
	local runes: { BasePart } = {}
	local anneau = cylindre(m, "AnneauRunes", 2.5, 0.08, o * CFrame.new(0, 1.62, 0), NEUTRE, Enum.Material.Neon)
	anneau.CanCollide = false
	table.insert(runes, anneau)
	for k = 0, 7 do -- runes gravées sur le fût
		local a = k * math.pi / 4
		local r = part(
			m,
			"Rune",
			Vector3.new(0.22, 0.5, 0.06),
			o * CFrame.Angles(0, a, 0) * CFrame.new(0, 1.1, -2.17) * CFrame.Angles(0, 0, (k % 2) * 0.6),
			NEUTRE,
			Enum.Material.Neon
		)
		r.CanCollide = false
		table.insert(runes, r)
	end
	-- quatre griffes de dragon agrippées au plateau
	for k = 0, 3 do
		local a = math.pi / 4 + k * math.pi / 2
		local g = o * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, -2.55)
		local doigt = Instance.new("WedgePart")
		doigt.Name = "Griffe"
		doigt.Anchored = true
		doigt.Size = Vector3.new(0.5, 1.3, 0.7)
		doigt.CFrame = g * CFrame.new(0, 1.25, 0) * CFrame.Angles(math.rad(-12), 0, 0)
		doigt.Color = PIERRE_SOMBRE
		doigt.Material = Enum.Material.Slate
		doigt.Parent = m
		local ongle = part(
			m,
			"Ongle",
			Vector3.new(0.22, 0.6, 0.22),
			g * CFrame.new(0, 2.05, 0.3) * CFrame.Angles(math.rad(35), 0, 0),
			OS_IVOIRE,
			Enum.Material.Marble
		)
		ongle.CanCollide = false
	end
	-- tête de dragon sculptée à l'arrière (côté clôture), yeux lumineux
	local t = o * CFrame.new(0, 1.9, 2.3)
	part(m, "Crane", Vector3.new(1.2, 1, 1.3), t, PIERRE, Enum.Material.Slate)
	part(
		m,
		"Machoire",
		Vector3.new(0.9, 0.45, 1.2),
		t * CFrame.new(0, -0.45, -0.75),
		PIERRE_SOMBRE,
		Enum.Material.Slate
	)
	for sx = -1, 1, 2 do
		local oeil = part(
			m,
			"Oeil",
			Vector3.new(0.18, 0.18, 0.1),
			t * CFrame.new(0.32 * sx, 0.15, -0.66),
			NEUTRE,
			Enum.Material.Neon
		)
		oeil.CanCollide = false
		table.insert(runes, oeil)
		local corne = part(
			m,
			"Corne",
			Vector3.new(0.2, 1, 0.2),
			t * CFrame.new(0.42 * sx, 0.75, 0.25) * CFrame.Angles(math.rad(-35), 0, math.rad(-18 * sx)),
			OS_IVOIRE,
			Enum.Material.Marble
		)
		corne.CanCollide = false
	end
	-- cristaux colorés autour (couleur de la rareté obtenue)
	local cristaux: { BasePart } = {}
	for k, a in { -2.1, 2.1, 3.14 } do
		local c = part(
			m,
			"Cristal",
			Vector3.new(0.45, 1.3 + 0.25 * k, 0.45),
			o * CFrame.Angles(0, a, 0) * CFrame.new(0, 0.95 + 0.12 * k, -2.85) * CFrame.Angles(0.2, 0.6, 0.15),
			NEUTRE,
			Enum.Material.Neon
		)
		c.CanCollide = false
		table.insert(cristaux, c)
	end
	local lumiere = Instance.new("PointLight")
	lumiere.Color = NEUTRE
	lumiere.Range = 10
	lumiere.Brightness = 0.6
	lumiere.Parent = anneau
	m.Parent = dossier
	return { modele = m, runes = runes, cristaux = cristaux, lumiere = lumiere, dessus = o * CFrame.new(0, 1.9, 0) }
end

local function teinter(a: Autel, c: Color3)
	for _, r in a.runes do
		r.Color = c
	end
	for _, r in a.cristaux do
		r.Color = c
	end
	a.lumiere.Color = c
end

-- (re)construit les autels d'une base selon le nombre de socles achetés
local function majBase(base: number)
	local m = Workspace:FindFirstChild("Monde")
	local b = m and m:FindFirstChild("Base" .. base)
	local n = if b then math.clamp((b:GetAttribute("SoclesRoll") :: number?) or 1, 1, CFG.MaxRollSlots) else 1
	autels[base] = autels[base] or {}
	for i = 1, CFG.MaxRollSlots do
		local a = autels[base][i]
		if i <= n and not a then
			local nouveau = construireAutel(base, i)
			autels[base][i] = nouveau
			if i > 1 and b and b:GetAttribute("OwnerUserId") == lp.UserId then -- nouveau socle acheté : apparition
				for _, p in nouveau.modele:GetDescendants() do
					if p:IsA("BasePart") then
						local fin = p.CFrame
						p.CFrame = fin * CFrame.new(0, -2.5, 0)
						TweenService:Create(p, TweenInfo.new(0.8, Enum.EasingStyle.Back), { CFrame = fin }):Play()
					end
				end
				son(SONS.eclat, 0.5)
			end
		elseif i > n and a then
			a.modele:Destroy()
			autels[base][i] = nil
		end
	end
end

-- ===== lézards sur les socles (joueur local) =====
local function retirerResultats()
	for _, r in resultats do
		r.modele:Destroy()
		local porteur = r.info.Parent -- le panneau vit sur sa pièce d'ancrage, à côté du modèle
		if porteur then
			porteur:Destroy()
		end
	end
	table.clear(resultats)
end

local function etiquette(parent: Instance, t: string, y: number, h: number, c: Color3)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Position = UDim2.fromScale(0, y)
	l.Size = UDim2.fromScale(1, h)
	l.Font = FONT
	l.TextScaled = true
	l.Text = t
	l.TextColor3 = c
	local s = Instance.new("UIStroke")
	s.Thickness = 2.5
	s.Parent = l
	l.Parent = parent
	return l
end

local function probaTexte(p: number?): string
	if not p or p <= 0 then
		return "?"
	end
	if p >= 0.01 then
		return Donnees.pct(p)
	end
	return "1 sur " .. Donnees.fmt(math.floor(1 / p + 0.5))
end

local function poserLezard(base: number, i: number, r: { [string]: any }): { modele: Model, info: BillboardGui }?
	local a = autels[base] and autels[base][i]
	local species = Catalog.Lizards[r.lizard]
	if not a or not species then
		return nil
	end
	local couleur = Catalog.rarityColor(species.rarity)
	local m = ModelFactory.lizard(species, couleur)
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = false
			d.CanQuery = false
		end
	end
	local taille = m:GetExtentsSize()
	local long = math.max(taille.X, taille.Z, 0.1)
	m:ScaleTo(m:GetScale() * math.clamp(3.2 / long, 0.5, 3))
	m:PivotTo(a.dessus * CFrame.Angles(0, math.pi, 0)) -- tourné vers la cour
	m.Parent = dossier
	-- pièce invisible au-dessus du socle qui porte le panneau (même méthode que SensationsFx.texte3D, rendue partout)
	local ancre = Instance.new("Part")
	ancre.Name = "AncreInfo"
	ancre.Anchored, ancre.CanCollide, ancre.CanQuery, ancre.CanTouch = true, false, false, false
	ancre.Transparency = 1
	ancre.Size = Vector3.new(0.2, 0.2, 0.2)
	ancre.CFrame = a.dessus * CFrame.new(0, 4.6, 0)
	ancre.Parent = dossier
	local bb = Instance.new("BillboardGui")
	bb.Name = "InfoLezard"
	bb.Size = UDim2.fromOffset(210, 118)
	bb.AlwaysOnTop = true
	bb.LightInfluence = 0
	bb.MaxDistance = 70
	bb.Adornee = ancre
	bb.Enabled = false
	local rang = Catalog.rarityRank(species.rarity)
	etiquette(bb, species.name, 0, 0.22, Color3.new(1, 1, 1))
	etiquette(bb, string.upper(Donnees.rarete(species.rarity)), 0.22, 0.2, couleur)
	etiquette(bb, "Chance : " .. probaTexte(odds[species.id]), 0.42, 0.16, Color3.fromRGB(255, 230, 150))
	etiquette(
		bb,
		"Valeur "
			.. Donnees.fmt(species.price)
			.. " · "
			.. species.capacity
			.. " orbe(s) · "
			.. species.moveSpeed
			.. " st/s",
		0.58,
		0.15,
		Color3.fromRGB(200, 235, 255)
	)
	etiquette(
		bb,
		if r.doublon
			then "Doublon : +"
				.. Donnees.fmt(RollSocles.remboursement(State.Current and State.Current.rebirths, CFG))
				.. " pièces"
			else "Mutation : aucune",
		0.74,
		0.15,
		if r.doublon then Color3.fromRGB(255, 200, 90) else Color3.fromRGB(190, 190, 190)
	)
	bb.Parent = ancre
	if rang >= 4 and not GraphicsProfile.sansEffets then -- lézards rares : gerbe de lumière (courte)
		local e = Instance.new("ParticleEmitter")
		e.Color = ColorSequence.new(couleur)
		e.LightEmission = 1
		e.Size = NumberSequence.new(0.5, 0)
		e.Lifetime = NumberRange.new(0.6, 1.2)
		e.Speed = NumberRange.new(4, 9)
		e.SpreadAngle = Vector2.new(35, 35)
		e.Rate = 0
		e.EmissionDirection = Enum.NormalId.Top
		e.Parent = a.runes[1]
		e:Emit(40 + 10 * rang)
		task.delay(2, function()
			e:Destroy()
		end)
	end
	return { modele = m, info = bb }
end

local function revelation(s: { [string]: any })
	local base = s.baseIndex
	if not base or not autels[base] then
		return
	end
	animEnCours = true
	passer = false
	retirerResultats()
	local ok, o = pcall(function()
		return Net.func("GetCatalogOdds"):InvokeServer("Lizards")
	end)
	if ok and type(o) == "table" then
		odds = o
	end
	local court = GraphicsProfile.sansEffets
	local function attendre(t: number)
		local fin = os.clock() + t
		while os.clock() < fin and not passer and not court do
			task.wait()
		end
	end
	-- 1. tous les socles actifs s'illuminent
	son(SONS.charge, 0.5)
	for i, a in autels[base] do
		if s.rollSlots[tostring(i)] then
			teinter(a, Color3.new(1, 1, 1))
			a.lumiere.Brightness = 3
		end
	end
	attendre(0.7)
	-- 2. silhouettes noires des lézards
	local poses = {}
	for i = 1, CFG.MaxRollSlots do
		local r = s.rollSlots[tostring(i)]
		if r then
			local x = poserLezard(base, i, r)
			if x then
				resultats[i] = x
				local h = Instance.new("Highlight")
				h.Name = "Silhouette"
				h.FillColor = Color3.new(0, 0, 0)
				h.FillTransparency = 0
				h.OutlineColor = Color3.new(1, 1, 1)
				h.OutlineTransparency = 0.2
				h.DepthMode = Enum.HighlightDepthMode.Occluded
				h.Parent = x.modele
				CreatureAnim.loop(x.modele, "Repos")
				table.insert(poses, { i = i, r = r, x = x, h = h })
			end
		end
	end
	attendre(0.9)
	-- 3. révélation des vrais modèles, socles à la couleur de la rareté, informations
	son(SONS.revelation, 0.6)
	for _, p in poses do
		local species = Catalog.Lizards[p.r.lizard]
		local couleur = Catalog.rarityColor(species.rarity)
		TweenService:Create(p.h, TweenInfo.new(if court or passer then 0 else 0.4), { FillTransparency = 1 }):Play()
		p.h.OutlineColor = couleur
		task.delay(if court or passer then 0 else 0.6, function()
			if p.h.Parent then
				p.h:Destroy()
			end
		end)
		local a = autels[base][p.i]
		if a then
			teinter(a, couleur)
			a.lumiere.Brightness = 1 + 0.25 * Catalog.rarityRank(species.rarity)
		end
		p.x.info.Enabled = true
		pcall(CreatureAnim.oneShot, p.x.modele, "Recolte")
	end
	animEnCours = false
end

-- animation idle légère (respiration, regard) en plus de la boucle d'animation
RunService.Heartbeat:Connect(function()
	local t = os.clock()
	for i, r in resultats do
		local base = State.Current and State.Current.baseIndex
		local a = base and autels[base] and autels[base][i]
		if a and r.modele.Parent then
			r.modele:PivotTo(
				a.dessus
					* CFrame.new(0, 0.05 * math.sin(t * 2 + i), 0)
					* CFrame.Angles(0, math.pi + 0.25 * math.sin(t * 0.6 + i), 0)
			)
		end
	end
end)

-- ===== panneau de lancement (près des socles) =====
local ui: { [string]: any } = {}

local function texte(
	p: Instance,
	t: string,
	pos: UDim2,
	taille: UDim2,
	c: Color3,
	max: number,
	ax: Enum.TextXAlignment?
)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Position, l.Size = pos, taille
	l.Font = FONT
	l.Text = t
	l.TextColor3 = c
	l.TextScaled = true
	l.TextXAlignment = ax or Enum.TextXAlignment.Left
	local k = Instance.new("UITextSizeConstraint")
	k.MaxTextSize = max
	k.Parent = l
	local s = Instance.new("UIStroke")
	s.Thickness = 2.5
	s.Parent = l
	l.Parent = p
	return l
end

local function bouton(p: Instance, nom: string, t: string, pos: UDim2, taille: UDim2, c: Color3): TextButton
	local b = Instance.new("TextButton")
	b.Name = nom
	b.Position, b.Size = pos, taille
	b.BackgroundColor3 = c
	b.Font = FONT
	b.Text = t
	b.TextScaled = true
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Parent = p
	local k = Instance.new("UICorner")
	k.CornerRadius = UDim.new(0, 12)
	k.Parent = b
	local s = Instance.new("UIStroke")
	s.Thickness = 3
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = b
	local s2 = Instance.new("UIStroke")
	s2.Thickness = 2
	s2.Parent = b
	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(170, 170, 170))
	g.Rotation = 90
	g.Parent = b
	return b
end

local function lancer()
	if animEnCours then
		passer = true
		return
	end
	Net.event("LancerRoll"):FireServer()
end

local function construireUi()
	local g = Instance.new("ScreenGui")
	g.Name = "SoclesRoll"
	g.ResetOnSpawn = false
	g.Enabled = false
	g.DisplayOrder = 4
	local f = Instance.new("Frame")
	f.Name = "Panneau"
	-- en bas à droite : la colonne de boutons (Monture, Réglages) et la barre de menus restent libres, même au téléphone
	f.AnchorPoint = Vector2.new(1, 1)
	f.Position = UDim2.new(1, -12, 1, -12)
	f.Size = UDim2.fromOffset(300, 330)
	f.BackgroundColor3 = Color3.fromRGB(40, 26, 18)
	f.BackgroundTransparency = 0.05
	f.Parent = g
	local k = Instance.new("UICorner")
	k.CornerRadius = UDim.new(0, 14)
	k.Parent = f
	local s = Instance.new("UIStroke")
	s.Thickness = 4
	s.Color = Color3.fromRGB(255, 61, 139)
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = f
	local echelle = Instance.new("UIScale")
	echelle.Parent = f
	ui.echelle = echelle
	texte(
		f,
		"ROLL DES LÉZARDS",
		UDim2.fromOffset(12, 8),
		UDim2.fromOffset(276, 26),
		Color3.fromRGB(255, 214, 120),
		26,
		Enum.TextXAlignment.Center
	)
	ui.socles = texte(f, "", UDim2.fromOffset(12, 40), UDim2.fromOffset(140, 24), Color3.new(1, 1, 1), 22)
	ui.chance = texte(
		f,
		"",
		UDim2.fromOffset(150, 40),
		UDim2.fromOffset(138, 24),
		Color3.fromRGB(200, 140, 255),
		22,
		Enum.TextXAlignment.Right
	)
	ui.probas = texte(f, "", UDim2.fromOffset(12, 70), UDim2.fromOffset(276, 150), Color3.fromRGB(230, 230, 230), 17)
	ui.probas.TextYAlignment = Enum.TextYAlignment.Top
	ui.probas.TextScaled = false
	ui.probas.TextSize = 16
	ui.probas.RichText = true
	ui.lancer =
		bouton(f, "Lancer", "LANCER", UDim2.fromOffset(12, 226), UDim2.fromOffset(276, 56), Color3.fromRGB(70, 220, 70))
	ui.lancer.Activated:Connect(lancer)
	ui.info = texte(
		f,
		"",
		UDim2.fromOffset(12, 288),
		UDim2.fromOffset(276, 34),
		Color3.fromRGB(255, 230, 150),
		16,
		Enum.TextXAlignment.Center
	)
	ui.info.TextWrapped = true
	ui.gui = g
	g.Parent = lp:WaitForChild("PlayerGui")
end

local NOMS_COURTS = {
	"Commun",
	"PeuCommun",
	"Rare",
	"Epique",
	"Legendaire",
	"Mythique",
	"Divin",
	"Cosmique",
	"Celeste",
	"Transcendant",
	"Secret",
	"Primordial",
}

local function majUi(s: { [string]: any })
	local n = RollSocles.socles((s.upgrades or {}).RollSlots, CFG)
	local niv = (s.upgrades or {}).RollLuck or 0
	local prix = RollSocles.prixLancement(n, s.rebirths, CFG)
	ui.socles.Text = "Socles : " .. n .. " / " .. CFG.MaxRollSlots
	ui.chance.Text = "Chance " .. RollSocles.texteChance(niv * CFG.LuckPerLevel)
	if animEnCours then
		ui.lancer.Text = "PASSER"
		ui.lancer.BackgroundColor3 = Color3.fromRGB(255, 180, 0)
	else
		ui.lancer.Text = "LANCER " .. n .. "× · " .. Donnees.fmt(prix)
		ui.lancer.BackgroundColor3 = if (s.money or 0) >= prix
			then Color3.fromRGB(70, 220, 70)
			else Color3.fromRGB(230, 60, 50)
	end
	-- probabilités réelles par rareté (actualisées avec la chance du joueur)
	local parR = RollSocles.parRarete(odds, function(id)
		local l = Catalog.Lizards[id]
		return l and l.rarity
	end)
	local lignes = {}
	for _, r in NOMS_COURTS do
		local p = parR[r]
		if p and p > 0 then
			local c = Catalog.rarityColor(r)
			table.insert(
				lignes,
				string.format('<font color="#%s">%s</font>  %s', c:ToHex(), Donnees.rarete(r), probaTexte(p))
			)
		end
		if #lignes >= 8 then
			break
		end
	end
	ui.probas.Text = "Probabilités par socle :\n" .. table.concat(lignes, "\n")
	local res = {}
	for i = 1, n do
		local r = s.rollSlots and s.rollSlots[tostring(i)]
		local l = r and Catalog.Lizards[r.lizard]
		if l then
			table.insert(res, Donnees.rarete(l.rarity))
		end
	end
	ui.info.Text = if #res > 0
		then "Derniers : " .. table.concat(res, ", ")
		else "Chaque socle tire son propre lézard."
end

local function pres(s: { [string]: any }): boolean
	local char = lp.Character
	local root = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root or not s.baseIndex or not Layout.Bases[s.baseIndex] then
		return false
	end
	local rel = Layout.Bases[s.baseIndex]:PointToObjectSpace(root.Position)
	local a, b = Layout.rollLocal(1), Layout.rollLocal(CFG.MaxRollSlots)
	return rel.X > a.X - 13 and rel.X < a.X + 6 and rel.Z < a.Z + 6 and rel.Z > b.Z - 6 and rel.Y < 15
end

function SoclesFx.start()
	dossier.Parent = Workspace
	construireUi()
	local monde = Workspace:WaitForChild("Monde")
	for b = 1, #Layout.Bases do
		task.spawn(function()
			local base = monde:WaitForChild("Base" .. b, 60)
			if base then
				majBase(b)
				base:GetAttributeChangedSignal("SoclesRoll"):Connect(function()
					majBase(b)
				end)
			end
		end)
	end
	-- invite au clavier / manette sur le premier socle
	task.spawn(function()
		while not (State.Current and State.Current.baseIndex and autels[State.Current.baseIndex]) do
			task.wait(0.5)
		end
		local base = (State.Current :: any).baseIndex
		local a = autels[base][1]
		local pi = Instance.new("ProximityPrompt")
		pi.Name = "LancerRoll"
		pi.ActionText = "Lancer le Roll"
		pi.ObjectText = "Socles de Roll"
		pi.KeyboardKeyCode = Enum.KeyCode.E
		pi.GamepadKeyCode = Enum.KeyCode.ButtonX
		pi.HoldDuration = 0.25
		pi.MaxActivationDistance = 12
		pi.RequiresLineOfSight = false
		pi.Parent = a.runes[1]
		pi.Triggered:Connect(lancer)
	end)
	lp:GetAttributeChangedSignal("RollLancement"):Connect(function()
		task.wait(0.15) -- laisse arriver la synchronisation des résultats
		if State.Current then
			task.spawn(revelation, State.Current)
		end
	end)
	task.spawn(function()
		while true do
			task.wait(0.2)
			local s = State.Current
			if s then
				local visible = pres(s)
				ui.gui.Enabled = visible
				if visible then
					if next(odds) == nil then
						local ok, o = pcall(function()
							return Net.func("GetCatalogOdds"):InvokeServer("Lizards")
						end)
						if ok and type(o) == "table" then
							odds = o
						end
					end
					majUi(s)
					local cam = Workspace.CurrentCamera
					ui.echelle.Scale = if cam then math.clamp(cam.ViewportSize.Y / 720, 0.6, 1.1) else 1
				end
			end
		end
	end)
	-- la chance change (achat) : probabilités à recharger
	State.Changed.Event:Connect(function(s)
		local niv = s and s.upgrades and s.upgrades.RollLuck
		if niv ~= ui.niveauChance then
			ui.niveauChance = niv
			table.clear(odds)
		end
	end)
end

return SoclesFx
