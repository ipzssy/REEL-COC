--!strict
-- Composants « Royaume draconique » (phase 2, intégration contrôlée — maquettes V2 validées le 2026-12-15).
-- Traduction de tools/maquettes_v2/v2.css en éléments Roblox réutilisables : on ne reconstruit pas chaque menu, on
-- remplace ses briques. Trois matières : pierre sculptée et or (cadres), parchemin et cuir (contenus), cristaux et
-- magie (gemmes, raretés hautes).
--
-- Royaume.dans(f) applique la palette au Kit le temps de f : tout ce que f construit avec le Kit (textes, boutons,
-- boîtes) prend les couleurs du Royaume. Les clics des boutons créés ainsi gardent la palette (Kit.portee).
-- Réglage : GameConfig.UI (PROVISOIRE). Theme = "GrandCiel" désactive tout.
local GameConfig = require(game.ReplicatedStorage.Shared.Config.GameConfig)
local Kit = require(script.Parent.Kit)

local px, dim, creer = Kit.px, Kit.dim, Kit.creer
local hex = Color3.fromHex
local k = ColorSequenceKeypoint.new

local Royaume = {}

local CFG = (GameConfig :: any).UI or {}
Royaume.actif = CFG.Theme == "Royaume"

-- écran passé au nouveau style ? (les autres restent en « Grand Ciel » jusqu'à validation)
function Royaume.ecran(id: string): boolean
	return Royaume.actif and (CFG.EcransRoyaume or {})[id] == true
end
function Royaume.matiere(id: string): string?
	return if Royaume.ecran(id) then (CFG.Matieres or {})[id] or "parchemin" else nil
end

-- ===== palette =====
Royaume.CONTOUR = hex("2a1406")
Royaume.OR_CLAIR, Royaume.OR, Royaume.OR_SOMBRE = hex("fff3a6"), hex("ffc93a"), hex("b86400")
Royaume.LISERE = hex("ffcf4a")

-- mêmes clés que le Kit ; les boutons ont trois teintes (haut, milieu, bas) en plus de la lèvre
local PALETTE: { [string]: any } = {
	ENCRE = hex("2a1406"),
	PAPIER = hex("f6e7c6"),
	PUITS = hex("ead4a4"),
	TRAIT = hex("b8955a"),
	SOURD = hex("6b4a2a"),
	BLANC = hex("fffaf0"),
	PLUS = hex("2f7a12"),
	MOINS = hex("b0241c"),
	-- milieu, lèvre, texte (false : blanc cerclé), haut, bas
	BOUTONS = {
		vert = { hex("4fd23a"), hex("0f5a14"), false, hex("b4ff7a"), hex("239a26") } :: { any },
		bleu = { hex("3aa8f0"), hex("0c2f7a"), false, hex("9ae8ff"), hex("1c62c8") } :: { any },
		jaune = { hex("ffbd2a"), hex("8a4a00"), false, hex("ffe98a"), hex("e08a0a") } :: { any },
		rouge = { hex("f2463a"), hex("5a0a0e"), false, hex("ffa08a"), hex("b4141e") } :: { any },
		rose = { hex("e0337a"), hex("5e0a30"), false, hex("ff9ac4"), hex("a8185a") } :: { any },
		violet = { hex("a456f0"), hex("36106a"), false, hex("e2b4ff"), hex("6a24c0") } :: { any },
		blanc = { hex("f3e2c4"), hex("7a5a36"), hex("3a2210"), hex("fff8ea"), hex("d6b075") } :: { any },
		gris = { hex("9a958c"), hex("3a3732"), false, hex("c8c4bc"), hex("6e6a62") } :: { any },
	},
}
local CHAMPS = { "ENCRE", "PAPIER", "PUITS", "TRAIT", "SOURD", "BLANC", "PLUS", "MOINS", "BOUTONS" }
local profondeur = 0
local sauve: { [string]: any } = {}

function Royaume.dans(f: () -> ())
	if not Royaume.actif then
		f()
		return
	end
	local K = Kit :: any
	if profondeur == 0 then
		for _, c in CHAMPS do
			sauve[c] = K[c]
			K[c] = PALETTE[c]
		end
		K.theme = "royaume"
	end
	profondeur += 1
	local ok, err = pcall(f :: any)
	profondeur -= 1
	if profondeur == 0 then
		for _, c in CHAMPS do
			K[c] = sauve[c]
		end
		K.theme = nil
	end
	if not ok then
		error(err, 0)
	end
end
Kit.portee = Royaume.dans

-- ===== matières =====
local function degrade(o: GuiObject, rot: number, ...: any): UIGradient
	local v, pts = { ... }, {}
	for i = 1, #v, 2 do
		table.insert(pts, k(v[i], v[i + 1]))
	end
	o.BackgroundColor3 = Color3.new(1, 1, 1)
	return creer("UIGradient", o, { Rotation = rot, Color = ColorSequence.new(pts) })
end
Royaume.degrade = degrade

-- intérieur des panneaux : une personnalité par menu
Royaume.MATIERES = {
	antre = { hex("2f6a66"), hex("1b3a42"), hex("0f1f2a") }, -- dragons : grotte aux reflets d'eau
	forge = { hex("3c3a40"), hex("23212a"), hex("18161c") }, -- améliorations : métal et braise
	parchemin = { hex("fff6dc"), hex("f1d9a6"), hex("d6b075") }, -- grimoire, index
	marche = { hex("fff0c8"), hex("f2d39a"), hex("d9a85e") }, -- boutique
	autel = { hex("2a1a66"), hex("1a1446"), hex("0c0a24") }, -- magie, mutations
} :: { [string]: { Color3 } }
Royaume.GEMMES = {
	antre = hex("3ae0ff"),
	forge = hex("ff7a2a"),
	parchemin = hex("e0337a"),
	marche = hex("ffc93a"),
	autel = hex("a456f0"),
} :: { [string]: Color3 }

-- pierre sculptée (anneau des panneaux) ; teinte : haut, milieu, bas
function Royaume.pierre(o: GuiObject, teinte: { Color3 }?)
	local t = teinte or { hex("8d8478"), hex("5b5247"), hex("3e372f") }
	degrade(o, 90, 0, t[1], 0.6, t[2], 1, t[3])
end

-- petit losange d'or (rivets des coins, gemmes)
function Royaume.losange(parent: Instance, taille: number, couleur: Color3?, p: Kit.Props?): Frame
	local f = creer("Frame", parent, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = dim(0, taille, 0, taille),
		Rotation = 45,
		ZIndex = 3,
	})
	Kit.coin(f, taille * 0.18)
	if couleur then
		degrade(f, 90, 0, couleur:Lerp(Color3.new(1, 1, 1), 0.55), 0.5, couleur, 1, couleur:Lerp(Color3.new(), 0.45))
	else
		degrade(f, 90, 0, Royaume.OR_CLAIR, 0.5, Royaume.OR, 1, Royaume.OR_SOMBRE)
	end
	Kit.contour(f, 0.12, Royaume.CONTOUR)
	for c, v in Kit.props(p) do
		(f :: any)[c] = v
	end
	return f
