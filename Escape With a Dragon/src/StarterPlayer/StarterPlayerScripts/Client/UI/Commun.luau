--!strict
-- Éléments partagés par plusieurs écrans : recherche, filtres, fiche illustrée avec aperçu 3D, grande carte, confirmations.
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")

local Shared = game.ReplicatedStorage.Shared
local Catalog = require(Shared.Catalog)
local GameConfig = require(Shared.Config.GameConfig)
local Layout = require(Shared.Config.Layout)
local ModelFactory = require(Shared.Util.ModelFactory)

local Apercu = require(script.Parent.Apercu)
local Cartes = require(script.Parent.Cartes)
local Donnees = require(script.Parent.Donnees)
local Fenetre = require(script.Parent.Fenetre)
local Kit = require(script.Parent.Kit)
local Royaume = require(script.Parent.Royaume)

local Commun = {}
local px, dim, creer, en = Kit.px, Kit.dim, Kit.creer, Kit.en
type Ctx = Fenetre.Ctx
type Props = Kit.Props

-- minuscules sans accents : « glacon » trouve « Glaçon »
local PLATS = {
	["é"] = "e",
	["è"] = "e",
	["ê"] = "e",
	["ë"] = "e",
	["à"] = "a",
	["â"] = "a",
	["î"] = "i",
	["ï"] = "i",
	["ô"] = "o",
	["ö"] = "o",
	["û"] = "u",
	["ù"] = "u",
	["ç"] = "c",
	["É"] = "e",
	["œ"] = "oe",
	["Œ"] = "oe",
	["Î"] = "i",
	["À"] = "a",
} :: { [string]: string }
function Commun.plat(t: string): string
	for a, b in PLATS do
		t = string.gsub(t, a, b)
	end
	return string.lower(t)
end
function Commun.contient(nom: string, cherche: string): boolean
	return cherche == "" or string.find(Commun.plat(nom), Commun.plat(cherche), 1, true) ~= nil
end

-- champ de recherche : le texte est gardé dans ctx.etat.cherche ; change() filtre sans reconstruire
function Commun.recherche(ctx: Ctx, parent: Instance, invite: string, p: Props, change: (string) -> ())
	local f = Kit.boite(parent, p, { fond = Kit.PUITS, coin = 0.7, trait = 0.13 })
	Kit.symbole(f, "loupe", 1.3, Kit.SOURD, { AnchorPoint = Vector2.new(0, 0.5), Position = dim(0, 0.8, 0.5, 0) })
	local t: TextBox = creer("TextBox", f, {
		Name = "Recherche",
		BackgroundTransparency = 1,
		Position = dim(0, 2.5, 0, 0),
		Size = dim(1, -3, 1, 0),
		Font = Enum.Font.BuilderSansBold,
		TextSize = Kit.corps(1.05),
		TextColor3 = Kit.BLANC,
		PlaceholderText = invite,
		PlaceholderColor3 = Kit.SOURD,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
		Text = ctx.etat.cherche or "",
	})
	t:GetPropertyChangedSignal("Text"):Connect(function()
		if #t.Text > 30 then
			t.Text = string.sub(t.Text, 1, 30)
		end
		ctx.etat.cherche = t.Text
		change(t.Text)
	end)
end

-- bouton de filtre : chaque appui passe au choix suivant
function Commun.suivant(parent: Instance, cle: string, picto: string, texte: string, p: Props, clic: () -> ())
	local b = creer("TextButton", nil, { Text = "", BackgroundColor3 = Kit.PANNEAU })
	for k, v in p do
		b[k] = v
	end
	Kit.coin(b, 0.7)
	Kit.contour(b, 0.13)
	Kit.symbole(b, picto, 1.2, nil, { AnchorPoint = Vector2.new(0, 0.5), Position = dim(0, 0.7, 0.5, 0) })
	Kit.texte(
		b,
		texte,
		{ t = 1, police = "gras", ajuste = true },
		{ Position = dim(0, 2.2, 0, 0), Size = dim(1, -2.7, 1, 0) }
	)
	Kit.cliquable(b, cle, clic)
	b.Parent = parent
end

-- rangée de choix ronds ; options { { id, texte } }
function Commun.puces(ctx: Ctx, parent: Instance, champ: string, options: { { string } }, p: Props): Frame
	local f = Kit.zone(parent, p)
	Kit.ligne(f, 0.6)
	for i, o in options do
		Kit.puce(f, o[2], nil, {
			actif = ctx.etat[champ] == o[1],
			cle = champ .. "_" .. o[1],
			t = 1,
			clic = function()
				ctx.etat[champ] = o[1]
				ctx.refaire()
			end,
		}, { LayoutOrder = i })
	end
	return f
