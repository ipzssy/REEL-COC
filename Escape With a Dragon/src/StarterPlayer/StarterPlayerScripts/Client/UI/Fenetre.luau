--!strict
-- Fenêtres de la phase 8 : bandeau de la couleur du menu, frange d'écailles, onglets, fermeture, ouverture et fermeture
-- animées, fond flouté. Une seule grande fenêtre à la fois (Hud) ; les boîtes de dialogue se posent par-dessus.
local GuiService = game:GetService("GuiService")
local Lighting = game:GetService("Lighting")

local Onglets = require(game.ReplicatedStorage.Shared.Logic.Onglets)
local Kit = require(script.Parent.Kit)
local Royaume = require(script.Parent.Royaume)
local px, dim, creer, en = Kit.px, Kit.dim, Kit.creer, Kit.en

local Fenetre = {}

export type Ctx = {
	corps: Frame, -- intérieur de la fenêtre
	l: number, -- largeur et hauteur de l'intérieur, en rem
	h: number,
	s: { [string]: any }, -- état du joueur reçu du serveur
	etat: { [string]: any }, -- choix de l'écran (sélection, filtre…), gardés entre deux ouvertures
	gui: ScreenGui,
	vif: (({ [string]: any }) -> ()) -> (), -- mise à jour sans reconstruction : à chaque état reçu et chaque seconde
	refaire: () -> (),
	-- F333 : prépare une partie de l'écran qui se refait seule (la fonction rendue la construit, puis la remplace)
	partie: (() -> GuiObject) -> () -> (),
	defil: { [string]: Vector2 }, -- place de chaque liste avant la reconstruction, par nom
	ouvrir: (string) -> (),
	fermer: () -> (),
	envoyer: (string, ...any) -> (),
	notifier: (string, string) -> (),
	action: (string, () -> (), string?) -> (), -- "X" ou "Y" à la manette ; le nom s'affiche dans le bandeau d'aide
}
export type Ecran = {
	titre: string,
	icone: string,
	couleur: string,
	groupe: string?, -- onglets partagés
	taille: { [string]: { number } }?, -- largeur et hauteur en rem selon le format
	droite: ((Ctx, Frame) -> ())?, -- remplace la bourse
	centre: boolean?, -- titre seul, centré dans le bandeau
	signature: ({ [string]: any }, { [string]: any }) -> string, -- l'écran n'est reconstruit que si elle change
	construire: (Ctx) -> (),
}
export type Onglet = { id: string, texte: string, pastille: string? }
export type Fen = {
	racine: Frame,
	corps: Frame,
	droite: Frame,
	l: number,
	h: number,
	cadre: Rect, -- place à l'écran, en pixels (audit F302)
	pastilles: { [string]: (string?) -> () }, -- par onglet : change la pastille rouge (audit F219)
	fermer: (rapide: boolean?) -> (),
}

-- ===== fond flouté =====
local flou = Instance.new("BlurEffect")
flou.Name = "FlouMenu"
flou.Size = 0
flou.Enabled = false
flou.Parent = Lighting
local ouvertes = 0
local cinema = false -- éclosion ou fusion à l'écran : le décor doit rester net
local function fond(n: number)
	ouvertes = math.max(0, ouvertes + n)
	if ouvertes > 0 and not cinema then
		flou.Enabled = true
	end
	local but = if ouvertes > 0 then 14 else 0
	Kit.anime(flou, 0.2, { Size = but })
	if but == 0 then
		task.delay(0.25, function()
			flou.Enabled = ouvertes > 0 and not cinema
		end)
	end
end
function Fenetre.cinema(v: boolean)
	cinema = v
	flou.Enabled = ouvertes > 0 and not v
end

local function voile(gui: ScreenGui, z: number, opacite: number, clic: () -> ()): TextButton
	local v = creer("TextButton", gui, {
		Name = "Voile",
		Text = "",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Kit.ENCRE,
		BackgroundTransparency = 1,
		Selectable = false,
		ZIndex = z,
	})
	Kit.anime(v, 0.18, { BackgroundTransparency = 1 - opacite })
	v.Activated:Connect(clic)
	return v
end

