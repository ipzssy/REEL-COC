--!strict
-- Fenêtres : fond de nuit, bandeau de la couleur du menu, onglets accrochés au contenu, croix, ouverture et fermeture
-- animées. Une seule grande fenêtre à la fois (Hud) ; les boîtes de dialogue se posent par-dessus.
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
	local but = if ouvertes > 0 then 10 else 0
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
		BackgroundColor3 = Kit.NOIR,
		BackgroundTransparency = 1,
		Selectable = false,
		ZIndex = z,
	})
	Kit.anime(v, 0.18, { BackgroundTransparency = 1 - opacite })
	v.Activated:Connect(
		function() -- sans argument : `fermer` prenait le clic reçu pour « ferme sans glisser » (F374)
			clic()
		end
	)
	return v
end

local COIN = 1.1
-- support centré, panneau de nuit et son ombre
local function support(gui: ScreenGui, l: number, h: number, dy: number, z: number): (Frame, Frame)
	local r = Kit.zone(gui, {
		Name = "Fenetre",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = dim(0.5, 0, 0.5, dy),
		Size = dim(0, l, 0, h),
		ZIndex = z,
	})
	local p = Kit.boite(r, { Name = "Panneau", Size = UDim2.fromScale(1, 1), Active = true }, {
		fond = Kit.FOND,
		coin = COIN,
		trait = 0.26,
	})
	Kit.ombre(p, 2.2, 0.8, 0.55)
	Kit.ecailles(p, COIN, 0.05)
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
	return r, p
end
-- place à l'écran une fois l'animation d'ouverture finie
local function place(gui: ScreenGui, l: number, h: number, dy: number): Rect
	local milieu = gui.AbsolutePosition + gui.AbsoluteSize / 2 + Vector2.new(0, px(dy))
	local demi = Vector2.new(px(l), px(h)) / 2
	return Rect.new(milieu - demi, milieu + demi)
end
-- Une fenêtre arrive et repart en glissant. Avant, elle grandissait : le moteur replaçait tous ses éléments et redessinait
-- ses textes à chaque image, soit 50 à 62 ms par image pour l'écran « Dragons », contre 14 à 19 ms en glissant (audit F357).
-- `bond` : la grande carte, légère, garde son bond.
local function entrer(r: Frame, bond: UIScale?)
	Kit.son("ouverture")
	if Kit.reduit then
		return
	end
	if bond then
		bond.Scale = 0.82
		Kit.anime(bond, 0.26, { Scale = 1 }, Enum.EasingStyle.Back)
	else
		local but = r.Position
		r.Position = but + dim(0, 0, 0, 5)
		Kit.anime(r, 0.26, { Position = but }, Enum.EasingStyle.Back)
	end