end

-- fond d'une illustration en haut d'un panneau ou d'une carte, bord à bord (couleur, ou nom d'une rareté)
function Commun.toile(parent: Instance, p: Props, coin: number, couleur: Color3 | string): Frame
	local clair, c, sombre
	if type(couleur) == "string" then
		clair, c, sombre = Royaume.fond(couleur)
	else
		clair, c, sombre = couleur:Lerp(Kit.BLANC, 0.35), couleur, couleur:Lerp(Kit.NOIR, 0.2)
	end
	local f = creer("Frame", nil, p)
	Kit.coin(f, coin, "haut")
	Royaume.degrade(f, 90, 0, clair, 0.6, c, 1, sombre)
	f.Parent = parent
	return f
end

-- message au milieu d'une liste vide
function Commun.vide(parent: Instance, picto: string, texte: string): Frame
	local f = Kit.zone(parent, { Name = "Vide" })
	Kit.pile(f, 0.6, Enum.VerticalAlignment.Center, Enum.HorizontalAlignment.Center)
	Kit.picto(f, picto, 4.5, nil, { LayoutOrder = 1 })
	Kit.texte(f, texte, { t = 1.1, multi = true, x = Enum.TextXAlignment.Center, couleur = Kit.SOURD }, {
		LayoutOrder = 2,
		Size = UDim2.fromScale(0.8, 0),
	})
	return f
end

-- place libre : l'icône éteinte de ce qu'elle attend, à la taille de la place
function Commun.libre(parent: Instance, p: Props, picto: string, titre: string, sous: string?): Frame
	local f = Kit.boite(parent, p, { fond = Kit.PUITS, coin = 0.9, trait = 0.13, couleur = Kit.TRAIT })
	Kit.pile(f, 0.3, Enum.VerticalAlignment.Center, Enum.HorizontalAlignment.Center)
	Kit.icone(f, picto, 1, {
		LayoutOrder = 1,
		Size = UDim2.fromScale(0.8, 0.36),
		ImageColor3 = Kit.SOURD,
		ImageTransparency = 0.5,
	})
	Kit.titre(
		f,
		titre,
		1.1,
		{ LayoutOrder = 2, Size = dim(0.9, 0, 0, 1.4) },
		{ couleur = Kit.SOURD, ajuste = true, x = Enum.TextXAlignment.Center }
	)
	if sous then
		Kit.texte(
			f,
			sous,
			{ t = 0.95, couleur = Kit.SOURD, ajuste = true, x = Enum.TextXAlignment.Center },
			{ LayoutOrder = 3, Size = dim(0.9, 0, 0, 1.4) }
		)
	end
	return f
end

export type Sujet = {
	sp: any,
	lezard: boolean?,
	mutation: string?,
	niveau: number?,
	taille: string?,
	uid: string?,
	depart: boolean?, -- dragon de départ : apparence exclusive
	stats: { { any } },
}

local function modele(x: Sujet): Model
	return if x.lezard
		then ModelFactory.lizard(x.sp, Catalog.rarityColor(x.sp.rarity))
		else ModelFactory.dragon(x.sp, x.mutation or "Normal", x.depart)
end
-- aperçu 3D qui tourne, à la place de l'image de la fiche (`parent` contient déjà la vue de Cartes)
function Commun.apercu3D(parent: GuiObject, cle: string, x: Sujet)
	local _, fond = Royaume.fond(x.sp.rarity)
	local vp = Apercu.montrer(parent, UDim2.new(), UDim2.fromScale(1, 1), {
		cle = cle,
		contenu = x.sp.id .. "|" .. (x.mutation or "") .. (if x.depart then "|depart" else ""),
		fond = fond,
		recul = if x.lezard then nil else 0.95,
		seul = parent:FindFirstChild("Portrait", true) == nil,
		modele = function()
			return modele(x)
		end,
	})
	vp.ZIndex = 2
	task.spawn(Cartes.relais, parent, vp)
end

