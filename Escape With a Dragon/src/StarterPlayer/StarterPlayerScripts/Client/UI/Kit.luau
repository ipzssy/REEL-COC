--!strict
-- Kit graphique « Grand Ciel » (phase 8) : panneaux clairs, texte encre, une couleur par menu, boutons à lèvre.
-- Traduction exacte de tools/maquettes/style.css. Unité : le rem des maquettes, converti en pixels par Kit.px.
-- L'interface est reconstruite quand l'écran ou la taille choisie change : tous les traits restent nets.
local TweenService = game:GetService("TweenService")

local Shared = game.ReplicatedStorage.Shared
local Appareil = require(Shared.Util.Appareil)
local Icons = require(Shared.Config.Icons)
local Images = require(Shared.Config.Images)
local InterfaceV2 = require(Shared.Config.InterfaceV2)
local IconesV3 = require(Shared.Config.IconesV3)

local Kit = {}

export type Props = { [string]: any }
local function props(p: Props?): Props
	return p or {}
end
Kit.props = props

export type Format = Appareil.Format
Kit.format = "PC" :: Format
Kit.rem = 16
Kit.manette = false -- dernière commande utilisée : une manette (aide en bas, sélection visible)
Kit.reduit = false -- réglage « Réduire les animations »
-- CQ intégration V2 : sons d'interface ORIGINAUX (tools/synth_ui_sounds.py, aucun échantillon externe), groupe
-- « Effets » (volume réglable dans Paramètres). Un même son au plus 8 fois par seconde (ANIMATIONS_ET_SONS.md §1).
Kit.SONS = {
	clic = { "rbxassetid://79601588482751", 0.35 },
	refus = { "rbxassetid://101641245320220", 0.4 },
	ouverture = { "rbxassetid://126995338756548", 0.3 },
	fermeture = { "rbxassetid://132465197094536", 0.25 },
	enclume = { "rbxassetid://78421853821568", 0.45 },
	equipe = { "rbxassetid://121743458310810", 0.4 },
} :: { [string]: { any } }
-- Validation CQ V3 (test réel, 2026-12-16) : un Sound neuf mettait ~0,33 s à démarrer (chargement à chaque clic, même
-- en cache) ; la copie d'un Sound déjà chargé démarre tout de suite (mesuré : 0,000 s). Un modèle par son est donc
-- chargé une fois au démarrage, puis copié à chaque lecture (les sons peuvent se superposer).
local SoundService = game:GetService("SoundService")
local modeles: { [string]: Sound } = {}
local dossierSons = Instance.new("Folder")
dossierSons.Name = "SonsInterface"
dossierSons.Parent = SoundService
for cle, d in Kit.SONS do
	local m = Instance.new("Sound")
	m.Name, m.SoundId, m.Volume = cle, d[1], d[2]
	m.Parent = dossierSons
	modeles[cle] = m
end
local dernierSon: { [string]: number } = {}
function Kit.son(cle: string)
	local m = modeles[cle]
	if not m or os.clock() - (dernierSon[cle] or 0) < 0.125 then
		return
	end
	dernierSon[cle] = os.clock()
	local snd = m:Clone()
	snd.PlaybackSpeed = 0.97 + math.random() * 0.06 -- légère variation : évite la répétition
	snd.SoundGroup = SoundService:FindFirstChild("Effets") :: SoundGroup?
	snd.Parent = SoundService
	snd.Ended:Once(function()
		snd:Destroy()
	end)
	snd:Play()
	task.delay(3, function()
		if snd.Parent then
			snd:Destroy()
		end
	end)
end
-- Phase 2 : thème en cours de construction (« royaume » pendant Royaume.dans) ; capturé par chaque bouton créé, pour
-- que son clic s'exécute avec la même palette (boîtes de dialogue ouvertes depuis un écran « Royaume »).
Kit.theme = nil :: string?
Kit.portee = nil :: ((() -> ()) -> ())?

local hex = Color3.fromHex
Kit.ENCRE, Kit.PAPIER, Kit.PUITS = hex("14233f"), hex("f2f8fe"), hex("dfeaf6")
Kit.TRAIT, Kit.SOURD, Kit.BLANC = hex("bfd2e6"), hex("455a7c"), Color3.new(1, 1, 1)
Kit.PLUS, Kit.MOINS = hex("1d7a0a"), hex("b3182c")
Kit.BOUTONS = {
	vert = { hex("45c21f"), hex("2a8410") },
	bleu = { hex("2490ff"), hex("0f5cb4") },
	jaune = { hex("ffb300"), hex("c47600") },
	rouge = { hex("f2404f"), hex("a81c33") },
	rose = { hex("e0337a"), hex("97184d") },
	blanc = { hex("ffffff"), hex("cfdeee"), Kit.ENCRE },
	gris = { hex("b6c2d1"), hex("8e9db1"), hex("33445f") },
} :: { [string]: { any } }
-- la même couleur sur le bouton du HUD et sur le bandeau de la fenêtre
Kit.MENU = {
	sac = hex("c9752c"),
	dragons = hex("ee4a2f"),
	lezards = hex("12a474"),
	index = hex("2176ff"),
	roll = hex("f58a07"),
	fusion = hex("e0337a"),
	montures = hex("0b9db4"),
	selles = hex("b0692c"),
	compagnons = hex("f0568f"),
	rebirth = hex("ea580c"),
	ameliorations = hex("3fa31c"),
	incubateurs = hex("e3a008"),
	parametres = hex("4f6484"),
} :: { [string]: Color3 }
Kit.RARETE = {
	Commun = hex("9fb0c2"),
	PeuCommun = hex("4cc94c"),
	Rare = hex("2f97ee"),
	Epique = hex("a45cf2"),
	Legendaire = hex("ffab1a"),
	Mythique = hex("ff4566"),
	Divin = hex("f7dc5c"),
	Cosmique = hex("5a49ff"),
	Celeste = hex("45dcf0"),
	Transcendant = hex("ff6fe6"),
	Secret = hex("4a4458"),
	Primordial = hex("ff3a0a"),
} :: { [string]: Color3 }
Kit.TEXTE_FONCE =
	{ Divin = true, Celeste = true, Commun = true, Legendaire = true, PeuCommun = true, Transcendant = true }
