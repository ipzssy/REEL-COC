--!strict
-- Cartes de collection (phase 8) : cadre de rareté ou de mutation, fond selon le rang, portrait, médaillon d'élément.
-- Rang : 1-4 écailles, 5-6 rayons, 7-10 irisé, 11-12 sombre (tools/maquettes/composants.js).
local Shared = game.ReplicatedStorage.Shared
local Catalog = require(Shared.Catalog)
local Images = require(Shared.Config.Images)
local DragonDepart = require(Shared.Config.DragonDepart)
local Kit = require(script.Parent.Kit)
local Royaume = require(script.Parent.Royaume)
local Donnees = require(script.Parent.Donnees)
local Apercu = require(script.Parent.Apercu)
local ModelFactory = require(Shared.Util.ModelFactory)

local Cartes = {}
type Props = Kit.Props
local props = Kit.props
local px, creer, dim = Kit.px, Kit.creer, Kit.dim
local hex = Color3.fromHex
local CENTRE = Enum.TextXAlignment.Center

local function cadre(rarete: string, mutation: string?): (ColorSequence, number)
	local m = mutation and Kit.CADRE_MUTATION[mutation]
	if m then
		return m, 45
	end
	if Kit.theme == "royaume" then -- maquettes V2 : bois, cuivre, argent, améthyste, or, rubis… (12 matières)
		local seq, rot = Royaume.cadre(rarete)
		if seq then
			return seq, rot
		end
	end
	local c, o = Kit.RARETE[rarete] or Kit.RARETE.Commun, Donnees.ordre(rarete)
	local k = ColorSequenceKeypoint.new
	if o > 10 then
		return ColorSequence.new({ k(0, c), k(0.45, Kit.ENCRE), k(1, hex("ff8a3d")) }), 45
	elseif o > 6 then
		return ColorSequence.new({
			k(0, Kit.BLANC),
			k(0.25, c),
			k(0.45, hex("9ff3ff")),
			k(0.6, hex("ffd0f3")),
			k(0.8, c),
			k(1, Kit.BLANC),
		}),
			45
	end
	return ColorSequence.new({ k(0, Kit.eclaircir(c, 0.45)), k(0.45, c), k(1, Kit.assombrir(c, 0.7)) }), 60
end

function Cartes.rarete(parent: Instance, rarete: string, t: number?, p: Props?): Frame
	return (
		Kit.plaque(
			parent,
			Donnees.rarete(rarete),
			Kit.RARETE[rarete] or Kit.RARETE.Commun,
			if Kit.TEXTE_FONCE[rarete] then Kit.ENCRE else Kit.BLANC,
			t or 0.8,
			p
		)
	)
end
function Cartes.mutation(parent: Instance, mutation: string?, t: number?, p: Props?): Frame?
	local m = mutation and Kit.MUTATION[mutation]
	if not mutation or not m then
		return nil
	end
	local f, l = Kit.plaque(parent, Donnees.mutation(mutation), m[1], m[2], t or 0.8, p)
	if mutation == "ArcEnCiel" then
		creer("UIGradient", f, { Color = Kit.ARC })
		creer("UIStroke", l, { Thickness = math.max(1, 0.06 * Kit.rem), Color = Kit.ENCRE })
	end
	return f
end
function Cartes.element(parent: Instance, element: string, rem: number, p: Props?): ImageLabel
	local i = Kit.image(nil :: any, "E_" .. element, { Size = dim(0, rem, 0, rem) })
	for k, v in props(p) do
		(i :: any)[k] = v
	end
	i.Parent = parent
	return i
end