-- Grande carte au centre ; boutons { { texte, couleur, picto, clic } } sous la carte
function Commun.grandeCarte(ctx: Ctx, x: Sujet, boutons: { { any } }?)
	local haut = ctx.gui.AbsoluteSize.Y / Kit.rem
	local b: { { any } } = boutons or {}
	local e = math.min(1.25, (haut - 4 - (if #b > 0 then 5 else 0)) / 31)
	local c = Fenetre.calque(ctx.gui, math.max(21 * e, 34), 30 * e + (if #b > 0 then 5.4 else 0))
	Cartes.grande(c.corps, e, x.sp, x, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0) })
	local bas = Kit.zone(
		c.corps,
		{ AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 1), Size = dim(1, 0, 0, 4.2) }
	)
	Kit.ligne(bas, 0.9, Enum.HorizontalAlignment.Center)
	for i, o in b do
		Kit.bouton(
			bas,
			o[1],
			{ cle = "Grande_" .. i, c = o[2], i = o[3], t = 1.25 },
			{ LayoutOrder = i, Size = dim(0, 0, 0, 3.8) },
			function()
				c.fermer()
				if o[4] then
					o[4]()
				end
			end
		)
	end
end

-- illustration de la fiche : élément, rareté, mutation ; toucher l'image ouvre la grande carte, « 3D » l'aperçu
function Commun.fiche(ctx: Ctx, parent: Instance, p: Props, l: number, h: number, x: Sujet, boutons: { { any } }?)
	local f = creer("TextButton", nil, { Text = "", BackgroundTransparency = 1, Size = dim(0, l, 0, h) })
	for k, v in p do
		f[k] = v
	end
	Cartes.vue(f, px(l), px(h), {
		rarete = x.sp.rarity,
		mutation = x.mutation,
		cle = (if x.lezard then "L_" else "D_") .. x.sp.id,
		depart = x.depart,
		place = "fiche",
		sansModele = ctx.etat.vue3D,
		coin = 1,
		cote = "haut",
		zoom = if h < l * 0.5 then 1.0 else 1.1,
	})
	if ctx.etat.vue3D then
		Commun.apercu3D(f, "Fiche" .. (if x.lezard then "L" else "D"), x)
	end
	local e = Kit.zone(f, { Position = dim(0, 0.6, 0, 0.6), Size = dim(1, -1.2, 0, 2.1), ZIndex = 3 })
	Kit.ligne(e, 0.35)
	if x.sp.element then
		Cartes.element(e, x.sp.element, 2.1, { LayoutOrder = 1 })
	end
	Cartes.rarete(e, x.sp.rarity, 0.95, { LayoutOrder = 2 })
	Cartes.mutation(e, x.mutation, 0.95, { LayoutOrder = 3 })
	Kit.puce(f, if ctx.etat.vue3D then "Image" else "3D", "tour", {
		cle = "Voir3D",
		t = 0.95,
		clic = function()
			ctx.etat.vue3D = not ctx.etat.vue3D
			ctx.refaire()
		end,
	}, { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -px(0.6), 1, -px(0.6)), ZIndex = 4 })
	Kit.cliquable(f, "VoirEnGrand", function()
		Commun.grandeCarte(ctx, x, boutons)
	end)
	f.Parent = parent
end

function Commun.sujetDragon(e: Donnees.Dragon): Sujet
	return {
		sp = e.sp,
		uid = e.uid,
		mutation = e.d.mutation,
		niveau = e.d.level or 1,
		taille = e.d.size,
		depart = e.d.depart,
		stats = Cartes.statsDragon(e.v),
	}
end

-- carte d'un dragon du joueur
function Commun.carteDragon(parent: Instance, l: number, e: Donnees.Dragon, o: Props): Cartes.Carte
	local b = table.clone(o)
	b.mutation = e.d.mutation
	b.depart = e.d.depart
	b.niveau = if o.sansNiveau then nil else e.d.level or 1
	b.cadenas = e.d.locked
	b.production = e.d.slot ~= nil and not o.sansNiveau
	b.valeur = o.valeur or (Donnees.fmt(e.v.parMin) .. "/min")
	b.picto = o.picto or (if o.valeur then nil else "coin")
	b.cle = o.cle or ("Dragon_" .. e.uid)
	return Cartes.carte(parent, l, e.sp, b, { LayoutOrder = o.ordre or 0 })
end

-- Longue liste de cartes (CQ intégration V2, CQ V3, F333, F344). Une case vide par élément : la liste garde sa hauteur, la
-- recherche masque des cases. Une carte compte ~60 éléments : elle n'est construite que près de la zone visible, 3 par
-- image, et détruite quand elle s'en éloigne beaucoup. Le coût ne dépend plus du nombre de dragons (avant : 5 200
-- éléments pour 200 dragons dans l'Antre, une image de 130 ms dès 60 dragons dans « Montures » et « Compagnons »).
-- `cle` dit ce que montre la liste (filtre, tri). Si elle change, c'est une autre liste : elle part du haut et se remplit
-- rangée par rangée. Sinon l'écran refait garde sa place et toutes ses cartes visibles, sans case vide.
-- `change` : à appeler quand les cases sont prêtes, puis chaque fois que la recherche en masque ou en montre.
-- `vue` : la zone qui défile, quand ce n'est pas la grille. `rang` : l'élément choisi. À la manette, sa carte existe dès
-- l'ouverture si elle est à l'écran, pour que la sélection se pose dessus (audit F354).
export type Liste = { cases: { Frame }, cartes: { [number]: Cartes.Carte }, change: () -> () }
function Commun.liste(
	ctx: Ctx,
	grille: ScrollingFrame,
	canevas: () -> (),
	colonnes: number,
	nombre: number,
	cle: string,
	construire: (Frame, number) -> Cartes.Carte,
	vue: ScrollingFrame?,
	rang: number?
): Liste
	local cadre = vue or grille
	local nom = cadre.Name
	if ctx.etat["liste" .. nom] ~= cle then
		ctx.etat["liste" .. nom] = cle
		ctx.defil[nom] = nil
	end
	local remC = Kit.rem
	local function dansContexte(g: () -> ()) -- même taille de texte qu'à la construction du menu
		local r0 = Kit.rem
		Kit.rem = remC
		g()
		Kit.rem = r0
	end
	local cases: { Frame } = {}
	local cartes: { [number]: Cartes.Carte } = {} -- celles qui existent en ce moment
	for i = 1, nombre do
		cases[i] = creer("Frame", grille, { Name = "Case_" .. i, LayoutOrder = i, BackgroundTransparency = 1 })
	end
	local visibles: { number } = {}
	local aJour, prevu, avance, commence = false, false, false, false
	local plusTard: () -> ()
	local function remplir(limite: number)
		prevu = false
		if Kit.jete(grille) then
			return
		end
		if not aJour then
			aJour = true
			table.clear(visibles)
			for i, x in cases do
				if x.Visible then
					table.insert(visibles, i)
				end
			end
		end
		-- Toutes les places sont lues avant de poser ou d'ôter une carte (audit F357) : en lire une après un changement
		-- obligeait le moteur à recalculer la fenêtre, plusieurs fois par image.
		local haut, hv = cadre.AbsolutePosition.Y, cadre.AbsoluteSize.Y
		local function distance(i: number): number
			local y = cases[i].AbsolutePosition.Y - haut
			return if y < 0 then -y - cases[i].AbsoluteSize.Y else y - hv
		end
		-- les rangées proches sont calculées d'après le pas de la grille, sans lire la place de chaque case
		local n = #visibles
		local premier, dernier = 1, n
		if n > colonnes then
			local y1 = cases[visibles[1]].AbsolutePosition.Y
			local pas = cases[visibles[colonnes + 1]].AbsolutePosition.Y - y1
			if pas > 0 then
				premier = math.max(0, math.floor((haut - hv - y1) / pas) - 1) * colonnes + 1
				dernier = math.min(n, (math.ceil((haut + 2 * hv - y1) / pas) + 2) * colonnes)
			end
		end
		local dabord = if rang
				and Kit.manette
				and not cartes[rang]
				and cases[rang].Visible
				and distance(rang) <= 0
			then rang
			else nil
		local aPoser: { number }, avances: { number } = {}, {} -- les cartes visibles d'abord, puis un écran d'avance
		for k = premier, dernier do
			local i = visibles[k]
			if not cartes[i] and i ~= dabord then
				local d = distance(i)
				if d <= 0 then
					table.insert(aPoser, i)
				elseif avance and d <= hv then
					table.insert(avances, i)
				end
			end
		end
		table.move(avances, 1, #avances, #aPoser + 1, aPoser)
		local aOter: { number } = {}
		local choisi = GuiService.SelectedObject -- manette : cette carte reste, sinon la sélection se perd
		for i in cartes do
			if (not cases[i].Visible or distance(i) > 3 * hv) and not (choisi and choisi:IsDescendantOf(cases[i])) then
				table.insert(aOter, i)
			end
		end

		local function poser(i: number)
			dansContexte(function()
				cartes[i] = construire(cases[i], i)
			end)
		end
		if dabord then
			poser(dabord)
		end
		for k = 1, math.min(limite, #aPoser) do
			poser(aPoser[k])
		end
		-- détruire six cartes d'un coup coûte autant que d'en construire six : même budget par image
		for k = 1, math.min(limite, #aOter) do
			local i = aOter[k]
			Kit.rendreCles(cases[i]) -- audit F355 : refaite plus tard, elle garde son nom, et la manette la retrouve
			cartes[i].o:Destroy()
			cartes[i] = nil
		end
		if #aPoser > limite or #aOter > limite then
			plusTard()
		end
	end
	function plusTard() -- une seule passe par image, à l'image suivante
		if not prevu then
			prevu = true
			RunService.Heartbeat:Once(function()
				remplir(3)
			end)
		end
	end
	cadre:GetPropertyChangedSignal("CanvasPosition"):Connect(plusTard)
	cadre:GetPropertyChangedSignal("AbsoluteSize"):Connect(plusTard)
	local disposition = grille:FindFirstChildOfClass("UIGridLayout")
	if disposition then -- les cases ne sont placées qu'au calcul de la grille
		disposition:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(plusTard)
	end
	local function change()
		aJour = false
		if commence then
			plusTard()
			return
		end
		commence = true
		local place = ctx.defil[nom]
		if place then
			canevas()
			cadre.CanvasPosition = place
			remplir(math.huge)
		elseif Kit.manette then
			remplir(colonnes) -- la sélection se pose sur une carte dès l'ouverture
		else
			task.delay(0, plusTard) -- l'image du clic construit déjà la fenêtre : les cartes viennent dans les suivantes
		end
		task.delay(0.35, function() -- après l'animation d'ouverture
			avance = true
			plusTard()
		end)
	end
	return { cases = cases, cartes = cartes, change = change }
end

-- argent du joueur, à droite du bandeau ; suit l'état en direct
function Commun.bourse(ctx: Ctx, p: Instance)
	local f = Kit.boite(p, {
		Name = "Bourse",
		LayoutOrder = 9,
		Size = dim(0, 0, 0, 2.7),
		AutomaticSize = Enum.AutomaticSize.X,
	}, { fond = Kit.NOIR, coin = 0.7 })
	f.BackgroundTransparency = 0.45
	local z = Kit.zone(f, { Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X })
	Kit.marge(z, 0.5, 0, 0.9, 0)
	Kit.ligne(z, 0)
	local l = Kit.pieceMontant(z, Donnees.fmt(ctx.s.money), 1.3)
	ctx.vif(function(s)
		l.Text = Donnees.fmt(s.money)
	end)
end

-- question avec deux réponses
function Commun.confirmer(
	ctx: Ctx,
	titre: string,
	couleur: string,
	texte: string,
	oui: string,
	c: string,
	clic: () -> (),
	illustration: ((Frame) -> ())?,
	non: string?
)
	-- sans illustration, la hauteur suit le texte (un texte court laissait un grand vide au-dessus des boutons)
	local h = 25
	if not illustration then
		local lignes = math.max(1, math.ceil((utf8.len(texte) or #texte) / 54))
		h = math.clamp(6.45 + 0.3 + lignes * 1.6 + 1.2 + 3.5, 13, 18)
	end
	local d = Fenetre.dialogue(ctx.gui, { titre = titre, couleur = couleur, l = 40, h = h })
	local x = if illustration then 11 else 0
	if illustration then
		illustration(Kit.zone(d.corps, en(0, 0, 10, d.h - 4.4)))
	end
	Kit.texte(
		d.corps,
		texte,
		{ t = 1.2, multi = true, x = if illustration then nil else Enum.TextXAlignment.Center }, -- sous le titre centré
		{ Position = dim(0, x, 0, 0.3), Size = dim(1, -x, 0, 0) }
	)
	local y = d.h - 3.5
	Kit.bouton(
		d.corps,
		non or "Annuler",
		{ cle = "Non", c = "neutre" },
		{ Position = dim(0, 0, 0, y), Size = dim(0.45, -0.5, 0, 3.4) },
		d.fermer
	)
	Kit.bouton(
		d.corps,
		oui,
		{ cle = "Oui", c = c },
		{ Position = dim(0.45, 0.5, 0, y), Size = dim(0.55, -0.5, 0, 3.4) },
		function()
			d.fermer()
			clic()
		end
	)
end

-- « Il te manque … » : jamais un refus sans explication
function Commun.tropCher(ctx: Ctx, cout: number, quoi: string)
	local argent = ctx.s.money
	local parMin, orbes = Donnees.production(ctx.s)
	local _, _, debit = Donnees.transport(ctx.s)
	if debit > 0 and orbes > debit then -- lézards débordés : seul ce qu'ils portent est vendu
		parMin *= debit / orbes
	end
	local d = Fenetre.dialogue(ctx.gui, { titre = "Pas assez de pièces", couleur = "rebirth", l = 36, h = 20 })
	local lig = Kit.zone(d.corps, en(0, 0.2, d.l, 2))
	Kit.ligne(lig, 0.4, Enum.HorizontalAlignment.Center)
	Kit.texte(lig, "Il te manque", { t = 1.2 }, { LayoutOrder = 1 })
	Kit.pieceMontant(lig, Donnees.fmt(cout - argent), 1.25, { LayoutOrder = 2 })
	Kit.texte(lig, quoi, { t = 1.2 }, { LayoutOrder = 3 })
	Kit.jauge(
		d.corps,
		argent / math.max(1, cout),
		Kit.BOUTONS.jaune[1],
		{ Position = dim(0, 0.1, 0, 3), Size = dim(1, -0.2, 0, 1.2) }
	)
	if parMin > 0 then
		local m = math.ceil((cout - argent) / parMin)
		local duree = if m >= 60 then string.format("%d h %02d", m // 60, m % 60) else m .. " min"
		Kit.texte(
			d.corps,
			if m > 600
				then "À ton rythme actuel : plus de 10 heures."
				else "À ton rythme actuel : environ " .. duree .. ".",
			{ t = 1.05, couleur = Kit.SOURD, x = Enum.TextXAlignment.Center },
			{ Position = dim(0, 0, 0, 4.9), Size = dim(1, 0, 0, 1.6) }
		)
	end
	Kit.bouton(
		d.corps,
		"Compris",
		{ cle = "Compris", c = "neutre" },
		{ Position = dim(0, 0, 0, d.h - 3.5), Size = dim(1, 0, 0, 3.4) },
		d.fermer
	)
end

-- Poser un œuf : le serveur n'accepte que près d'un incubateur libre de sa base (EggService.placeEgg). Audit F376 : loin de
-- là, le bouton restait vert et la pose était refusée. « pret », « plein » (tous occupés), « base » (chez soi, trop loin)
-- ou « loin ».
function Commun.couveuse(s: { [string]: any }): string
	local pris: { [number]: boolean } = {}
	for _, e in s.eggs do
		if e.state == "incubating" and e.incubator then
			pris[e.incubator] = true
		end
	end
	local perso = game:GetService("Players").LocalPlayer.Character
	local racine = perso and perso:FindFirstChild("HumanoidRootPart") :: BasePart?
	local d, libres = math.huge, 0
	for i = 1, GameConfig.Eggs.MaxIncubators do
		if not pris[i] then
			libres += 1
			if racine and s.baseIndex then
				d = math.min(d, (Layout.toWorld(s.baseIndex, Layout.incubatorLocal(i)) - racine.Position).Magnitude)
			end
		end
	end
	if libres == 0 then
		return "plein"
	end
	return if d <= GameConfig.Eggs.IncubatorReach - 1 then "pret" elseif d < 75 then "base" else "loin"
end

-- bouton d'achat : vert si abordable, gris sinon (l'explication s'ouvre alors) ; suit l'argent en direct
function Commun.achat(
	ctx: Ctx,
	parent: Instance,
	o: Props,
	p: Props,
	cout: number,
	quoi: string,
	clic: () -> ()
): Kit.Bouton
	o.prix = Donnees.fmt(cout)
	local b: Kit.Bouton
	b = Kit.bouton(parent, o.texte or "", o, p, function()
		if ctx.s.money >= cout then
			clic()
		else
			Commun.tropCher(ctx, cout, quoi)
		end
	end)
	local avant: boolean? = nil
	local function maj(s: { [string]: any })
		local ok = s.money >= cout
		if ok ~= avant then
			avant = ok
			b.couleur(if ok then (o.c or "vert") else "gris")
			b.o:SetAttribute("Abordable", ok)
		end
	end
	maj(ctx.s)
	ctx.vif(maj)
	return b
end

return Commun