Kit.MUTATION = { -- fond, texte
	Or = { hex("ffc21a"), hex("3b2200") },
	Diamant = { hex("8fe9ff"), hex("06344a") },
	ArcEnCiel = { hex("ffffff"), hex("ffffff") },
	Radioactif = { hex("9cf01e"), hex("1d3300") },
	Galactique = { hex("4a35d8"), hex("ffffff") },
	Spectral = { hex("c9d6ff"), hex("1c2350") },
	Astral = { hex("fff1b8"), hex("5a3a00") },
} :: { [string]: { Color3 } }
local function degrade(...: any): ColorSequence -- position, couleur, position, couleur…
	local v, k = { ... }, {}
	for i = 1, #v, 2 do
		table.insert(k, ColorSequenceKeypoint.new(v[i], hex(v[i + 1])))
	end
	return ColorSequence.new(k)
end
Kit.ARC = degrade(0, "d93a3a", 0.25, "c98a00", 0.5, "2f9c12", 0.75, "1b7fd0", 1, "8a3fe0")
Kit.CADRE_MUTATION = {
	Or = degrade(0, "fff3b0", 0.35, "ffc21a", 0.6, "d98a00", 1, "ffe27a"),
	Diamant = degrade(0, "ffffff", 0.35, "8fe9ff", 0.6, "3bb8ea", 1, "e6fbff"),
	ArcEnCiel = degrade(0, "ff5a5a", 0.25, "ffb300", 0.5, "57d02c", 0.75, "2aa4ff", 1, "c45cf2"),
	Radioactif = degrade(0, "eaff9c", 0.4, "9cf01e", 1, "4c9a00"),
	Galactique = degrade(0, "8f7bff", 0.5, "2b1d9e", 1, "ff7de0"),
	Spectral = degrade(0, "ffffff", 0.5, "c9d6ff", 1, "8fa4e8"),
	Astral = degrade(0, "ffffff", 0.4, "fff1b8", 1, "e6b94a"),
} :: { [string]: ColorSequence }

-- ===== mesures =====
function Kit.px(x: number): number
	return math.floor(x * Kit.rem + 0.5)
end
local px = Kit.px
-- taille ou position : part de l'écran parent + rem
function Kit.dim(xs: number, x: number, ys: number, y: number): UDim2
	return UDim2.new(xs, px(x), ys, px(y))
end
local dim = Kit.dim
-- emplacement en rem dans le parent : gauche, haut, largeur, hauteur
function Kit.en(x: number, y: number, l: number, h: number): Props
	return { Position = dim(0, x, 0, y), Size = dim(0, l, 0, h) }
end

function Kit.detecter(): Format
	return Appareil.format()
end

-- Écran des maquettes, en rem, pour chaque format.
local ECRANS =
	{ PC = { 100, 56.25 }, Tablet = { 78.7, 54.7 }, Phone = { 79.6, 36.8 }, Console = { 93.6, 52.7 } } :: { [string]: { number } }
function Kit.mesurer(format: Format, taille: Vector2, echelle: number)
	Kit.format = format
	local e = ECRANS[format]
	Kit.rem = math.clamp(math.min(taille.X / e[1], taille.Y / e[2]) * echelle, 5, 48)
end
function Kit.tel(): boolean
	return Kit.format == "Phone"
end
function Kit.doigt(): boolean
	return Kit.format == "Phone" or Kit.format == "Tablet"
end

-- haut et bas d'un bandeau (Hud.bandeau), en pixels depuis le haut de `calque` ; nil quand il n'est pas affiché
local function etendue(calque: Instance?, ecran: string, cadre: string): (number?, number?)
	local joueur = game:GetService("Players").LocalPlayer
	local pg = joueur and joueur:FindFirstChildOfClass("PlayerGui")
	local g = pg and pg:FindFirstChild(ecran)
	local c = g and g:FindFirstChild(cadre)
	if
		calque
		and calque:IsA("GuiBase2d")
		and g
		and g:IsA("ScreenGui")
		and g.Enabled
		and c
		and c:IsA("GuiObject")
		and c.Visible
	then
		local haut = c.AbsolutePosition.Y - calque.AbsolutePosition.Y
		return haut, haut + c.AbsoluteSize.Y
	end
	return nil, nil
end
-- Introduction : bas de la consigne. Tout ce qui se pose en haut de l'écran passe dessous : notifications, jauge du
-- gardien, titres, compte à rebours.
function Kit.basConsigne(calque: Instance?): number?
	local _, bas = etendue(calque, "Introduction", "Consigne")
	return bas
end
-- le même, pour la consigne ou pour « Recherche d'un adversaire »
function Kit.basBandeau(calque: Instance?): number?
	local _, bas = etendue(calque, "AreneRecherche", "Recherche")
	return Kit.basConsigne(calque) or bas
end
-- F342 : au téléphone, la bulle de conseil dépliée n'a pas la place de tenir sous « Recherche d'un adversaire » : la
-- recherche s'efface le temps de la lire (elle couvrait son titre)
function Kit.conseilDeplie(): boolean
	local joueur = game:GetService("Players").LocalPlayer
	local pg = joueur and joueur:FindFirstChildOfClass("PlayerGui")
	local hud = pg and pg:FindFirstChild("HUD")
	local v = hud and hud:FindFirstChild("Tutoriel")
	local b = v and v:FindFirstChild("Bulle")
	return Kit.format == "Phone"
		and v ~= nil
		and (v :: GuiObject).Visible
		and b ~= nil
		and (b :: GuiObject).Visible
		and b:GetAttribute("Depliee") == true
end
-- F340 : hauteur où poser un élément prévu à `y` et haut de `h` (pixels) : sa place, ou sous la recherche d'un adversaire
-- s'ils se touchent (au téléphone elle est plus bas : ils tiennent l'un au-dessus de l'autre)
function Kit.sousRecherche(calque: Instance?, y: number, h: number, ecart: number): number
	local haut, bas = etendue(calque, "AreneRecherche", "Recherche")
	return if haut and bas and y + h > haut and y < bas + ecart then bas + ecart else y
end

-- ===== briques =====
function Kit.creer(classe: string, parent: Instance?, p: Props?): any
	local i = Instance.new(classe) :: any
	if i:IsA("GuiObject") then
		i.BorderSizePixel = 0
		i.BackgroundColor3 = Kit.BLANC
		if i:IsA("GuiButton") then
			i.AutoButtonColor = false
		end
	end
	for k, v in props(p) do
		i[k] = v
	end
	i.Parent = parent
	return i
end
local creer = Kit.creer

function Kit.coin(parent: Instance, rem: number)
	creer("UICorner", parent, { CornerRadius = UDim.new(0, px(rem)) })
end
function Kit.contour(parent: Instance, rem: number?, couleur: Color3?): UIStroke
	return creer("UIStroke", parent, {
		Thickness = math.max(1, (rem or 0.17) * Kit.rem),
		Color = couleur or Kit.ENCRE,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	})