-- support centré + ombre + panneau ; l'échelle sert uniquement à l'animation
local function support(gui: ScreenGui, l: number, h: number, dy: number, z: number): (Frame, Frame, UIScale)
	local r = Kit.zone(gui, {
		Name = "Fenetre",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = dim(0.5, 0, 0.5, dy),
		Size = dim(0, l, 0, h),
		ZIndex = z,
	})
	local ombre = creer("Frame", r, {
		Name = "Ombre",
		Position = dim(0, -0.28, 0, 0.6),
		Size = dim(1, 0.56, 1, 0.45),
		BackgroundColor3 = Kit.ENCRE,
		BackgroundTransparency = 0.6,
	})
	Kit.coin(ombre, 2.2)
	local p = Kit.boite(r, { Name = "Panneau", Size = UDim2.fromScale(1, 1), ZIndex = 2, Active = true }, {
		fond = Kit.PAPIER,
		coin = 2,
		trait = 0.28,
	})
	-- audit F28 : les clics dans une partie vide restent dans la fenêtre (avant : ils atteignaient le voile du fond,
	-- posé derrière, et fermaient le menu)
	creer("TextButton", p, {
		Name = "Fond",
		Text = "",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Selectable = false,
		ZIndex = 0,
	})
	return r, p, creer("UIScale", r, { Scale = 1 })
end
-- place à l'écran une fois l'animation d'ouverture finie
local function place(gui: ScreenGui, l: number, h: number, dy: number): Rect
	local milieu = gui.AbsolutePosition + gui.AbsoluteSize / 2 + Vector2.new(0, px(dy))
	local demi = Vector2.new(px(l), px(h)) / 2
	return Rect.new(milieu - demi, milieu + demi)
end
local function entrer(e: UIScale)
	Kit.son("ouverture")
	e.Scale = if Kit.reduit then 1 else 0.82
	Kit.anime(e, 0.26, { Scale = 1 }, Enum.EasingStyle.Back)