-- Fond illustré + portrait, recadrés à la taille exacte (l, h en pixels) : les arrondis restent propres sans découpe.
-- o : rarete, mutation, cle (clé du portrait), noir, zoom, coin
function Cartes.vue(parent: Instance, l: number, h: number, o: { [string]: any }): Frame
	local c = Kit.RARETE[o.rarete] or Kit.RARETE.Commun
	local rang = Donnees.ordre(o.rarete)
	local coin = o.coin or 0.7
	if o.noir then
		c, rang = hex("c9d8e7"), 1
	end
	local f = creer("Frame", nil, { Name = "Vue", Size = UDim2.fromOffset(l, h) })
	Kit.coin(f, coin)
	Kit.contour(f, o.trait or 0.12)
	local k = ColorSequenceKeypoint.new
	local fond = if rang > 10
		then ColorSequence.new(hex("2a2f45"), hex("171a26"))
		elseif rang > 6 then ColorSequence.new({
			k(0, Kit.eclaircir(c, 0.7)),
			k(0.5, c),
			k(1, hex("1b2bd0"):Lerp(c, 0.6)),
		})
		elseif o.noir then ColorSequence.new(c)
		else ColorSequence.new({ k(0, Kit.eclaircir(c, 0.75)), k(0.6, c), k(1, Kit.assombrir(c, 0.75)) })
	creer("UIGradient", f, { Color = fond, Rotation = if rang > 6 then 60 else 75 })
	local grand = math.max(l, h)
	if rang <= 4 then
		Kit.ecailles(f, coin, if o.noir then 0.35 else 0.22)
	else
		local r = Kit.image(f, "Rayons", {
			Size = UDim2.fromScale(1, 1),
			ImageRectSize = Vector2.new(l, h) / grand * 760,
			ImageColor3 = if rang <= 6 then Kit.eclaircir(c, 0.62) else Kit.BLANC,
			ImageTransparency = if rang <= 6 then 0.1 elseif rang <= 10 then 0.7 else 0.92,
		})
		r.ImageRectOffset = Vector2.new(512, 500) - r.ImageRectSize / 2
		Kit.coin(r, coin)
	end
	if not o.noir then
		local lueur =
			Kit.lueur(f, 1, if rang <= 4 then 0.45 else 0.85, if rang > 10 then c:Lerp(hex("ff8a3d"), 0.45) else nil)
		lueur.Size = UDim2.fromScale(1, 1)
		lueur.Position = UDim2.fromScale(0.5, 0.5)
		Kit.coin(lueur, coin)
		local m = o.mutation and Kit.MUTATION[o.mutation]
		if m then -- halo de la mutation derrière la créature
			local halo = Kit.lueur(f, 1, 0.55, if o.mutation == "ArcEnCiel" then nil else m[1])
			halo.Size = UDim2.fromScale(1, 1)
			halo.Position = UDim2.fromScale(0.5, 0.5)
			Kit.coin(halo, coin)
		end
	end
	local r: { number }? = Images.Rects[o.cle]
	local exclusif = if DragonDepart.V324 then DragonDepart.V324.Espece else ""
	if o.depart and o.cle == "D_" .. exclusif then
		-- audit F13 : le dragon de départ (« Fulguraile ») n'a pas de portrait dessiné. Son vrai modèle 3D prend la place ;
		-- avant, la carte montrait le dragon du catalogue, un autre animal que celui reçu.
		r = nil
		local mutation = o.mutation or "Normal"
		Apercu.montrer(f, UDim2.new(), UDim2.fromScale(1, 1), {
			cle = string.format("Depart_%s_%dx%d", o.place or "", l, h),
			contenu = exclusif .. "|" .. mutation .. "|depart",
			fond = c,
			recul = 0.95,
			sansFond = true,
			modele = function()
				return ModelFactory.dragon(Catalog.Dragons[exclusif] :: any, mutation, true)
			end,
		})
	end
	if r then
		-- la partie du portrait visible : largeur entière (zoom 1,12), hauteur coupée selon le cadre
		local z = o.zoom or 1.12
		local lu = math.min(r[4] / z, r[4] / z)
		local hu = lu * h / l
		if hu > r[4] then -- cadre plus haut que large : le portrait couvre toute la hauteur
			hu, lu = r[4], r[4] * l / h
		end
		local y = if o.haut then 0 else math.max(0, (r[4] - hu) * (if h < l then 0.12 else 0.4))
		local i = Kit.image(f, o.cle, {
			Name = "Portrait",
			Size = UDim2.fromScale(1, 1),
			ImageRectSize = Vector2.new(lu, hu),
			ImageRectOffset = Vector2.new(r[2] + (r[4] - lu) / 2, r[3] + y),
		})
		if o.entier then -- CQ V4 (montures) : le portrait entier, centré, au lieu d'une bande coupée (la tête seule)
			local cote = math.min(l, h) * 0.96
			i.ImageRectSize, i.ImageRectOffset = Vector2.new(r[4], r[4]), Vector2.new(r[2], r[3])
			i.AnchorPoint, i.Position = Vector2.new(0.5, 1), UDim2.fromScale(0.5, 1) -- le cou part du bas du cadre
			i.Size = UDim2.fromOffset(cote, cote)
			if l > cote * 1.05 then
				-- audit F309 : une aile coupée net au bord de l'image, au milieu d'un cadre plus large : bords fondus
				local n = NumberSequenceKeypoint.new
				creer("UIGradient", i, {
					Transparency = NumberSequence.new({ n(0, 1), n(0.12, 0), n(0.88, 0), n(1, 1) }),
				})
			end
		end
		Kit.coin(i, coin)
		if i.Image == "" then -- image pas encore importée : icône du jeu, jamais un cadre vide
			Kit.icone(
				f,
				if string.sub(o.cle, 1, 1) == "L"
					then "lizard"
					elseif string.sub(o.cle, 1, 1) == "O" then "egg"
					else "dragon",
				1,
				{
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromScale(0.7, 0.7),
					ImageColor3 = if o.noir then Color3.new() else Kit.BLANC,
					ImageTransparency = if o.noir then 0.58 else 0,
				}
			)
		elseif o.noir then
			i.ImageColor3, i.ImageTransparency = Color3.new(), 0.58
		elseif o.mutation and Kit.CADRE_MUTATION[o.mutation] then
			-- le portrait prend la teinte de la mutation réellement portée (adoucie : les détails restent lisibles)
			local pts = {}
			for _, p in Kit.CADRE_MUTATION[o.mutation].Keypoints do
				table.insert(
					pts,
					ColorSequenceKeypoint.new(
						p.Time,
						Kit.eclaircir(p.Value, if o.mutation == "Galactique" then 0.5 else 0.45)
					)
				)
			end
			local fondu = i:FindFirstChildOfClass("UIGradient") -- bords déjà fondus : un seul dégradé par image
			if fondu then
				fondu.Color = ColorSequence.new(pts)
			else
				creer("UIGradient", i, { Color = ColorSequence.new(pts), Rotation = 35 })
			end
			if o.mutation == "Spectral" then
				i.ImageTransparency = 0.1 -- phase 2 : moins transparent, la créature reste lisible
			end
			-- phase 2 : liseré de la mutation autour du portrait (Galactique, Astral, Spectral se confondaient)
			local LISERES = { Galactique = hex("ff7de0"), Astral = hex("e6b94a"), Spectral = hex("7f95e0") }
			local lc = LISERES[o.mutation]
			if lc then
				local lis = creer("Frame", f, {
					Name = "LisereMutation",
					BackgroundTransparency = 1,
					Size = UDim2.fromScale(1, 1),
					ZIndex = 2,
				})
				Kit.coin(lis, coin)
				Kit.contour(lis, 0.2, lc).ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			end
		end
	end
	if not o.noir and (rang > 6 or (o.mutation and o.mutation ~= "Normal")) then
		local b = creer("Frame", f, { Name = "Reflet", Size = UDim2.fromScale(1, 1) })
		Kit.coin(b, coin)
		local n = NumberSequenceKeypoint.new
		creer("UIGradient", b, {
			Rotation = 25,
			Transparency = NumberSequence.new({
				n(0, 1),
				n(0.34, 1),
				n(0.42, 0.5),
				n(0.47, 1),
				n(0.6, 1),
				n(0.66, 0.68),
				n(0.7, 1),
				n(1, 1),
			}),
		})
	end
	f.Parent = parent
	return f
