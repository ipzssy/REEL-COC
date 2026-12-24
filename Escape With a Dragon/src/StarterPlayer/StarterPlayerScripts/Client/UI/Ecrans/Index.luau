--!strict
-- Écran 5 : Index. Quatre onglets (dragons, lézards, œufs, mutations), mêmes catégories et bonus que le serveur.
local UI = script.Parent.Parent
local Shared = game.ReplicatedStorage.Shared
local Catalog = require(Shared.Catalog)
local GameConfig = require(Shared.Config.GameConfig)
local Commun = require(UI.Commun)
local Cartes = require(UI.Cartes)
local Donnees = require(UI.Donnees)
local Fenetre = require(UI.Fenetre)
local Kit = require(UI.Kit)
local px, dim, en, creer = Kit.px, Kit.dim, Kit.en, Kit.creer
local hex = Color3.fromHex
local CENTRE = Enum.TextXAlignment.Center

type Entree = { id: string, nom: string, trouve: number, total: number, couleur: Color3, bonus: string? }

local function compter(t: { [string]: any }?, ids: { any }, filtre: ((any) -> boolean)?): (number, number)
	local n, total = 0, 0
	for _, x in ids do
		if not filtre or filtre(x) then
			total += 1
			if t and t[x.id] then
				n += 1
			end
		end
	end
	return n, total
end

local EXTRA = { mutations = "Mutations", sizes = "Tailles", fusions = "Fusions" } :: { [string]: string }
local TEINTES = { mutations = "a45cf2", sizes = "ffab1a", fusions = "e0337a" } :: { [string]: string }

local function entrees(s: { [string]: any }, genre: string): { Entree }
	local l: { Entree } = {}
	local function extra(id: string)
		for _, p in s.indexProgress or {} do
			if p.label == id then
				table.insert(l, {
					id = id,
					nom = EXTRA[id],
					trouve = p.found,
					total = p.total,
					couleur = hex(TEINTES[id]),
					bonus = Donnees.bonus(p.reward),
				})
			end
		end
	end
	if genre == "dragons" then
		for _, p in s.indexProgress or {} do
			if Catalog.Rarities[p.label] then
				table.insert(l, {
					id = p.label,
					nom = Donnees.rarete(p.label),
					trouve = p.found,
					total = p.total,
					couleur = Kit.RARETE[p.label],
					bonus = Donnees.bonus(p.reward),
				})
			end
		end
	elseif genre == "lizards" then
		for _, r in Catalog.RarityList do
			local n, t = compter(s.index.lizards, Catalog.LizardList, function(x)
				return x.rarity == r.id
			end)
			if t > 0 then
				table.insert(l, { id = r.id, nom = r.name, trouve = n, total = t, couleur = Kit.RARETE[r.id] })
			end
		end
	elseif genre == "eggs" then
		-- audit F157 : trois œufs « spéciaux » de la base ne sont donnés par aucune action du jeu. Comptés, ils laissaient la
		-- catégorie bloquée à 12 / 15 pour toujours ; ils n'apparaissent que si le joueur en a un.
		local n, t = compter(s.index.eggs, Catalog.EggList, function(x)
			return x.biomeIndex ~= nil
		end)
		table.insert(l, { id = "eggs", nom = "Œufs des biomes", trouve = n, total = t, couleur = hex("e3a008") })
		extra("sizes")
	else
		extra("mutations")
		extra("fusions")
	end
	return l
end

