--!strict
-- Écran 7 : fusion. Calculs de Shared/Logic/Fusion ; le serveur rejoue tout à la confirmation.
local UI = script.Parent.Parent
local Shared = game.ReplicatedStorage.Shared
local Catalog = require(Shared.Catalog)
local GameConfig = require(Shared.Config.GameConfig)
local Fusion = require(Shared.Logic.Fusion)
local Commun = require(UI.Commun)
local Cartes = require(UI.Cartes)
local Donnees = require(UI.Donnees)
local Fenetre = require(UI.Fenetre)
local Kit = require(UI.Kit)
local px, dim, en, creer = Kit.px, Kit.dim, Kit.en, Kit.creer
local hex = Color3.fromHex

local Ecran = { titre = "Fusion", icone = "fusion", couleur = "fusion", groupe = "dragons" }
local TAILLES: { [string]: number } = {}
for i, z in Catalog.SizeList do
	TAILLES[z.id] = i
end

function Ecran.signature(s: { [string]: any }, etat: { [string]: any }): string
	local l = {
		string.format(
			"%s|%s|%.4f|%d",
			etat.fusionA or "",
			etat.fusionB or "",
			Donnees.multiplicateurVente(s),
			s.productionSlots
		),
	}
	for uid, d in s.dragons do
		table.insert(
			l,
			table.concat(
				{ uid, d.level or 1, d.speedLevel or 0, d.slot or 0, d.mutation, if d.locked then 1 else 0 },
				","
			)
		)
	end
	table.sort(l)
	return table.concat(l, ";")
end

local function compatibles(a: Donnees.Dragon?, tous: { Donnees.Dragon }): { Donnees.Dragon }
	local l = {}
	for _, e in tous do
		if a then
			if Fusion.check(a.d, e.d, a.uid == e.uid, Catalog.FusionRecipes) then
				table.insert(l, e)
			end
		else
			for _, f in tous do
				if Fusion.check(e.d, f.d, e.uid == f.uid, Catalog.FusionRecipes) then
					table.insert(l, e)
					break
				end
			end
		end
	end
	table.sort(l, function(x, y)
		return if x.rang ~= y.rang
			then x.rang > y.rang
			elseif x.sp.id ~= y.sp.id then x.sp.id < y.sp.id
			else x.uid < y.uid
	end)
	return l
end

-- choix d'un dragon : seuls ceux qui peuvent vraiment fusionner sont proposés
local function choisir(ctx: Fenetre.Ctx, champ: string, liste: { Donnees.Dragon })
	local tel = Kit.tel()
	local d = Fenetre.dialogue(ctx.gui, {
		titre = if champ == "fusionA" then "Choisis le premier dragon" else "Choisis le deuxième dragon",
		couleur = "fusion",
		l = if tel then 72 else 70,
		h = if tel then 34 else 42,
		croix = true,
	})
	if #liste == 0 then
		Commun.vide(
			d.corps,
			"fusion",
			if champ == "fusionA"
				then "Il te faut deux dragons de la même espèce et de la même mutation, sans cadenas."
				else "Aucun autre dragon ne correspond : même espèce, même mutation, sans cadenas."
		)
		return
	end
	local p = Kit.puits(d.corps, en(0, 0, d.l, d.h))
	local colonnes = if tel then 5 else 6
	local g, l, canevas = Kit.grille(p, { Name = "Choix" }, px(d.l), colonnes, 0.76)
	local rang: number? = nil
	for i, e in liste do
		rang = if ctx.etat[champ] == e.uid then i else rang
	end
	Commun.liste(ctx, g, canevas, colonnes, #liste, champ, function(case, i)
		local e = liste[i]
		return Commun.carteDragon(case, l, e, {
			choisi = ctx.etat[champ] == e.uid,
			clic = function()
				ctx.etat[champ] = e.uid
				if champ == "fusionA" then
					ctx.etat.fusionB = nil
				end
				d.fermer()
				ctx.refaire()
			end,
		})
	end, nil, rang).change()
end

