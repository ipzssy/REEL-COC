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
local Appareil = require(Shared.Util.Appareil)
local ModelFactory = require(Shared.Util.ModelFactory)
local Net = require(Shared.Net)
local State = require(script.Parent.State)
local CreatureAnim = require(script.Parent.CreatureAnim)
local GraphicsProfile = require(script.Parent.GraphicsProfile)
local Scene = require(script.Parent.Scene)
local Donnees = require(script.Parent.Parent.UI.Donnees)
local Hud = require(script.Parent.Parent.UI.Hud)
local Notifs = require(script.Parent.Parent.UI.Notifs)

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
type Resultat = { modele: Model, info: SurfaceGui, ancre: Part, prix: TextLabel?, invite: ProximityPrompt? }
local resultats: { [number]: Resultat } = {}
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
	-- 2026-12-19 : tourné vers un point de l'allée centrale un peu vers l'entrée (le joueur arrive de là)
	local centre = Vector3.new(0, 0, p.Z - 8)
	return o * CFrame.lookAt(Vector3.new(p.X, 0, p.Z), centre)
end

-- ===== V324 : LEVIER MÉDIÉVAL DRACONIQUE (un seul levier active tous les socles ; le Roll est gratuit) =====
-- Placé au bout de la rangée, côté allée, tourné vers le joueur. Bras de bois cerclé de fer, pommeau d'ambre lumineux,
-- montants de pierre coiffés de serres dorées, runes gravées. Animation : le bras bascule vers le bas puis remonte.
type Levier = {
	modele: Model,
	bras: { BasePart },
	pivot: CFrame,
	decal: { CFrame },
	runes: { BasePart },
	pommeau: BasePart,
}
local levier: Levier? = nil
local OR = Color3.fromRGB(214, 168, 64)
local BOIS = Color3.fromRGB(104, 66, 38)
local FER = Color3.fromRGB(70, 70, 78)
-- couleurs partagées par le levier (V324) et les socles
local PIERRE_CLAIRE = Color3.fromRGB(150, 140, 126)
local AMBRE = Color3.fromRGB(255, 176, 70)