-- case générale (œuf, taille, mutation, fusion) : connue ou à découvrir
local function tuile(
	g: Instance,
	l: number,
	h: number,
	ordre: number,
	o: {
		nom: string,
		sous: string,
		connu: boolean,
		couleur: Color3,
		sequence: ColorSequence?,
		dessin: (Frame) -> (),
	}
)
	local f = Kit.boite(
		g,
		{ LayoutOrder = ordre, Name = "Case_" .. o.nom },
		{ coin = 0.9, trait = 0.17, fond = if o.connu then o.couleur else hex("3f4467") }
	)
	if o.connu and o.sequence then
		f.BackgroundColor3 = Kit.BLANC
		creer("UIGradient", f, { Color = o.sequence, Rotation = 45 })
	end
	local hb = px(if Kit.tel() then 3.4 else 3.7)
	local v = Kit.zone(f, { Size = UDim2.fromOffset(l, h - hb) })
	if o.connu then
		Kit.lueur(v, 1, 0.7)
	end
	o.dessin(v)
	local b = creer("Frame", f, {
		Position = UDim2.fromOffset(0, h - hb),
		Size = UDim2.fromOffset(l, hb),
		BackgroundColor3 = if o.connu then o.couleur:Lerp(Kit.NOIR, 0.7) else Kit.PUITS,
	})
	Kit.coin(b, 0.9, "bas")
	Kit.titre(
		b,
		if o.connu then o.nom else "???",
		1.15,
		{ Position = dim(0, 0.3, 0, 0.25), Size = dim(1, -0.6, 0, 1.6) },
		{ ajuste = true, x = CENTRE, contour = 0.12, couleur = if o.connu then nil else Kit.SOURD }
	)
	Kit.texte(
		b,
		o.sous,
		{ t = 0.95, police = "gras", ajuste = true, x = CENTRE, couleur = if o.connu then hex("ffe08a") else Kit.SOURD },
		{ Position = dim(0, 0.3, 0, if Kit.tel() then 1.8 else 2), Size = dim(1, -0.6, 0, 1.35) }
	)
end
local function centre(v: Instance, part: number, cle: string, noir: boolean)
	local i = Kit.image(v, cle, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(part, part),
		SizeConstraint = Enum.SizeConstraint.RelativeYY,
	})
	if noir then
		i.ImageColor3, i.ImageTransparency = Kit.NOIR, 0.3
	end
end
local function bille(v: Instance, mutation: string, x: number, part: number)
	local m = Kit.MUTATION[mutation]
	local r = creer("Frame", v, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(x, 0.5),
		Size = UDim2.fromScale(part, part),
		SizeConstraint = Enum.SizeConstraint.RelativeYY,
		BackgroundColor3 = if m then Kit.BLANC else hex("d8e2ee"),
	})
	creer("UICorner", r, { CornerRadius = UDim.new(0.5, 0) })
	Kit.contour(r, 0.16)
	if Kit.CADRE_MUTATION[mutation] then
		creer("UIGradient", r, { Color = Kit.CADRE_MUTATION[mutation], Rotation = 45 })
	else -- audit F102 : « Normal » était un rond vide : une perle nacrée, comme les autres billes
		r.BackgroundColor3 = Kit.BLANC
		creer("UIGradient", r, { Color = ColorSequence.new(Kit.BLANC, hex("8fa6bf")), Rotation = 60 })
	end
	-- audit F309 : « Normal » et « Or » restaient des disques plats : ombre en bas, éclat en haut, comme une vraie perle
	local ombre = creer("Frame", r, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = hex("1a1030") })
	creer("UICorner", ombre, { CornerRadius = UDim.new(0.5, 0) })
	creer("UIGradient", ombre, {
		Rotation = 65,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.5, 1),
			NumberSequenceKeypoint.new(1, 0.45),
		}),
	})
	local eclat = creer("Frame", r, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.34, 0.27),
		Size = UDim2.fromScale(0.36, 0.2),
		Rotation = -32,
		BackgroundColor3 = Kit.BLANC,
		BackgroundTransparency = 0.2,
	})
	creer("UICorner", eclat, { CornerRadius = UDim.new(0.5, 0) })
end

-- œufs dont peut sortir cette rareté (poids réels du catalogue), la meilleure chance d'abord
local function ou(rarete: string): { string }
	local l: { { id: string, part: number, ordre: number } } = {}
	for i, e in Catalog.EggList do
		local poids, total = e.rarityWeights[rarete] or 0, 0
		for _, p in e.rarityWeights do
			total += p
		end
		if poids > 0 and e.biome then
			table.insert(l, { id = e.id, part = poids / total, ordre = i })
		end
	end
	table.sort(l, function(a, b)
		return if math.abs(a.part - b.part) > 1e-6 then a.part > b.part else a.ordre < b.ordre
	end)
	local ids = {}
	for i, x in l do
		ids[i] = x.id
	end
	return ids
