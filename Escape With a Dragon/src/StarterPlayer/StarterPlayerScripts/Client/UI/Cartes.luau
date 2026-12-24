--!strict
-- Cartes de collection : aplat de la rareté, grande image, bande sombre avec le nom et une valeur ; liseré en dégradé pour
-- une mutation. À partir de Légendaire, des rayons ; à partir de Divin, un reflet et des teintes à part (Royaume.fond).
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

-- bord d'une carte : noir, ou le dégradé de sa mutation
function Cartes.bord(f: Instance, epaisseur: number, mutation: string?)
	local trait = Kit.contour(f, epaisseur)
	local m = mutation and Kit.CADRE_MUTATION[mutation]
	if m then
		trait.Color, trait.Thickness = Kit.BLANC, trait.Thickness * 1.9
		creer("UIGradient", trait, { Name = "Cadre", Color = m, Rotation = 45 })
	end
end
-- bande du nom : la couleur de la rareté, presque nuit
local function bande(rarete: string): Color3
	local _, c = Royaume.fond(rarete)
	return c:Lerp(Kit.NOIR, 0.7)
end

function Cartes.rarete(parent: Instance, rarete: string, t: number?, p: Props?): Frame
	return (
		Kit.plaque(
			parent,
			Donnees.rarete(rarete),
			Kit.RARETE[rarete] or Kit.RARETE.Commun,
			if Kit.TEXTE_FONCE[rarete] then Kit.NOIR else Kit.BLANC,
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
		creer("UIStroke", l, { Thickness = math.max(1, 0.08 * Kit.rem), Color = Kit.NOIR })
	end
	return f
end
-- nom d'une rareté écrit sur l'image : la teinte claire de son fond. « Secret », presque noir, ne se lisait pas (F386)
local function encre(rarete: string): Color3
	return if rarete == "Secret" then Catalog.rarityTexte(rarete) else (Royaume.fond(rarete))
end
function Cartes.element(parent: Instance, element: string, rem: number, p: Props?): ImageLabel
	local i = Kit.image(nil :: any, "E_" .. element, { Size = dim(0, rem, 0, rem) })
	for k, v in props(p) do
		(i :: any)[k] = v
	end
	i.Parent = parent
	return i
end

-- Lot 23 (audit F13) : la grande carte d'un dragon muté montre son vrai modèle. Le dégradé posé sur le dessin ne rendait pas la
-- mutation : à côté d'un dragon Diamant tout en cristal, la carte gardait un portrait violet et jaune. Jamais dans les listes :
-- bien trop lourd.
-- Lot 25 : et rien que lui. Le dessin restait 1,7 s avant le modèle : la récompense montrait d'abord un autre dragon. Il ne sert
-- plus que si le modèle n'a pas pu être téléchargé.
local function grandModele(ecran: Instance, sp: any, mutation: string, depart: boolean, fond: Color3): Apercu.Options
	return {
		cle = "Grande" .. ecran.Name, -- par écran : une éclosion pendant « Voir en grand » n'en prend pas le modèle
		contenu = sp.id .. "|" .. mutation .. (if depart then "|depart" else ""),
		fond = fond,
		recul = 0.95,
		fixe = true,
		modele = function()
			return ModelFactory.dragon(sp, mutation, depart)
		end,
	}
end
local function vraiModele(hote: Frame, dessin: ImageLabel?, sp: any, mutation: string, depart: boolean, fond: Color3)
	local ecran = hote:FindFirstAncestorWhichIsA("ScreenGui")
	if not ecran then
		if dessin then
			dessin.Visible = true -- carte pas encore à l'écran : jamais un cadre vide
		end
		return
	end
	-- « Voir en grand » : rien n'a préparé ce modèle. Le dessin de la liste reste jusqu'à lui (la carte s'ouvrait vide plus d'une
	-- seconde) ; le dragon de départ n'en a pas : l'anneau tourne tout de suite
	local menu = ecran.Name == "HUD"
	local avant = if menu then dessin else nil
	if avant then
		avant.Visible = true
	end
	local o = grandModele(ecran, sp, mutation, depart, fond)
	if not Apercu.existe(o) then
		task.wait(0.15) -- la carte et ses effets se construisent dans la même image : pas un modèle de plus à ce moment-là
	end
	if not hote:IsDescendantOf(game) then
		return -- carte déjà refermée
	end
	local vp = Apercu.montrer(hote, UDim2.new(), UDim2.fromScale(1, 1), o)
	vp.ImageTransparency = if avant then 0.98 else 0
	local attente = vp:FindFirstChild("Chargement") :: Frame?
	if attente then
		attente.Visible = menu and not avant -- pas d'anneau sur une récompense, sauf si le modèle tarde
		task.delay(if avant then 2 else 0.6, function()
			attente.Visible = true
		end)
		attente.Destroying:Wait() -- modèle prêt, téléchargement raté ou carte fermée
		task.wait()
	end
	if vp.Parent ~= hote then
		return
	end
	if not vp.Visible then
		if dessin then
			dessin.Visible = true
		else
			vp.Visible = true -- dragon de départ : aucun dessin, le modèle incomplet vaut mieux que rien
		end
	elseif avant then
		vp.ImageTransparency = 0
		avant.Visible = false
	end
end
-- Lot 25 : un aperçu n'est dessiné qu'une seconde après son arrivée à l'écran. Les scènes l'y posent d'avance, presque
-- invisible (à 1, le moteur ne le dessine pas), et la carte n'a plus qu'à le prendre.
function Cartes.preparer(hote: Frame, sp: any, mutation: string?, depart: boolean?)
	local m = mutation or "Normal"
	local ecran = hote:FindFirstAncestorWhichIsA("ScreenGui")
	if not ecran or not (depart or Kit.CADRE_MUTATION[m]) then
		return -- son dessin est déjà le bon
	end
	local _, fond = Royaume.fond(sp.rarity)
	local vp = Apercu.montrer(hote, UDim2.new(), UDim2.fromScale(1, 1), grandModele(ecran, sp, m, depart == true, fond))
	vp.ImageTransparency = 0.98
	local attente = vp:FindFirstChild("Chargement") :: Frame?
	if attente then
		attente.Visible = false
	end
end
-- Lot 25 : une seule image à la fois sur une fiche. Le dessin reste jusqu'à ce que le modèle soit prêt, puis lui laisse la place
-- (et la garde s'il n'a pas pu être téléchargé) ; avant, ils étaient superposés plus d'une seconde.
function Cartes.relais(hote: Instance, vp: ViewportFrame)
	local vue = hote:FindFirstChild("Vue")
	local dessin = vue and vue:FindFirstChild("Portrait") :: ImageLabel?
	local attente = vp:FindFirstChild("Chargement")
	if dessin and attente then
		vp.ImageTransparency = 0.98
		attente.Destroying:Wait()
		task.wait()
		if vp.Parent ~= hote or not vp.Visible then
			return
		end
		Kit.anime(dessin, 0.12, { ImageTransparency = 1 })
		task.wait(0.12)
		Kit.anime(vp, 0.15, { ImageTransparency = 0 })
	elseif vp.Visible then
		vp.ImageTransparency = 0
		if dessin then
			dessin.Visible = false
		end
	end
end

-- Fond illustré + portrait, recadrés à la taille exacte (l, h en pixels) : les arrondis restent propres sans découpe.
-- o : rarete, mutation, cle (clé du portrait), noir, zoom, coin, cote (coins arrondis : « haut »), trait, place,
-- sansModele (un aperçu 3D est posé dessus : pas un second pour le dragon de départ)
function Cartes.vue(parent: Instance, l: number, h: number, o: { [string]: any }): Frame
	local rang = Donnees.ordre(o.rarete)
	local clair, c, sombre = Royaume.fond(o.rarete)
	local coin, cote: string? = o.coin or 0.7, o.cote
	if o.noir then
		rang, clair, c, sombre = 1, hex("50557e"), hex("3f4467"), hex("30344f")
	end
	local f = creer("Frame", nil, { Name = "Vue", Size = UDim2.fromOffset(l, h) })
	Kit.coin(f, coin, cote)
	if o.trait then
		Kit.contour(f, o.trait)
	end
	Royaume.degrade(f, 90, 0, clair, 0.6, c, 1, sombre)
	if rang >= 5 then
		local r = Kit.image(f, "Rayons", {
			Size = UDim2.fromScale(1, 1),
			ImageRectSize = Vector2.new(l, h) / math.max(l, h) * 760,
			ImageTransparency = if rang <= 6 then 0.76 else 0.64,
		})
		r.ImageRectOffset = Vector2.new(512, 500) - r.ImageRectSize / 2
		Kit.coin(r, coin, cote)
	end
	if not o.noir then
		local m = o.mutation and Kit.MUTATION[o.mutation]
		-- halo derrière la créature : blanc, ou de la couleur de sa mutation
		local lueur = Kit.lueur(f, 1, 0.55, if m and o.mutation ~= "ArcEnCiel" then m[1] else nil)
		lueur.Size, lueur.Position = UDim2.fromScale(1, 1), UDim2.fromScale(0.5, 0.5)
		Kit.coin(lueur, coin, cote)
	end
	local r: { number }? = Images.Rects[o.cle]
	local exclusif = if DragonDepart.V324 then DragonDepart.V324.Espece else ""
	if o.depart and o.cle == "D_" .. exclusif then
		-- audit F13 : le dragon de départ (« Fulguraile ») n'a pas de portrait dessiné. Son vrai modèle 3D prend la place ;
		-- avant, la carte montrait le dragon du catalogue, un autre animal que celui reçu.
		r = nil
		local mutation, sp = o.mutation or "Normal", Catalog.Dragons[exclusif] :: any
		if o.place == "grande" then
			task.defer(vraiModele, Kit.zone(f, { Name = "Modele" }), nil, sp, mutation, true, c)
		elseif not o.sansModele then
			Apercu.montrer(f, UDim2.new(), UDim2.fromScale(1, 1), {
				cle = string.format("Depart_%s_%dx%d", o.place or "", l, h),
				contenu = exclusif .. "|" .. mutation .. "|depart",
				fond = c,
				recul = 0.95,
				fixe = true,
				seul = true,
				modele = function()
					return ModelFactory.dragon(sp, mutation, true)
				end,
			})
		end
	end
	if r then
		-- la partie du portrait visible : largeur entière (zoom 1,12), hauteur coupée selon le cadre. Lot 25 : un lézard va d'un
		-- bord à l'autre de son portrait ; agrandi, son museau sortait du cadre
		local z = if string.sub(o.cle, 1, 2) == "L_" then 1 else o.zoom or 1.12
		local lu = math.min(r[4] / z, r[4] / z)
		local hu = lu * h / l
		if hu > r[4] then -- cadre plus haut que large : le portrait couvre toute la hauteur
			hu, lu = r[4], r[4] * l / h
		end
		-- cadre très large (fiche au téléphone) : la bande descend sur la tête, au lieu de montrer la couronne
		local part = if h < l then 0.12 + 0.3 * math.clamp((0.62 - h / l) / 0.3, 0, 1) else 0.4
		local y = if o.haut then 0 else math.max(0, (r[4] - hu) * part)
		local i = Kit.image(f, o.cle, {
			Name = "Portrait",
			Size = UDim2.fromScale(1, 1),
			ImageRectSize = Vector2.new(lu, hu),
			ImageRectOffset = Vector2.new(r[2] + (r[4] - lu) / 2, r[3] + y),
		})
		if o.entier then -- CQ V4 (montures) : le portrait entier, centré, au lieu d'une bande coupée (la tête seule)
			local carre = math.min(l, h) * 0.96
			i.ImageRectSize, i.ImageRectOffset = Vector2.new(r[4], r[4]), Vector2.new(r[2], r[3])
			i.AnchorPoint, i.Position = Vector2.new(0.5, 1), UDim2.fromScale(0.5, 1) -- le cou part du bas du cadre
			i.Size = UDim2.fromOffset(carre, carre)
			if l > carre * 1.05 then
				-- audit F309 : une aile coupée net au bord de l'image, au milieu d'un cadre plus large : bords fondus
				local n = NumberSequenceKeypoint.new
				creer("UIGradient", i, {
					Transparency = NumberSequence.new({ n(0, 1), n(0.12, 0), n(0.88, 0), n(1, 1) }),
				})
			end
		end
		Kit.coin(i, coin, cote)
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
					ImageColor3 = if o.noir then Kit.NOIR else Kit.BLANC,
					ImageTransparency = if o.noir then 0.35 else 0,
				}
			)
		elseif o.noir then
			i.ImageColor3, i.ImageTransparency = Kit.NOIR, 0.3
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
			local sp = if string.sub(o.cle, 1, 2) == "D_" then Catalog.Dragons[string.sub(o.cle, 3)] else nil
			if o.place == "grande" and sp then
				i.Visible = false
				task.defer(vraiModele, Kit.zone(f, { Name = "Modele" }), i, sp, o.mutation, o.depart == true, c)
			end
		end
	end
	if not o.noir and (rang > 6 or (o.mutation and o.mutation ~= "Normal")) then
		local b = creer("Frame", f, { Name = "Reflet", Size = UDim2.fromScale(1, 1) })
		Kit.coin(b, coin, cote)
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
	local f = creer(if o.clic then "TextButton" else "Frame", nil, {
		Size = UDim2.fromOffset(l, h),
		BackgroundColor3 = if noir then Kit.PUITS else bande(sp.rarity),
	})
	if o.clic then
		f.Text = ""
	end
	Kit.coin(f, 0.9)
	Cartes.bord(f, 0.17, if noir then nil else o.mutation)
	local tn = math.clamp(lr * 0.12, if Kit.tel() then 1.05 else 0.9, 2) -- CQ V3 : PC 0,8 → 0,9 (lisibilité)
	local hn = math.ceil(tn * Kit.rem * 1.2)
	local hv = if o.valeur then math.ceil(Kit.corps(tn * 0.92) * 1.2) else 0
	local hb = hn + hv + px(0.45)
	Cartes.vue(f, l, h - hb, {
		rarete = sp.rarity,
		mutation = o.mutation,
		cle = o.image or ((if o.lezard then "L_" else "D_") .. sp.id),
		depart = o.depart,
		noir = noir,
		coin = 0.9,
		cote = "haut",
	})
	if not o.sansRarete then
		Kit.texte(f, Donnees.rarete(sp.rarity), {
			t = 0.8,
			police = "gras",
			couleur = if noir then Kit.SOURD else encre(sp.rarity),
			contour = 0.12,
		}, {
			Name = "Rarete",
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.fromOffset(px(0.45), h - hb - px(0.1)),
			ZIndex = 3,
		})
	end
	Kit.titre(f, if noir then "???" else sp.name, tn, {
		Name = "Nom",
		Position = UDim2.fromOffset(px(0.3), h - hb + px(0.15)),
		Size = UDim2.new(1, -2 * px(0.3), 0, hn),
	}, { ajuste = true, x = CENTRE, contour = 0.12, couleur = if noir then Kit.SOURD else nil })
	local montant: TextLabel? = nil
	if o.valeur then
		local v = Kit.zone(f, { Position = UDim2.fromOffset(0, h - hv - px(0.25)), Size = UDim2.new(1, 0, 0, hv) })
		Kit.ligne(v, 0.22, Enum.HorizontalAlignment.Center)
		if o.picto and not noir then
			Kit.picto(v, o.picto, tn * 1.05, nil, { LayoutOrder = 1 })
		end
		local affiche = if noir then "À découvrir" else o.valeur :: string
		local lab = Kit.texte(v, affiche, {
			t = tn * 0.92, -- CQ V3 : production des cartes plus lisible (0,82 → 0,92)
			police = "gras",
			couleur = if noir then Kit.SOURD else (o.couleurValeur or hex("ffe08a")),
		}, { Name = "Valeur", LayoutOrder = 2 })
		-- audit F138 : taille d'après le texte AFFICHÉ (« À découvrir » sortait en deux tailles selon la valeur cachée)
		lab.TextSize = math.min(lab.TextSize, math.floor(l / math.max(5, utf8.len(affiche) or #affiche) * 1.7))
		montant = lab
	end
	if not noir then
		local te = if sp.element then math.clamp(lr * 0.2, 1.7, 3.2) else 0
		if sp.element then
			Cartes.element(f, sp.element, te, { Position = dim(0, 0.25, 0, 0.25), ZIndex = 4 })
		end
		-- en haut à droite, l'un sous l'autre, à des places calculées : une disposition par carte pèse dans une longue liste
		local y = px(0.35)
		local function aDroite(haut: number, nom: string): Props
			local q: Props = {
				Name = nom,
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -px(0.45), 0, y),
				ZIndex = 3,
			}
			y += haut + px(0.15)
			return q
		end
		local function mot(texte: string, t: number, couleur: Color3?, nom: string)
			local b = { t = t, police = "gras", contour = 0.13, couleur = couleur }
			Kit.texte(f, texte, b, aDroite(math.ceil(Kit.corps(t) * 1.22), nom))
		end
		if o.niveau then
			mot("Niv. " .. o.niveau, 0.9, nil, "Niveau")
		end
		if o.plaque then
			mot(o.plaque, 1.05, Kit.PLUS, "Gain")
		end
		if o.production then
			Kit.icone(f, "home", 1.75, aDroite(px(1.75), "Production"))
		end
		if o.cadenas then
			Kit.icone(f, "lock", 1.75, aDroite(px(1.75), "Cadenas"))
		end
		Cartes.mutation(f, o.mutation, 0.78, { Position = dim(0, 0.35, 0, te + 0.45), ZIndex = 3 })
	end
	if o.gris then
		local voile = creer("Frame", f, {
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Kit.FOND,
			BackgroundTransparency = 0.35,
			ZIndex = 5,
		})
		Kit.coin(voile, 0.9)
	end
	local choix: Frame? = nil -- l'anneau d'or n'existe que sur une carte choisie au moins une fois
	local rem = Kit.rem
	local fond, teinte = f.BackgroundColor3, if montant then montant.TextColor3 else Kit.BLANC
	local self: Carte = {
		o = f,
		choisir = function(v: boolean)
			if v and not choix then
				local r0 = Kit.rem
				Kit.rem = rem
				local c = creer("Frame", f, {
					Name = "Choix",
					BackgroundTransparency = 1,
					Size = UDim2.fromScale(1, 1),
					ZIndex = 6,
				})
				Kit.coin(c, 0.9)
				Kit.contour(c, 0.36, Kit.OR)
				choix, Kit.rem = c, r0
			end
			if choix then
				choix.Visible = v
			end
			-- la bande du nom passe à l'or : l'anneau seul se confondait avec le bord des mutations Or et Astral
			f.BackgroundColor3 = if v then Kit.OR else fond
			if montant then
				montant.TextColor3 = if v then Kit.NOIR else teinte
			end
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
		local f = creer("Frame", nil, {
			Name = "GrandeCarte",
			Size = UDim2.fromOffset(l, h),
			BackgroundColor3 = bande(sp.rarity),
		})
		Kit.coin(f, 1.3)
		Cartes.bord(f, 0.26, o.mutation)
		local stats = o.stats or {}
		local hb = px(1.2 + 2 + 1.5 + 0.4 + #stats * 1.95 + 1.9)
		Cartes.vue(f, l, h - hb, {
			rarete = sp.rarity,
			mutation = o.mutation,
			cle = (if o.lezard then "L_" else "D_") .. sp.id,
			depart = o.depart,
			place = "grande",
			coin = 1.3,
			cote = "haut",
		})
		local bas = Kit.zone(f, {
			Name = "Plaque",
			Position = UDim2.fromOffset(px(0.4), h - hb),
			Size = UDim2.fromOffset(l - 2 * px(0.4), hb),
		})
		-- une seule étiquette : le texte d'une plaque imbriquée disparaît quand la carte tourne (moteur)
		Kit.titre(bas, Donnees.rarete(sp.rarity), 1.25, {
			Name = "Rarete",
			AnchorPoint = Vector2.new(0, 1),
			Position = dim(0, 0.6, 0, 0.5),
			ZIndex = 3,
		}, { couleur = encre(sp.rarity), contour = 0.18 })
		Kit.titre(bas, sp.name, 1.7, { Position = dim(0, 0.6, 0, 0.9), Size = dim(1, -1.2, 0, 2.2) }, {
			ajuste = true,
			contour = 0.18,
		})
		local sous = if o.lezard
			then "Lézard transporteur"
			else Donnees.nom(sp.element) .. " · Famille " .. Donnees.nom(sp.archetype) .. (if o.taille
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
					AnchorPoint = Vector2.new(1, 0.5), -- lot 25 : un nombre qui grossit sortait de la carte à droite
					Position = dim(1, 0, 0, 0.925),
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
			Cartes.element(f, sp.element, 3.6, { Position = dim(0, 0.6, 0, 0.6), ZIndex = 4 })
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
			Kit.titre(d, "Niv. " .. o.niveau, 1.2, { LayoutOrder = 2 }, { contour = 0.18 })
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
		{ "orb", "Valeur d'un orbe", Donnees.fmt(v.orbe) },
		{ "strength", "Puissance", tostring(v.puissance) },
	}
end

return Cartes
