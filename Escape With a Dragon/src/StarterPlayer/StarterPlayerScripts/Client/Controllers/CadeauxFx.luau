--!strict
-- V324 (brief §9) : fenêtre des cadeaux quotidiens. S'ouvre SEULE à la connexion quand un cadeau attend, et
-- seulement APRÈS l'introduction (jamais par-dessus le premier œuf). 7 cartes, la carte du jour brille ; « Récupérer »
-- envoie Cadeau("reclamer") : c'est le SERVEUR qui vérifie le jour et paie (CadeauxService). Testé en jeu (V324).
-- Audit F304 : la fenêtre, ses boutons et sa case du HUD viennent du Kit (Hud.dialogue, Hud.cadeau), comme tous les menus ;
-- avant, tout était dessiné ici, dans un autre style (bois sombre, croix ronde, bouton du HUD sans nom).

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = game.ReplicatedStorage:WaitForChild("Shared")
local Net = require(Shared.Net)
local CFG = require(Shared.Config.Cadeaux)
local Cadeaux = require(Shared.Logic.Cadeaux)
local State = require(script.Parent.State)
local UI = script.Parent.Parent.UI
local Donnees = require(UI.Donnees)
local Fenetre = require(UI.Fenetre)
local Hud = require(UI.Hud)
local Kit = require(UI.Kit)
local Royaume = require(UI.Royaume)
local dim, creer, en = Kit.dim, Kit.creer, Kit.en
local hex = Color3.fromHex

local CadeauxFx = {}

local lp = Players.LocalPlayer

type Carte = { f: Frame, montant: TextLabel, pris: Frame, halo: Frame, ruban: Frame, echelle: UIScale }
local fenetre: Fenetre.Dialogue? = nil
local cartes: { Carte } = {}
local boutons: { recuperer: Kit.Bouton, plusTard: Kit.Bouton, demain: Kit.Bouton }? = nil
local dejaOuvert = false
local vue = false -- ouverte au moins une fois pendant cette visite, par sa case ou toute seule
local introJouee = false -- audit F22 : introduction jouée pendant cette session, aucune fenêtre ne s'ouvre toute seule

local function etat(): Cadeaux.Etat
	local s = State.Current
	local c = s and s.cadeaux
	return if type(c) == "table" then c :: any else Cadeaux.nouveau()
end

local function introFinie(): boolean
	local e = lp:GetAttribute("IntroEtape")
	return e == nil or e == "libre"
end

local function couleur(i: number): Color3
	local c = (CFG :: any).Cartes[i].couleur
	return Color3.fromRGB(c[1], c[2], c[3])
end

-- ===== V324 corrections : illustrations 3D en relief (cadeau, pièces, coffre) dans des ViewportFrame =====
-- Construites ici en pièces Roblox (aucune image à téléverser) ; elles tournent doucement tant que la fenêtre est ouverte.
local vignettes: { { modele: Model, base: CFrame, phase: number } } = {}

local function piece(
	m: Model,
	nom: string,
	taille: Vector3,
	cf: CFrame,
	c: Color3,
	mat: Enum.Material?,
	forme: Enum.PartType?
)
	local p = Instance.new("Part")
	p.Name = nom
	p.Size = taille
	p.CFrame = cf
	p.Color = c
	p.Material = mat or Enum.Material.SmoothPlastic
	p.Shape = forme or Enum.PartType.Block
	p.Anchored = true
	p.Parent = m
	return p
end

local ORP = Color3.fromRGB(255, 196, 40)
local function pile(m: Model, x: number, z: number, n: number)
	for k = 0, n - 1 do
		piece(
			m,
			"Piece",
			Vector3.new(0.32, 1.5, 1.5),
			CFrame.new(x, -0.9 + k * 0.34, z) * CFrame.Angles(0, 0, math.pi / 2),
			ORP,
			Enum.Material.Foil,
			Enum.PartType.Cylinder
		)
	end
end