end
function Kit.marge(parent: Instance, g: number, h: number, d: number?, b: number?)
	creer("UIPadding", parent, {
		PaddingLeft = UDim.new(0, px(g)),
		PaddingTop = UDim.new(0, px(h)),
		PaddingRight = UDim.new(0, px(d or g)),
		PaddingBottom = UDim.new(0, px(b or h)),
	})
end
-- boîte transparente
function Kit.zone(parent: Instance, p: Props?): Frame
	local f = creer("Frame", nil, { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) })
	for k, v in props(p) do
		f[k] = v
	end
	f.Parent = parent
	return f
end
export type Boite = { fond: Color3?, coin: number?, trait: number?, couleur: Color3?, [string]: any }
-- panneau plein : fond, arrondi, trait
function Kit.boite(parent: Instance, p: { [string]: any }, o: Props?): Frame
	local f = creer("Frame", nil, p)
	local b: Props = o or {}
	f.BackgroundColor3 = b.fond or Kit.BLANC
	if b.coin then
		Kit.coin(f, b.coin)
	end
	if b.trait then
		Kit.contour(f, b.trait, b.couleur)
	end
	f.Parent = parent
	return f
end
function Kit.puits(parent: Instance, p: { [string]: any }): Frame
	local bord = if Kit.theme == "royaume" then Kit.TRAIT else hex("b3c8de") -- audit F212 : liseré bleu sur parchemin
	return Kit.boite(parent, p, { fond = Kit.PUITS, coin = 1.1, trait = 0.08, couleur = bord })
end

local HAUT, GAUCHE = Enum.VerticalAlignment.Top, Enum.HorizontalAlignment.Left
function Kit.ligne(
	parent: Instance,
	ecart: number,
	h: Enum.HorizontalAlignment?,
	v: Enum.VerticalAlignment?
): UIListLayout
	return creer("UIListLayout", parent, {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = h or GAUCHE,
		VerticalAlignment = v or Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, px(ecart)),
		SortOrder = Enum.SortOrder.LayoutOrder,
	})
end
function Kit.pile(
	parent: Instance,
	ecart: number,
	v: Enum.VerticalAlignment?,
	h: Enum.HorizontalAlignment?
): UIListLayout
	return creer("UIListLayout", parent, {
		HorizontalAlignment = h or GAUCHE,
		VerticalAlignment = v or HAUT,
		Padding = UDim.new(0, px(ecart)),
		SortOrder = Enum.SortOrder.LayoutOrder,
	})
end
-- occupe la place restante dans une ligne ou une pile
function Kit.etire(o: Instance)
	creer("UIFlexItem", o, { FlexMode = Enum.UIFlexMode.Fill })
end
function Kit.ressort(parent: Instance, ordre: number)
	Kit.etire(Kit.zone(parent, { Size = UDim2.new(), LayoutOrder = ordre }))
end