end

export type Carte = { o: GuiObject, choisir: (boolean) -> () }
-- l : largeur en pixels. sp : espèce du catalogue. o : lezard, mutation, niveau, cadenas, production, valeur, picto,
-- noir, gris, choisi, sansRarete, plaque (texte vert), cle, clic, hauteur
function Cartes.carte(parent: Instance, l: number, sp: any, o: { [string]: any }, p: Props?): Carte
	local lr = l / Kit.rem -- largeur en rem : les textes suivent la taille de la carte
	local h = o.hauteur or math.floor(l / 0.76)
	local noir = o.noir == true
	local f = creer(if o.clic then "TextButton" else "Frame", nil, { Size = UDim2.fromOffset(l, h) })
	if o.clic then
		f.Text = ""
	end
	Kit.coin(f, 1.05)
	local trait = Kit.contour(f, 0.17)
	local seq, rot = cadre(sp.rarity, o.mutation)
	creer("UIGradient", f, {
		Color = if noir or o.gris then ColorSequence.new(hex("9fb3c9")) else seq,
		Rotation = rot,
	})
	if Kit.theme == "royaume" and not noir and not o.gris then
		-- CQ intégration V2 : vrai cadre de rareté et cimier des maquettes ; sinon gemmes dessinées par le Kit
		if not Royaume.cadreImage(f, sp.rarity, l) then
			Royaume.ornements(f, Donnees.ordre(sp.rarity), Kit.RARETE[sp.rarity] or Kit.RARETE.Commun)
		end
	end
	local m = px(0.3)
	local tn = math.clamp(lr * 0.115, if Kit.tel() then 1.05 else 0.9, 2) -- CQ V3 : PC 0,8 → 0,9 (lisibilité)
	local hn = math.ceil(tn * Kit.rem * 1.2)
	local hv = if o.valeur then math.ceil(Kit.corps(tn * 0.92) * 1.2) else 0
	local hb = px(if o.sansRarete then 0.25 else 0.7) + hn + hv + px(0.25)
	Cartes.vue(f, l - 2 * m, h - 2 * m - hb, {
		rarete = sp.rarity,
		mutation = o.mutation,
		cle = o.image or ((if o.lezard then "L_" else "D_") .. sp.id),
		depart = o.depart,
		noir = noir,
		zoom = if o.lezard then 1.18 else 1.12,
	}).Position =
		UDim2.fromOffset(m, m)
	local bas = creer("Frame", f, {
		Name = "Plaque",
		Position = UDim2.fromOffset(m, h - m - hb),
		Size = UDim2.fromOffset(l - 2 * m, hb),
		BackgroundColor3 = if noir then hex("e9f1f9") else Kit.BLANC,
	})
	Kit.coin(bas, 0.6)
	Kit.contour(bas, 0.12)
	if not o.sansRarete then
		Cartes.rarete(
			bas,
			sp.rarity,
			0.78,
			{ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0), ZIndex = 3 }
		)
	end
	Kit.titre(bas, if noir then "???" else sp.name, tn, {
		Name = "Nom",
		Position = UDim2.new(0, px(0.2), 1, -(hn + hv + px(0.2))),
		Size = UDim2.new(1, -px(0.4), 0, hn),
	}, { ajuste = true, x = CENTRE, couleur = if noir then Kit.SOURD else nil })
	if o.valeur then
		local v = Kit.zone(bas, { Position = UDim2.new(0, 0, 1, -(hv + px(0.2))), Size = UDim2.new(1, 0, 0, hv) })
		Kit.ligne(v, 0.22, Enum.HorizontalAlignment.Center)
		if o.picto and not noir then
			Kit.picto(v, o.picto, tn * 1.05, nil, { LayoutOrder = 1 })
		end
		local affiche = if noir then "À découvrir" else o.valeur :: string
		local lab = Kit.texte(v, affiche, {
			t = tn * 0.92, -- CQ V3 : production des cartes plus lisible (0,82 → 0,92)
			police = "gras",
			couleur = if noir then Kit.SOURD else o.couleurValeur,
		}, { Name = "Valeur", LayoutOrder = 2 })
		-- audit F138 : taille d'après le texte AFFICHÉ (« À découvrir » sortait en deux tailles selon la valeur cachée)
		lab.TextSize =
			math.min(lab.TextSize, math.floor((l - 2 * m) / math.max(5, utf8.len(affiche) or #affiche) * 1.75))
	end
	if not noir then
		if sp.element then
			Cartes.element(
				f,
				sp.element,
				math.clamp(lr * 0.2, 1.7, 3.4),
				{ Position = dim(0, -0.45, 0, -0.45), ZIndex = 4 }
			)
		end
		local d = Kit.zone(f, {
			Name = "Droite",
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -px(0.5), 0, px(0.5)),
			Size = dim(0, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.XY,
			ZIndex = 3,
		})
		Kit.pile(d, 0.25, nil, Enum.HorizontalAlignment.Right)
		if o.niveau then
			Kit.plaque(d, "Niv. " .. o.niveau, Kit.ENCRE, Kit.BLANC, 0.82, { LayoutOrder = 1 })
		end
		if o.plaque then
			Kit.plaque(d, o.plaque, Kit.PLUS, Kit.BLANC, 1, { LayoutOrder = 1 })
		end
		if o.production then
			local r = creer("Frame", d, {
				Name = "Production",
				LayoutOrder = 2,
				Size = dim(0, 1.75, 0, 1.75),
				BackgroundColor3 = Kit.BOUTONS.vert[1],
			})
			creer("UICorner", r, { CornerRadius = UDim.new(0.5, 0) })
			Kit.contour(r, 0.12)
			Kit.icone(r, "home", 1.2, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) })
		end
		if o.cadenas then
			local r = creer("Frame", d, {
				Name = "Cadenas",
				LayoutOrder = 3,
				Size = dim(0, 1.75, 0, 1.75),
				BackgroundColor3 = Kit.BOUTONS.jaune[1],
			})
			Kit.coin(r, 0.5)
			Kit.contour(r, 0.12)
			Kit.symbole(
				r,
				"cad",
				1.35,
				hex("3b1c06"), -- audit F309 : pâle sur le jaune
				{ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) }
			)
		end
		local ye = if sp.element then math.clamp(lr * 0.2, 1.7, 3.4) - 0.25 else 0.5 -- sous la pastille d'élément
		Cartes.mutation(f, o.mutation, 0.78, { Position = dim(0, 0.5, 0, math.max(ye, 1.5)), ZIndex = 3 })
	end
	if o.gris then
		local voile = creer(
			"Frame",
			f,
			{ Size = UDim2.fromScale(1, 1), BackgroundColor3 = hex("8fa0b5"), BackgroundTransparency = 0.5, ZIndex = 5 }
		)
		Kit.coin(voile, 1.05)
	end
	local contour = creer("Frame", f, {
		Name = "Choix",
		BackgroundTransparency = 1,
		Position = dim(0, -0.22, 0, -0.22),
		Size = dim(1, 0.44, 1, 0.44),
		Visible = false,
	})
	Kit.coin(contour, 1.25)
	Kit.contour(contour, 0.34, Kit.BOUTONS.bleu[1])
	local self: Carte = {
		o = f,
		choisir = function(v: boolean)
			contour.Visible = v
			trait.Color = if v then Kit.BLANC else Kit.ENCRE
			f:SetAttribute("Choisi", v)
		end,
	}
	self.choisir(o.choisi == true)
	if o.clic then
		Kit.cliquable(f, o.cle or sp.id, o.clic)
	end
	for k, v in props(p) do
		f[k] = v
	end
	f.Parent = parent
	return self