local function modele(nom: string, teinte: Color3): Model
	local m = Instance.new("Model")
	if nom == "cadeau" then
		piece(m, "Boite", Vector3.new(2.6, 2.2, 2.6), CFrame.new(0, -0.3, 0), teinte)
		piece(m, "Couvercle", Vector3.new(2.9, 0.6, 2.9), CFrame.new(0, 1.05, 0), teinte:Lerp(Color3.new(1, 1, 1), 0.2))
		for _, r in { Vector3.new(0.5, 2.95, 2.95), Vector3.new(2.95, 2.95, 0.5) } do
			piece(m, "Ruban", r, CFrame.new(0, 0, 0), ORP, Enum.Material.Foil)
		end
		for _, a in { -1, 1 } do
			piece(
				m,
				"Noeud",
				Vector3.new(1.3, 0.7, 0.7),
				CFrame.new(a * 0.55, 1.6, 0) * CFrame.Angles(0, 0, a * 0.6),
				ORP,
				Enum.Material.Foil,
				Enum.PartType.Ball
			)
		end
	elseif nom == "coffre" then
		local bois = Color3.fromRGB(150, 86, 40)
		piece(m, "Corps", Vector3.new(3.2, 1.8, 2.2), CFrame.new(0, -0.5, 0), bois, Enum.Material.Wood)
		piece(
			m,
			"Couvercle", -- demi-cylindre couché dans la longueur (audit F30 : il était debout, le coffre illisible)
			Vector3.new(3.2, 2.2, 2.2),
			CFrame.new(0, 0.4, 0),
			bois:Lerp(Color3.new(0, 0, 0), 0.1),
			Enum.Material.Wood,
			Enum.PartType.Cylinder
		)
		for _, x in { -1.1, 1.1 } do
			piece(m, "Bande", Vector3.new(0.35, 1.9, 2.34), CFrame.new(x, -0.5, 0), ORP, Enum.Material.Foil)
			piece(
				m,
				"Bande",
				Vector3.new(0.35, 2.34, 2.34),
				CFrame.new(x, 0.4, 0),
				ORP,
				Enum.Material.Foil,
				Enum.PartType.Cylinder
			)
		end
		piece(m, "Serrure", Vector3.new(0.6, 0.7, 0.3), CFrame.new(0, 0.3, -1.15), ORP, Enum.Material.Foil)
		local g = piece(
			m,
			"Gemme",
			Vector3.new(0.5, 0.5, 0.5),
			CFrame.new(0, 1.55, 0),
			teinte,
			Enum.Material.Neon,
			Enum.PartType.Ball
		)
		g.Size = Vector3.one * 0.7
	else -- pieces
		pile(m, -0.8, 0.3, 5)
		pile(m, 0.8, 0.3, 3)
		pile(m, 0, -0.7, 7)
	end
	return m
end