local function construireLevier(base: number): Levier
	local m = Instance.new("Model")
	m.Name = "LevierRoll"
	local p1 = Layout.rollLocal(1)
	local pos = Vector3.new(p1.X - 7.5, 0, p1.Z + 3)
	local L = Layout.Bases[base] * CFrame.lookAt(pos, Vector3.new(0, 0, pos.Z))
	part(m, "Marche", Vector3.new(4.6, 0.5, 3.4), L * CFrame.new(0, 0.25, 0), PIERRE_SOMBRE, Enum.Material.Cobblestone)
	part(m, "Socle", Vector3.new(3.6, 0.7, 2.4), L * CFrame.new(0, 0.85, 0), PIERRE, Enum.Material.Slate)
	local runes: { BasePart } = {}
	for k = -1, 1 do
		local r = part(
			m,
			"Rune",
			Vector3.new(0.35, 0.35, 0.06),
			L * CFrame.new(k * 1.0, 0.85, -1.22),
			AMBRE,
			Enum.Material.Neon
		)
		r.CastShadow = false
		table.insert(runes, r)
	end
	for _, x in { -1.25, 1.25 } do
		part(m, "Montant", Vector3.new(0.6, 3.4, 0.9), L * CFrame.new(x, 2.9, 0), PIERRE_CLAIRE, Enum.Material.Slate)
		part(
			m,
			"Chapiteau",
			Vector3.new(0.9, 0.35, 1.2),
			L * CFrame.new(x, 4.75, 0),
			PIERRE_SOMBRE,
			Enum.Material.Slate
		)
		for g = -1, 1 do -- serre dorée : trois griffes recourbées
			part(
				m,
				"Griffe",
				Vector3.new(0.18, 0.7, 0.18),
				L * CFrame.new(x + g * 0.22, 5.2, -0.1) * CFrame.Angles(-0.5, 0, g * 0.25),
				OR,
				Enum.Material.Metal
			)
		end
	end
	local pivot = L * CFrame.new(0, 3.6, 0)
	local axe = part(m, "Axe", Vector3.new(2.9, 0.5, 0.5), pivot, FER, Enum.Material.Metal, Enum.PartType.Cylinder)
	axe.CastShadow = false
	-- bras (décalages mesurés depuis le pivot ; on le fait tourner autour de l'axe X local)
	local bras: { BasePart } = {}
	local decal: { CFrame } = {}
	local function piece(nom: string, taille: Vector3, d: CFrame, c: Color3, mat: Enum.Material, forme: Enum.PartType?)
		local x = part(m, nom, taille, pivot * d, c, mat, forme)
		x.CanCollide = false
		table.insert(bras, x)
		table.insert(decal, d)
		return x
	end
	piece("Bras", Vector3.new(0.45, 3.2, 0.45), CFrame.new(0, 1.6, 0), BOIS, Enum.Material.Wood)
	piece("Cerclage", Vector3.new(0.55, 0.18, 0.55), CFrame.new(0, 0.9, 0), FER, Enum.Material.Metal)
	piece("Cerclage", Vector3.new(0.55, 0.18, 0.55), CFrame.new(0, 2.3, 0), FER, Enum.Material.Metal)
	local pommeau = piece(
		"Pommeau",
		Vector3.new(0.95, 0.95, 0.95),
		CFrame.new(0, 3.35, 0),
		AMBRE,
		Enum.Material.Neon,
		Enum.PartType.Ball
	)
	local lum = Instance.new("PointLight")
	lum.Color = AMBRE
	lum.Range = 9
	lum.Brightness = 1.2
	lum.Parent = pommeau
	m.Parent = dossier
	local lv: Levier = { modele = m, bras = bras, pivot = pivot, decal = decal, runes = runes, pommeau = pommeau }
	return lv
end

local function poserBras(lv: Levier, angle: number)
	local cfs = table.create(#lv.bras)
	for k, d in lv.decal do
		cfs[k] = lv.pivot * CFrame.Angles(angle, 0, 0) * d
	end
	Workspace:BulkMoveTo(lv.bras, cfs, Enum.BulkMoveMode.FireCFrameChanged)
end

local ANGLE_HAUT, ANGLE_BAS = -0.55, 0.95
local levierBouge = false
local function actionnerLevier()
	local lv = levier
	if not lv or levierBouge then
		return
	end
	levierBouge = true
	task.spawn(function()
		local function aller(de: number, a: number, duree: number)
			local t0 = os.clock()
			while true do
				local u = math.clamp((os.clock() - t0) / duree, 0, 1)
				local e = 1 - (1 - u) ^ 3
				poserBras(lv, de + (a - de) * e)
				if u >= 1 then
					break
				end
				RunService.Heartbeat:Wait()
			end
		end
		son(SONS.charge, 0.45)
		aller(ANGLE_HAUT, ANGLE_BAS, 0.32)
		for _, r in lv.runes do
			r.Color = Color3.new(1, 1, 1)
		end
		task.wait(0.9)
		aller(ANGLE_BAS, ANGLE_HAUT, 0.6)
		for _, r in lv.runes do
			r.Color = AMBRE
		end
		levierBouge = false
	end)
end

-- Autel draconique (pièces Roblox, modèle original). 2026-12-18 nuit, retour ChatGPT V307 (« trop futuriste ») :
-- plus d'anneau ni de barres lumineuses ; marches octogonales de pierre taillée, fût sculpté, quatre serres de dragon,
-- pilier arrière surmonté d'une tête de dragon gueule ouverte, deux grappes de cristaux sur rochers, runes GRAVÉES
-- (petits glyphes ambrés incrustés) qui prennent la couleur de la rareté.
local function octogone(m: Instance, nom: string, cote: number, h: number, cf: CFrame, c: Color3, mat: Enum.Material)
	part(m, nom, Vector3.new(cote, h, cote), cf, c, mat)
	part(m, nom, Vector3.new(cote, h, cote), cf * CFrame.Angles(0, math.pi / 4, 0), c, mat)
end
local function construireAutel(base: number, i: number): Autel
	local m = Instance.new("Model")
	m.Name = "Socle" .. i
	local o = repere(base, i)
	octogone(m, "Marche", 6.0, 0.5, o * CFrame.new(0, 0.25, 0), PIERRE_SOMBRE, Enum.Material.Cobblestone)
	octogone(m, "Socle", 4.7, 0.6, o * CFrame.new(0, 0.8, 0), PIERRE, Enum.Material.Slate)
	cylindre(m, "Fut", 1.9, 1.2, o * CFrame.new(0, 1.7, 0), PIERRE_SOMBRE, Enum.Material.Slate)
	for k = 0, 3 do -- moulures sculptées autour du fût
		part(
			m,
			"Moulure",
			Vector3.new(0.5, 1.2, 0.5),
			o * CFrame.Angles(0, k * math.pi / 2 + math.pi / 4, 0) * CFrame.new(0, 1.7, -1.85),
			PIERRE_CLAIRE,
			Enum.Material.Slate
		)
	end
	cylindre(m, "Plateau", 2.5, 0.45, o * CFrame.new(0, 2.5, 0), PIERRE_CLAIRE, Enum.Material.Slate)
	cylindre(m, "Bordure", 2.62, 0.14, o * CFrame.new(0, 2.32, 0), PIERRE_SOMBRE, Enum.Material.Slate)
	local runes: { BasePart } = {}
	for k = 0, 7 do -- runes gravées sur la tranche du plateau (glyphes en deux traits)
		local a = k * math.pi / 4
		local g = o * CFrame.Angles(0, a, 0) * CFrame.new(0, 2.5, -2.52)
		local r1 =
			part(m, "Rune", Vector3.new(0.09, 0.32, 0.05), g * CFrame.Angles(0, 0, 0.35), AMBRE, Enum.Material.Neon)
		local r2 = part(
			m,
			"Rune",
			Vector3.new(0.22, 0.07, 0.05),
			g * CFrame.new(0, 0.04 * (k % 3 - 1), 0),
			AMBRE,
			Enum.Material.Neon
		)
		r1.CanCollide, r2.CanCollide = false, false
		table.insert(runes, r1)
		table.insert(runes, r2)
	end
	-- quatre serres de dragon qui agrippent le plateau
	for k = 0, 3 do
		local a = math.pi / 4 + k * math.pi / 2
		local g = o * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, -2.55)
		local doigt = Instance.new("WedgePart")
		doigt.Name = "Serre"
		doigt.Anchored = true
		doigt.Size = Vector3.new(0.75, 1.9, 1.1)
		doigt.CFrame = g * CFrame.new(0, 1.75, 0.05) * CFrame.Angles(math.rad(-10), 0, 0)
		doigt.Color = PIERRE_SOMBRE
		doigt.Material = Enum.Material.Slate
		doigt.Parent = m
		local ongle = part(
			m,
			"Ongle",
			Vector3.new(0.28, 0.85, 0.28),
			g * CFrame.new(0, 2.85, 0.45) * CFrame.Angles(math.rad(48), 0, 0),
			OS_IVOIRE,
			Enum.Material.Marble
		)
		ongle.CanCollide = false
	end
	-- pilier arrière (côté clôture) et tête de dragon gueule ouverte, yeux ambrés
	part(m, "Pilier", Vector3.new(1.3, 4.6, 1.3), o * CFrame.new(0, 2.3, 3.3), PIERRE, Enum.Material.Slate)
	part(m, "Chapiteau", Vector3.new(1.8, 0.4, 1.8), o * CFrame.new(0, 4.7, 3.3), PIERRE_SOMBRE, Enum.Material.Slate)
	local t = o * CFrame.new(0, 5.55, 3.0)
	part(m, "Crane", Vector3.new(1.6, 1.2, 1.9), t, PIERRE, Enum.Material.Slate)
	part(m, "Museau", Vector3.new(1.1, 0.55, 1.2), t * CFrame.new(0, 0.05, -1.35), PIERRE, Enum.Material.Slate)
	part(
		m,
		"Machoire",
		Vector3.new(1.0, 0.35, 1.3),
		t * CFrame.new(0, -0.6, -1.2) * CFrame.Angles(math.rad(18), 0, 0),
		PIERRE_SOMBRE,
		Enum.Material.Slate
	)
	for sx = -1, 1, 2 do
		local oeil = part(
			m,
			"Oeil",
			Vector3.new(0.22, 0.2, 0.1),
			t * CFrame.new(0.42 * sx, 0.28, -0.96),
			AMBRE,
			Enum.Material.Neon
		)
		oeil.CanCollide = false
		table.insert(runes, oeil)
		local corne = part(
			m,
			"Corne",
			Vector3.new(0.26, 1.3, 0.26),
			t * CFrame.new(0.5 * sx, 0.95, 0.45) * CFrame.Angles(math.rad(-40), 0, math.rad(-18 * sx)),
			OS_IVOIRE,
			Enum.Material.Marble
		)
		corne.CanCollide = false
		local croc = part(
			m,
			"Croc",
			Vector3.new(0.12, 0.32, 0.12),
			t * CFrame.new(0.3 * sx, -0.32, -1.75),
			OS_IVOIRE,
			Enum.Material.Marble
		)
		croc.CanCollide = false
	end
	-- deux grappes de cristaux sur rochers, à l'avant (couleur de la rareté obtenue)
	local cristaux: { BasePart } = {}
	for sx = -1, 1, 2 do
		local c0 = o * CFrame.new(3.0 * sx, 0, -1.9)
		part(
			m,
			"Rocher",
			Vector3.new(1.3, 0.7, 1.2),
			c0 * CFrame.new(0, 0.35, 0) * CFrame.Angles(0, 0.4 * sx, 0.1),
			PIERRE_SOMBRE,
			Enum.Material.Rock
		)
		for k = 1, 3 do
			local c = part(
				m,
				"Cristal",
				Vector3.new(0.38, 0.9 + 0.35 * k, 0.38),
				c0
					* CFrame.new(0.25 * (k - 2), 0.9 + 0.15 * k, 0.15 * (k % 2))
					* CFrame.Angles(0.25 * (k - 2), 0.5 * k, 0.3 * (k - 2) * sx),
				NEUTRE,
				Enum.Material.Glass
			)
			c.CanCollide = false
			c.Transparency = 0.15
			table.insert(cristaux, c)
		end
	end
	local lumiere = Instance.new("PointLight")
	lumiere.Color = AMBRE
	lumiere.Range = 9
	lumiere.Brightness = 0.5
	lumiere.Shadows = false
	lumiere.Parent = runes[1]
	m.Parent = dossier
	return { modele = m, runes = runes, cristaux = cristaux, lumiere = lumiere, dessus = o * CFrame.new(0, 2.75, 0) }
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
		r.info:Destroy()
		r.ancre:Destroy()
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

local function poserLezard(base: number, i: number, r: { [string]: any }): Resultat?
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
	m:ScaleTo(m:GetScale() * math.clamp(4.6 / long, 0.5, 4)) -- 2026-12-18 nuit : lézards plus grands sur l'autel
	-- 2026-12-19 (test joueur) : un lézard regarde vers son -Z (comme le personnage, ExplorerFx) ; le repère de l'autel
	-- a son -Z vers l'allée : AUCUNE demi-rotation (avant : tourné de 180°, le joueur ne voyait que son dos)
	m:PivotTo(a.dessus)
	m.Parent = dossier
	-- 2026-12-18 nuit : plaque d'informations = pièce invisible + SurfaceGui tournée vers la caméra à chaque image
	-- (un BillboardGui ne s'affichait dans aucune capture : impossible à vérifier). Rendu comme les panneaux, qui
	-- apparaissent bien à l'écran. Placée au-dessus du lézard, dans le PlayerGui (comme Pupitres).
	local ancre = Instance.new("Part")
	ancre.Name = "PlaqueInfo"
	ancre.Anchored, ancre.CanCollide, ancre.CanQuery, ancre.CanTouch = true, false, false, false
	ancre.Transparency = 1
	-- V324 : plaque complète (brief §6) : nom, rareté + probabilité réelle, vitesse, capacité, prix d'adoption
	ancre.Size = Vector3.new(3.8, 2.3, 0.05)
	ancre.CFrame = a.dessus * CFrame.new(0, 4.6, 0)
	ancre.Parent = dossier
	local bb = Instance.new("SurfaceGui")
	bb.Name = "InfoLezard"
	bb.Face = Enum.NormalId.Front
	bb.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	bb.PixelsPerStud = 46
	-- false : vérifié à l'image dans Studio (V309) ; avec true, la plaque ne s'affichait pas.
	bb.AlwaysOnTop = false
	bb.LightInfluence = 0
	bb.MaxDistance = 80
	bb.Adornee = ancre
	local fond = Instance.new("Frame") -- cartouche de parchemin, bordure de la couleur de la rareté
	fond.Size = UDim2.fromScale(1, 1)
	fond.BackgroundColor3 = Color3.fromRGB(70, 44, 26)
	fond.BackgroundTransparency = 0.15
	fond.Parent = bb
	local k = Instance.new("UICorner")
	k.CornerRadius = UDim.new(0.12, 0)
	k.Parent = fond
	local st = Instance.new("UIStroke")
	st.Thickness = 5
	st.Color = couleur
	st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	st.Parent = fond
	bb.Enabled = false
	local rang = Catalog.rarityRank(species.rarity)
	etiquette(fond, species.name, 0.02, 0.24, Color3.new(1, 1, 1))
	etiquette(
		fond,
		-- string.upper laisse les accents en minuscules (« LéGENDAIRE »)
		string.gsub(string.upper(Donnees.rarete(species.rarity)), "é", "É")
			.. " · "
			.. probaTexte(odds[species.id]),
		0.26,
		0.2,
		Catalog.rarityTexte(species.rarity)
	)
	etiquette(
		fond,
		"Vitesse "
			.. Donnees.net(species.moveSpeed)
			.. " · Porte "
			.. species.capacity
			.. " orbe"
			.. (if species.capacity > 1 then "s" else ""),
		0.48,
		0.18,
		Color3.fromRGB(200, 235, 255)
	)
	local prixAdoption = RollSocles.prixAdoption(species.price, State.Current and State.Current.rebirths, CFG)
	local prixLabel = etiquette(
		fond,
		if r.adopte or r.obtenu then "ADOPTÉ !" else "Adopter : " .. Donnees.fmt(prixAdoption) .. " pièces",
		0.7,
		0.27,
		if r.adopte or r.obtenu then Color3.fromRGB(120, 255, 120) else Color3.fromRGB(255, 220, 90)
	)
	local invite: ProximityPrompt? = nil
	if RollSocles.adoptable(r) then
		local pi = Instance.new("ProximityPrompt")
		pi.Name = "Adopter"
		pi.ActionText = "Adopter · " .. Donnees.fmt(prixAdoption)
		pi.ObjectText = species.name
		pi.KeyboardKeyCode = Enum.KeyCode.F
		pi.GamepadKeyCode = Enum.KeyCode.ButtonY
		pi.HoldDuration = 0.3
		pi.MaxActivationDistance = 9
		pi.RequiresLineOfSight = false
		pi.Enabled = false -- activée après la révélation
		pi.Parent = ancre
		pi.Triggered:Connect(function()
			Net.event("AdopterLezard"):FireServer(i)
		end)
		invite = pi
	end
	bb.Parent = lp:WaitForChild("PlayerGui")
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
	return { modele = m, info = bb, ancre = ancre, prix = prixLabel, invite = invite }
end

local function revelation(s: { [string]: any }, rapide: boolean?)
	local base = s.baseIndex
	if not base or not autels[base] then
		return
	end
	animEnCours = true
	passer = rapide == true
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
		if p.x.invite then
			p.x.invite.Enabled = true
		end
		pcall(CreatureAnim.oneShot, p.x.modele, "Recolte")
	end
	animEnCours = false
end

-- animation idle légère (respiration, regard) en plus de la boucle d'animation
RunService.Heartbeat:Connect(function()
	local t = os.clock()
	local cam = Workspace.CurrentCamera
	if cam then
		for _, r in resultats do
			if r.info.Enabled then
				local p = r.ancre.Position
				local v = cam.CFrame.Position
				r.ancre.CFrame = CFrame.lookAt(p, Vector3.new(v.X, p.Y, v.Z)) -- tourne sur l'axe vertical seulement
			end
		end
	end
	for i, r in resultats do
		local base = State.Current and State.Current.baseIndex
		local a = base and autels[base] and autels[base][i]
		if a and r.modele.Parent then
			r.modele:PivotTo(
				a.dessus
					* CFrame.new(0, 0.05 * math.sin(t * 2 + i), 0)
					* CFrame.Angles(0, 0.25 * math.sin(t * 0.6 + i), 0)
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
	local m = Instance.new("UIPadding") -- « LEVIER · GRATUIT » touchait les deux bords
	m.PaddingLeft, m.PaddingRight = UDim.new(0, 14), UDim.new(0, 14)
	m.PaddingTop, m.PaddingBottom = UDim.new(0, 5), UDim.new(0, 5)
	m.Parent = b
	return b
end

-- le serveur refuse un tirage à moins de 4 s du précédent : avant, le levier descendait et sonnait pour rien
local pretA = 0
local function lancer()
	if animEnCours then
		passer = true
		return
	end
	if levierBouge or os.clock() < pretA then
		return
	end
	pretA = os.clock() + CFG.RerollCooldownSeconds + 0.3
	actionnerLevier()
	task.delay(0.3, function() -- le bras touche la butée : les socles s'activent
		Net.event("LancerRoll"):FireServer()
	end)
end

-- 2026-12-18 nuit (retour ChatGPT V307) : plus de fenêtre noire. Carte « parchemin » comme les autres menus
-- (crème, bordure dorée, contour d'encre, bandeau de titre en relief), texte brun foncé ; les probabilités sont
-- repliées par défaut dans une section dépliable (« Probabilités ▼ ») pour ne pas encombrer l'écran.
local CREME = Color3.fromRGB(252, 236, 196)
local ENCRE = Color3.fromRGB(58, 34, 18)
local OR_BORD = Color3.fromRGB(232, 166, 48)
local HAUT_REPLIE, LARGE_REPLIE, LARGE_DEPLIE = 214, 300, 572 -- dépliée vers la GAUCHE (Réglages reste libre)

-- Audit F176 : dépliées à gauche, les probabilités couvraient le sac et la barre de menus (sauf sur un grand écran de
-- PC), et leur bouton n'avait que 15 px de haut au téléphone. Sans assez de place à gauche, elles remplacent le levier
-- dans le même cadre ; au téléphone, le bouton est plus haut.
-- Audit F202 : sur tablette, le panneau couvrait la moitié d'« Améliorer ». Il prend la place à droite de la barre, sans
-- la dépasser.
local function echelle(hud: Instance?): number
	local cam = Workspace.CurrentCamera
	if not cam then
		return 1
	end
	local e = math.clamp(cam.ViewportSize.Y / 720, 0.6, 1.1)
	local barre = (hud and hud:FindFirstChild("Barre", true)) :: GuiObject?
	if barre and barre.AbsoluteSize.X > 0 then
		local libre = cam.ViewportSize.X - barre.AbsolutePosition.X - barre.AbsoluteSize.X - 20
		e = math.clamp(libre / LARGE_REPLIE, 0.6, e)
	end
	return e
end

local function disposer(hud: Instance?)
	local e = ui.echelle.Scale
	local ecran = ui.gui.AbsoluteSize.X
	local barre = (hud and hud:FindFirstChild("Barre", true)) :: GuiObject?
	local droite = if barre then barre.AbsolutePosition.X + barre.AbsoluteSize.X else 0.65 * ecran
	local bascule = ecran - droite < LARGE_DEPLIE * e + 24
	local doigt = Appareil.tactile()
	local haut = if doigt then HAUT_REPLIE + 14 else HAUT_REPLIE
	-- grand écran tactile : le bouton de saut de Roblox (210 px) reste entièrement dessous, sinon son bord dépassait
	local cam = Workspace.CurrentCamera
	local grand = doigt and cam ~= nil and math.min(cam.ViewportSize.X, cam.ViewportSize.Y) > 500
	local bas = if grand then math.max(12, 210 - math.floor(haut * e)) else 12
	local ouvertes = ui.ouvertes == true
	local cle = `{bascule}{doigt}{ouvertes}{bas}`
	if cle == ui.disposition then
		return
	end
	ui.disposition = cle
	local seules = bascule and ouvertes
	for _, x in ui.corps do
		x.Visible = not seules
	end
	ui.panneau.Size = UDim2.fromOffset(if ouvertes and not bascule then LARGE_DEPLIE else LARGE_REPLIE, haut)
	ui.panneau.Position = UDim2.new(1, -12, 1, -bas)
	ui.probas.Visible = ouvertes
	ui.probas.TextSize = if seules then 18 else 16
	local b = ui.depli
	if seules then
		b.Position, b.Size, b.Text = UDim2.fromOffset(158, 20), UDim2.fromOffset(122, 40), "◀ Retour"
	else
		b.Position = UDim2.fromOffset(if doigt then 43 else 60, 164)
		b.Size = if doigt then UDim2.fromOffset(200, 40) else UDim2.fromOffset(166, 26)
		b.Text = if ouvertes then "Probabilités ▶" elseif bascule then "Probabilités" else "◀ Probabilités"
	end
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
	f.Size = UDim2.fromOffset(LARGE_REPLIE, HAUT_REPLIE)
	f.BackgroundColor3 = OR_BORD
	f.Parent = g
	local k = Instance.new("UICorner")
	k.CornerRadius = UDim.new(0, 18)
	k.Parent = f
	local s = Instance.new("UIStroke")
	s.Thickness = 4
	s.Color = ENCRE
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = f
	local interieur = Instance.new("Frame") -- parchemin dans le cadre doré
	interieur.Name = "Parchemin"
	interieur.Position = UDim2.fromOffset(7, 7)
	interieur.Size = UDim2.new(1, -14, 1, -14)
	interieur.BackgroundColor3 = CREME
	interieur.Parent = f
	local k2 = Instance.new("UICorner")
	k2.CornerRadius = UDim.new(0, 13)
	k2.Parent = interieur
	local gr = Instance.new("UIGradient")
	gr.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(236, 214, 170))
	gr.Rotation = 90
	gr.Parent = interieur
	local echelle = Instance.new("UIScale")
	echelle.Parent = f
	ui.echelle = echelle
	ui.panneau = f
	-- contenu principal collé au bord droit ; la colonne des probabilités s'ouvre à sa gauche
	local principal = Instance.new("Frame")
	principal.Name = "Principal"
	principal.BackgroundTransparency = 1
	principal.AnchorPoint = Vector2.new(1, 0)
	principal.Position = UDim2.fromScale(1, 0)
	principal.Size = UDim2.new(0, 286, 1, 0)
	principal.Parent = interieur
	-- bandeau de titre en relief (débordant en haut, comme les onglets des menus)
	local bandeau = Instance.new("Frame")
	bandeau.Name = "Bandeau"
	bandeau.AnchorPoint = Vector2.new(0.5, 0.5)
	bandeau.Position = UDim2.new(0.5, 0, 0, 4)
	bandeau.Size = UDim2.fromOffset(236, 38)
	bandeau.BackgroundColor3 = Color3.fromRGB(196, 60, 200)
	bandeau.Parent = f
	local k3 = Instance.new("UICorner")
	k3.CornerRadius = UDim.new(0, 12)
	k3.Parent = bandeau
	local s3 = Instance.new("UIStroke")
	s3.Thickness = 3
	s3.Color = ENCRE
	s3.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s3.Parent = bandeau
	local g3 = Instance.new("UIGradient")
	g3.Color = ColorSequence.new(Color3.fromRGB(255, 140, 255), Color3.fromRGB(150, 40, 170))
	g3.Rotation = 90
	g3.Parent = bandeau
	texte(
		bandeau,
		"ROLL DES LÉZARDS",
		UDim2.fromOffset(8, 4),
		UDim2.new(1, -16, 1, -8),
		Color3.new(1, 1, 1),
		26,
		Enum.TextXAlignment.Center
	)
	-- pastilles socles / chance (texte brun sur crème, pas de contour)
	local function pastille(x: number, c: Color3): TextLabel
		local p = Instance.new("Frame")
		p.Position = UDim2.fromOffset(x, 34)
		p.Size = UDim2.fromOffset(134, 32)
		p.BackgroundColor3 = c
		p.Parent = principal
		local kp = Instance.new("UICorner")
		kp.CornerRadius = UDim.new(0, 10)
		kp.Parent = p
		local sp = Instance.new("UIStroke")
		sp.Thickness = 2.5
		sp.Color = ENCRE
		sp.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		sp.Parent = p
		return texte(
			p,
			"",
			UDim2.fromOffset(6, 3),
			UDim2.new(1, -12, 1, -6),
			Color3.new(1, 1, 1),
			22,
			Enum.TextXAlignment.Center
		)
	end
	ui.socles = pastille(6, Color3.fromRGB(50, 160, 230))
	ui.chance = pastille(146, Color3.fromRGB(150, 80, 230))
	ui.lancer = bouton(
		principal,
		"Lancer",
		"LANCER",
		UDim2.fromOffset(6, 76),
		UDim2.fromOffset(274, 58),
		Color3.fromRGB(70, 200, 60)
	)
	ui.lancer.Activated:Connect(lancer)
	ui.info =
		texte(principal, "", UDim2.fromOffset(8, 138), UDim2.fromOffset(270, 22), ENCRE, 15, Enum.TextXAlignment.Center)
	ui.info.TextWrapped = true
	local trait = ui.info:FindFirstChildOfClass("UIStroke")
	if trait then
		trait.Enabled = false
	end
	-- section dépliable des probabilités
	local depli = Instance.new("TextButton")
	depli.Name = "Probabilites"
	depli.Position = UDim2.fromOffset(60, 164)
	depli.Size = UDim2.fromOffset(166, 26)
	depli.BackgroundColor3 = Color3.fromRGB(240, 200, 120)
	depli.Font = FONT
	depli.TextSize = 17
	depli.TextColor3 = ENCRE
	depli.Text = "◀ Probabilités"
	depli.Parent = principal
	local kd = Instance.new("UICorner")
	kd.CornerRadius = UDim.new(0, 10)
	kd.Parent = depli
	local sd = Instance.new("UIStroke")
	sd.Thickness = 2
	sd.Color = ENCRE
	sd.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	sd.Parent = depli
	ui.probas = texte(interieur, "", UDim2.fromOffset(12, 26), UDim2.fromOffset(270, 172), ENCRE, 22)
	ui.probas.TextYAlignment = Enum.TextYAlignment.Top
	ui.probas.TextScaled = false
	ui.probas.TextSize = 16
	ui.probas.RichText = true
	ui.probas.Visible = false
	local tp = ui.probas:FindFirstChildOfClass("UIStroke")
	if tp then
		tp.Enabled = false
	end
	ui.depli = depli
	ui.gui = g
	ui.corps = { ui.socles.Parent, ui.chance.Parent, ui.lancer, ui.info }
	depli.Activated:Connect(function()
		ui.ouvertes = not ui.ouvertes
		disposer(lp.PlayerGui:FindFirstChild("HUD"))
	end)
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

-- même total que RollService.luck (serveur) : amélioration + Index + compagnons
local function chanceTotale(s: { [string]: any }): number
	return ((s.upgrades or {}).RollLuck or 0) * CFG.LuckPerLevel
		+ ((s.indexBonus or {}).luck or 0)
		+ ((s.companionBonus or {}).luck or 0)
end

local function majUi(s: { [string]: any })
	local n = RollSocles.socles((s.upgrades or {}).RollSlots, CFG)
	ui.socles.Text = "Socles " .. n .. " / " .. CFG.MaxRollSlots
	ui.chance.Text = "Chance " .. RollSocles.texteChance(chanceTotale(s))
	if animEnCours then
		ui.lancer.Text = "PASSER"
		ui.lancer.BackgroundColor3 = Color3.fromRGB(255, 180, 0)
	elseif os.clock() < pretA then
		ui.lancer.Text = "RECHARGE…"
		ui.lancer.BackgroundColor3 = Color3.fromRGB(150, 150, 150)
	else
		ui.lancer.Text = "LEVIER · GRATUIT"
		ui.lancer.BackgroundColor3 = Color3.fromRGB(70, 220, 70)
	end
	-- probabilités réelles par rareté (actualisées avec la chance du joueur)
	local parR = RollSocles.parRarete(odds, function(id)
		local l = Catalog.Lizards[id]
		return l and l.rarity
	end)
	-- huit lignes tiennent : la dernière regroupe tout le reste (avec la Chance au maximum, un tirage sur douze sortait
	-- une rareté absente du tableau)
	local lignes = {}
	local reste, premiere = 0, nil :: string?
	local function ligne(r: string, nom: string, p: number)
		local c = Catalog.rarityTexte(r, true)
		table.insert(lignes, string.format('<font color="#%s">%s</font>  %s', c:ToHex(), nom, probaTexte(p)))
	end
	for _, r in NOMS_COURTS do
		local p = parR[r]
		if p and p > 0 then
			if #lignes < 7 then
				ligne(r, Donnees.rarete(r), p)
			else
				premiere = premiere or r
				reste += p
			end
		end
	end
	if premiere then
		ligne(premiere, Donnees.rarete(premiere) .. " ou mieux", reste)
	end
	ui.probas.Text = "<b>Par socle :</b>\n" .. table.concat(lignes, "\n")
	local attente = 0
	for i = 1, n do
		local r = s.rollSlots and s.rollSlots[tostring(i)]
		if RollSocles.adoptable(r) then
			attente += 1
		end
	end
	ui.info.Text = if attente > 0
		then attente .. " lézard" .. (if attente > 1 then "s" else "") .. " à adopter (devant le socle)"
		else "Tirage gratuit · tu choisis qui adopter"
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

-- un lézard à adopter est-il à portée de main ?
local function adoptionProche(): boolean
	local char = lp.Character
	local root = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	for _, x in resultats do
		local pi = x.invite
		if root and pi and pi.Enabled and (x.ancre.Position - root.Position).Magnitude <= pi.MaxActivationDistance then
			return true
		end
	end
	return false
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
		local lv = construireLevier(base)
		levier = lv
		poserBras(lv, ANGLE_HAUT)
		local pi = Instance.new("ProximityPrompt")
		pi.Name = "LancerRoll"
		pi.ActionText = "Actionner le levier"
		pi.ObjectText = "Roll gratuit"
		pi.KeyboardKeyCode = Enum.KeyCode.E
		pi.GamepadKeyCode = Enum.KeyCode.ButtonX
		pi.HoldDuration = 0.25
		pi.MaxActivationDistance = 12
		pi.RequiresLineOfSight = false
		pi.Parent = lv.pommeau
		pi.Triggered:Connect(lancer)
		ui.inviteLevier = pi
		-- tirages en attente au chargement (reconnexion) : posés tout de suite, sans animation
		local s0 = State.Current
		if s0 and s0.rollSlots and next(s0.rollSlots) then
			task.spawn(revelation, s0, true)
		end
	end)
	-- adoption : la plaque passe à « ADOPTÉ », l'invite disparaît
	State.Changed.Event:Connect(function(s)
		for i, x in resultats do
			local r = s and s.rollSlots and s.rollSlots[tostring(i)]
			if r and (r.adopte or r.obtenu) then
				if x.invite then
					x.invite:Destroy()
					x.invite = nil
					son(SONS.eclat, 0.5)
				end
				if x.prix then
					x.prix.Text = "ADOPTÉ !" -- la police n'a pas de coche : un vide s'affichait
					x.prix.TextColor3 = Color3.fromRGB(120, 255, 120)
				end
			elseif r and RollSocles.adoptable(r) and x.prix and x.invite then
				-- le prix suit les Rebirths : un lézard tiré avant gardait l'ancien prix à l'écran
				local prix = Donnees.fmt(RollSocles.prixAdoption(Catalog.Lizards[r.lizard].price, s.rebirths, CFG))
				x.prix.Text = "Adopter : " .. prix .. " pièces"
				x.invite.ActionText = "Adopter · " .. prix
			end
		end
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
				-- audit F76 : un menu ouvert reste entier, le panneau se retire au lieu de cacher son coin
				local hud = lp.PlayerGui:FindFirstChild("HUD")
				local visible = pres(s)
					and not Scene.occupe()
					-- au doigt, « Voler » s'affiche au même endroit (audit F184) : en selle, il reste les invites
					and not (Appareil.tactile() and lp:GetAttribute("Monture") ~= nil)
				ui.gui.Enabled = visible
				Hud.coin(visible)
				Notifs.ecarter(if visible then math.ceil(ui.panneau.AbsoluteSize.X) + 12 else 0)
				-- audit F178 : au doigt, les deux invites se chevauchaient, et toucher « Adopter » tirait le levier, ce
				-- qui remplaçait le lézard ; le levier reste au bouton du panneau, et en face de lui
				if ui.inviteLevier then
					ui.inviteLevier.Enabled = not (Appareil.tactile() and adoptionProche())
				end
				if not visible and ui.ouvertes then
					ui.ouvertes = false
					disposer(hud)
				end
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
					ui.echelle.Scale = echelle(hud)
					disposer(hud)
				end
			end
		end
	end)
	-- la chance change (achat, Index, compagnons ; audit F116) : probabilités à recharger
	State.Changed.Event:Connect(function(s)
		local niv = s and string.format("%.4f", chanceTotale(s))
		if niv ~= ui.niveauChance then
			ui.niveauChance = niv
			table.clear(odds)
		end
	end)
end

return SoclesFx