end
local function sortir(r: Frame, e: UIScale, v: GuiObject?)
	Kit.son("fermeture")
	if v then
		Kit.anime(v, 0.15, { BackgroundTransparency = 1 })
		task.delay(0.17, v.Destroy, v)
	end
	for _, b in r:GetDescendants() do -- plus aucun clic possible pendant la sortie
		if b:IsA("GuiButton") then
			b.Interactable = false
		end
	end
	Kit.anime(e, 0.15, { Scale = 0.7 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
	Kit.anime(r, 0.15, { Position = r.Position + UDim2.fromScale(0, 0.06) })
	task.delay(if Kit.reduit then 0 else 0.15, Kit.jeter, r)
end

-- bandeau coloré + frange ; renvoie la hauteur occupée (rem)
local function bandeau(p: Frame, l: number, couleur: Color3, ht: number): Frame
	local clair = couleur:Lerp(Kit.BLANC, 0.22)
	local frange = Kit.zone(
		p,
		{ Name = "Frange", Position = dim(0, 0, 0, ht - 0.1), Size = dim(1, 0, 0, 1.9), ClipsDescendants = true }
	)
	for i, c in { couleur:Lerp(Kit.ENCRE, 0.45), couleur } do
		Kit.image(frange, "Frange", {
			Position = dim(0, if i == 1 then -1.2 else 0, 0, if i == 1 then 0.28 else 0),
			Size = dim(1, if i == 1 then 1.2 else 0, 0, 1.2),
			ScaleType = Enum.ScaleType.Tile,
			TileSize = UDim2.fromOffset(px(2.4), px(1.2)),
			ImageColor3 = c,
			ZIndex = i,
		})
	end
	local t = creer("Frame", p, { Name = "Tete", Size = dim(1, 0, 0, ht), ZIndex = 2 })
	Kit.coin(t, 1.95)
	creer("UIGradient", t, { Rotation = 90, Color = ColorSequence.new(clair, couleur) })
	local bas = creer("Frame", t, { Position = dim(0, 0, 0, 2), Size = dim(1, 0, 0, ht - 2) }) -- blanc : le dégradé multiplie
	creer("UIGradient", bas, { Rotation = 90, Color = ColorSequence.new(clair:Lerp(couleur, 2 / ht), couleur) })
	Kit.ecailles(t, 1.95, 0.2)
	return t
end

export type Options = {
	titre: string,
	icone: string,
	couleur: string,
	onglets: { Onglet },
	gabarit: string?, -- titre le plus long du groupe : les onglets gardent leur place d'une page à l'autre
	actif: string,
	l: number,
	h: number,
	sansAnim: boolean?,
	centre: boolean?,
	matiere: string?, -- phase 2 : écran en style « Royaume » (antre, forge, parchemin…)
	fermer: () -> (),
	onglet: (string) -> (),
}
-- place prise par les boutons Roblox en haut à gauche, en pixels depuis le bord de la fenêtre (téléphone surtout). Le
-- chat, caché pendant un menu, la rétrécit : on garde la plus grande vue, sinon les onglets glissaient de 44 pixels sous
-- le doigt au premier changement d'onglet (audit F170).
local barreRoblox = 0
local function retraitRoblox(gui: ScreenGui, gauche: number, haut: number): number
	local i = GuiService.TopbarInset
	barreRoblox = math.max(barreRoblox, i.Min.X)
	return if haut < i.Max.Y then math.max(0, barreRoblox - gui.AbsolutePosition.X - gauche) else 0
end

function Fenetre.creer(gui: ScreenGui, o: Options): Fen
	local tel = Kit.tel()
	local ht = if tel then 4.4 else 4.9
	local dy = if tel then 0 elseif Kit.manette then -1.4 else 0.6
	local v = voile(gui, 10, 0.35, o.fermer)
	local r, p, ech = support(gui, o.l, o.h, dy, 11)
	r:SetAttribute("Couleur", o.couleur)
	r.SelectionGroup = true
	for _, d in { "Up", "Down", "Left", "Right" } do -- la manette reste dans la fenêtre
		(r :: any)["SelectionBehavior" .. d] = Enum.SelectionBehavior.Stop
	end
	local couleurMenu = Kit.MENU[o.couleur] or Kit.MENU.parametres
	local t: Frame
	if o.matiere then -- Royaume : anneau de pierre, intérieur de la matière, titre sur un ruban
		Royaume.habiller(p, o.matiere, 0.7, ht + 0.35)
		t = Kit.zone(p, { Name = "Tete", Size = dim(1, 0, 0, ht), ZIndex = 2 })
	else
		t = bandeau(p, o.l, couleurMenu, ht)
	end
	local g = retraitRoblox(gui, (gui.AbsoluteSize.X - px(o.l)) / 2, (gui.AbsoluteSize.Y - px(o.h)) / 2 + px(dy))
		/ Kit.rem
	local ti = if tel then 5 else 5.8
	if not o.centre then
		Kit.icone(t, o.icone, ti, { Position = dim(0, g - 0.2, 0, ht - 0.55 - ti), ZIndex = 3 })
	end
	local gauche = Kit.zone(t, { Position = dim(0, g + ti + 0.4, 0, 0), Size = dim(1, -(g + ti), 1, 0), ZIndex = 3 })
	-- CQ V3 : sans onglets, le ruban d'une fenêtre Royaume est centré (comme sur les maquettes)
	local auCentre = o.centre or (o.matiere ~= nil and #o.onglets <= 1)
	if auCentre then
		gauche.Position, gauche.Size = UDim2.new(), UDim2.fromScale(1, 1)
	end
	Kit.ligne(gauche, 0.45, if auCentre then Enum.HorizontalAlignment.Center else nil)
	local tt = if o.centre then (if tel then 2.4 else 2.9) elseif tel then 2 else 2.35
	local part: number?, margeOnglet = 1, 0.95
	if #o.onglets > 1 then
		local textes = {}
		for i, x in o.onglets do
			textes[i] = Kit.mesure(x.texte, 1.08, "titre").X / Kit.rem
		end
		local voulu = if o.matiere
			then Royaume.largeurRuban(o.titre, tt * 0.86, ht - 1.1, o.gabarit)
			else Kit.mesure(o.titre, tt, "titre").X
		part, margeOnglet = Onglets.repartir(o.l, g + ti + 0.4, textes, voulu / Kit.rem, Kit.manette == true)
	end
	if not part then
		r:SetAttribute("SansRuban", true)
	elseif o.matiere then
		Royaume.ruban(
			gauche,
			o.titre,
			couleurMenu,
			tt * 0.86 * part,
			(ht - 1.1) * part,
			{ Name = "Titre" },
			if #o.onglets > 1 then o.gabarit else nil
		)
	else
		Kit.titre(gauche, o.titre, tt * part, { Name = "Titre" }, { contour = 0.13 })
	end
	local lb = Kit.zone(gauche, { LayoutOrder = 1, Size = dim(0, 0.4, 0, 1) })
	local pastilles: { [string]: (string?) -> () } = {}
	if #o.onglets > 1 and Kit.manette then
		lb.Size = dim(0, 2.8, 0, 2)
		Kit.touche(lb, "LB")
	end
	for i, x in o.onglets do
		if #o.onglets < 2 then
			break -- un onglet seul ne mène nulle part et décentrait le titre
		end
		local a = x.id == o.actif
		local b = creer("TextButton", nil, {
			Text = "",
			LayoutOrder = i + 1,
			Size = dim(0, 0, 0, if tel then 2.9 else 2.45),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundColor3 = if a then Kit.BLANC else Kit.ENCRE,
			BackgroundTransparency = if a then 0 else 0.65,
		})
		Kit.coin(b, 0.9)
		if a then
			Kit.contour(b, 0.16)
		end
		local int = Kit.zone(b, { Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X })
		Kit.marge(int, margeOnglet, 0)
		Kit.ligne(int, 0)
		Kit.titre(int, x.texte, 1.08, nil, { couleur = if a then Kit.ENCRE else Kit.BLANC })
		pastilles[x.id] = Kit.pastille(b)
		pastilles[x.id](x.pastille)
		Kit.cliquable(b, "Onglet_" .. x.id, function()
			if not a then
				o.onglet(x.id)
			end
		end)
		b.Parent = gauche
	end
	if #o.onglets > 1 and Kit.manette then
		local rb = Kit.zone(gauche, { LayoutOrder = 99, Size = dim(0, 2.8, 0, 2) })
		Kit.touche(rb, "RB")
	end
	local droite = Kit.zone(t, {
		Name = "Droite",
		AnchorPoint = Vector2.new(1, 0),
		Position = dim(1, -5.2, 0, 0),
		Size = dim(0, 20, 1, 0),
		ZIndex = 4,
	})
	Kit.ligne(droite, 0.6, Enum.HorizontalAlignment.Right)
	Kit.bouton(t, "", { cle = "Fermer", c = "rouge", i = "x", t = 1.5 }, {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = dim(1, -1, 0.5, 0),
		Size = dim(0, 3.4, 0, 3.4),
		ZIndex = 4,
	}, o.fermer)
	-- audit F211 : le contenu touchait le cadre doré (gauche, droite, bas) et laissait une bande vide sous le titre
	local mx, my = 1.1, 1.75
	if o.matiere then
		mx, my = 1.6, 1.25
	end
	local l, h = o.l - 2 * mx, o.h - ht - 2.75
	local corps = Kit.zone(p, { Name = "Corps", Position = dim(0, mx, 0, ht + my), Size = dim(0, l, 0, h), ZIndex = 1 })
	fond(1)
	if not o.sansAnim then
		entrer(ech)
	else
		v.BackgroundTransparency = 0.65
		corps.Position += dim(0, 1.6, 0, 0)
		Kit.anime(corps, 0.16, { Position = dim(0, mx, 0, ht + my) })
	end
	local fini = false
	return {
		racine = r,
		corps = corps,
		droite = droite,
		l = l,
		h = h,
		cadre = place(gui, o.l, o.h, dy),
		pastilles = pastilles,
		fermer = function(rapide: boolean?)
			if fini then
				return
			end
			fini = true
			fond(-1)
			if rapide then
				v:Destroy()
				Kit.jeter(r)
			else
				sortir(r, ech, v)
			end
		end,
	}
end

-- ===== boîtes de dialogue =====
export type Dialogue = { corps: Frame, l: number, h: number, racine: Frame, fermer: () -> (), cadre: Rect? }
local pile: { Dialogue } = {}
function Fenetre.dialogueOuvert(): Dialogue?
	return pile[#pile]
end
function Fenetre.fermerDialogues()
	for i = #pile, 1, -1 do
		pile[i].fermer()
	end
end
-- manette : la sélection revient où elle était ; si la fenêtre a été refaite entre-temps, sur le bouton du même nom.
-- Après une grande carte, plus rien n'était sélectionné (audit F353).
local function rendreSelection(gui: ScreenGui, avant: GuiObject?)
	if not Kit.manette or not avant then
		return
	end
	local fenetre = gui:FindFirstChild("Fenetre")
	if avant:IsDescendantOf(game) then
		GuiService.SelectedObject = avant
	elseif fenetre then
		Fenetre.viser(fenetre, avant.Name)
	end
end
-- o : titre, couleur (menu), l, h ; fermée par B, par le voile ou par ses boutons. croix = true pour un choix sans
-- bouton « Annuler » : au téléphone il remplit presque l'écran, et rien ne montrait comme en sortir (audit F218)
function Fenetre.dialogue(gui: ScreenGui, o: Kit.Props): Dialogue
	local avant = GuiService.SelectedObject
	local self: Dialogue = {} :: any
	local l, h = o.l or 38, o.h or 20
	-- audit F301 : dans le cadre de parchemin, textes et boutons touchaient presque la bordure (3 px). Le cadre est un peu
	-- plus grand et les marges plus larges : la place du contenu ne change pas
	local royaume = Kit.theme == "royaume"
	local cote, haut, bas = 1.3, 3.6 + 1.75, 1.1
	if royaume then
		cote, haut, bas = 2.2, 4.8, 2
		l, h = l + 1.8, h + 0.35
	end
	local v = voile(gui, 30, 0.5, function()
		self.fermer()
	end)
	local r, p, ech = support(gui, l, h, 0, 31)
	r.Name = "Dialogue"
	r.SelectionGroup = true
	local tete: Frame
	for _, d in { "Up", "Down", "Left", "Right" } do
		(r :: any)["SelectionBehavior" .. d] = Enum.SelectionBehavior.Stop
	end
	if royaume then -- ouverte depuis un écran « Royaume » : parchemin et ruban
		Royaume.habiller(p, "parchemin", 0.6, 3.9)
		tete = Kit.zone(p, { Name = "Tete", Size = dim(1, 0, 0, 3.6), ZIndex = 2 })
		Royaume.ruban(tete, o.titre or "", Kit.MENU[o.couleur or "parametres"], 1.35, 2.8, {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = dim(0.5, 0, 0, 0.55),
		})
	else
		tete = bandeau(p, l, Kit.MENU[o.couleur or "parametres"], 3.6)
		Kit.titre(tete, o.titre or "", 1.6, {
			Position = dim(0, 1.3, 0, 0.6),
			Size = dim(1, if o.croix then -6 else -2.6, 0, 2.4),
			ZIndex = 3,
		}, {
			contour = 0.12,
			ajuste = true,
		})
	end
	if o.croix then
		Kit.bouton(tete, "", { cle = "Fermer", c = "rouge", i = "x", t = 1.4 }, {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = dim(1, -0.95, 0, 2.35),
			Size = dim(0, 3.2, 0, 3.2),
			ZIndex = 4,
		}, function()
			self.fermer()
		end)
	end
	self.racine, self.l, self.h, self.cadre = r, l - 2 * cote, h - haut - bas, place(gui, l, h, 0)
	self.corps = Kit.zone(p, en(cote, haut, self.l, self.h))
	fond(1)
	entrer(ech)
	function self.fermer()
		local i = table.find(pile, self)
		if not i then
			return
		end
		table.remove(pile, i)
		fond(-1)
		sortir(r, ech, v)
		if o.ferme then
			o.ferme()
		end
		rendreSelection(gui, avant)
	end
	table.insert(pile, self)
	if Kit.manette then
		task.defer(Fenetre.viser, r)
	end
	return self
end
-- grande carte au centre de l'écran, sans panneau
function Fenetre.calque(gui: ScreenGui, l: number, h: number): Dialogue
	local avant = GuiService.SelectedObject
	local self: Dialogue = {} :: any
	local v = voile(gui, 30, 0.6, function()
		self.fermer()
	end)
	local r = Kit.zone(gui, {
		Name = "Calque",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = dim(0, l, 0, h),
		ZIndex = 31,
	})
	r.SelectionGroup = true
	local ech = creer("UIScale", r)
	fond(1)
	entrer(ech)
	self.racine, self.corps, self.l, self.h = r, r, l, h
	function self.fermer()
		local i = table.find(pile, self)
		if i then
			table.remove(pile, i)
			fond(-1)
			sortir(r, ech, v)
			rendreSelection(gui, avant)
		end
	end
	table.insert(pile, self)
	if Kit.manette then
		task.defer(Fenetre.viser, r)
	end
	return self
end

-- place la sélection de la manette sur le premier élément utile d'une fenêtre
function Fenetre.viser(r: Instance, nom: string?)
	if not Kit.manette or not r:IsDescendantOf(game) then
		return
	end
	local voulu = if nom then r:FindFirstChild(nom, true) else nil
	if voulu and voulu:IsA("GuiObject") then
		GuiService.SelectedObject = voulu
		return
	end
	local mieux: GuiObject?, note = nil, math.huge
	for _, b in r:GetDescendants() do
		if
			b:IsA("GuiButton")
			and b.Selectable
			and b.Visible
			and b.Name ~= "Fermer"
			and string.sub(b.Name, 1, 7) ~= "Onglet_"
		then
			local n = b.AbsolutePosition.Y * 2 + b.AbsolutePosition.X - (if b:GetAttribute("Choisi") then 1e5 else 0)
			if n < note then
				mieux, note = b, n
			end
		end
	end
	GuiService.SelectedObject = mieux or (r:FindFirstChild("Fermer", true) :: GuiObject?)
end

return Fenetre