-- ===== textes =====
-- Téléphone : aucun texte sous 1,15 rem (lisibilité demandée par l'utilisateur).
local TextService = game:GetService("TextService")
local POLICES = {
	titre = Enum.Font.FredokaOne,
	gras = Enum.Font.BuilderSansExtraBold,
	texte = Enum.Font.BuilderSansBold,
} :: { [string]: Enum.Font }
function Kit.corps(rem: number): number
	return px(if Kit.tel() then math.max(rem, 1.15) else math.max(rem, 0.9))
end
-- place prise par un texte, en pixels (mêmes police et taille que Kit.texte) ; largeur donnée : texte replié
function Kit.mesure(texte: string, t: number, police: string?, largeur: number?): Vector2
	return TextService:GetTextSize(
		texte,
		math.min(Kit.corps(t), 100),
		POLICES[police or "texte"],
		Vector2.new(if largeur then math.max(largeur, 1) else 1e5, 1e5)
	)
end
-- o : t (taille en rem), police, couleur, contour (texte blanc cerclé d'encre), l (largeur fixe : réduit si trop long), multi (retour à la ligne)
function Kit.texte(parent: Instance, texte: string, o: Props?, p: Props?): TextLabel
	local b: Props = o or {}
	local h = Kit.corps(b.t or 1)
	local l = creer("TextLabel", nil, {
		BackgroundTransparency = 1,
		Font = POLICES[b.police or "texte"],
		TextSize = math.min(h, 100),
		TextColor3 = b.couleur or (if b.contour then Kit.BLANC else Kit.ENCRE),
		Text = texte,
		TextXAlignment = b.x or Enum.TextXAlignment.Left,
		TextYAlignment = if b.multi then Enum.TextYAlignment.Top else Enum.TextYAlignment.Center,
		Size = UDim2.fromOffset(0, math.ceil(h * 1.22)),
	})
	if b.multi then
		l.TextWrapped = true
		l.Size = UDim2.fromScale(1, 0)
		l.AutomaticSize = Enum.AutomaticSize.Y
	elseif b.ajuste then -- une ligne, réduite jusqu'à tenir dans sa largeur
		l.TextScaled = true
		l.Size = UDim2.new(1, 0, 0, math.ceil(h * 1.22))
		creer("UITextSizeConstraint", l, { MaxTextSize = math.min(h, 100), MinTextSize = 6 })
	else
		l.AutomaticSize = Enum.AutomaticSize.X
	end
	if b.contour then
		creer("UIStroke", l, {
			Thickness = math.max(1, (if type(b.contour) == "number" then b.contour else 0.13) * Kit.rem),
			Color = Kit.ENCRE,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
			LineJoinMode = Enum.LineJoinMode.Round,
		})
	end
	for k, v in props(p) do
		l[k] = v
	end
	l.Parent = parent
	return l
end
function Kit.titre(parent: Instance, texte: string, t: number, p: Props?, o: Props?): TextLabel
	local b = table.clone(props(o))
	b.t, b.police = t, "titre"
	return Kit.texte(parent, texte, b, p)
end

-- ===== images =====
-- CQ intégration V2 : dans le thème « Royaume », les 36 icônes ORIGINALES des maquettes (InterfaceV2) remplacent
-- les icônes « Grand Ciel ». Clé du Kit → nom de l'icône V2 ; une clé V2 directe (« favori », « bouclier »…) marche aussi.
local ICONES_V2: { [string]: string } = {
	speedPlayer = "course", -- CQ V3 : Vitesse du joueur (botte ailée)
	speedLizard = "lezardRapide", -- CQ V3 : Vitesse des lézards
	coin = "piece",
	egg = "oeuf",
	dragon = "dragon",
	lizard = "lezard",
	upgrade = "ameliorer",
	rebirth = "rebirth",
	index = "grimoire",
	settings = "reglages",
	stats = "quete",
	backpack = "sac",
	day = "jour",
	night = "nuit",
	home = "bases",
	wild = "sauvage",
	roll = "de",
	orb = "orbe",
	strength = "force",
	speed = "vitesse",
	friends = "amis",
	sparkle = "etoile",
	mount = "monture",
	lock = "cadenas",
	fusion = "fusion",
}
-- icônes V3 sans équivalent dans l'ancien atlas : image de repli hors du thème Royaume
local REPLI_ICONE: { [string]: string } = {
	speedPlayer = "speed",
	speedLizard = "speed",
	-- icônes V4 (2026-12-18) : repli sur l'icône utilisée avant
	arena = "strength",
	chance = "sparkle",
	production = "dragon",
	incubation = "egg",
	medal = "sparkle",
	reward = "coin",
}
function Kit.iconeV2(cle: string): string?
	local r = InterfaceV2["icone_" .. (ICONES_V2[cle] or cle)]
	return if r then r.id else nil
end
-- Icônes V3 (Config/IconesV3) : prioritaires dans TOUS les thèmes dès que l'interrupteur est actif et l'id renseigné,
-- pour qu'un même objet ait la même image partout (HUD Royaume, menus Grand Ciel, notifications). Repli : V2 dans le
-- thème Royaume, sinon l'icône d'origine (Icons.luau, recadrée).
Kit.IconesV3 = IconesV3
function Kit.iconeV3(cle: string): string?
	return IconesV3.id(cle)
end
-- une image en couleur existe pour cette clé (V3, V2 du thème, ou icône d'origine) ?
function Kit.aImage(cle: string): boolean
	return IconesV3.id(cle) ~= nil or Icons[cle] ~= nil or (Kit.theme == "royaume" and Kit.iconeV2(cle) ~= nil)
end
-- image redimensionnable sans déformation (9 tranches) ; ech = pixels d'écran par pixel de l'image
function Kit.tranches(parent: Instance?, nom: string, ech: number, p: Props?): ImageLabel
	local r = InterfaceV2[nom]
	local i = creer("ImageLabel", nil, {
		Name = nom,
		BackgroundTransparency = 1,
		Image = if r then r.id else "",
		ScaleType = if r and r.tranche then Enum.ScaleType.Slice else Enum.ScaleType.Stretch,
		Size = UDim2.fromScale(1, 1),
	})
	if r and r.tranche then
		local t = r.tranche
		i.SliceCenter = Rect.new(t[1], t[2], t[3], t[4])
		i.SliceScale = ech
	end
	for k, v in props(p) do
		i[k] = v
	end
	i.Parent = parent
	return i
end
Kit.InterfaceV2 = InterfaceV2
function Kit.icone(parent: Instance, cle: string, rem: number, p: Props?): ImageLabel
	local ic: Icons.Icon? = Icons[cle] or Icons[REPLI_ICONE[cle] or ""]
	local v3 = IconesV3.id(cle)
	local v2 = if not v3 and Kit.theme == "royaume" then Kit.iconeV2(cle) else nil
	local i = creer("ImageLabel", nil, {
		Name = "Icone",
		BackgroundTransparency = 1,
		Size = dim(0, rem, 0, rem),
		Image = v3 or v2 or (if ic then ic.id else ""),
		ScaleType = Enum.ScaleType.Fit,
	})
	i:SetAttribute("Serie", if v3 then "V3" elseif v2 then "V2" elseif ic then "V1" else "aucune")
	if v3 or v2 then
		ic = nil -- image entière, sans recadrage
	end
	if ic and ic.rect then
		i.ImageRectOffset = Vector2.new(ic.rect[1], ic.rect[2])
		i.ImageRectSize = Vector2.new(ic.rect[3], ic.rect[3])
	end
	for k, v in props(p) do
		i[k] = v
	end
	i.Parent = parent
	return i
end
-- image du kit ou portrait (Shared/Config/Images)
function Kit.image(parent: Instance, cle: string, p: Props?): ImageLabel
	local r = Images.Rects[cle]
	local i = creer("ImageLabel", nil, { Name = cle, BackgroundTransparency = 1 })
	if r then
		i.Image = Images.Ids[r[1]] or ""
		i.ImageRectOffset = Vector2.new(r[2], r[3])
		i.ImageRectSize = Vector2.new(r[4], r[4])
	else
		i.Image = Images.Ids[cle] or ""
	end
	for k, v in props(p) do
		i[k] = v
	end
	i.Parent = parent
	return i
end
-- grosse flèche vers la droite ; une liste ignore la rotation de ses éléments, d'où le cadre
function Kit.versDroite(parent: Instance, rem: number, ordre: number)
	local z = Kit.zone(parent, { LayoutOrder = ordre, Size = dim(0, rem, 0, rem) })
	Kit.image(z, "fleche", { Size = UDim2.fromScale(1, 1), Rotation = -90 })
end
function Kit.symbole(parent: Instance, nom: string, rem: number, couleur: Color3?, p: Props?): ImageLabel
	local i = Kit.image(nil :: any, "P_" .. nom, { Size = dim(0, rem, 0, rem), ImageColor3 = couleur or Kit.ENCRE })
	for k, v in props(p) do
		(i :: any)[k] = v
	end
	i.Parent = parent
	return i
end
-- pictogramme : icône en couleur du jeu si elle existe, sinon symbole au trait
function Kit.picto(parent: Instance, nom: string, rem: number, couleur: Color3?, p: Props?): ImageLabel
	if Kit.aImage(nom) then
		return Kit.icone(parent, nom, rem, p)
	end
	return Kit.symbole(parent, nom, rem, couleur, p)
end
function Kit.ecailles(parent: Instance, coin: number?, opacite: number?): ImageLabel
	local i = Kit.image(parent, "Ecailles", {
		Size = UDim2.fromScale(1, 1),
		ScaleType = Enum.ScaleType.Tile,
		TileSize = UDim2.fromOffset(px(2.75), px(2.375)),
		-- CQ intégration V2 : plus d'écailles blanches répétitives dans le thème « Royaume »
		ImageTransparency = if Kit.theme == "royaume" then 1 else 1 - (opacite or 0.2),
		Visible = Kit.theme ~= "royaume",
	})
	if coin then
		Kit.coin(i, coin)
	end
	return i
end
-- rayons de lumière qui remplissent une boîte, coins arrondis compris (ClipsDescendants coupe à angle droit)
function Kit.rayons(parent: Instance, couleur: Color3, opacite: number?, p: Props?): ImageLabel
	local i = Kit.image(nil :: any, "Rayons", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		ImageRectOffset = Vector2.new(112, 100), -- centre de l'étoile au centre de la boîte
		ImageRectSize = Vector2.new(800, 800),
		ScaleType = Enum.ScaleType.Crop,
		ImageColor3 = couleur,
		ImageTransparency = 1 - (opacite or 1),
	})
	for k, v in props(p) do
		(i :: any)[k] = v
	end
	Kit.coin(i, 1.25)
	i.Parent = parent
	return i
end
function Kit.lueur(parent: Instance, taille: number, opacite: number?, couleur: Color3?): ImageLabel
	return Kit.image(parent, "lueur", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.45),
		Size = UDim2.fromScale(taille, taille),
		ImageTransparency = 1 - (opacite or 1),
		ImageColor3 = couleur or Kit.BLANC,
	})
