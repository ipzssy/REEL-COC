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
local CollectionService = game:GetService("CollectionService")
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
local DecorKit = require(Shared.Util.DecorKit)
local ModelFactory = require(Shared.Util.ModelFactory)
local Neon = require(Shared.Util.Neon)
local Net = require(Shared.Net)
local State = require(script.Parent.State)
local CreatureAnim = require(script.Parent.CreatureAnim)
local GraphicsProfile = require(script.Parent.GraphicsProfile)
local Scene = require(script.Parent.Scene)
local Donnees = require(script.Parent.Parent.UI.Donnees)
local Hud = require(script.Parent.Parent.UI.Hud)
local Kit = require(script.Parent.Parent.UI.Kit)
local Royaume = require(script.Parent.Parent.UI.Royaume)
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

-- ===== Lot 24 : sculptures et runes communes aux socles et au levier =====
local function sansContact(p: BasePart)
	p.Anchored = true
	p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = false, false, false, false
end

-- Cristal taillé, le même que ceux des bases (avant : une barre de verre). pied = son point au sol.
local function cristal(m: Instance, pied: CFrame, large: number, haut: number): BasePart
	local assets = game.ReplicatedStorage:FindFirstChild("Assets")
	local decor = assets and assets:FindFirstChild("Decor")
	local source = decor and decor:FindFirstChild("CristalPointe")
	local p = (if source and source:IsA("MeshPart") then source:Clone() else Instance.new("Part")) :: BasePart
	p.Name = "Cristal"
	p.Size = Vector3.new(large, haut, large * 0.92)
	p.CFrame = pied * CFrame.new(0, haut / 2, 0)
	p.Color = NEUTRE
	p.Material = Enum.Material.Glass
	p.Transparency = 0.15
	sansContact(p)
	p.Parent = m
	return p
end

-- Griffe d'ivoire sur son doigt de pierre, comme autour des nids. pied = point d'appui, pointe vers -Z.
-- Place sans modèles (tests) : deux pièces simples.
local function serre(m: Instance, pied: CFrame, taille: number)
	local source = DecorKit.find("GriffeLegere")
	if not source then
		local k = taille
		local talon = Vector3.new(0.2, 0.75, 0.2) * k
		sansContact(
			part(
				m,
				"Serre",
				talon,
				pied * CFrame.new(0, 0.55 * k, 0) * CFrame.Angles(-0.35, 0, 0),
				OS_IVOIRE,
				Enum.Material.Marble
			)
		)
		local doigt = Vector3.new(0.4, 0.28, 0.65) * k
		sansContact(
			part(m, "Doigt", doigt, pied * CFrame.new(0, 0.14 * k, 0.15 * k), PIERRE_SOMBRE, Enum.Material.Slate)
		)
		return
	end
	local g = source:Clone()
	g.Name = "Serre"
	local _, boite = g:GetBoundingBox()
	g:ScaleTo(g:GetScale() * taille / math.max(boite.X, boite.Y, boite.Z))
	for _, d in g:GetDescendants() do
		if d:IsA("BasePart") then
			local ivoire = d.Name == "Griffe"
			d.Color = if ivoire then OS_IVOIRE else PIERRE_SOMBRE
			d.Material = if ivoire then Enum.Material.Marble else Enum.Material.Slate
			sansContact(d)
			d:AddTag("TeteBase") -- cachée de loin, comme les têtes (masquerTetesLointaines)
		end
	end
	g:PivotTo(pied)
	g.Parent = m
end

-- Runes : des traits droits dans un carré de 1, vus de face (x vers la gauche du lecteur, y vers le haut).
-- Avant : deux petites barres croisées, illisibles à trois pas.
type Traits = { { number } }
local PLUME: Traits = { { 0.17, -0.5, 0.17, 0.5 }, { 0.17, 0.5, -0.25, 0.22 }, { 0.17, 0.12, -0.25, -0.16 } }
local CROC: Traits = { { -0.18, 0.5, 0.2, 0 }, { 0.2, 0, -0.18, -0.5 } }
local RUNE_OR = Neon.OR
local function graver(m: Instance, cf: CFrame, haut: number, traits: Traits, trait: number, runes: { BasePart })
	for _, t in traits do
		local dx, dy = (t[3] - t[1]) * haut, (t[4] - t[2]) * haut
		local p = part(
			m,
			"Rune",
			Vector3.new(trait, math.sqrt(dx * dx + dy * dy) + trait * 0.6, 0.06),
			cf
				* CFrame.new((t[1] + t[3]) / 2 * haut, (t[2] + t[4]) / 2 * haut, 0)
				* CFrame.Angles(0, 0, math.atan2(-dx, dy)),
			RUNE_OR,
			Enum.Material.Neon
		)
		sansContact(p)
		table.insert(runes, p)
	end