end

-- Habille un panneau existant : anneau de pierre, rivets d'or aux coins, intérieur de la matière (renvoyé).
-- marge : épaisseur de l'anneau (rem) ; haut : place gardée en haut pour le titre (rem).
local V2 = Kit.InterfaceV2
-- CQ intégration V2 : vrai cadre des maquettes (anneau de pierre sculptée, liseré d'or, intérieur de la matière),
-- en image 9 tranches, avec les quatre coins en aile de dragon et la pointe sertie d'une gemme.
-- f = pixels d'écran par pixel CSS de la maquette (l'anneau de 14 px CSS mesure « marge » rem).
local function cadreV2(p: Frame, matiere: string, marge: number, haut: number): Frame?
	local nom = "panneau_" .. matiere
	if not V2[nom] then
		nom = "panneau_parchemin"
	end
	if not V2[nom] then
		return nil
	end
	local f = px(marge) / 14
	p.BackgroundTransparency = 1
	p.ClipsDescendants = false
	local trait = p:FindFirstChildOfClass("UIStroke")
	if trait then
		trait.Enabled = false
	end
	Kit.tranches(p, nom, f / 2, {
		Name = "CadreV2",
		Position = UDim2.fromOffset(-4 * f, -4 * f),
		Size = UDim2.new(1, 8 * f, 1, 20 * f),
		ZIndex = 1,
	})
	local int = creer("Frame", p, {
		Name = "Interieur",
		BackgroundTransparency = 1,
		Position = dim(0, marge, 0, haut),
		Size = dim(1, -2 * marge, 1, -haut - marge),
		ZIndex = 1,
	})
	local c = 92 * f
	local COINS: { { any } } = {
		{ "hg", Vector2.new(0, 0) },
		{ "hd", Vector2.new(1, 0) },
		{ "bg", Vector2.new(0, 1) },
		{ "bd", Vector2.new(1, 1) },
	}
	for _, x in COINS do
		local nomC: string, pos: Vector2 = x[1], x[2]
		local r = V2["coin_" .. nomC]
		if r then
			creer("ImageLabel", p, {
				Name = "Coin_" .. nomC,
				BackgroundTransparency = 1,
				Image = r.id,
				AnchorPoint = pos,
				Position = UDim2.new(
					pos.X,
					if pos.X == 0 then -22 * f else 22 * f,
					pos.Y,
					if pos.Y == 0 then -22 * f else 22 * f
				),
				Size = UDim2.fromOffset(c, c),
				ZIndex = 4,
			})
		end
	end
	if V2.pointe then
		creer("ImageLabel", p, {
			Name = "Pointe",
			BackgroundTransparency = 1,
			Image = V2.pointe.id,
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 1, -36 * f),
			Size = UDim2.fromOffset(110 * f, 70 * f),
			ZIndex = 4,
		})
	end
	return int
end