end
function Kit.eclaircir(c: Color3, part: number): Color3 -- part de la couleur d'origine (color-mix avec du blanc)
	return Kit.BLANC:Lerp(c, part)
end
function Kit.assombrir(c: Color3, part: number): Color3
	return Kit.ENCRE:Lerp(c, part)
end

-- ===== animations =====
function Kit.anime(
	o: Instance,
	duree: number,
	but: { [string]: any },
	style: Enum.EasingStyle?,
	sens: Enum.EasingDirection?
): Tween
	local t = TweenService:Create(
		o,
		TweenInfo.new(
			if Kit.reduit then 0.01 else duree,
			style or Enum.EasingStyle.Quad,
			sens or Enum.EasingDirection.Out
		),
		but
	)
	t:Play()
	return t
end

-- CQ V4 : un grand menu (Antre à 2 000 dragons : ~2 000 cases et ~30 cartes) coûtait une image de 781 ms à détruire
-- d'un coup lors d'un changement de filtre. Le menu est retiré de l'écran immédiatement, puis détruit par paquets
-- de 400 éléments par image (des feuilles vers la racine).
function Kit.jeter(x: Instance)
	local tout = x:GetDescendants()
	if #tout < 400 then
		x:Destroy()
		return
	end
	x.Parent = nil
	task.spawn(function()
		for i = #tout, 1, -1 do
			tout[i]:Destroy()
			if i % 400 == 0 then
				task.wait()
			end
		end
		x:Destroy()
	end)
end

-- ===== boutons =====
export type Bouton = {
	o: TextButton,
	couleur: (string) -> (), -- vert, bleu, jaune, rouge, rose, blanc, gris
	texte: (string) -> (),
	prix: (string?) -> (), -- pièce + montant après le texte
	icone: (string?) -> (),
}
local cles: { [string]: number } = {} -- une suite stable : la sélection manette survit à la reconstruction
function Kit.nouvellesCles()
	table.clear(cles)
end
function Kit.rendreCles(partie: Instance) -- avant de refaire une partie d'un écran : ses boutons retrouvent leur nom
	for _, b in partie:GetDescendants() do
		if b:IsA("GuiButton") then
			cles[b.Name] = nil
		end
	end
end
local halo = Instance.new("Frame") -- sélection visible à la manette : blanc puis jaune
halo.BackgroundTransparency = 1
halo.Size = UDim2.new(1, 14, 1, 14)
halo.Position = UDim2.fromOffset(-7, -7)
do
	local a = Instance.new("UIStroke")
	a.Color, a.Thickness = hex("ffb300"), 6
	a.Parent = halo
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 18)
	c.Parent = halo
	local f = Instance.new("Frame")
	f.BackgroundTransparency = 1
	f.Size = UDim2.new(1, -2, 1, -2)
	f.Position = UDim2.fromOffset(1, 1)
	f.Parent = halo
	a = Instance.new("UIStroke")
	a.Color, a.Thickness = Color3.new(1, 1, 1), 3
	a.Parent = f
	c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 17)
	c.Parent = f
end
Kit.HALO = halo

-- rend un objet cliquable (souris, doigt, manette) : retour visuel au survol et à l'appui
function Kit.cliquable(b: GuiButton, cle: string, clic: () -> ())
	cles[cle] = (cles[cle] or 0) + 1
	b.Name = if cles[cle] > 1 then cle .. "_" .. cles[cle] else cle
	b.Selectable = true
	b.SelectionImageObject = halo
	local s = creer("UIScale", b)
	local function va(v: number)
		Kit.anime(s, 0.09, { Scale = if Kit.reduit then 1 else v })
	end
	b.MouseEnter:Connect(function()
		va(1.03)
	end)
	b.MouseLeave:Connect(function()
		va(1)
	end)
	b.MouseButton1Down:Connect(function()
		va(0.95)
	end)
	b.MouseButton1Up:Connect(function()
		va(1)
	end)
	local dernier = 0
	local portee = if Kit.theme then Kit.portee else nil
	b.Activated:Connect(function()
		if os.clock() - dernier < 0.15 then
			return -- double clic involontaire
		end
		dernier = os.clock()
		Kit.son("clic")
		if portee then
			portee(clic)
		else
			clic()
		end
	end)
end