end
-- frise de trois runes : un croc de chaque côté de la plume. place(k) = repère de la rune k (-1, 0 ou 1)
local function frise(m: Instance, haut: number, trait: number, runes: { BasePart }, place: (number) -> CFrame)
	graver(m, place(0), haut, PLUME, trait, runes)
	graver(m, place(-1) * CFrame.Angles(0, 0, math.pi), haut, CROC, trait, runes)
	graver(m, place(1), haut, CROC, trait, runes)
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
-- montants de pierre coiffés de deux griffes, runes gravées. Animation : le bras bascule vers le bas puis remonte.
type Levier = {
	modele: Model,
	bras: { BasePart },
	pivot: CFrame,
	decal: { CFrame },
	runes: { BasePart },
	pommeau: BasePart,
}
local levier: Levier? = nil
local OR = Color3.fromRGB(255, 176, 62) -- métal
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
	-- Lot 24 : la frise des socles (avant : trois carrés jaunes unis)
	frise(m, 0.5, 0.09, runes, function(k)
		return L * CFrame.new(k * 0.95, 0.85, -1.21)
	end)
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
		-- Lot 24 : une vraie griffe par montant, tournée vers le bras (avant : trois planchettes dorées)
		serre(m, L * CFrame.new(x * 0.88, 4.92, 0) * CFrame.Angles(0, math.pi / 2 * math.sign(x), 0), 1.2)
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
	piece("Cerclage", Vector3.new(0.62, 0.22, 0.62), CFrame.new(0, 2.84, 0), OR, Enum.Material.Foil) -- monture du pommeau
	local pommeau = piece(
		"Pommeau",
		Vector3.new(0.95, 0.95, 0.95),
		CFrame.new(0, 3.35, 0),
		RUNE_OR,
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
			r.Color = RUNE_OR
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
	-- Lot 24 : 0,03 plus bas, sinon les deux dessus sont confondus et leurs textures croisées scintillent
	part(m, nom, Vector3.new(cote, h, cote), cf * CFrame.new(0, -0.03, 0) * CFrame.Angles(0, math.pi / 4, 0), c, mat)
end

-- Lot 23 : tête de dragon sculptée (la même que sur la piste et au portail de l'arène) au lieu d'un assemblage de
-- cubes. pied = centre de sa base ; museau vers -Z. Les yeux rejoignent les runes : ils prennent la couleur de la
-- rareté. false si le modèle n'est pas dans la place : l'appelant garde sa tête en pièces.
local function teteSculptee(m: Model, pied: CFrame, taille: number, runes: { BasePart }): boolean
	local source = DecorKit.find("TeteDragonLegere") or DecorKit.find("TeteDragon")
	if not source then
		return false
	end
	local tete = source:Clone()
	tete.Name = "TeteDragon"
	local _, boite = tete:GetBoundingBox()
	tete:ScaleTo(tete:GetScale() * taille / math.max(boite.X, boite.Y, boite.Z))
	for _, d in tete:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide, d.CanQuery, d.CanTouch, d.CastShadow = false, false, false, false
			if d.Name == "Yeux" then
				d.Color, d.Material = RUNE_OR, Enum.Material.Neon
				table.insert(runes, d)
			elseif d.Name == "Cornes" then
				d.Color, d.Material = OS_IVOIRE, Enum.Material.Marble
			else
				d.Color, d.Material = PIERRE_CLAIRE, Enum.Material.Slate
			end
			d:AddTag("TeteBase")
		end
	end
	tete:PivotTo(pied)
	tete.Parent = m
	-- la sculpture est sans collision : un bloc invisible garde la tête solide, comme celle en pièces
	local appui = part(
		m,
		"TeteAppui",
		Vector3.new(0.45, 0.5, 0.6) * taille,
		pied * CFrame.new(0, 0.35 * taille, 0.15 * taille),
		PIERRE,
		Enum.Material.Slate
	)
	appui.Transparency = 1
	return true
end

-- Lot 23 : les têtes sculptées des bases (autels, et pistes : PisteService) comptent 3 656 triangles chacune, même en
-- version légère. Masquées au loin, à la distance du profil graphique. Pas par Monde9Lod : depuis le village, il cache
-- tout le décor au-delà de |x| = 120. Écrit au changement seulement (rien à refaire quand la caméra ne bouge pas).
-- Lot 25 : l'état se relit sur la pièce. Il était noté dans une table faible indexée par la pièce, que le ramasse-miettes
-- vide même quand la pièce existe encore : au retour d'une expédition, la base restait sans têtes ni griffes.
local function masquerTetesLointaines()
	local cam = Workspace.CurrentCamera
	if not cam then
		return
	end
	local portee = GraphicsProfile.get().decorNear
	for _, d in CollectionService:GetTagged("TeteBase") do
		if d:IsA("BasePart") then
			local voulu = if (d.Position - cam.CFrame.Position).Magnitude >= portee then 1 else 0
			if d.LocalTransparencyModifier ~= voulu then
				d.LocalTransparencyModifier = voulu
			end
		end
	end
end

-- griffes d'un autel : hauteur du pied, distance au centre, taille, inclinaison (réglées à l'image). Penchées un peu vers
-- l'extérieur : la pointe s'arrête à 2,2 studs du centre, les plus gros geckos (3,2 studs de large) n'y touchent pas
local SERRE_Y, SERRE_R, SERRE_T, SERRE_PENCHE = 0.15, 3.65, 3.05, math.rad(-2)
-- grappe de cristaux d'un flanc : écart sur le rocher (x, z), largeur, hauteur, inclinaison (x, z)
local GRAPPE = {
	{ 0.12, 0.08, 0.64, 1.75, 0.02, -0.1 },
	{ -0.18, -0.36, 0.48, 1.2, -0.3, 0.12 },
	{ 0.3, 0.42, 0.42, 0.95, 0.34, -0.3 },
}

local function construireAutel(base: number, i: number): Autel
	local m = Instance.new("Model")
	m.Name = "Socle" .. i
	local o = repere(base, i)
	octogone(m, "Marche", 6.0, 0.5, o * CFrame.new(0, 0.25, 0), PIERRE_SOMBRE, Enum.Material.Cobblestone)
	octogone(m, "Socle", 4.7, 0.6, o * CFrame.new(0, 0.8, 0), PIERRE, Enum.Material.Slate)
	cylindre(m, "Fut", 1.9, 1.2, o * CFrame.new(0, 1.7, 0), PIERRE_SOMBRE, Enum.Material.Slate)
	-- Lot 24 : table à deux étages. Dalle claire dessus (même hauteur qu'avant : le lézard ne bouge pas) et, dessous,
	-- un bandeau sombre assez haut pour des runes qu'on lit de loin. Avant : de petites taches sur une tranche claire.
	cylindre(m, "Plateau", 2.62, 0.25, o * CFrame.new(0, 2.6, 0), PIERRE_CLAIRE, Enum.Material.Slate)
	cylindre(m, "Bordure", 2.5, 0.7, o * CFrame.new(0, 2.125, 0), PIERRE_SOMBRE, Enum.Material.Slate)
	local runes: { BasePart } = {}
	for _, cote in { 0, 1, -1 } do -- l'avant d'abord (sa première rune porte la lumière), puis les flancs ; l'arrière ne se voit pas
		frise(m, 0.5, 0.09, runes, function(k)
			return o * CFrame.Angles(0, cote * math.pi / 2 - k * math.rad(23), 0) * CFrame.new(0, 2.125, -2.51)
		end)
	end
	-- quatre griffes, les mêmes qu'autour des nids : le doigt posé au sol sur un coin de la marche, la pointe sur le plateau
	for k = 0, 3 do
		serre(
			m,
			o
				* CFrame.Angles(0, math.pi / 4 + k * math.pi / 2, 0)
				* CFrame.new(0, SERRE_Y, -SERRE_R)
				* CFrame.Angles(0, math.pi, 0)
				* CFrame.Angles(-SERRE_PENCHE, 0, 0),
			SERRE_T
		)
	end
	-- pilier arrière (côté clôture) et tête de dragon gueule ouverte, yeux ambrés
	part(m, "Pilier", Vector3.new(1.3, 4.6, 1.3), o * CFrame.new(0, 2.3, 3.3), PIERRE, Enum.Material.Slate)
	part(m, "Chapiteau", Vector3.new(1.8, 0.4, 1.8), o * CFrame.new(0, 4.7, 3.3), PIERRE_SOMBRE, Enum.Material.Slate)
	-- le cou est en arrière du pivot : la tête avance un peu pour qu'il repose sur le chapiteau (dessus à 4,9)
	if not teteSculptee(m, o * CFrame.new(0, 4.6, 2.5), 3.2, runes) then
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
				RUNE_OR,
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
	end
	-- deux grappes de cristaux sur rochers, à l'avant (couleur de la rareté obtenue)
	local cristaux: { BasePart } = {}
	for sx = -1, 1, 2 do
		local c0 = o * CFrame.new(3.25 * sx, 0, -0.3) -- Lot 24 : sur les flancs, entre les griffes
		part(
			m,
			"Rocher",
			Vector3.new(1.3, 0.7, 1.2),
			c0 * CFrame.new(0, 0.35, 0) * CFrame.Angles(0, 0.4 * sx, 0.1),
			PIERRE_SOMBRE,
			Enum.Material.Rock
		)
		for _, g in GRAPPE do -- Lot 24 (F137) : cristaux taillés, plantés dans le rocher
			local pied = CFrame.new(g[1] * sx, 0.42, g[2])
				* CFrame.Angles(g[5], 0, g[6] * sx)
				* CFrame.Angles(0, 3 * g[3], 0)
			table.insert(cristaux, cristal(m, c0 * pied, g[3], g[4]))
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
	local neon = Neon.pour(c) -- Lot 24 (F441) : la vraie couleur de la rareté (l'or sortait jaune citron)
	for _, r in a.runes do
		r.Color = neon
	end
	for _, r in a.cristaux do
		r.Color = c
	end
	a.lumiere.Color = c
end

-- Lot 24 : place d'un socle pas encore acheté. Une dalle ronde au ras du pavé et un losange gravé, éteint (le violet
-- sourd des habitats fermés) : on voit que d'autres socles viendront le long du mur. Le socle acheté la remplace.
local places: { [number]: { [number]: Model } } = {} -- [base][socle]
local function construirePlace(base: number, i: number): Model
	local m = Instance.new("Model")
	m.Name = "PlaceSocle" .. i
	local o = repere(base, i)
	sansContact(cylindre(m, "PlaceDalle", 2.3, 0.14, o * CFrame.new(0, 0.23, 0), PIERRE, Enum.Material.Slate))
	for _, l in { { 2, 0.33, Color3.fromRGB(84, 62, 122) }, { 1.56, 0.36, PIERRE } } :: { { any } } do
		local losange = CFrame.new(0, l[2] - 0.05, 0) * CFrame.Angles(0, math.pi / 4, 0)
		sansContact(part(m, "PlaceRune", Vector3.new(l[1], 0.1, l[1]), o * losange, l[3], Enum.Material.Slate))
	end
	m.Parent = dossier
	return m
end

-- (re)construit les autels d'une base selon le nombre de socles achetés
local function majBase(base: number)
	local m = Workspace:FindFirstChild("Monde")
	local b = m and m:FindFirstChild("Base" .. base)
	local n = if b then math.clamp((b:GetAttribute("SoclesRoll") :: number?) or 1, 1, CFG.MaxRollSlots) else 1
	autels[base] = autels[base] or {}
	places[base] = places[base] or {}
	for i = 1, CFG.MaxRollSlots do
		local place = places[base][i]
		if i > n and not place then
			places[base][i] = construirePlace(base, i)
		elseif i <= n and place then
			place:Destroy()
			places[base][i] = nil
		end
		local a = autels[base][i]
		if i <= n and not a then
			local nouveau = construireAutel(base, i)
			autels[base][i] = nouveau
			if i > 1 and b and b:GetAttribute("OwnerUserId") == lp.UserId then -- nouveau socle acheté : apparition
				for _, p in nouveau.modele:GetDescendants() do
					if p:IsA("BasePart") then
						local fin = p.CFrame
						p.CFrame = fin - Vector3.new(0, 2.5, 0) -- tout monte du sol (avant : les pièces couchées glissaient de côté)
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
			.. (if odds[species.id] then Donnees.chance(odds[species.id]) else "?"),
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
	local mienne = State.Current and State.Current.baseIndex
	local premier = mienne and autels[mienne] and autels[mienne][1]
	if not cam or not premier or (premier.dessus.Position - cam.CFrame.Position).Magnitude > 130 then
		return -- trop loin pour voir ces petits mouvements
	end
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

-- Audit F308 : refait avec les briques du Kit (parchemin cerclé d'or, ruban, boutons en relief), aux tailles du HUD.
-- Avant : un dessin à part, en pixels fixes, avec des lettres de 10 pixels au téléphone et de 12 sur une télé.
-- Repris des retours précédents : jamais par-dessus le sac ni la barre de menus (audits F176, F202), probabilités
-- repliées par défaut (V307). Dépliées, elles prennent la place du levier dans le même cadre ; la croix y revient.
type Panneau = {
	cle: string, -- format, taille et manette à la construction
	gui: ScreenGui,
	f: Frame,
	corps: Frame,
	probas: Frame,
	lignes: { { nom: TextLabel, p: TextLabel } },
	socles: TextLabel,
	chance: TextLabel,
	info: TextLabel,
	lancer: Kit.Bouton,
	etat: string, -- libellé du bouton
}
local LARGE, RANGEES = 22, 8 -- largeur en rem, lignes du tableau
local ui: Panneau? = nil
local ouvertes = false
local inviteLevier: ProximityPrompt? = nil
local niveauChance: string? = nil

local function deplier(oui: boolean)
	ouvertes = oui
	if ui then
		ui.corps.Visible, ui.probas.Visible = not oui, oui
	end
end

local function construireUi(cle: string): Panneau
	local dim, creer, en = Kit.dim, Kit.creer, Kit.en
	local tel = Kit.tel()
	local g = creer("ScreenGui", nil, {
		Name = "SoclesRoll",
		ResetOnSpawn = false,
		Enabled = false,
		DisplayOrder = 4,
		ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	local h = if tel then 15.45 else 16.8 -- au téléphone, il s'arrête sous « Monture »
	-- en bas à droite, au-dessus de la bande d'aide d'une manette. Au doigt : au-dessus du bouton de saut de Roblox, qu'il
	-- cachait (70 pixels de côté sur un petit écran, 120 au-delà)
	local bas = if Kit.manette then Kit.px(4.8) else Kit.px(1.4)
	local cam = Workspace.CurrentCamera
	if not Kit.manette and Kit.doigt() and cam and Appareil.tactile() then
		bas = if math.min(cam.ViewportSize.X, cam.ViewportSize.Y) <= 500 then 92 else 212
	end
	local rem = Kit.rem
	if tel then -- audit F389 : en « Grande », sur un petit téléphone, il montait sur « Monture », qui disparaissait
		Kit.rem = math.min(rem, math.max(rem / 1.3, (Hud.sousMonture() - bas - 2) / h))
	end
	local f = Kit.boite(g, {
		Name = "Panneau",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -Kit.px(if tel then 0.8 else 1.4), 1, -bas),
		Size = dim(0, LARGE, 0, h),
	}, { fond = Kit.FOND, coin = 1, trait = 0.22 })
	local ht = if tel then 3.2 else 2.9
	Kit.titre(
		Royaume.tete(f, Kit.MENU.roll, ht, 1),
		"Roll des lézards",
		1.45,
		{ Position = dim(0, 1, 0, 0), Size = dim(1, -2, 0, ht - 0.2), ZIndex = 3 },
		{ contour = 0.15, ajuste = true }
	)
	local m = 0.9
	local l = LARGE - 2 * m

	-- levier
	local yl = ht + (if tel then 0.3 else 0.7)
	local corps = Kit.zone(f, { Name = "Levier", Position = dim(0, m, 0, yl), Size = dim(0, l, 1, -yl) })
	local hp = if tel then 2.2 else 2.4
	local function pastille(x: number, icone: string): TextLabel
		local p = Kit.puits(corps, en(x, 0, (l - 0.6) / 2, hp))
		Kit.icone(p, icone, hp - 0.35, { AnchorPoint = Vector2.new(0, 0.5), Position = dim(0, 0.35, 0.5, 0) })
		return Kit.titre(p, "", 1.15, { Position = dim(0, 2.6, 0, 0), Size = dim(1, -2.9, 1, 0) }, { ajuste = true })
	end
	local socles, chance = pastille(0, "roll"), pastille((l + 0.6) / 2, "chance")
	local y = hp + (if tel then 0.25 else 0.6)
	local bouton = Kit.bouton(
		corps,
		"",
		{ cle = "LancerRoll", c = "vert", gros = true, t = 1.6 },
		en(0, y, l, if tel then 3.9 else 4.4),
		lancer
	)
	y += if tel then 3.95 else 4.8
	local info = Kit.texte(
		corps,
		"",
		{ t = 1.05, couleur = Kit.SOURD, ajuste = true, x = Enum.TextXAlignment.Center },
		en(0, y, l, 1.5)
	)
	-- calé en bas : au doigt, ses 30 pixels mordaient sur la phrase au-dessus
	Kit.bouton(corps, "Probabilités", { cle = "Probabilites", c = "neutre", t = 1.1 }, {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = dim(0.5, 0, 1, if tel then -0.4 else -0.8),
		Size = dim(0, 12, 0, if tel then Kit.auDoigt(3) else 2.8),
	}, function()
		deplier(true)
	end)

	-- probabilités
	-- devant l'en-tête (ZIndex 2) : sa croix passait derrière et ne se voyait plus
	local yt = 3.55
	local probas = Kit.zone(f, {
		Name = "Tableau",
		Position = dim(0, m, 0, yt),
		Size = dim(0, l, 1, -4.1),
		ZIndex = 3,
	})
	local hr = (h - 4.1) / RANGEES
	local lignes = {}
	for i = 1, RANGEES do
		local r = Kit.boite(probas, {
			Name = "Rang" .. i,
			Position = dim(0, 0, 0, (i - 1) * hr),
			Size = dim(1, 0, 0, hr),
			BackgroundTransparency = if i % 2 == 1 then 0.3 else 1,
		}, { fond = Kit.PANNEAU, coin = 0.4 })
		local function texte(x: Enum.TextXAlignment, k: number, largeur: number): TextLabel
			return Kit.texte(r, "", { t = math.min(1.25, hr * 0.82), police = "gras", ajuste = true, x = x }, {
				AnchorPoint = Vector2.new(k, 0),
				Position = dim(k, if k == 0 then 0.4 else -0.4, 0, 0),
				Size = dim(largeur, -0.6, 1, 0),
			})
		end
		lignes[i] = { nom = texte(Enum.TextXAlignment.Left, 0, 0.62), p = texte(Enum.TextXAlignment.Right, 1, 0.38) }
	end
	Kit.bouton(probas, "", { cle = "FermerProbabilites", c = "rouge", i = "x", t = 1.4 }, {
		AnchorPoint = Vector2.new(1, 0),
		Position = dim(1, m - 0.3, 0, (if tel then 0.1 else 0.2) - yt),
		Size = if tel then dim(0, 3.7, 0, 3) else dim(0, 2.7, 0, 2.5),
		ZIndex = 5,
	}, function()
		deplier(false)
	end)
	Kit.rem = rem

	g.Parent = lp:WaitForChild("PlayerGui")
	return {
		cle = cle,
		gui = g,
		f = f,
		corps = corps,
		probas = probas,
		lignes = lignes,
		socles = socles,
		chance = chance,
		info = info,
		lancer = bouton,
		etat = "",
	}
end

-- le panneau du format en cours (téléphone tourné, manette branchée, fenêtre redimensionnée : refait)
local function panneau(): Panneau
	local pret: Panneau = nil :: any
	Hud.avec(function()
		local cle = `{Kit.format} {Kit.rem} {Kit.manette}`
		local u = ui
		if u and u.cle == cle then
			pret = u
			return
		end
		if u then
			u.gui:Destroy()
		end
		pret = construireUi(cle)
		ui = pret
		deplier(ouvertes)
	end)
	return pret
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

local function majUi(u: Panneau, s: { [string]: any })
	local n = RollSocles.socles((s.upgrades or {}).RollSlots, CFG)
	u.socles.Text = "Socles " .. n .. " / " .. CFG.MaxRollSlots
	u.chance.Text = "Chance " .. RollSocles.texteChance(chanceTotale(s))
	local etat = if animEnCours then "Passer" elseif os.clock() < pretA then "Recharge…" else "Lancer le Roll"
	if etat ~= u.etat then
		u.etat = etat
		u.lancer.texte(etat)
		u.lancer.couleur(if etat == "Passer" then "neutre" elseif etat == "Recharge…" then "gris" else "vert")
	end
	-- probabilités réelles par rareté (actualisées avec la chance du joueur)
	local parR = RollSocles.parRarete(odds, function(id)
		local l = Catalog.Lizards[id]
		return l and l.rarity
	end)
	-- huit lignes tiennent : la dernière regroupe tout le reste (avec la Chance au maximum, un tirage sur douze sortait
	-- une rareté absente du tableau)
	local k = 0
	local reste, premiere = 0, nil :: string?
	local function ligne(r: string, nom: string, p: number)
		k += 1
		local x = u.lignes[k]
		x.nom.Text, x.nom.TextColor3 = nom, Catalog.rarityTexte(r)
		x.p.Text = Donnees.chance(p)
	end
	for _, r in NOMS_COURTS do
		local p = parR[r]
		if p and p > 0 then
			if k < RANGEES - 1 then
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
	for i = k + 1, RANGEES do
		u.lignes[i].nom.Text, u.lignes[i].p.Text = "", ""
	end
	local attente = 0
	for i = 1, n do
		local r = s.rollSlots and s.rollSlots[tostring(i)]
		if RollSocles.adoptable(r) then
			attente += 1
		end
	end
	u.info.Text = if attente > 0
		then attente .. " lézard" .. (if attente > 1 then "s" else "") .. " à adopter, devant le socle"
		else "Tirage gratuit : tu choisis qui adopter"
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

-- Lot 25 : levier tiré, son invite restait une seconde à l'écran, à moitié sous les boutons. Elle disparaît jusqu'au prochain
-- tirage possible, mais sa touche passe toujours l'animation (style « Custom » : active, sans image). Roblox ne lit ce style
-- qu'à l'apparition de l'invite : elle est coupée, puis rendue au passage suivant.
local function majInvite()
	local pi = inviteLevier
	if not pi then
		return
	end
	local style = if animEnCours or os.clock() < pretA
		then Enum.ProximityPromptStyle.Custom
		else Enum.ProximityPromptStyle.Default
	if pi.Style ~= style then
		pi.Style, pi.Enabled = style, false
		return
	end
	-- audit F178 : au doigt, les deux invites se chevauchaient, et toucher « Adopter » tirait le levier, ce qui remplaçait
	-- le lézard ; le levier reste au bouton du panneau, et en face de lui
	pi.Enabled = not (Appareil.tactile() and adoptionProche())
end

function SoclesFx.start()
	dossier.Parent = Workspace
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
		pi.Triggered:Connect(function()
			lancer()
			majInvite()
		end)
		inviteLevier = pi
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
			masquerTetesLointaines()
			local s = State.Current
			if s then
				-- audit F76 : un menu ouvert reste entier, le panneau se retire au lieu de cacher son coin
				local visible = pres(s)
					and not Scene.occupe()
					-- au doigt, « Voler » s'affiche au même endroit (audit F184) : en selle, il reste les invites
					and not (Appareil.tactile() and lp:GetAttribute("Monture") ~= nil)
				local u = if visible then panneau() else ui
				if u then
					u.gui.Enabled = visible
				end
				Hud.coin(
					if u and visible
						then Rect.new(u.f.AbsolutePosition, u.f.AbsolutePosition + u.f.AbsoluteSize)
						else nil
				)
				Notifs.ecarter(if u and visible then math.ceil(u.f.AbsoluteSize.X) + 12 else 0)
				majInvite()
				if not visible and ouvertes then
					deplier(false)
				end
				if u and visible then
					if next(odds) == nil then
						local ok, o = pcall(function()
							return Net.func("GetCatalogOdds"):InvokeServer("Lizards")
						end)
						if ok and type(o) == "table" then
							odds = o
						end
					end
					majUi(u, s)
				end
			end
		end
	end)
	-- la chance change (achat, Index, compagnons ; audit F116) : probabilités à recharger
	State.Changed.Event:Connect(function(s)
		local niv = s and string.format("%.4f", chanceTotale(s))
		if niv ~= niveauChance then
			niveauChance = niv
			table.clear(odds)
		end
	end)
end

return SoclesFx