function Royaume.habiller(p: Frame, matiere: string, marge: number, haut: number): Frame
	local v2 = cadreV2(p, matiere, marge, haut)
	if v2 then
		return v2
	end
	Royaume.pierre(p)
	local trait = p:FindFirstChildOfClass("UIStroke")
	if trait then
		trait.Color = Royaume.CONTOUR
	end
	-- grain de la pierre : écailles très légères
	Kit.ecailles(p, 2, 0.9)
	local m = Royaume.MATIERES[matiere] or Royaume.MATIERES.parchemin
	local int = creer("Frame", p, {
		Name = "Interieur",
		Position = dim(0, marge, 0, haut),
		Size = dim(1, -2 * marge, 1, -haut - marge),
		ZIndex = 1,
	})
	Kit.coin(int, 1.4)
	degrade(int, 90, 0, m[1], 0.45, m[2], 1, m[3])
	Kit.contour(int, 0.24, Royaume.LISERE)
	-- second liseré, brun, juste à l'intérieur de l'or
	local l2 = creer("Frame", int, {
		Name = "Lisere",
		BackgroundTransparency = 1,
		Position = dim(0, 0.24, 0, 0.24),
		Size = dim(1, -0.48, 1, -0.48),
	})
	Kit.coin(l2, 1.2)
	Kit.contour(l2, 0.14, hex("8a4a10"))
	if matiere == "forge" then -- lueur de braise au pied du panneau
		local b = creer("Frame", int, {
			Name = "Braise",
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.fromScale(0.5, 1),
			Size = UDim2.fromScale(1, 0.45),
			BackgroundColor3 = hex("ff7a2a"),
		})
		Kit.coin(b, 1.4)
		creer("UIGradient", b, { Rotation = 90, Transparency = NumberSequence.new(1, 0.55) })
	elseif matiere == "antre" then -- reflet d'eau en haut
		local b = creer("Frame", int, {
			Name = "Reflet",
			Size = UDim2.fromScale(1, 0.4),
			BackgroundColor3 = hex("7fe8e0"),
		})
		Kit.coin(b, 1.4)
		creer("UIGradient", b, { Rotation = 90, Transparency = NumberSequence.new(0.8, 1) })
	end
	for _, c in { Vector2.new(0, 0), Vector2.new(1, 0), Vector2.new(0, 1), Vector2.new(1, 1) } do
		Royaume.losange(p, 1.3, nil, {
			Name = "Rivet",
			Position = UDim2.new(
				c.X,
				if c.X == 0 then px(marge * 0.5) else -px(marge * 0.5),
				c.Y,
				if c.Y == 0 then px(marge * 0.5) else -px(marge * 0.5)
			),
		})
	end
	return int
end

-- Ruban de titre : couleur du menu, liseré d'or, pointes aux deux bouts, gemme. Largeur selon le texte.
-- Disposition : [pointe][bande][pointe] dans une ligne ; chaque pointe est un losange sombre glissé sous la bande.
local function cleMenu(couleur: Color3): string?
	for c, v in Kit.MENU do
		if v == couleur then
			return c
		end
	end
	return nil
end
-- gabarit : titre le plus long du groupe d'onglets ; le ruban garde sa largeur d'une page à l'autre (audit F27)
-- largeur du ruban (pixels) : calculée, jamais automatique. Des morceaux étirés dans un cadre à taille automatique
-- s'agrandissent l'un l'autre et poussaient les onglets hors de la fenêtre. Au moins les deux têtes et un peu de bande.
function Royaume.largeurRuban(titre: string, t: number, h: number, gabarit: string?): number
	local hp = px(h * 1.25)
	local css = hp / 72 -- pixels d'écran par pixel CSS (ruban 930 × 144 = 72 px CSS de haut à ×2)
	local function largeur(texte: string): number
		return math.ceil(Kit.mesure(texte, t, "titre").X * 1.02 + 2 * 118 * 0.75 * css)
	end
	return math.max(hp * 3.6, largeur(titre), if gabarit then largeur(gabarit) else 0)