-- dragon important : il faut maintenir le bouton 1,2 s (souris, doigt ou manette)
local function maintenir(ctx: Fenetre.Ctx, a: Donnees.Dragon, b: Donnees.Dragon, clic: () -> ())
	local d = Fenetre.dialogue(
		ctx.gui,
		{ titre = "Fusionner ces deux dragons ?", couleur = "fusion", l = 44, h = if Kit.tel() then 32 else 34 }
	)
	local hc = d.h - 7.2
	local lc = px(hc * 0.76)
	local rang = Kit.zone(d.corps, en(0, 0, d.l, hc))
	Kit.ligne(rang, 1, Enum.HorizontalAlignment.Center)
	Commun.carteDragon(rang, lc, a, { ordre = 1 })
	Kit.titre(rang, "+", 3.4, { LayoutOrder = 2 }, { contour = 0.2 })
	Commun.carteDragon(rang, lc, b, { ordre = 3 })
	Kit.texte(
		d.corps,
		"Ces deux dragons vont disparaître définitivement.",
		{ t = 1.1, ajuste = true, x = Enum.TextXAlignment.Center },
		{ Position = dim(0, 0, 0, hc + 0.6), Size = dim(1, 0, 0, 1.6) }
	)
	local y = d.h - 3.8
	Kit.bouton(
		d.corps,
		"Annuler",
		{ cle = "Non", c = "blanc" },
		{ Position = dim(0, 0, 0, y), Size = dim(0.36, -0.5, 0, 3.7) },
		d.fermer
	)
	local m = Kit.bouton(d.corps, "Maintenir pour fusionner", { cle = "Maintenir", c = "rose" }, {
		Position = dim(0.36, 0.5, 0, y),
		Size = dim(0.64, -0.5, 0, 3.7),
	}, function() end)
	local plein = creer(
		"Frame",
		m.o:FindFirstChild("Face"),
		{ Name = "Avance", BackgroundTransparency = 0.5, Size = UDim2.fromScale(0, 1) }
	)
	Kit.coin(plein, 1)
	local jeton, fait = 0, false
	local function debut()
		jeton += 1
		local j, t0 = jeton, os.clock()
		while j == jeton and not fait and plein.Parent do
			local v = math.min(1, (os.clock() - t0) / 1.2)
			plein.Size = UDim2.fromScale(v, 1)
			if v >= 1 then
				fait = true
				d.fermer()
				clic()
				return
			end
			task.wait()
		end
	end
	local function fin()
		jeton += 1
		if not fait and plein.Parent then
			plein.Size = UDim2.fromScale(0, 1)
		end
	end
	local function bon(i: InputObject): boolean
		return i.UserInputType == Enum.UserInputType.MouseButton1
			or i.UserInputType == Enum.UserInputType.Touch
			or i.KeyCode == Enum.KeyCode.ButtonA
			or i.KeyCode == Enum.KeyCode.Return
	end
	m.o.InputBegan:Connect(function(i)
		if bon(i) then
			debut()
		end
	end)
	m.o.InputEnded:Connect(function(i)
		if bon(i) then
			fin()
		end
	end)
	m.o.MouseLeave:Connect(fin)
end

local function fleche(avant: string, apres: string): string
	return avant .. " → " .. apres -- audit F213 : « 57,7 K > 60,9 K » se lisait comme une comparaison fausse
end