end

local GENRES = {
	dragons = { titre = "Index", invite = "Chercher une espèce", icone = "dragon" },
	lizards = { titre = "Index", invite = "Chercher un lézard", icone = "lizard" },
	eggs = { titre = "Index", invite = "", icone = "egg" },
	mutations = { titre = "Index", invite = "", icone = "sparkle" },
} :: { [string]: { [string]: string } }

local function ecran(genre: string): Fenetre.Ecran
	local info = GENRES[genre]
	local champ = "cat_" .. genre
	local e = {} :: Fenetre.Ecran
	e.titre, e.icone, e.couleur, e.groupe = info.titre, "index", "index", "index"
	function e.signature(s, etat)
		local n = 0
		for _, p in entrees(s, genre) do
			n = n * 31 % 1e9 + p.trouve
		end
		return (etat[champ] or "") .. tostring(etat.manquants) .. n
	end
	function e.droite(ctx, p)
		local n, t = 0, 0
		for _, x in entrees(ctx.s, genre) do
			n += x.trouve
			t += x.total
		end
		Kit.puce(p, n .. " / " .. t, info.icone, { t = 1.2 })
	end
	function e.construire(ctx)
		local s, etat, c = ctx.s, ctx.etat, ctx.corps
		local tel = Kit.tel()
		local cats = entrees(s, genre)
		local cat = cats[1]
		for _, x in cats do
			if x.id == etat[champ] then
				cat = x
			end
		end
		-- catégories
		local lg = 24
		local z = Kit.defile(c, en(-0.4, 0, lg + 0.4, ctx.h))
		z.Name = "Categories"
		local pile = Kit.pile(z, 0.55)
		Kit.marge(z, 0.4, 0.35)
		for i, x in cats do
			local a = x == cat
			local hc = (if x.bonus then 4.7 else 3.5)
			local b = creer("TextButton", nil, {
				Text = "",
				LayoutOrder = i,
				Size = dim(1, -1, 0, hc),
				BackgroundColor3 = Kit.PANNEAU,
			})
			Kit.coin(b, 0.8)
			Kit.contour(b, if a then 0.32 else 0.13, if a then Kit.OR else nil)
			local bord = creer("Frame", b, { Size = dim(0, 0.9, 1, 0), BackgroundColor3 = x.couleur })
			Kit.coin(bord, 0.45)
			Kit.titre(
				b,
				x.nom,
				1.2,
				{ Position = dim(0, 1.5, 0, 0.35), Size = dim(0.6, -1.5, 0, 1.6) },
				{ ajuste = true }
			)
			local fini = x.trouve >= x.total
			local d = Kit.zone(b, { Position = dim(0.6, 0, 0, 0.35), Size = dim(0.4, -0.8, 0, 1.6) })
			Kit.ligne(d, 0.3, Enum.HorizontalAlignment.Right)
			if fini then
				Kit.symbole(d, "ok", 1.2, Kit.PLUS, { LayoutOrder = 1 })
			end
			Kit.texte(
				d,
				if fini then "Terminé" else x.trouve .. " / " .. x.total,
				{ t = 1.02, police = "gras", couleur = if fini then Kit.PLUS else nil },
				{ LayoutOrder = 2 }
			)
			Kit.jauge(
				b,
				x.trouve / math.max(1, x.total),
				x.couleur,
				{ Position = dim(0, 1.5, 0, 2.15), Size = dim(1, -2.3, 0, 0.75) }
			)
			if x.bonus then
				Kit.texte(
					b,
					"Bonus permanent : " .. x.bonus,
					{ t = 0.95, couleur = Kit.SOURD, ajuste = true },
					{ Position = dim(0, 1.5, 0, 3.1), Size = dim(1, -2.3, 0, 1.35) }
				)
			end
			Kit.cliquable(b, "Categorie_" .. x.id, function()
				etat[champ] = x.id
				ctx.refaire()
			end)
			b.Parent = z
		end
		local function canevas()
			z.CanvasSize = UDim2.fromOffset(0, pile.AbsoluteContentSize.Y + px(0.8))
		end
		pile:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(canevas)
		canevas()

		-- cartes de la catégorie
		local x0, ld = lg + 1.1, ctx.l - lg - 1.1
		local liste: { any } = {}
		local especes = genre == "dragons" or genre == "lizards"
		local vus = s.index[genre] or {}
		local y = 0
		local cartes: { any } = {} -- { objet, nom }
		if especes then
			local ho = Kit.auDoigt(2.8)
			Commun.recherche(ctx, c, info.invite, en(x0, 0, ld - 22, ho), function(t)
				for _, x in cartes do
					x[1].Visible = Commun.contient(x[2], t)
				end
			end)
			local m = Kit.boite(c, en(x0 + ld - 21.4, 0, 21.4, ho), { coin = 0.7 })
			Kit.texte(
				m,
				"Manquants seulement",
				{ t = 1, police = "gras", ajuste = true },
				{ Position = dim(0, 0.8, 0, 0), Size = dim(1, -6.4, 1, 0) }
			)
			local function basculer()
				etat.manquants = not etat.manquants
				ctx.refaire()
			end
			Kit.interrupteur(m, "Manquants", etat.manquants == true, {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = dim(1, if tel then -0.2 else -0.5, 0.5, 0),
				Size = if tel then dim(0, 5.4, 0, 2.7) else dim(0, 4.6, 0, 2.2),
			}, basculer)
			if Kit.doigt() then -- toute la ligne répond au doigt
				local ligne = creer("TextButton", m, {
					Text = "",
					BackgroundTransparency = 1,
					Size = UDim2.fromScale(1, 1),
					ZIndex = 6,
				})
				Kit.cliquable(ligne, "ManquantsLigne", basculer)
				ligne.Selectable = false -- pour le doigt ; à la manette, l'interrupteur suffit
			end
			y = ho + 0.8
			local source: { any } = if genre == "dragons" then Catalog.DragonList :: any else Catalog.LizardList :: any
			for _, sp in source do
				if sp.rarity == cat.id and not (etat.manquants and vus[sp.id]) then
					table.insert(liste, sp)
				end
			end
			table.sort(liste, function(p, q)
				local vp, vq = vus[p.id] == true, vus[q.id] == true
				return if vp ~= vq
					then vp
					else Donnees.numero(if genre == "dragons" then "D" else "L", p.id) < Donnees.numero(
						if genre == "dragons" then "D" else "L",
						q.id
					)
			end)
		end
		local reste = cat.total - cat.trouve
		local pied = if cat.bonus or genre == "lizards" then 4.2 else 0
		local puits = Kit.puits(c, en(x0, y, ld, ctx.h - y - pied))
		local rapport = if especes then 0.76 else 0.92
		local g, l = Kit.grille(puits, { Name = "Liste" }, px(ld), if tel then 4 else 5, rapport)
		local h = math.floor(l / rapport)
		if especes then
			for i, sp in liste do
				local connu = vus[sp.id] == true
				local k = Cartes.carte(g, l, sp, {
					lezard = genre == "lizards",
					noir = not connu,
					valeur = if genre == "dragons" then Donnees.biome(sp.homeBiome) else "Porte × " .. sp.capacity,
					cle = "Espece_" .. sp.id,
					clic = function()
						if not connu then
							ctx.notifier(
								"Info",
								if genre == "dragons"
									then "Encore inconnu. Cherche du côté de : " .. Donnees.biome(sp.homeBiome)
									else "Encore inconnu. Les lézards viennent du Roll gratuit."
							)
						elseif genre == "lizards" then
							Commun.grandeCarte(ctx, {
								sp = sp,
								lezard = true,
								stats = {
									{ "speedLizard", "Vitesse", Donnees.net(sp.moveSpeed) },
									{ "orb", "Orbes portés", "× " .. sp.capacity },
								},
							}, { { "Fermer", "neutre" } })
						else
							Commun.grandeCarte(ctx, {
								sp = sp,
								niveau = 1,
								taille = "Moyen",
								mutation = "Normal",
								stats = Cartes.statsDragon(Donnees.vue(s, {
									species = sp.id,
									size = "Moyen",
									mutation = "Normal",
									level = 1,
									power = sp.baseStats.power,
								})),
							}, { { "Fermer", "neutre" } })
						end
					end,
				}, { LayoutOrder = i })
				table.insert(cartes, { k.o, if connu then sp.name else "" } :: { any })
				k.o.Visible = Commun.contient(if connu then sp.name else "", etat.cherche or "")
			end
			if #liste == 0 then
				Commun.vide(puits, "ok", "Catégorie terminée : il ne manque plus rien ici !")
			end
		elseif cat.id == "eggs" then
			for i, e2 in Catalog.EggList do
				local nom, image = Donnees.oeuf(e2.id)
				local connu = (s.index.eggs or {})[e2.id] == true
				if not e2.biomeIndex and not connu then
					continue
				end
				tuile(g, l, h, i, {
					nom = nom,
					sous = if e2.biomeIndex then "Biome " .. e2.biomeIndex else "Œuf spécial",
					connu = connu,
					couleur = hex("ffd75c"),
					dessin = function(v)
						centre(v, 1.05, image, not connu)
					end,
				})
			end
		elseif cat.id == "sizes" then
			for i, t in Catalog.SizeList do
				local connu = (s.index.sizes or {})[t.id] == true
				tuile(g, l, h, i, {
					nom = t.name,
					sous = Donnees.net(t.weightKg) .. " kg",
					connu = connu,
					couleur = hex("ffc27a"),
					dessin = function(v)
						centre(v, 0.5 + i * 0.12, "O_Nature", not connu)
					end,
				})
			end
		elseif cat.id == "mutations" then
			for i, m in Catalog.MutationList do
				local connu = (s.index.mutations or {})[m.id] == true
				tuile(g, l, h, i, {
					nom = m.name,
					sous = "Valeur × " .. Donnees.net(m.mult),
					connu = connu,
					couleur = if Kit.MUTATION[m.id] then Kit.MUTATION[m.id][1] else hex("d8e2ee"),
					sequence = Kit.CADRE_MUTATION[m.id],
					dessin = function(v)
						if connu then
							bille(v, m.id, 0.5, 0.62)
						else
							Kit.titre(
								v,
								"?",
								3,
								{ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) },
								{
									couleur = Kit.SOURD,
								}
							)
						end
					end,
				})
			end
		else
			for i, r in Catalog.FusionRecipes do
				local connu = (s.index.fusions or {})[Catalog.fusionId(i)] == true
				local nom = Donnees.mutation(r.result)
				tuile(g, l, h, i, {
					nom = nom,
					sous = if connu
						then "2 × " .. Donnees.mutation(r.inputs[1])
						else "Fusionne 2 " .. Donnees.mutation(r.inputs[1]),
					connu = connu,
					couleur = if Kit.MUTATION[r.result] then Kit.MUTATION[r.result][1] else hex("d8e2ee"),
					sequence = Kit.CADRE_MUTATION[r.result],
					dessin = function(v)
						bille(v, r.inputs[1], 0.2, 0.4)
						bille(v, r.inputs[2], 0.46, 0.4)
						Kit.symbole(
							v,
							"fd",
							1.2,
							nil,
							{ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.65, 0.5) }
						)
						if connu then
							bille(v, r.result, 0.84, 0.46)
						else
							Kit.titre(
								v,
								"?",
								2,
								{ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.86, 0.5) },
								{
									couleur = Kit.SOURD,
								}
							)
						end
					end,
				})
			end
		end
		if pied == 0 then
			return
		end
		-- ce qu'il reste à faire, et ce que ça donne
		local texte: string
		local bonus: string = cat.bonus or ""
		if genre == "lizards" then
			local n, t = compter(s.index.lizards, Catalog.LizardList)
			reste = t - n
			bonus = Donnees.bonus(GameConfig.IndexBonus.Extra.lizards)
			texte = if reste == 0
				then "Les " .. t .. " lézards sont découverts : " .. bonus .. ", pour toujours."
				else "Encore " .. Donnees.pluriel(reste, "lézard") .. " pour gagner " .. bonus .. ", pour toujours."
		elseif reste == 0 then
			texte = "Terminé : " .. bonus .. ", pour toujours."
		else
			texte = string.format("Encore %d à trouver pour gagner %s, pour toujours.", reste, bonus)
		end
		local f = Kit.bande(c, en(x0, ctx.h - 3.5, ld, 3.5))
		Kit.icone(f, if reste == 0 then "sparkle" else "stats", 2.3, { Position = dim(0, 0.8, 0.5, -1.15) })
		local lb = if reste > 0 and especes then 14.5 else 0
		Kit.texte(
			f,
			texte,
			{ t = 1.1, ajuste = true },
			{ Position = dim(0, 3.7, 0, 0), Size = dim(1, -4.5 - lb, 1, 0) }
		)
		if lb > 0 then
			Kit.bouton(
				f,
				"Où les trouver ?", -- lézards : « Lancer un Roll » ne lançait rien, il disait seulement où aller
				{ cle = "OuTrouver", c = "vert", t = 1.1 },
				{
					AnchorPoint = Vector2.new(1, 0.5),
					Position = dim(1, -0.5, 0.5, 0),
					Size = dim(0, 14, 0, if tel then 3 else 2.7),
				},
				function()
					if genre == "lizards" then -- 2026-12-18 nuit : le Roll se lance sur les socles de la base
						ctx.notifier("Info", "Les lézards s'obtiennent aux socles de Roll de ta base.")
						return
					end
					-- les œufs en image : avant, une phrase de six noms de biomes dans une boîte vide
					local oeufs = ou(cat.id)
					local colonnes = if #oeufs == 4 then 2 else 3
					local hc, ec = if tel then 4.8 else 5.6, 0.7
					local rangs = math.ceil(#oeufs / colonnes)
					local d = Fenetre.dialogue(ctx.gui, {
						titre = cat.nom .. " : où les trouver ?",
						couleur = "index",
						l = 62,
						h = 6.45 + 2.3 + rangs * (hc + ec) + 4,
					})
					Kit.texte(
						d.corps,
						"Vole ces œufs, la meilleure chance d'abord :",
						{ t = 1.15, x = CENTRE },
						{ Size = dim(1, 0, 0, 1.6) }
					)
					local lc = (d.l - (colonnes - 1) * ec) / colonnes
					for i, id in oeufs do
						local nom, image = Donnees.oeuf(id)
						local k, rang = (i - 1) % colonnes, (i - 1) // colonnes
						local p = Kit.puits(d.corps, en(k * (lc + ec), 2.3 + rang * (hc + ec), lc, hc))
						p.Name = "Oeuf_" .. i
						Kit.image(p, image, {
							AnchorPoint = Vector2.new(0, 0.5),
							Position = dim(0, 0.2, 0.5, 0),
							Size = dim(0, hc - 0.2, 0, hc - 0.2),
						})
						Kit.titre(
							p,
							nom,
							1.2,
							{ Position = dim(0, hc + 0.3, 0.5, -1.8), Size = dim(1, -hc - 0.9, 0, 1.8) },
							{ ajuste = true, contour = 0.12 }
						)
						-- deux biomes voisins ont le même dessin d'œuf : le numéro dit lequel chercher (audit F385)
						local numero = Catalog.Eggs[id] and Catalog.Eggs[id].biomeIndex
						Kit.texte(p, if numero then "Biome " .. numero else "", { t = 1, couleur = Kit.SOURD }, {
							Position = dim(0, hc + 0.3, 0.5, 0.1),
						})
					end
					Kit.bouton(
						d.corps,
						"Compris",
						{ cle = "Compris", c = "neutre" },
						en((d.l - 24) / 2, d.h - 3.5, 24, 3.4),
						d.fermer
					)
				end
			)
		end
	end
	return e
end

return {
	Index = ecran("dragons"),
	IndexLezards = ecran("lizards"),
	IndexOeufs = ecran("eggs"),
	IndexMutations = ecran("mutations"),
}