end
function Royaume.ruban(
	parent: Instance,
	titre: string,
	couleur: Color3,
	t: number,
	h: number,
	p: Kit.Props?,
	gabarit: string?
): Frame
	local cle = cleMenu(couleur)
	local res = if cle then V2["ruban_" .. cle] else nil
	if res then -- CQ intégration V2 : le vrai ruban des maquettes, têtes de dragon aux deux bouts
		local hp = px(h * 1.25)
		local css = hp / 72 -- pixels d'écran par pixel CSS (ruban 930 × 144 = 72 px CSS de haut à ×2)
		local lr = Royaume.largeurRuban(titre, t, h, gabarit)
		local r = Kit.zone(nil :: any, { Name = "Ruban", Size = UDim2.fromOffset(lr, hp), ZIndex = 3 })
		-- audit F33 : une image en neuf tranches affichée plus petite que son original est ROGNÉE par Roblox (têtes de
		-- dragon coupées en bas, titre posé sur le bord). Trois morceaux étirés gardent le dessin entier.
		local bande = Kit.zone(r, { Name = "Bande", ZIndex = 3 })
		local tr = res.tranche or { 225, 0, 705, 144 }
		local long, haut = res.taille[1], res.taille[2]
		-- morceaux : début et largeur dans l'image, position et largeur à l'écran
		local ech = haut / hp
		local morceaux: { { number } }
		if lr * ech <= long then
			-- titre court : deux moitiés nettes. La bande du milieu, écrasée dans 30 pixels, devenait un pavé gris (F91)
			local g = math.round(lr / 2)
			local wg, wd = math.floor(g * ech), math.floor((lr - g) * ech)
			morceaux = { { 0, wg, 0, g }, { long - wd, wd, g, lr - g } }
		else
			local bg, bd = math.round(tr[1] / ech), math.round((long - tr[3]) / ech)
			morceaux = {
				{ 0, tr[1], 0, bg },
				{ tr[1], tr[3] - tr[1], bg, lr - bg - bd },
				{ tr[3], long - tr[3], lr - bd, bd },
			}
		end
		for i, m in morceaux do
			creer("ImageLabel", bande, {
				Name = "Morceau" .. i,
				BackgroundTransparency = 1,
				Image = res.id,
				ImageRectOffset = Vector2.new(m[1], 0),
				ImageRectSize = Vector2.new(m[2], haut),
				Position = UDim2.fromOffset(m[3], 0),
				Size = UDim2.new(0, m[4], 1, 0),
				ZIndex = 3,
			})
		end
		local contenu = Kit.zone(r, { Name = "Contenu", Size = UDim2.fromScale(1, 0.75), ZIndex = 4 })
		creer("UIPadding", contenu, { PaddingTop = UDim.new(0, 6 * 0.75 * css) })
		Kit.ligne(contenu, 0.5, Enum.HorizontalAlignment.Center)
		Kit.titre(contenu, titre, t, { Name = "Titre", LayoutOrder = 2, ZIndex = 4 }, { contour = 0.13 })
		for c, v in Kit.props(p) do
			(r :: any)[c] = v
		end
		r.Parent = parent
		return r
	end
	local r = Kit.zone(nil :: any, {
		Name = "Ruban",
		Size = dim(0, 0, 0, h),
		AutomaticSize = Enum.AutomaticSize.X,
		ZIndex = 3,
	})
	Kit.ligne(r, -h * 0.3)
	local sombre = couleur:Lerp(Royaume.CONTOUR, 0.55)
	local function pointe(ordre: number, gauche: boolean)
		local z = Kit.zone(r, { Name = "Pointe", LayoutOrder = ordre, Size = dim(0, h * 0.55, 0, h), ZIndex = 2 })
		local pt = creer("Frame", z, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(if gauche then 0.75 else 0.25, 0.62),
			Size = dim(0, h * 0.62, 0, h * 0.62),
			Rotation = 45,
			BackgroundColor3 = sombre,
			ZIndex = 2,
		})
		Kit.contour(pt, 0.18, Royaume.CONTOUR)
	end
	pointe(1, true)
	local bande = creer("Frame", r, {
		Name = "Bande",
		LayoutOrder = 2,
		Size = dim(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		ZIndex = 3,
	})
	Kit.coin(bande, 0.9)
	degrade(bande, 90, 0, couleur:Lerp(Color3.new(1, 1, 1), 0.35), 0.5, couleur, 1, couleur:Lerp(Royaume.CONTOUR, 0.4))
	Kit.contour(bande, 0.2, Royaume.CONTOUR)
	local l = creer("Frame", bande, {
		Name = "Lisere",
		BackgroundTransparency = 1,
		Position = dim(0, 0.22, 0, 0.22),
		Size = dim(1, -0.44, 1, -0.44),
		ZIndex = 3,
	})
	Kit.coin(l, 0.7)
	Kit.contour(l, 0.13, Royaume.LISERE)
	-- la gemme et le titre vivent dans leur propre rangée : un UIListLayout placé sur la bande rangerait aussi le
	-- liseré (cadre à l'échelle) et repousserait le titre hors de l'écran (défaut vu dans Studio le 2026-12-15)
	local contenu = Kit.zone(bande, {
		Name = "Contenu",
		Size = dim(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		ZIndex = 4,
	})
	Kit.marge(contenu, 1.4, 0)
	Kit.ligne(contenu, 0.5, Enum.HorizontalAlignment.Center)
	Royaume.losange(contenu, 1.1, Royaume.LISERE, {
		Name = "Gemme",
		LayoutOrder = 1,
		AnchorPoint = Vector2.new(0, 0),
		Position = UDim2.new(),
		ZIndex = 4,
	})
	Kit.titre(contenu, titre, t, { Name = "Titre", LayoutOrder = 2, ZIndex = 4 }, { contour = 0.13 })
	pointe(3, false)
	for c, v in Kit.props(p) do
		(r :: any)[c] = v
	end
	r.Parent = parent
	return r
end

-- Plaque de ressource du HUD : bois teinté violet, liseré d'or, bords arrondis.
function Royaume.plaque(parent: Instance, p: Kit.Props, rayon: number): Frame
	local f = creer("Frame", nil, {})
	for c, v in p do
		(f :: any)[c] = v
	end
	if V2.plaque then -- CQ intégration V2 : plaque de bois violet à liseré d'or des maquettes (9 tranches)
		f.BackgroundTransparency = 1
		local img = Kit.tranches(f, "plaque", 1, { Name = "PlaqueV2", Size = UDim2.new(1, 0, 1, px(0.3)), ZIndex = -1 })
		local function ech()
			img.SliceScale = math.max(0.05, f.AbsoluteSize.Y / 108)
		end
		f:GetPropertyChangedSignal("AbsoluteSize"):Connect(ech)
		task.defer(ech)
		f.Parent = parent
		return f
	end
	Kit.coin(f, rayon)
	degrade(f, 90, 0, hex("5a4872"), 0.5, hex("3a2c50"), 1, hex("2a1e3a"))
	Kit.contour(f, 0.22, Royaume.CONTOUR)
	local l = creer("Frame", f, {
		Name = "Lisere",
		BackgroundTransparency = 1,
		Position = dim(0, 0.2, 0, 0.2),
		Size = dim(1, -0.4, 1, -0.4),
	})
	Kit.coin(l, math.max(0.3, rayon - 0.2))
	Kit.contour(l, 0.15, Royaume.LISERE)
	f.Parent = parent
	return f
end

-- ===== case V3 du HUD (maquettes UI/maquettes_hud_v3, PROPOSITION 2026-12-17) =====
-- V253 (2026-12-17, demande du propriétaire « alléger les cadres des boutons ») : cadre LÉGER. Plus d'anneau de fer ni
-- de cornières ; un contour sombre fin, un liseré d'or mince, l'émail occupe 90 % de la case, ombre plus douce : l'icône
-- respire. Image UI/cadres_v3/export/case_<émail>_v2.png si elle est téléversée (Config/IconesV3.Cadres,
-- clés case_<émail>_v2), sinon le même dessin par code (UIGradient, UIStroke, UICorner) : jamais d'image vide.
-- Les anciennes cases lourdes (case_<émail>.png, ids conservés dans IconesV3.Cadres) ne sont plus utilisées.
-- Émail de chaque bouton : celui des maquettes V3.
Royaume.EMAUX_HUD = {
	index = "bleu",
	rebirth = "violet",
	monture = "vert",
	reglages = "orange",
	sac = "orange",
	dragons = "rouge",
	lezards = "vert",
	oeufs = "or",
	ameliorer = "violet",
	cadeau = "rose",
} :: { [string]: string }
-- haut (clair), milieu, bas (sombre) de chaque émail ; repris des PNG case_*.png
Royaume.EMAUX = {
	bleu = { hex("9ae8ff"), hex("3aa8f0"), hex("1c56b8") },
	vert = { hex("c4ffa0"), hex("5fd24a"), hex("1f8a26") },
	rouge = { hex("ffb4a0"), hex("f2564a"), hex("a8141e") },
	orange = { hex("ffe0a0"), hex("ff9a2a"), hex("c4500a") },
	violet = { hex("f0c4ff"), hex("b46af0"), hex("5a1eb0") },
	["or"] = { hex("fff6b0"), hex("ffd03a"), hex("d08a0a") },
	rose = { hex("ffc4dc"), hex("f0568f"), hex("b01a5a") }, -- cadeau du jour (audit F304) : dessiné, sans image
} :: { [string]: { Color3 } }
Royaume.FER = { hex("f2f5f8"), hex("a8b0bc"), hex("4e5560") }
-- émail le plus proche d'une couleur de menu (boutons sans émail attitré)
local function emailProche(c: Color3): string
	local meilleur, d = "or", math.huge
	for nom, e in Royaume.EMAUX do
		local m = e[2]
		local v = (m.R - c.R) ^ 2 + (m.G - c.G) ^ 2 + (m.B - c.B) ^ 2
		if v < d then
			meilleur, d = nom, v
		end
	end
	return meilleur
end
-- émail neutre des boutons indisponibles (transport d'un œuf, zone sauvage fermée la nuit)
Royaume.EMAIL_ETEINT = { hex("d2cec6"), hex("9a958c"), hex("625e57") }
Royaume.OR_ETEINT = { hex("e6e2da"), hex("b4aea4"), hex("7a746a") }
-- Réglages du cadre léger (PROPOSITION V253), en fraction du côté (case) ou de la hauteur (bouton de navigation)
Royaume.LEGER = {
	rayon = 0.16, -- arrondi extérieur
	lisere = 0.045, -- épaisseur du liseré d'or
	contour = 0.1, -- trait sombre extérieur (rem)
	contourEmail = 0.05, -- trait sombre intérieur (rem), à demi transparent
	ombre = 0.03, -- décalage de l'ombre
	ombreTransparence = 0.8,
	reflet = 0.62, -- transparence du reflet vitré (0 = blanc plein)
}

-- Cadre léger commun aux cases du HUD et aux boutons Accueil / Sauvage : ombre douce, liseré d'or mince, émail.
-- cote : longueur de référence (côté de la case ou hauteur du bouton), en rem. Renvoie l'or et l'émail (couleurs
-- modifiables ensuite par Royaume.teinter).
local function cadreLeger(b: GuiObject, cote: number, email: { Color3 }): (Frame, Frame)
	local L = Royaume.LEGER
	local ombre = creer("Frame", b, {
		Name = "Ombre",
		Position = dim(0, 0, 0, cote * L.ombre),
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Royaume.CONTOUR,
		BackgroundTransparency = L.ombreTransparence,
		ZIndex = 1,
	})
	Kit.coin(ombre, cote * L.rayon)
	local orl = creer("Frame", b, { Name = "Or", Size = UDim2.fromScale(1, 1), ZIndex = 2 })
	Kit.coin(orl, cote * L.rayon)
	degrade(orl, 90, 0, Royaume.OR_CLAIR, 0.5, Royaume.OR, 1, Royaume.OR_SOMBRE)
	Kit.contour(orl, L.contour, Royaume.CONTOUR)
	local m = cote * L.lisere
	local emaille = creer("Frame", orl, {
		Name = "Email",
		Position = dim(0, m, 0, m),
		Size = dim(1, -2 * m, 1, -2 * m),
		ZIndex = 2,
	})
	Kit.coin(emaille, cote * (L.rayon - L.lisere * 0.6))
	degrade(emaille, 90, 0, email[1], 0.5, email[2], 1, email[3])
	local c = Kit.contour(emaille, L.contourEmail, Royaume.CONTOUR)
	c.Transparency = 0.35
	-- reflet vitré, discret, en haut de l'émail
	local reflet = creer("Frame", emaille, {
		Name = "Reflet",
		Position = dim(0.08, 0, 0, cote * 0.025),
		Size = dim(0.84, 0, 0.34, 0),
		BackgroundTransparency = L.reflet,
		ZIndex = 2,
	})
	Kit.coin(reflet, cote * 0.06)
	creer("UIGradient", reflet, { Rotation = 90, Transparency = NumberSequence.new(0.2, 1) })
	return orl, emaille
end
-- change les couleurs d'un cadre léger (or ou or éteint, émail)
function Royaume.teinter(orl: Frame, emaille: Frame, email: { Color3 }, eteint: boolean?)
	local o = if eteint then Royaume.OR_ETEINT else { Royaume.OR_CLAIR, Royaume.OR, Royaume.OR_SOMBRE }
	local go, ge = orl:FindFirstChildOfClass("UIGradient"), emaille:FindFirstChildOfClass("UIGradient")
	if go then
		go.Color = ColorSequence.new({ k(0, o[1]), k(0.5, o[2]), k(1, o[3]) })
	end
	if ge then
		ge.Color = ColorSequence.new({ k(0, email[1]), k(0.5, email[2]), k(1, email[3]) })
	end
end

function Royaume.caseV3(
	parent: Instance,
	cle: string,
	icone: string,
	nom: string,
	couleur: Color3,
	ordre: number,
	t: number,
	clic: () -> ()
): ((string?) -> (), TextButton)
	local email = Royaume.EMAUX_HUD[cle] or emailProche(couleur)
	local e = Royaume.EMAUX[email]
	local b = creer("TextButton", nil, {
		Name = cle,
		Text = "",
		LayoutOrder = ordre,
		Size = dim(0, t, 0, t),
		BackgroundTransparency = 1,
	})
	b:SetAttribute("Email", email)
	local image = Kit.IconesV3.cadre("case_" .. email .. "_v2")
	if image then
		local ombre = creer("Frame", b, {
			Name = "Ombre",
			Position = dim(0, 0, 0, t * Royaume.LEGER.ombre),
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Royaume.CONTOUR,
			BackgroundTransparency = 1, -- l'ombre douce est dans l'image
			ZIndex = 1,
		})
		Kit.coin(ombre, t * Royaume.LEGER.rayon)
		creer("ImageLabel", b, {
			Name = "CaseV3",
			BackgroundTransparency = 1,
			Image = image.id,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 2,
		})
	else
		cadreLeger(b, t, e)
	end
	-- icône : 70 % de la case, centrée, à 9 % du haut (l'émail plus large la laisse respirer)
	Kit.icone(b, icone, t * 0.7, {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = dim(0.5, 0, 0.09, 0),
		ZIndex = 4,
	})
	-- nom à cheval sur le bord bas (texte 20 % de la case, au moins le minimum du Kit)
	Kit.titre(b, nom, t * 0.2, {
		Name = "Nom",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = dim(0.5, 0, 1, t * 0.08),
		Size = dim(1, 1, 0, t * 0.3),
		ZIndex = 5,
	}, { contour = 0.12, ajuste = true, x = Enum.TextXAlignment.Center })
	Kit.cliquable(b, cle, clic)
	b.Parent = parent
	return Kit.pastille(b), b
end

-- Bouton de navigation V3 (Accueil, Sauvage), V253 : même famille que les cases (cadre léger, liseré d'or, émail
-- des maquettes), icône V3 à gauche et nom à droite. Mêmes fonctions que Kit.bouton pour le HUD : couleur(nom) avec
-- « bleu », « vert », … (émail) ou « gris » (indisponible : émail de pierre, liseré éteint, texte et icône atténués) ;
-- icone(cle) (« cad » = cadenas). h : hauteur du bouton en rem ; tt : taille du texte en rem.
function Royaume.navV3(
	parent: Instance,
	cle: string,
	nom: string,
	o: { c: string, i: string?, h: number, tt: number },
	p: { [string]: any },
	clic: () -> ()
): Kit.Bouton
	local h = o.h
	local b = creer("TextButton", nil, {
		Text = "",
		BackgroundTransparency = 1,
		AutoButtonColor = false,
	})
	for kk, v in p do
		b[kk] = v
	end
	local orl, emaille = cadreLeger(b, h, Royaume.EMAUX[o.c] or Royaume.EMAUX.bleu)
	local contenu = Kit.zone(b, { Name = "Contenu", ZIndex = 4 })
	Kit.ligne(contenu, 0.45, Enum.HorizontalAlignment.Center)
	local lab = Kit.titre(contenu, nom, o.tt, { LayoutOrder = 2, Name = "Texte", ZIndex = 5 }, { contour = 0.11 })
	local ic: GuiObject? = nil
	-- petit téléphone : l'icône rétrécit pour que le mot reste dans son cadre (« Sauvage » en touchait le bord)
	local libre = (if p.Size then p.Size.X.Offset / Kit.rem else 100) - Kit.mesure(nom, o.tt, "titre").X / Kit.rem
	local hi = math.clamp(libre - 0.45 - 1.4, h * 0.45, h * 0.78)
	local eteint = false
	local self: Kit.Bouton = { o = b } :: any
	function self.couleur(n: string)
		eteint = n == "gris" or Royaume.EMAUX[n] == nil
		Royaume.teinter(orl, emaille, if eteint then Royaume.EMAIL_ETEINT else Royaume.EMAUX[n], eteint)
		b:SetAttribute("Etat", if eteint then "indisponible" else "disponible")
		lab.TextTransparency = if eteint then 0.2 else 0
		if ic and ic:IsA("ImageLabel") then
			ic.ImageTransparency = if eteint then 0.3 else 0
		end
	end
	function self.texte(v: string)
		lab.Text = v
		lab.Visible = v ~= ""
	end
	function self.prix(_v: string?) end
	function self.icone(n: string?)
		if ic then
			ic:Destroy()
			ic = nil
		end
		if n then
			local i = Kit.picto(contenu, n, hi, Kit.BLANC, { LayoutOrder = 1, ZIndex = 5 })
			i:SetAttribute("Cle", n)
			if eteint then
				i.ImageTransparency = 0.3
			end
			ic = i
		end
	end
	self.couleur(o.c)
	if o.i then
		self.icone(o.i)
	end
	Kit.cliquable(b, cle, clic)
	b.Parent = parent
	return self
end

-- Écusson du HUD (bouton de menu) : blason à pointe, couleur du menu, liseré d'or, icône, nom.
-- Renvoie le réglage de la pastille et le bouton. Interrupteur IconesV3 actif : case V3 (ci-dessus).
function Royaume.ecusson(
	parent: Instance,
	cle: string,
	icone: string,
	nom: string,
	couleur: Color3,
	ordre: number,
	t: number,
	clic: () -> ()
): ((string?) -> (), TextButton)
	if Kit.IconesV3.Actif then
		return Royaume.caseV3(parent, cle, icone, nom, couleur, ordre, t, clic)
	end
	local b = creer("TextButton", nil, {
		Text = "",
		LayoutOrder = ordre,
		Size = dim(0, t, 0, t * 1.04),
		BackgroundTransparency = 1,
	})
	-- pointe (derrière le corps)
	local pointe = creer("Frame", b, {
		Name = "Pointe",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.74),
		Size = dim(0, t * 0.5, 0, t * 0.5),
		Rotation = 45,
		ZIndex = 1,
	})
	Kit.coin(pointe, t * 0.06)
	degrade(pointe, 45, 0, couleur, 1, couleur:Lerp(Royaume.CONTOUR, 0.45))
	Kit.contour(pointe, 0.2, Royaume.CONTOUR)
	local corps = creer("Frame", b, {
		Name = "Face",
		Size = dim(1, 0, 0, t * 0.76),
		ZIndex = 2,
	})
	Kit.coin(corps, t * 0.2)
	degrade(corps, 90, 0, couleur:Lerp(Color3.new(1, 1, 1), 0.4), 0.55, couleur, 1, couleur:Lerp(Royaume.CONTOUR, 0.3))
	Kit.contour(corps, 0.2, Royaume.CONTOUR)
	local l = creer("Frame", corps, {
		Name = "Lisere",
		BackgroundTransparency = 1,
		Position = dim(0, 0.22, 0, 0.22),
		Size = dim(1, -0.44, 1, -0.44),
		ZIndex = 2,
	})
	Kit.coin(l, t * 0.16)
	Kit.contour(l, 0.14, Royaume.LISERE)
	Kit.ecailles(corps, t * 0.2, 0.75)
	local ti = t * 0.62
	Kit.icone(b, icone, ti, {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = dim(0.5, 0, 0, -t * 0.08),
		ZIndex = 3,
	})
	Kit.titre(b, nom, math.min(1.05, t * 0.19), {
		Name = "Nom",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = dim(0.5, 0, 1, -t * 0.02),
		Size = dim(1, 0.8, 0, 1.5),
		ZIndex = 4,
	}, { contour = 0.13, ajuste = true, x = Enum.TextXAlignment.Center })
	Kit.cliquable(b, cle, clic)
	b.Parent = parent
	return Kit.pastille(b), b
end

-- ===== cadres de rareté (maquettes V2 : 12 cadres réellement différents) =====
local CADRES = {
	Commun = { 90, "b0814e", "6e4724" }, -- bois
	PeuCommun = { 90, "e8a85a", "8a4a1a" }, -- cuivre
	Rare = { 90, "f0f6ff", "8aa2c0", "4a5e7a" }, -- argent
	Epique = { 30, "e0b0ff", "7a2ad8", "c070ff", "4a1496" }, -- améthyste taillée
	Legendaire = { 90, "fff3a6", "ffc93a", "c06a08" }, -- or
	Mythique = { 90, "ff8a7a", "b0102a", "4a0410" }, -- rubis
	Divin = { 90, "ffffff", "fff3a3", "d8b04a" }, -- or blanc
	Cosmique = { 90, "7a6aff", "2a1a96", "0e0838" }, -- nuit étoilée
	Celeste = { 90, "ffffff", "a8f4ff", "3ab0d8" }, -- ciel
	Transcendant = { 115, "ff7af2", "ffd86a", "7affc8", "7ab4ff", "ff7af2" }, -- prisme
	Secret = { 90, "3a3a44", "0a0a0e" }, -- obsidienne
	Primordial = { 90, "ffb03a", "ff2a00", "3a0800" }, -- magma
} :: { [string]: { any } }
function Royaume.cadre(rarete: string): (ColorSequence?, number)
	local c = CADRES[rarete]
	if not c then
		return nil, 0
	end
	local n = #c - 1
	local pts = {}
	for i = 2, #c do
		table.insert(pts, k(if n == 1 then 0 else (i - 2) / (n - 1), hex(c[i])))
	end
	if n == 2 then -- deux teintes : on garde un milieu net
		pts = { k(0, hex(c[2])), k(1, hex(c[3])) }
	end
	return ColorSequence.new(pts), c[1]
end

-- Ornements selon le rang (1 à 12) : gemme au sommet (4+), gemmes aux coins (7+), cimier à trois pointes (10+).
-- CQ intégration V2 : cadre de rareté et cimier ORIGINAUX des maquettes (images) ; renvoie false sans image
function Royaume.cadreImage(f: GuiObject, rarete: string, largeur: number): boolean
	local cadre, cimier = V2["cadre_" .. rarete], V2["cimier_" .. rarete]
	if not cadre then
		return false
	end
	local e = largeur / 158 -- pixels d'écran par pixel CSS de la carte des maquettes
	f.BackgroundTransparency = 1
	local trait = f:FindFirstChildOfClass("UIStroke")
	if trait then
		trait.Enabled = false
	end
	local g = f:FindFirstChildOfClass("UIGradient")
	if g then
		g.Enabled = false
	end
	Kit.tranches(f, "cadre_" .. rarete, e / 2, {
		Name = "CadreRarete",
		Size = UDim2.new(1, 0, 1, 6 * e),
		ZIndex = f.ZIndex,
	})
	if cimier then
		creer("ImageLabel", f, {
			Name = "Cimier",
			BackgroundTransparency = 1,
			Image = cimier.id,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0, 0),
			Size = UDim2.fromOffset(84 * e * 0.8, 54 * e * 0.8),
			ZIndex = 6,
		})
	end
	return true
end

function Royaume.ornements(f: GuiObject, rang: number, couleur: Color3)
	if rang >= 4 then
		Royaume.losange(f, 1.15, couleur, {
			Name = "GemmeHaut",
			Position = UDim2.new(0.5, 0, 0, 0),
			ZIndex = 6,
		})
	end
	if rang >= 7 then
		for _, x in { 0, 1 } do
			Royaume.losange(f, 0.85, couleur, {
				Name = "GemmeCoin",
				Position = UDim2.new(x, 0, 1, 0),
				ZIndex = 6,
			})
		end
	end
	if rang >= 10 then
		for i, dx in { -1.1, 1.1 } do
			Royaume.losange(f, 0.75, nil, {
				Name = "Cimier" .. i,
				Position = UDim2.new(0.5, px(dx), 0, px(0.25)),
				ZIndex = 5,
			})
		end
	end
end

-- Bandeau d'une phrase sur parchemin cerclé d'or, ses boutons à droite (placé par Hud.bandeau : `haut` depuis le haut de
-- l'écran, `cote` à laisser libre de chaque côté, en rem). Sa largeur suit la phrase, qui se réduit si elle est trop
-- longue. `ecrire` se rappelle ensuite de n'importe où (seul : sans les boutons).
export type BoutonBandeau = { cle: string, texte: string, l: number, clic: () -> () }
export type Bandeau = { f: Frame, boutons: { Kit.Bouton }, ecrire: (string, boolean?) -> () }
function Royaume.bandeau(gui: ScreenGui, nom: string, liste: { BoutonBandeau }, haut: number, cote: number): Bandeau
	local tel, rem = Kit.tel(), Kit.rem
	local t = if tel then 1.6 else 1.45
	local hb = math.max(2.7, if Kit.doigt() then 42 / rem else 0) -- 42 pixels : la taille d'un doigt
	local f = Kit.boite(gui, {
		Name = nom,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = dim(0.5, 0, 0, haut),
		Size = dim(0, 10, 0, hb + 1),
	}, { coin = 1.2, trait = 0.2, couleur = Royaume.CONTOUR })
	degrade(f, 90, 0, hex("fff6dc"), 0.5, hex("f6e7c6"), 1, hex("ead4a4"))
	local lisere = Kit.zone(f, { Name = "Lisere", Position = dim(0, 0.2, 0, 0.2), Size = dim(1, -0.4, 1, -0.4) })
	Kit.coin(lisere, 1)
	Kit.contour(lisere, 0.14, Royaume.LISERE)
	local droite = 0.5
	local boutons: { Kit.Bouton } = {}
	for i = #liste, 1, -1 do
		local b = liste[i]
		boutons[i] = Kit.bouton(f, b.texte, { cle = b.cle, c = "blanc", t = 1.05 }, {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = dim(1, -droite, 0.5, 0),
			Size = dim(0, b.l, 0, hb),
		}, b.clic)
		droite += b.l + 0.8
	end
	local texte = Kit.texte(f, "", { t = t, police = "gras", ajuste = true, x = Enum.TextXAlignment.Center }, {
		Name = "Phrase",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = dim(0, 1.1, 0.5, 0),
	})
	local function ecrire(phrase: string, seul: boolean?)
		for _, b in boutons do
			b.o.Visible = not seul
		end
		local marges = (1.1 + (if seul then 1.1 else droite + 0.1)) * rem
		local avant = Kit.rem
		Kit.rem = rem
		local large = Kit.mesure(string.gsub(phrase, "%d", "0"), t, "gras").X -- un compteur ne fait pas trembler le cadre
		Kit.rem = avant
		texte.Text = phrase
		texte.Size = UDim2.new(1, -marges, 0, texte.Size.Y.Offset)
		f.Size = UDim2.fromOffset(
			math.min(math.ceil(large + marges) + 3, gui.AbsoluteSize.X - 2 * cote * rem),
			f.Size.Y.Offset
		)
	end
	return { f = f, boutons = boutons, ecrire = ecrire }
end

return Royaume