end

-- carte d'un œuf du joueur (famille du biome, rareté, taille, mutation garantie)
function Cartes.oeuf(parent: Instance, l: number, e: any, o: { [string]: any }, p: Props?): Carte
	local nom, image = Donnees.oeuf(e.eggId)
	local b = table.clone(o)
	b.image = image
	b.mutation = e.guaranteedMutation
	b.valeur = o.valeur or (if e.state == "incubating" then "En incubation" else Donnees.taille(e.size))
	return Cartes.carte(parent, l, { id = e.eggId, name = nom, rarity = e.rarityHint }, b, p)
end

-- Grande carte (21 × 30 rem × echelle) : éclosion, fusion, « Voir en grand ».
-- o : lezard, mutation, niveau, taille, stats { { picto, nom, valeur, avant? } }
function Cartes.grande(parent: Instance, echelle: number, sp: any, o: { [string]: any }, p: Props?): Frame
	local ancien = Kit.rem
	Kit.rem = ancien * echelle -- toutes les mesures de la carte suivent l'échelle
	local ok, res = pcall(function(): Frame
		local l, h = px(21), px(30)
		local f = creer("Frame", nil, { Name = "GrandeCarte", Size = UDim2.fromOffset(l, h) })
		Kit.coin(f, 1.6)
		Kit.contour(f, 0.26)
		local seq, rot = cadre(sp.rarity, o.mutation)
		creer("UIGradient", f, { Name = "Cadre", Color = seq, Rotation = rot })
		local m = px(0.6)
		local stats = o.stats or {}
		local hb = px(1.2 + 2 + 1.5 + 0.4 + #stats * 1.95 + 1.9)
		Cartes.vue(f, l - 2 * m, h - 2 * m - hb, {
			rarete = sp.rarity,
			mutation = o.mutation,
			cle = (if o.lezard then "L_" else "D_") .. sp.id,
			depart = o.depart,
			place = "grande",
			coin = 1,
			trait = 0.18,
		}).Position =
			UDim2.fromOffset(m, m)
		local bas = creer(
			"Frame",
			f,
			{ Name = "Plaque", Position = UDim2.fromOffset(m, h - m - hb), Size = UDim2.fromOffset(l - 2 * m, hb) }
		)
		Kit.coin(bas, 0.9)
		Kit.contour(bas, 0.18)
		-- une seule étiquette : le texte d'une plaque imbriquée disparaît quand la carte tourne (moteur)
		local rar = Kit.texte(bas, Donnees.rarete(sp.rarity), {
			t = 1.05,
			police = "gras",
			x = Enum.TextXAlignment.Center,
			couleur = if Kit.TEXTE_FONCE[sp.rarity] then Kit.ENCRE else Kit.BLANC,
		}, {
			Name = "Rarete",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0),
			Size = dim(0, 0, 0, 1.7),
			BackgroundTransparency = 0,
			BackgroundColor3 = Kit.RARETE[sp.rarity] or Kit.RARETE.Commun,
			ZIndex = 3,
		})
		Kit.marge(rar, 0.5, 0)
		Kit.coin(rar, 0.5)
		Kit.contour(rar, 0.11)
		Kit.titre(bas, sp.name, 1.6, { Position = dim(0, 0.6, 0, 1.2), Size = dim(1, -1.2, 0, 2) }, { ajuste = true })
		local sous = if o.lezard
			then "Lézard transporteur"
			else Donnees.nom(sp.element) .. " · " .. Donnees.nom(sp.archetype) .. (if o.taille
				then " · " .. Donnees.taille(o.taille)
				else "")
		Kit.texte(
			bas,
			sous,
			{ t = 0.95, couleur = Kit.SOURD, ajuste = true },
			{ Position = dim(0, 0.6, 0, 3.2), Size = dim(1, -1.2, 0, 1.4) }
		)
		for i, s in stats do
			local r = Kit.zone(
				bas,
				{ Name = "Stat" .. i, Position = dim(0, 0.6, 0, 4.9 + (i - 1) * 1.95), Size = dim(1, -1.2, 0, 1.85) }
			)
			Kit.picto(r, s[1], 1.6)
			Kit.texte(
				r,
				s[2],
				{ t = 1.05, ajuste = true },
				{ Position = dim(0, 2.1, 0, 0.2), Size = dim(0.55, -2.1, 0, 1.45) }
			)
			Kit.texte(
				r,
				s[3],
				{ t = 1.1, police = "gras", ajuste = true, x = Enum.TextXAlignment.Right, couleur = s[4] },
				{
					Name = "Valeur",
					Position = dim(0.55, 0, 0, 0.2),
					Size = dim(0.45, 0, 0, 1.45),
				}
			)
		end
		Kit.texte(
			bas,
			if o.lezard then "Lézards" else Donnees.biome(sp.homeBiome),
			{ t = 0.9, couleur = Kit.SOURD, ajuste = true },
			{
				Position = UDim2.new(0, px(0.6), 1, -px(1.7)),
				Size = dim(0.62, 0, 0, 1.3),
			}
		)
		Kit.texte(
			bas,
			string.format(
				"N° %02d / %d",
				Donnees.numero(if o.lezard then "L" else "D", sp.id),
				if o.lezard then #Catalog.LizardList else #Catalog.DragonList
			),
			{ t = 0.9, couleur = Kit.SOURD, ajuste = true, x = Enum.TextXAlignment.Right },
			{
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -px(0.6), 1, -px(1.7)),
				Size = dim(0.38, -1.2, 0, 1.3),
			}
		)
		if sp.element then
			Cartes.element(f, sp.element, 3.6, { Position = dim(0, -0.8, 0, -0.8), ZIndex = 4 })
		end
		local d = Kit.zone(f, {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -px(1.1), 0, px(1.1)),
			Size = UDim2.new(),
			AutomaticSize = Enum.AutomaticSize.XY,
			ZIndex = 3,
		})
		Kit.pile(d, 0.35, nil, Enum.HorizontalAlignment.Right)
		Cartes.mutation(d, o.mutation, 1.1, { LayoutOrder = 1 })
		if o.niveau then
			Kit.plaque(d, "Niv. " .. o.niveau, Kit.ENCRE, Kit.BLANC, 1, { LayoutOrder = 2 })
		end
		for k, v in props(p) do
			f[k] = v
		end
		f.Parent = parent
		return f
	end)
	Kit.rem = ancien
	if not ok then
		error(res)
	end
	return res :: Frame
end
-- les trois lignes d'un dragon sur la grande carte
function Cartes.statsDragon(v: Donnees.Vue): { { any } }
	return {
		{ "coin", "Production", Donnees.fmt(v.parMin) .. "/min" },
		{ "orb", "Valeur d'une orbe", Donnees.fmt(v.orbe) },
		{ "strength", "Puissance", tostring(v.puissance) },
	}
end

return Cartes