-- o : cle, c (couleur), i (pictogramme), t (taille du texte), gros ; p : propriétés (Size, Position…)
function Kit.bouton(parent: Instance, texte: string, o: { [string]: any }, p: { [string]: any }, clic: () -> ()): Bouton
	local gros = o.gros
	local t = o.t or (if gros then 1.5 else 1.15)
	local rayon = if gros then 1.2 else 1
	local b = creer("TextButton", nil, { Text = "", Size = dim(0, 0, 0, if gros then 4.2 else 3.2) })
	for k, v in p do
		b[k] = v
	end
	Kit.coin(b, rayon)
	local traitB = Kit.contour(b, 0.17)
	local royal = Kit.theme == "royaume"
	local levre = if royal then 0.42 else 0.34
	local face = creer("Frame", b, { Name = "Face", Size = dim(1, 0, 1, -levre) })
	Kit.coin(face, rayon)
	local brillant = creer("UIGradient", face, { Rotation = 90 })
	local relief: ImageLabel? = nil
	local reflet: Frame? = nil
	if royal then
		-- CQ intégration V2 : le vrai bouton en relief des maquettes (image 9 tranches : face, lèvre, contour)
		-- ZIndex -1 : sous la face et le texte (superposition « Sibling » : à égalité, le dernier créé passerait dessus)
		local r = Kit.tranches(b, "bouton_vert", 1, { Name = "Relief", ZIndex = -1, Visible = false })
		local function echelle()
			r.SliceScale = math.max(0.05, b.AbsoluteSize.Y / 150)
		end
		b:GetPropertyChangedSignal("AbsoluteSize"):Connect(echelle)
		task.defer(echelle)
		relief = r
	end
	if royal then
		-- maquettes V2 : reflet en haut de la face, et la face s'enfonce à l'appui (état « appuyé »)
		reflet = creer("Frame", face, {
			Name = "Reflet",
			Position = dim(0, 0.6, 0, 0.25),
			Size = dim(1, -1.2, 0.38, 0),
			BackgroundTransparency = 0.45,
		})
		Kit.coin(reflet :: Frame, rayon * 0.8)
		creer("UIGradient", reflet :: Frame, {
			Rotation = 90,
			Transparency = NumberSequence.new(0.1, 1),
		})
		local function enfonce(v: boolean)
			face.Position = if v then dim(0, 0, 0, levre * 0.8) else UDim2.new()
			if relief then
				relief.Position = if v then dim(0, 0, 0, levre * 0.6) else UDim2.new()
			end
		end
		b.MouseButton1Down:Connect(function()
			enfonce(true)
		end)
		b.MouseButton1Up:Connect(function()
			enfonce(false)
		end)
		b.MouseLeave:Connect(function()
			enfonce(false)
		end)
	end
	local contenu =
		Kit.zone(face, { Name = "Contenu", Size = UDim2.new(1, -px(0.7), 1, 0), Position = dim(0, 0.35, 0, 0) })
	Kit.ligne(contenu, 0.4, Enum.HorizontalAlignment.Center)
	local ic: GuiObject? = nil
	local trace: ImageLabel? = nil -- symbole au trait : à la couleur du texte
	local ombres: { ImageLabel } = {}
	local lab = Kit.titre(contenu, texte, t, { LayoutOrder = 2, Name = "Texte" }, { contour = 0.11 })
	local trait = lab:FindFirstChildOfClass("UIStroke") :: UIStroke
	local piece = Kit.icone(contenu, "coin", t * 1.3, { LayoutOrder = 3, Visible = false })
	local montant = Kit.titre(contenu, "", t, { LayoutOrder = 4, Visible = false, Name = "Prix" }, { contour = 0.11 })
	local trait2 = montant:FindFirstChildOfClass("UIStroke") :: UIStroke
	local couleurTexte = Kit.BLANC
	local self: Bouton = { o = b } :: any
	-- le contenu se réduit s'il dépasse la largeur du bouton
	local ech = creer("UIScale", contenu)
	local liste = contenu:FindFirstChildOfClass("UIListLayout") :: UIListLayout
	local regle = "" -- texte et place du dernier réglage
	local function ajuster()
		-- audit F309 : un texte long (« Explorer avec moi » au téléphone) touchait les deux bords
		local marge = if lab.Visible and lab.Text ~= "" then 1.5 else 0.7
		local dispo, besoin = face.AbsoluteSize.X - px(marge), liste.AbsoluteContentSize.X / math.max(0.01, ech.Scale)
		if dispo > 4 and b.AutomaticSize == Enum.AutomaticSize.None then
			-- audit F356 : les lettres sont arrondies au pixel, la largeur ne suit donc pas tout à fait l'échelle. Pour un même
			-- texte et une même place, l'échelle ne fait que baisser ; avant, elle montait et descendait 80 fois de suite
			local v = math.clamp(dispo / math.max(1, besoin), 0.5, 1)
			local cle = `{lab.Text}|{montant.Text}|{dispo}`
			if cle ~= regle or v < ech.Scale then
				regle = cle
				ech.Scale = v
			end
		end
	end
	if b.Size.X.Scale == 0 and b.Size.X.Offset == 0 then -- largeur selon le contenu
		local function large()
			b.Size =
				UDim2.new(0, liste.AbsoluteContentSize.X + px(if gros then 3 else 2), b.Size.Y.Scale, b.Size.Y.Offset)
		end
		liste:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(large)
		task.defer(large)
	else
		liste:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(ajuster)
		face:GetPropertyChangedSignal("AbsoluteSize"):Connect(ajuster)
	end
	local RELIEFS = { vert = "vert", bleu = "bleu", jaune = "or", rouge = "rouge", violet = "violet", gris = "off" }
	function self.couleur(nom: string)
		local c = Kit.BOUTONS[nom] or Kit.BOUTONS.bleu
		if relief then -- image si la couleur existe dans les maquettes ; sinon (blanc, rose) le dessin du Kit
			local img = RELIEFS[nom]
			local r = img and InterfaceV2["bouton_" .. img]
			relief.Visible = r ~= nil
			if r then
				relief.Image = r.id
			end
			b.BackgroundTransparency = if r then 1 else 0
			face.BackgroundTransparency = if r then 1 else 0
			traitB.Enabled = r == nil
			if reflet then
				reflet.Visible = r == nil
			end
		end
		b.BackgroundColor3 = c[2]
		brillant.Color = if c[4] -- palette à trois teintes (Royaume) : haut, milieu, bas
			then ColorSequence.new({
				ColorSequenceKeypoint.new(0, c[4]),
				ColorSequenceKeypoint.new(0.55, c[1]),
				ColorSequenceKeypoint.new(1, c[5] or c[1]),
			})
			else ColorSequence.new({
				ColorSequenceKeypoint.new(0, c[1]:Lerp(Kit.BLANC, 0.33)),
				ColorSequenceKeypoint.new(0.45, c[1]),
				ColorSequenceKeypoint.new(1, c[1]),
			})
		couleurTexte = c[3] or Kit.BLANC -- false (palette Royaume) : texte blanc cerclé, comme nil
		lab.TextColor3, montant.TextColor3 = couleurTexte, couleurTexte
		trait.Enabled, trait2.Enabled = not c[3], not c[3]
		if trace then
			trace.ImageColor3 = couleurTexte
			for _, x in ombres do
				x.Visible = not c[3]
			end
		end
	end
	function self.texte(v: string)
		lab.Text = v
		lab.Visible = v ~= ""
	end
	function self.prix(v: string?)
		piece.Visible, montant.Visible = v ~= nil, v ~= nil
		montant.Text = v or ""
	end
	function self.icone(nom: string?)
		if ic then
			ic:Destroy()
			ic, trace = nil, nil
			table.clear(ombres)
		end
		if nom and (IconesV3.id(nom) or Icons[nom] or (royal and Kit.iconeV2(nom))) then
			ic = Kit.icone(contenu, nom, t * 1.45, { LayoutOrder = 1 })
		elseif nom then
			-- symbole au trait, cerclé d'encre comme le texte à côté (audit F309 : pâle sur un bouton gris ou jaune)
			local z = Kit.zone(contenu, { Name = "Symbole", LayoutOrder = 1, Size = dim(0, t * 1.1, 0, t * 1.1) })
			for _, d in { Vector2.xAxis, -Vector2.xAxis, Vector2.yAxis, -Vector2.yAxis } do
				table.insert(
					ombres,
					Kit.symbole(z, nom, t * 1.1, nil, {
						Position = dim(0, d.X * 0.11, 0, d.Y * 0.11),
						Visible = trait.Enabled,
					})
				)
			end
			trace = Kit.symbole(z, nom, t * 1.1, couleurTexte)
			ic = z
		end
	end
	if o.i then
		self.icone(o.i)
	end
	self.couleur(o.c or "bleu")
	self.texte(texte)
	if o.prix then
		self.prix(o.prix)
	end
	Kit.cliquable(b, o.cle or texte, clic)
	-- en superposition « Global », un bouton placé au-dessus (ZIndex) recouvrirait son propre texte
	if b.ZIndex > 1 then
		local function monter(d: Instance)
			if d:IsA("GuiObject") and d.ZIndex < b.ZIndex and d.Name ~= "Relief" then
				d.ZIndex = b.ZIndex
			end
		end
		for _, d in b:GetDescendants() do
			monter(d)
		end
		b.DescendantAdded:Connect(monter)
	end
	b.Parent = parent
	return self