function Ecran.construire(ctx: Fenetre.Ctx)
	local s, etat, c = ctx.s, ctx.etat, ctx.corps
	local tel = Kit.tel()
	local tous = Donnees.dragons(s)
	local par: { [string]: Donnees.Dragon } = {}
	for _, e in tous do
		par[e.uid] = e
	end
	local paires = compatibles(nil, tous)
	local a: Donnees.Dragon? = par[etat.fusionA or ""] or paires[1]
	etat.fusionA = if a then a.uid else nil
	local avec = if a then compatibles(a, tous) else {}
	local b: Donnees.Dragon? = par[etat.fusionB or ""]
	if b and not table.find(avec, b) then
		b = nil
	end
	b = b or avec[1]
	etat.fusionB = if b then b.uid else nil

	local hb = if tel then 6.6 else 7.4
	local haut = ctx.h - hb - 0.9
	local f = Kit.boite(c, en(0, 0, ctx.l, haut), { fond = Kit.BLANC, coin = 1.4, trait = 0.2 })
	local k = ColorSequenceKeypoint.new
	creer("UIGradient", f, {
		Rotation = 10,
		Color = ColorSequence.new({
			k(0, hex("ffd45c")), -- de l'or des deux dragons au bleu du résultat (avant : deux aplats coupés net)
			k(0.45, hex("ffae7a")),
			k(0.7, hex("c79be8")),
			k(1, hex("6fb9f7")),
		}),
	})
	Kit.ecailles(f, 1.4, 0.25)
	local ecart, fl = if tel then 1.2 else 2, if tel then 4.5 else 7
	-- audit F345 : sur iPad, la rangée (deux cartes, « + », flèche, résultat 1,14 fois plus grand) sortait de la fenêtre
	local place3 = (ctx.l - 4 * ecart - fl - 4.8) / 3.14
	local lc = math.min(if tel then 10.5 else 18.5, (haut - 2.4) * 0.76 / 1.14, place3)
	local rang = Kit.zone(f, { ZIndex = 2 })
	Kit.ligne(rang, ecart, Enum.HorizontalAlignment.Center)
	local function place(e: Donnees.Dragon?, champ: string, ordre: number, liste: { Donnees.Dragon })
		local function clic()
			choisir(ctx, champ, liste)
		end
		if e then
			Commun.carteDragon(rang, px(lc), e, { ordre = ordre, clic = clic, cle = champ })
		else
			local v = creer(
				"TextButton",
				rang,
				{ Text = "", BackgroundTransparency = 1, LayoutOrder = ordre, Size = dim(0, lc, 0, lc / 0.76) }
			)
			Commun.libre(v, { Size = UDim2.fromScale(1, 1) }, "Choisir", "un dragon")
			Kit.cliquable(v, champ, clic)
		end
	end
	place(a, "fusionA", 1, paires)
	Kit.titre(rang, "+", if tel then 3.2 else 4.5, { LayoutOrder = 2 }, { contour = 0.22 })
	place(b, "fusionB", 3, avec)
	Kit.versDroite(rang, fl, 4)

	local function cadre(x: number, l: number): Frame
		return Kit.bande(c, en(x, haut + 0.9, l, hb))
	end
	local ok, pourquoi, ri = Fusion.check(
		(if a then a.d else nil) :: any,
		(if b then b.d else nil) :: any,
		a ~= nil and b ~= nil and a.uid == b.uid,
		Catalog.FusionRecipes
	)
	if not ok or not ri or not a or not b then
		Commun.libre(
			rang,
			{ LayoutOrder = 5, Size = dim(0, lc * 1.14, 0, lc * 1.14 / 0.76) },
			"Résultat",
			"dragon obtenu"
		)
		local x = cadre(0, ctx.l)
		Kit.titre(
			x,
			if #paires == 0 then "Aucune fusion possible pour l'instant" else (pourquoi or "Choisis deux dragons"),
			1.35,
			{ Position = dim(0, 1, 0, 1), Size = dim(1, -2, 0, 1.8) },
			{ ajuste = true, x = Enum.TextXAlignment.Center }
		)
		Kit.texte(
			x,
			"Deux dragons de la même espèce et de la même mutation, sans cadenas, donnent un seul dragon, de mutation supérieure.",
			{ t = 1.05, couleur = Kit.SOURD, multi = true, x = Enum.TextXAlignment.Center },
			{ Position = dim(0, 1, 0, 3.1), Size = dim(1, -2, 0, 0) }
		)
		return
	end
	local da, db = a :: Donnees.Dragon, b :: Donnees.Dragon
	local res: any = Fusion.result(da.d, db.d, Catalog.FusionRecipes[ri], TAILLES)
	local mut = Catalog.Mutations[res.mutation]
	local cout = Fusion.cost(GameConfig.Fusion, Catalog.Rarities[da.sp.rarity].productionMult, mut.mult)
	local vr = Donnees.vue(s, res)
	local part = Donnees.partProduction(s)
	local partA, partB = part(da), part(db)
	local bilan = Fusion.balance(
		math.floor(da.v.parMin), -- comme sur les deux cartes : 134 + 134 affichait 269
		math.floor(db.v.parMin),
		vr.parMin,
		partA,
		partB,
		res.slot ~= nil or Donnees.placeLibre(s) ~= nil -- le serveur place le dragon obtenu s'il reste une place
	)
	Cartes.carte(rang, px(lc * 1.14), da.sp, {
		mutation = res.mutation,
		valeur = Donnees.fmt(vr.parMin) .. "/min",
		picto = "coin",
		plaque = "100 % sûr",
		cle = "Resultat",
		clic = function()
			Commun.grandeCarte(ctx, {
				sp = da.sp,
				mutation = res.mutation,
				niveau = res.level,
				taille = res.size,
				stats = {
					{ "orb", "Par orbe", fleche(Donnees.fmt(da.v.orbe), Donnees.fmt(vr.orbe)) },
					{ "speed", "Vol", fleche(Donnees.dec(da.v.vitesse, 1), Donnees.dec(vr.vitesse, 1)) },
					{ "strength", "Puissance", fleche(tostring(da.v.puissance), tostring(vr.puissance)) },
				},
			}, { { "Fermer", "blanc" } })
		end,
	}, { LayoutOrder = 5 })

	local l3 = if tel then 22 else 24
	local l1 = (ctx.l - l3 - 1.8) / 2
	local function bilanCadre(
		x: number,
		titre: string,
		avant: number,
		apres: number,
		part: number,
		sous: string,
		bon: boolean
	)
		local q = cadre(x, l1)
		Kit.texte(
			q,
			titre,
			{ t = 0.98, couleur = Kit.SOURD, ajuste = true },
			{ Position = dim(0, 0.9, 0, 0.5), Size = dim(1, if tel then -6.4 else -1.8, 0, 1.4) }
		)
		local z = Kit.zone(q, { Position = dim(0, 0.9, 0, 2), Size = dim(1, -1.8, 0, 2.2) })
		Kit.ligne(z, 0.45)
		local t = if tel then 1.15 else 1.35
		Kit.pieceMontant(z, Donnees.fmt(avant), t, { LayoutOrder = 1 })
		Kit.symbole(z, "fd", 1.2, nil, { LayoutOrder = 2 })
		Kit.pieceMontant(z, Donnees.fmt(apres), t, { LayoutOrder = 3 })
		local pc = math.floor(part * 100 + 0.5)
		Kit.plaque(
			q,
			(if pc > 0 then "+" else "") .. pc .. " %",
			if part < 0 then hex("c22738") else Kit.PLUS,
			Kit.BLANC,
			1.05,
			{ Name = "Ecart", AnchorPoint = Vector2.new(1, 0), Position = dim(1, -0.8, 0, if tel then 0.45 else 2.1) }
		)
		Kit.texte(
			q,
			sous,
			{ t = 0.98, ajuste = true, couleur = if bon then Kit.PLUS else Kit.SOURD },
			{ Position = dim(0, 0.9, 1, -2.1), Size = dim(1, -1.8, 0, 1.4) }
		)
	end
	bilanCadre(
		0,
		"Production totale, par minute",
		bilan.before,
		bilan.after,
		bilan.change,
		if da.d.slot ~= nil and db.d.slot ~= nil
			then "Les deux produisent déjà dans ta base"
			elseif partA + partB == 0 then "Aucun des deux ne produit en ce moment"
			else string.format(
				"Leur part dans ta base : %s",
				fleche(Donnees.fmt(bilan.baseBefore), Donnees.fmt(bilan.baseAfter)) .. " /min"
			),
		false
	)
	local libere = da.d.slot ~= nil and db.d.slot ~= nil
	bilanCadre(
		l1 + 0.9,
		"Production par habitat, par minute",
		bilan.before / 2,
		bilan.after,
		bilan.perSlot,
		if libere then "1 habitat libéré" else "Deux dragons deviennent un seul",
		libere
	)
	local x3 = ctx.l - l3
	local important = Fusion.isImportant(da.rang, Catalog.mutationRank(da.d.mutation), GameConfig.Fusion)
	local function envoyer()
		ctx.envoyer("FuseDragons", da.uid, db.uid, true)
		etat.fusionA, etat.fusionB = nil, nil
	end
	local function lancer()
		if important then
			maintenir(ctx, da, db, envoyer)
		else
			Commun.confirmer(
				ctx,
				"Fusionner ?",
				"fusion",
				"Ces deux dragons deviennent un seul " .. da.sp.name .. " " .. mut.name .. ".",
				"Fusionner",
				"rose",
				envoyer
			)
		end
	end
	Commun.achat(
		ctx,
		c,
		{ texte = "Fusionner", cle = "Fusionner", c = "rose", gros = true, t = if tel then 1.25 else 1.45 },
		en(x3, haut + 1.1, l3, 4.4),
		cout,
		"pour cette fusion.",
		lancer
	)
	ctx.action("Y", function()
		if ctx.s.money >= cout then
			lancer()
		end
	end, "Fusionner")
	Kit.texte(
		c,
		"Ces deux dragons disparaissent", -- « de départ » désignait aussi le dragon reçu au début du jeu
		{ t = 0.95, couleur = Kit.SOURD, ajuste = true, x = Enum.TextXAlignment.Center },
		en(x3, haut + 5.7, l3, 1.4)
	)
end

return Ecran