end
local function sortir(r: Frame, v: GuiObject?, bond: UIScale?)
	Kit.son("fermeture")
	if v then
		Kit.anime(v, 0.15, { BackgroundTransparency = 1 })
		task.delay(0.17, v.Destroy, v)
	end
	creer("TextButton", r, { -- plus aucun clic possible pendant la sortie
		Name = "Garde",
		Text = "",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Selectable = false,
		ZIndex = 100,
	})
	if bond then
		Kit.anime(bond, 0.15, { Scale = 0.7 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
		Kit.anime(r, 0.15, { Position = r.Position + UDim2.fromScale(0, 0.06) })
	else
		Kit.anime(r, 0.15, { Position = r.Position + UDim2.fromScale(0, 1) }, nil, Enum.EasingDirection.In)
	end
	task.delay(if Kit.reduit then 0 else 0.15, Kit.jeter, r)
end

export type Options = {
	titre: string,
	icone: string,
	couleur: string, -- clé de Kit.MENU
	onglets: { Onglet },
	gabarit: string?, -- titre le plus long du groupe : les onglets gardent leur place d'une page à l'autre
	actif: string,
	l: number,
	h: number,
	sansAnim: boolean?,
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
	local v = voile(gui, 10, 0.3, o.fermer)
	local r, p = support(gui, o.l, o.h, dy, 11)
	r.SelectionGroup = true
	for _, d in { "Up", "Down", "Left", "Right" } do -- la manette reste dans la fenêtre
		(r :: any)["SelectionBehavior" .. d] = Enum.SelectionBehavior.Stop
	end
	local couleur = Kit.MENU[o.couleur] or Kit.MENU.parametres
	local t = Royaume.tete(p, couleur, ht, COIN)
	local g = retraitRoblox(gui, (gui.AbsoluteSize.X - px(o.l)) / 2, (gui.AbsoluteSize.Y - px(o.h)) / 2 + px(dy))
		/ Kit.rem
	local ti = if tel then 5 else 5.8
	Kit.icone(t, o.icone, ti, { Position = dim(0, g - 0.2, 0, ht - 0.45 - ti), ZIndex = 3 })
	local debut = g + ti + 0.4
	local tt = if tel then 2 else 2.3
	local part: number?, margeOnglet = 1, 0.95
	local textes: { number } = {}
	if #o.onglets > 1 then
		for i, x in o.onglets do
			textes[i] = Kit.mesure(x.texte, 1.15, "titre").X / Kit.rem
		end
		-- le titre le plus long du groupe : les onglets ne bougent pas d'une page à l'autre
		local voulu = math.max(Kit.mesure(o.titre, tt, "titre").X, Kit.mesure(o.gabarit or "", tt, "titre").X) / Kit.rem
		part, margeOnglet = Onglets.repartir(o.l, debut, textes, voulu, Kit.manette == true)
		debut += if part then voulu * part + 0.9 else 0
	end
	if part then
		Kit.titre(t, o.titre, tt * part, {
			Name = "Titre",
			AnchorPoint = Vector2.new(0, 0.5),
			Position = dim(0, g + ti + 0.4, 0.48, 0),
			ZIndex = 3,
		}, { contour = 0.18 })
	else
		r:SetAttribute("SansTitre", true) -- cinq onglets sur un petit écran : l'icône et l'onglet disent déjà la page
	end
	-- onglets : celui de la page a la couleur du contenu, dont il fait partie
	local pastilles: { [string]: (string?) -> () } = {}
	if #o.onglets > 1 then -- un onglet seul ne mène nulle part
		local rang =
			Kit.zone(t, { Name = "Onglets", Position = dim(0, debut, 0, 0), Size = dim(1, -debut, 1, 0), ZIndex = 3 })
		Kit.ligne(rang, 0.45, nil, Enum.VerticalAlignment.Bottom)
		for i, x in o.onglets do
			local a = x.id == o.actif
			local b = creer("TextButton", nil, {
				Text = "",
				LayoutOrder = i + 1,
				-- largeur calculée : avec AutomaticSize, une pastille élargissait son onglet
				Size = dim(
					0,
					textes[i] + 2 * margeOnglet,
					0,
					if a then ht - 0.75 else math.min(ht - 0.75, Kit.auDoigt(ht - 1.15))
				),
				BackgroundColor3 = if a then Kit.FOND else couleur:Lerp(Kit.NOIR, 0.42),
			})
			Kit.coin(b, 0.8, "haut")
			if not a then
				creer("Frame", b, {
					Name = "Filet",
					AnchorPoint = Vector2.new(0, 1),
					Position = UDim2.fromScale(0, 1),
					Size = dim(1, 0, 0, 0.2),
					BackgroundColor3 = Kit.NOIR,
				})
			end
			local int = Kit.zone(b, { Size = UDim2.fromScale(1, 1), ZIndex = 2 })
			Kit.ligne(int, 0, Enum.HorizontalAlignment.Center)
			Kit.titre(int, x.texte, 1.15, nil, { contour = 0.13, couleur = if a then Kit.OR else nil })
			pastilles[x.id] = Kit.pastille(b)
			pastilles[x.id](x.pastille)
			Kit.cliquable(b, "Onglet_" .. x.id, function()
				if not a then
					o.onglet(x.id)
				end
			end)
			b.Parent = rang
		end
		if Kit.manette then
			for i, nom in { "LB", "RB" } do
				local z =
					Kit.zone(rang, { LayoutOrder = if i == 1 then 0 else 99, Size = dim(0, 2.8, 0, ht * 0.5 + 1) })
				Kit.touche(z, nom)
			end
		end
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
		Size = dim(0, Kit.auDoigt(3.4), 0, Kit.auDoigt(3.4)),
		ZIndex = 4,
	}, o.fermer)
	-- audit F211 : le contenu ne touche jamais le bord, et suit le bandeau sans bande vide
	local mx, my = 1.4, 1.2
	local l, h = o.l - 2 * mx, o.h - ht - 2.5
	local corps = Kit.zone(p, { Name = "Corps", Position = dim(0, mx, 0, ht + my), Size = dim(0, l, 0, h), ZIndex = 1 })
	fond(1)
	local cadre = place(gui, o.l, o.h, dy)
	r:SetAttribute("Place", cadre) -- les messages se rangent à côté (Notifs), même pendant qu'elle glisse
	if not o.sansAnim then
		entrer(r)
	else
		v.BackgroundTransparency = 0.7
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
		cadre = cadre,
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
				sortir(r, v)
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
-- o : titre, couleur (menu), l, h ; fermée par B, par la croix, par le voile ou par ses boutons
function Fenetre.dialogue(gui: ScreenGui, o: Kit.Props): Dialogue
	local avant = GuiService.SelectedObject
	local self: Dialogue = {} :: any
	local l, h = (o.l or 38) + 0.6, (o.h or 20) + 0.15
	local cote, haut, bas = 1.6, 4.9, 1.7
	local v = voile(gui, 30, 0.5, function()
		self.fermer()
	end)
	local r, p = support(gui, l, h, 0, 31)
	r.Name = "Dialogue"
	r.SelectionGroup = true
	for _, d in { "Up", "Down", "Left", "Right" } do
		(r :: any)["SelectionBehavior" .. d] = Enum.SelectionBehavior.Stop
	end
	local tel = Kit.tel()
	local ht, croix = if tel then 4.1 else 3.7, Kit.auDoigt(3.1) -- la croix a la taille d'un doigt au téléphone
	local tete = Royaume.tete(p, Kit.MENU[o.couleur or "parametres"], ht, COIN)
	-- au téléphone, une boîte haute passe sous les boutons de Roblox : son titre commence après eux. Le texte est à 0,9 rem
	-- du haut : s'ils ne touchent que ce bord, il garde sa place
	local g = retraitRoblox(gui, (gui.AbsoluteSize.X - px(l)) / 2, (gui.AbsoluteSize.Y - px(h)) / 2 + px(0.9)) / Kit.rem
	local xt = math.max(1.6, g + 0.4)
	Kit.titre(tete, o.titre or "", 1.65, {
		Name = "Titre",
		Position = dim(0, xt, 0, 0),
		Size = dim(1, -xt - 4.8, 0, ht - 0.2),
		ZIndex = 3,
	}, { contour = 0.16, ajuste = true })
	Kit.bouton(tete, "", { cle = "Fermer", c = "rouge", i = "x", t = 1.3 }, {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = dim(1, -0.6, 0, ht / 2 - 0.1),
		Size = if tel then dim(0, math.max(3.5, croix), 0, croix) else dim(0, 2.9, 0, 2.7),
		ZIndex = 4,
	}, function()
		self.fermer()
	end)
	self.racine, self.l, self.h, self.cadre = r, l - 2 * cote, h - haut - bas, place(gui, l, h, 0)
	self.corps = Kit.zone(p, en(cote, haut, self.l, self.h))
	fond(1)
	entrer(r)
	function self.fermer()
		local i = table.find(pile, self)
		if not i then
			return
		end
		table.remove(pile, i)
		fond(-1)
		sortir(r, v)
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
	entrer(r, ech)
	self.racine, self.corps, self.l, self.h = r, r, l, h
	function self.fermer()
		local i = table.find(pile, self)
		if i then
			table.remove(pile, i)
			fond(-1)
			sortir(r, v, ech)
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
	local voulu = if nom then Kit.trouver(r, nom) else nil
	if voulu then
		GuiService.SelectedObject = voulu
		return
	end
	local mieux: GuiObject?, note = nil, math.huge
	-- la croix seulement s'il n'y a rien d'autre. Audit F370 : un bouton « Fermer » en toutes lettres était écarté aussi, et
	-- la croix d'une fenêtre ouverte par-dessus une autre s'appelle « Fermer_2 » : la manette n'avait plus de sélection
	local croix: GuiObject? = nil
	for _, b in r:GetDescendants() do
		if
			b:IsA("GuiButton")
			and b.Selectable
			and b.Visible
			and string.sub(b.Name, 1, 7) ~= "Onglet_"
			and not Kit.jete(b)
		then
			if b.Name == "Fermer" or string.sub(b.Name, 1, 7) == "Fermer_" then
				croix = croix or b
				continue
			end
			local n = b.AbsolutePosition.Y * 2 + b.AbsolutePosition.X - (if b:GetAttribute("Choisi") then 1e5 else 0)
			if n < note then
				mieux, note = b, n
			end
		end
	end
	GuiService.SelectedObject = mieux or croix
end

return Fenetre