end

-- ===== petits éléments =====
-- étiquette ronde (o.actif : sur fond encre)
function Kit.puce(parent: Instance, texte: string, picto: string?, o: Props?, p: Props?): (Frame, TextLabel)
	local b: Props = o or {}
	local t = b.t or 0.95
	-- audit F154, F346 : au doigt, une puce cliquable faisait 17 à 19 pixels de haut (téléphone), 22 à 24 (iPad)
	local h = Kit.corps(t) * (if b.clic and Kit.doigt() then 2.5 else 1.75)
	local f = creer(if b.clic then "TextButton" else "Frame", nil, {
		BackgroundColor3 = if b.actif then Kit.ENCRE else (b.fond or Kit.BLANC),
		Size = UDim2.fromOffset(0, h),
		AutomaticSize = Enum.AutomaticSize.X,
	})
	if b.clic then
		f.Text = ""
	end
	creer("UICorner", f, { CornerRadius = UDim.new(0.5, 0) })
	Kit.contour(f, 0.12)
	local int = Kit.zone(f, { Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X })
	Kit.marge(int, if picto then 0.45 else 0.8, 0, 0.8, 0)
	Kit.ligne(int, 0.35)
	if picto then
		Kit.picto(int, picto, t * 1.4, if b.actif then Kit.BLANC else nil, { LayoutOrder = 1 })
	end
	local l = Kit.texte(int, texte, {
		t = t,
		police = "gras",
		couleur = if b.actif then Kit.BLANC else b.couleur,
	}, { LayoutOrder = 2 })
	for k, v in props(p) do
		f[k] = v
	end
	if b.clic then
		Kit.cliquable(f, b.cle or texte, b.clic)
	end
	f.Parent = parent
	return f, l
end
-- petite plaque rectangulaire (niveau, rareté, mutation)
function Kit.plaque(
	parent: Instance,
	texte: string,
	fond: Color3,
	couleur: Color3,
	t: number?,
	p: Props?
): (Frame, TextLabel)
	local ts = t or 0.8
	local f = creer("Frame", nil, {
		BackgroundColor3 = fond,
		Size = UDim2.fromOffset(0, math.ceil(Kit.corps(ts) * 1.55)),
		AutomaticSize = Enum.AutomaticSize.X,
	})
	Kit.coin(f, 0.5)
	Kit.contour(f, 0.11)
	local int = Kit.zone(f, { Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X })
	Kit.marge(int, 0.5, 0)
	Kit.ligne(int, 0.2)
	local l = Kit.texte(int, texte, { t = ts, police = "gras", couleur = couleur })
	for k, v in props(p) do
		f[k] = v
	end
	f.Parent = parent
	return f, l
end
function Kit.pieceMontant(parent: Instance, montant: string, t: number?, p: Props?): TextLabel
	local ts = t or 1.1
	local f = Kit.zone(parent, { Size = dim(0, 0, 0, ts * 1.4), AutomaticSize = Enum.AutomaticSize.X })
	Kit.ligne(f, 0.25)
	Kit.icone(f, "coin", ts * 1.3, { LayoutOrder = 1 })
	local l = Kit.texte(f, montant, { t = ts, police = "gras" }, { LayoutOrder = 2 })
	for k, v in props(p) do
		(f :: any)[k] = v
	end
	return l
end
-- jauge ; renvoie la fonction qui change son remplissage (0 à 1)
function Kit.jauge(parent: Instance, part: number, couleur: Color3?, p: Props?): (Frame, (number) -> ())
	local f = creer("Frame", nil, { BackgroundColor3 = hex("c3d4e6"), Size = dim(1, 0, 0, 1.05) })
	for k, v in props(p) do
		f[k] = v
	end
	creer("UICorner", f, { CornerRadius = UDim.new(0.5, 0) })
	Kit.contour(f, 0.13)
	local i = creer("Frame", f, { Name = "Plein", BackgroundColor3 = couleur or Kit.BOUTONS.vert[1] })
	creer("UICorner", i, { CornerRadius = UDim.new(0.5, 0) })
	creer("UIGradient", i, {
		Rotation = 90,
		Color = ColorSequence.new(Kit.BLANC, Color3.fromRGB(205, 205, 215)),
	})
	local function remplir(v: number)
		local x = math.clamp(if v == v then v else 0, 0, 1)
		i.Visible = x > 0
		i.Size = UDim2.fromScale(math.max(x, 0.04), 1)
	end
	remplir(part)
	f.Parent = parent
	return f, remplir
end
-- icône, nom, valeur à droite, jauge facultative
function Kit.stat(
	parent: Instance,
	ordre: number,
	picto: string,
	nom: string,
	valeur: string,
	part: number?,
	couleur: Color3?
): TextLabel
	local h = math.max(1.6, Kit.corps(1) * 1.3 / Kit.rem)
	local f = Kit.zone(parent, { LayoutOrder = ordre, Size = dim(1, 0, 0, h + (if part then 0.85 else 0)) })
	Kit.picto(f, picto, 1.55, nil, { Position = dim(0, 0, 0, (h - 1.55) / 2) })
	local l = Kit.texte(
		f,
		nom,
		{ t = 1, ajuste = true },
		{ Position = dim(0, 2.1, 0, 0), Size = UDim2.new(0.6, -px(2.1), 0, px(h)) }
	)
	l.Name = "Nom"
	local v = Kit.texte(f, valeur, { t = 1, police = "gras", ajuste = true, x = Enum.TextXAlignment.Right }, {
		Position = UDim2.fromScale(0.6, 0),
		Size = UDim2.new(0.4, 0, 0, px(h)),
	})
	if part then
		Kit.jauge(f, part, couleur, { Position = dim(0, 2.2, 0, h + 0.1), Size = UDim2.new(1, -px(2.3), 0, px(0.6)) })
	end
	return v