local function vignette(parent: Instance, nom: string, teinte: Color3, y: number, taille: number): ViewportFrame
	local v = Instance.new("ViewportFrame")
	v.Name = "Illustration"
	v.BackgroundTransparency = 1
	v.AnchorPoint = Vector2.new(0.5, 0)
	v.Position, v.Size = dim(0.5, 0, 0, y), dim(0, taille, 0, taille)
	v.Ambient = Color3.fromRGB(170, 160, 150)
	v.LightColor = Color3.fromRGB(255, 244, 220)
	v.LightDirection = Vector3.new(-1, -2, -1.5)
	v.Parent = parent
	local m = modele(nom, teinte)
	m.Parent = v
	local cam = Instance.new("Camera")
	cam.FieldOfView = 40
	cam.CFrame = CFrame.lookAt(Vector3.new(0, 3.2, -7.2), Vector3.new(0, 0, 0))
	cam.Parent = v
	v.CurrentCamera = cam
	-- axe de rotation vertical, quelle que soit la première pièce du modèle (la pile de pièces basculait sur le côté)
	m.WorldPivot = CFrame.new()
	table.insert(vignettes, { modele = m, base = CFrame.new(), phase = #vignettes * 0.7 })
	return v
end

local function dispo(): boolean
	return Cadeaux.disponible(etat(), Workspace:GetServerTimeNow(), CFG)
end

-- montant écrit en entier tant qu'il tient dans la carte
local function ecrit(n: number): string
	return if n < 100000 then Donnees.milliers(n) else Donnees.fmt(n)
end

local function fermer()
	local d = fenetre
	if d then
		d.fermer()
	end
end

local ouvrir: () -> boolean
local function maj()
	local s = State.Current
	local e = etat()
	local attend = dispo()
	Hud.cadeau(attend and introFinie(), ouvrir :: any)
	local b = boutons
	if not fenetre or not b then
		return
	end
	-- après le 7e cadeau, le serveur repart déjà à zéro : les sept cartes restent cochées jusqu'au lendemain
	local suivant = if not attend and e.serie == 0 then #CFG.Recompenses + 1 else Cadeaux.prochain(e, CFG)
	for i, c in cartes do
		local aujourdhui = attend and i == suivant
		c.montant.Text = ecrit(Cadeaux.montant(i, if s then s.rebirths or 0 else 0, CFG))
		c.pris.Visible = i < suivant
		c.halo.Visible, c.ruban.Visible = aujourdhui, aujourdhui
		c.echelle.Scale = if aujourdhui then 1.05 else 1
	end
	-- cadeau pris : il n'y a plus rien à remettre à plus tard
	b.recuperer.o.Visible, b.plusTard.o.Visible, b.demain.o.Visible = attend, attend, not attend
end

-- sept cartes illustrées (pièces, cadeau, coffre) ; celle du jour cerclée d'or sous « AUJOURD'HUI », celles déjà prises
-- assombries et cochées. Fermer ne fait rien perdre : le serveur garde le cadeau jusqu'à ce qu'il soit récupéré.
local LARGE, GRANDE, ECART, HAUT = 8.6, 10.4, 0.9, 17 -- rem
local function construire(d: Fenetre.Dialogue)
	fenetre, vue = d, true
	table.clear(cartes)
	table.clear(vignettes)
	Kit.texte(
		d.corps,
		"Un cadeau par jour. Un jour manqué ne fait rien perdre.",
		{ t = 1.25, x = Enum.TextXAlignment.Center },
		{ Name = "Sous", Size = dim(1, 0, 0, 1.7) }
	)
	local total = (#CFG.Recompenses - 1) * ECART
	for _, r in CFG.Recompenses do
		total += if (r :: any).grand then GRANDE else LARGE
	end
	local rang = Kit.zone(d.corps, en((d.l - total) / 2, 3, total, HAUT))
	local x = 0
	for i, r in CFG.Recompenses do
		local grand = (r :: any).grand == true
		local l, h = if grand then GRANDE else LARGE, if grand then HAUT else HAUT - 1.6
		local c = couleur(i)
		local f = creer("Frame", rang, {
			Name = "Carte" .. i,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = dim(0, x + l / 2, 0.5, 0),
			Size = dim(0, l, 0, h),
		})
		x += l + ECART
		Kit.coin(f, 1.1)
		Royaume.degrade(f, 90, 0, c:Lerp(Kit.BLANC, 0.35), 0.5, c, 1, c:Lerp(Royaume.CONTOUR, 0.4))
		Kit.contour(f, 0.2, Royaume.CONTOUR)
		local lisere = Kit.zone(f, { Position = dim(0, 0.2, 0, 0.2), Size = dim(1, -0.4, 1, -0.4) })
		Kit.coin(lisere, 0.9)
		Kit.contour(lisere, 0.12, Royaume.LISERE)
		local halo = Kit.zone(f, {
			Name = "Halo",
			Position = dim(0, -0.3, 0, -0.3),
			Size = dim(1, 0.6, 1, 0.6),
			Visible = false,
		})
		Kit.coin(halo, 1.4)
		Kit.contour(halo, 0.4, hex("ffe45c"))
		vignette(f, (CFG :: any).Cartes[i].image, c:Lerp(Kit.BLANC, 0.15), 2.2, l - 0.4)
		Kit.titre(
			f,
			"Jour " .. i,
			if grand then 1.5 else 1.35,
			{ Name = "Jour", Position = dim(0, 0, 0, 0.7), Size = dim(1, 0, 0, 1.8), ZIndex = 2 },
			{ contour = 0.13, ajuste = true, x = Enum.TextXAlignment.Center }
		)
		local prix = Kit.boite(f, {
			Name = "Prix",
			AnchorPoint = Vector2.new(0.5, 1),
			Position = dim(0.5, 0, 1, -0.75),
			Size = dim(1, -1.3, 0, 2.5),
			ZIndex = 2,
		}, { fond = hex("fff4e0"), coin = 1.1, trait = 0.12 })
		Kit.ligne(prix, 0, Enum.HorizontalAlignment.Center)
		local montant = Kit.pieceMontant(prix, "", if grand then 1.5 else 1.3, { Name = "Montant" })
		local ruban = Kit.plaque(f, "AUJOURD'HUI", hex("ffe45c"), hex("5a2c00"), 1, {
			Name = "Ruban",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = dim(0.5, 0, 0, -0.1),
			ZIndex = 5,
			Visible = false,
		})
		local pris = creer("Frame", f, {
			Name = "Pris",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Royaume.CONTOUR,
			BackgroundTransparency = 0.4,
			ZIndex = 4,
			Visible = false,
		})
		Kit.coin(pris, 1.1)
		Kit.symbole(pris, "ok", 4.6, hex("8dff6a"), {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.45),
		})
		cartes[i] = {
			f = f,
			montant = montant,
			pris = pris,
			halo = halo,
			ruban = ruban,
			echelle = creer("UIScale", f, { Name = "Echelle" }),
		}
	end
	local function bouton(cle: string, t: string, c: string, taille: number, x0: number, l: number, clic: () -> ())
		return Kit.bouton(d.corps, t, { cle = cle, c = c, gros = true, t = taille }, {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = dim(0.5, x0, 1, 0),
			Size = dim(0, l, 0, 4),
		}, clic)
	end
	boutons = {
		recuperer = bouton("Recuperer", "Récupérer", "vert", 1.7, 8, 22, function()
			if dispo() then
				Net.event("Cadeau"):FireServer("reclamer")
			else
				fermer()
			end
		end),
		plusTard = bouton("PlusTard", "Plus tard", "gris", 1.35, -11.5, 15, fermer),
		demain = bouton("Demain", "Reviens demain !", "gris", 1.5, 0, 22, fermer),
	}
	maj()
	if Kit.manette then
		task.defer(Fenetre.viser, d.racine, if dispo() then "Recuperer" else "Demain")
	end
end

-- faux : un menu, une autre fenêtre ou une cinématique occupe l'écran
function ouvrir(): boolean
	return Hud.dialogue({
		titre = "Cadeaux du jour",
		couleur = "compagnons",
		l = 72,
		h = 32,
		construire = construire,
		ferme = function()
			fenetre, boutons = nil, nil
			table.clear(cartes)
			table.clear(vignettes)
		end,
	})
end

-- jamais par-dessus l'action : ni pendant un vol, ni pendant une poursuite, ni avec un œuf porté
local function calme(): boolean
	return lp:GetAttribute("Monture") == nil
		and lp:GetAttribute("EnVol") == nil
		and lp:GetAttribute("Poursuite") == nil
		and lp:GetAttribute("CarryingEgg") ~= true
end

-- ouverture automatique : une fois par session, après l'introduction, si un cadeau attend
local function essayerOuvrir()
	if not introFinie() then
		introJouee = true
		return
	end
	if dejaOuvert or introJouee or not State.Current then
		return -- après l'introduction, le cadeau attend sur sa case du HUD : la fenêtre ne coupe pas le jeu
	end
	if dispo() then
		dejaOuvert = true
		task.spawn(function()
			-- attend un moment calme (2 s minimum), écran libre ; si l'action reprend, la fenêtre se ferme seule
			repeat
				task.wait(2)
			until vue or not dispo() or (calme() and ouvrir()) -- F324 : déjà vue, elle ne revient pas toute seule
		end)
	end
end

function CadeauxFx.ouvrir()
	ouvrir()
end

-- gerbe de pièces qui jaillit de la carte (récompense visible, sans texte)
local function gerbe(d: Fenetre.Dialogue, c: Frame)
	local centre = c.AbsolutePosition + c.AbsoluteSize / 2 - d.racine.AbsolutePosition
	for k = 1, 14 do
		local p = creer("Frame", d.racine, {
			Name = "Eclat",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(22, 22),
			Position = UDim2.fromOffset(centre.X, centre.Y),
			BackgroundColor3 = ORP,
			ZIndex = 10,
		})
		creer("UICorner", p, { CornerRadius = UDim.new(0.5, 0) })
		creer("UIStroke", p, { Color = Color3.fromRGB(150, 90, 0), Thickness = 2 })
		local a = (k / 14) * math.pi * 2
		TweenService:Create(p, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Position = UDim2.fromOffset(centre.X + math.cos(a) * 160, centre.Y + math.sin(a) * 120 - 60),
			BackgroundTransparency = 1,
		}):Play()
		task.delay(0.75, p.Destroy, p)
	end
end

function CadeauxFx.start()
	-- les illustrations tournent doucement et flottent, seulement quand la fenêtre est visible
	RunService.RenderStepped:Connect(function()
		if not fenetre then
			return
		end
		local t = os.clock()
		for _, v in vignettes do
			v.modele:PivotTo(
				v.base * CFrame.new(0, 0.15 * math.sin(t * 2 + v.phase), 0) * CFrame.Angles(0, t * 0.8 + v.phase, 0)
			)
		end
	end)
	State.Changed.Event:Connect(function()
		maj()
		essayerOuvrir()
	end)
	lp:GetAttributeChangedSignal("IntroEtape"):Connect(function()
		maj()
		essayerOuvrir()
	end)
	for _, nom in { "Monture", "EnVol", "Poursuite", "CarryingEgg" } do
		lp:GetAttributeChangedSignal(nom):Connect(function()
			if fenetre and not calme() then
				fermer() -- le cadeau reste à récupérer plus tard (case du HUD)
			end
		end)
	end
	lp:GetAttributeChangedSignal("CadeauRecu"):Connect(function()
		local d, c = fenetre, cartes[(lp:GetAttribute("CadeauRecu") :: number?) or 1]
		if not d or not c then
			return
		end
		c.echelle.Scale = 1.3
		TweenService:Create(c.echelle, TweenInfo.new(0.4, Enum.EasingStyle.Back), { Scale = 1 }):Play()
		gerbe(d, c.f)
		task.delay(1.4, function()
			if fenetre == d then
				fermer()
			end
		end)
	end)
	maj()
	essayerOuvrir()
end

return CadeauxFx