end
-- pastille rouge d'alerte, en haut à droite
function Kit.pastille(parent: Instance): (string?) -> ()
	local f, l = Kit.plaque(parent, "", hex("f2404f"), Kit.BLANC, 0.95, {
		Name = "Pastille",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(1, -px(0.3), 0, px(0.3)),
		ZIndex = 5,
		Visible = false,
	})
	return function(v: string?)
		f.Visible = v ~= nil
		l.Text = v or ""
	end
end
function Kit.interrupteur(parent: Instance, cle: string, actif: boolean, p: { [string]: any }, clic: () -> ())
	local b = creer("TextButton", nil, {
		Text = "",
		Size = if Kit.tel() then dim(0, 5.8, 0, 3) else dim(0, 4.6, 0, 2.4), -- téléphone : à la taille d'un doigt
		BackgroundColor3 = if actif then Kit.BOUTONS.vert[1] else hex("b6c5d6"),
	})
	for k, v in p do
		b[k] = v
	end
	creer("UICorner", b, { CornerRadius = UDim.new(0.5, 0) })
	Kit.contour(b, 0.16)
	local large, rond = b.Size.X.Offset, b.Size.Y.Offset - px(0.5)
	local r = creer("Frame", b, {
		AnchorPoint = Vector2.new(0, 0.5),
		Size = UDim2.fromOffset(rond, rond),
		Position = UDim2.new(0, if actif then large - rond - px(0.25) else px(0.25), 0.5, 0),
	})
	creer("UICorner", r, { CornerRadius = UDim.new(0.5, 0) })
	Kit.contour(r, 0.13)
	b:SetAttribute("Actif", actif)
	Kit.cliquable(b, cle, clic)
	b.Parent = parent
end
-- choix côte à côte ; options : { { valeur, texte } }
function Kit.segments(
	parent: Instance,
	cle: string,
	options: { { any } },
	choisi: any,
	p: { [string]: any },
	clic: (any) -> ()
)
	-- au téléphone, 2,6 rem faisaient 23 pixels de haut, peu pour un doigt (audit F154)
	local f = Kit.boite(
		parent,
		{ Size = dim(0, 0, 0, if Kit.tel() then 3 else 2.6), AutomaticSize = Enum.AutomaticSize.X },
		{
			fond = Kit.PUITS,
			coin = 0.9,
			trait = 0.15,
		}
	)
	for k, v in p do
		(f :: any)[k] = v
	end
	Kit.ligne(f, 0)
	for i, o in options do
		local a = o[1] == choisi
		local b = creer("TextButton", nil, {
			Text = "",
			LayoutOrder = i,
			Size = UDim2.fromScale(0, 1),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundColor3 = Kit.BOUTONS.bleu[1],
			BackgroundTransparency = if a then 0 else 1,
		})
		b:SetAttribute("Actif", a)
		Kit.coin(b, 0.85)
		Kit.marge(b, 0.95, 0)
		Kit.ligne(b, 0)
		Kit.texte(b, o[2], { t = 1, police = "gras", couleur = if a then Kit.BLANC else Kit.SOURD })
		Kit.cliquable(b, cle .. "_" .. i, function()
			clic(o[1])
		end)
		b.Parent = f
	end
end
-- ligne blanche encadrée
function Kit.bande(parent: Instance, p: { [string]: any }, fond: Color3?, couleur: Color3?): Frame
	return Kit.boite(parent, p, { fond = fond, coin = 1, trait = 0.15, couleur = couleur or Kit.TRAIT })
end
-- liste déroulante ; la taille du contenu suit la disposition donnée
function Kit.defile(parent: Instance, p: { [string]: any }): ScrollingFrame
	local f = creer("ScrollingFrame", nil, {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ScrollBarThickness = px(0.5),
		ScrollBarImageColor3 = Kit.ENCRE,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		CanvasSize = UDim2.new(),
		VerticalScrollBarInset = Enum.ScrollBarInset.None,
		Selectable = false,
		ElasticBehavior = Enum.ElasticBehavior.WhenScrollable,
	})
	for k, v in p do
		f[k] = v
	end
	f.Parent = parent
	return f
end
-- grille à n colonnes de cases de même rapport (largeur / hauteur), dans une liste déroulante
function Kit.grille(
	parent: Instance,
	p: { [string]: any },
	largeur: number,
	n: number,
	rapport: number,
	marge: number?
): (ScrollingFrame, number, () -> ())
	local f = Kit.defile(parent, p)
	local m, e = px(marge or 1), px(0.85)
	local l = math.floor((largeur - 2 * m - (n - 1) * e) / n)
	-- audit F223 : l'ornement de rareté dépasse la carte de 14 % de sa largeur ; sans cette place, la liste en rognait la
	-- pointe sur la première rangée (grille à marge imposée : son écran s'en occupe)
	local haut = if marge then m else math.max(m, math.ceil(l * 0.14))
	local g = creer("UIGridLayout", f, {
		CellSize = UDim2.fromOffset(l, math.floor(l / rapport)),
		CellPadding = UDim2.fromOffset(e, px(1)),
		SortOrder = Enum.SortOrder.LayoutOrder,
	})
	Kit.marge(f, marge or 1, haut / Kit.rem, marge or 1, marge or 1)
	local function canevas()
		f.CanvasSize = UDim2.fromOffset(0, g.AbsoluteContentSize.Y + haut + m)
	end
	g:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(canevas)
	canevas()
	return f, l, canevas
end
-- touche de manette dessinée (aide et invites)
local TOUCHES = { A = "3fae1a", B = "e0303f", X = "1f7fe8", Y = "e09a00" } :: { [string]: string }
function Kit.touche(parent: Instance, nom: string, ordre: number?, t: number?)
	local s = t or 2
	local f = creer("Frame", parent, {
		LayoutOrder = ordre or 0,
		BackgroundColor3 = hex(TOUCHES[nom] or "4f6484"),
		Size = dim(0, if #nom > 1 then s * 1.3 else s, 0, s),
	})
	creer("UICorner", f, { CornerRadius = UDim.new(if #nom > 1 then 0.25 else 0.5, 0) })
	Kit.contour(f, 0.13)
	Kit.texte(f, nom, { t = s * 0.52, police = "gras", couleur = Kit.BLANC, x = Enum.TextXAlignment.Center }, {
		Size = UDim2.fromScale(1, 1),
		AutomaticSize = Enum.AutomaticSize.None,
	})
end

return Kit
