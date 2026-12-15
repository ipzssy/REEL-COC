--!strict
-- Écran 3 : collection de dragons (recherche, filtres, fiche, améliorations, production, cadenas, fusion, libérer).
local UI = script.Parent.Parent
local Catalog = require(game.ReplicatedStorage.Shared.Catalog)
local DragonRoles = require(game.ReplicatedStorage.Shared.Logic.DragonRoles)
local MeilleursDragons = require(game.ReplicatedStorage.Shared.Logic.MeilleursDragons)
local Commun = require(UI.Commun)
local Donnees = require(UI.Donnees)
local Fenetre = require(UI.Fenetre)
local Kit = require(UI.Kit)
local dim, en = Kit.dim, Kit.en

local Dragons =
	{ titre = "Dragons", titreRoyaume = "Antre des dragons", icone = "dragon", couleur = "dragons", groupe = "dragons" }

local TRIS =
	{ { "production", "Production" }, { "rarete", "Rareté" }, { "mutation", "Mutation" }, { "niveau", "Niveau" } }
local ROLES = { companion = "Compagnon", mount = "Monture" } :: { [string]: string }

function Dragons.signature(s: { [string]: any }, etat: { [string]: any }): string
	local l = { string.format("%d|%.4f|%s", s.productionSlots, Donnees.multiplicateurVente(s), etat.choix or "") }
	for uid, d in s.dragons do
		table.insert(
			l,
			table.concat({
				uid,
				d.level or 1,
				d.speedLevel or 0,
				d.slot or 0,
				d.mutation,
				d.role or "",
				if d.locked then 1 else 0,
			}, ",")
		)
	end
	table.sort(l)
	return table.concat(l, ";")
end

-- texte cherché : nom, rareté, mutation et élément (« or », « légendaire », « feu »… trouvent aussi le dragon)
local function cleRecherche(e: Donnees.Dragon): string
	return table.concat({
		e.sp.name,
		Donnees.rarete(e.sp.rarity),
		if e.d.mutation and e.d.mutation ~= "Normal" then Donnees.mutation(e.d.mutation) else "",
		if e.sp.element then Donnees.nom(e.sp.element) else "",
	}, " ")
end
local function rangMutation(e: Donnees.Dragon): number
	local m = Catalog.Mutations[e.d.mutation]
	return if m and e.d.mutation ~= "Normal" then m.mult else 0
end

-- « Équiper les meilleurs » : le joueur choisit le critère ; le serveur classe et pose (favoris et rôles intacts)
function Dragons.meilleurs(ctx: Fenetre.Ctx)
	local d = Fenetre.dialogue(ctx.gui, { titre = "Équiper les meilleurs", couleur = "dragons", l = 44, h = 23 })
	Kit.texte(
		d.corps,
		"Choisis ce qui compte le plus. Tes favoris (cadenas) déjà posés restent en place ; montures et compagnons ne bougent pas. Aucun dragon n'est supprimé.",
		{ t = 1.05, multi = true },
		{ Position = dim(0, 0, 0, 0.2), Size = dim(1, 0, 0, 0) }
	)
	local AIDE = {
		production = { "coin", "jaune", "Le plus de pièces par minute" },
		vitesse = { "speed", "bleu", "Les allers-retours les plus courts" },
		puissance = { "strength", "rouge", "La plus grande puissance" },
		general = { "sparkle", "vert", "Le meilleur équilibre des trois" },
	}
	local g = Kit.zone(d.corps, en(0, 5.6, d.l, d.h - 5.6))
	for i, mode in MeilleursDragons.MODES do
		local a = AIDE[mode]
		local x, y = (i - 1) % 2, (i - 1) // 2
		local z = Kit.zone(g, {
			Position = UDim2.new(x * 0.5, if x == 1 then Kit.px(0.4) else 0, 0, Kit.px(y * 6.4)),
			Size = UDim2.new(0.5, -Kit.px(0.4), 0, Kit.px(6)),
		})
		Kit.bouton(z, MeilleursDragons.LIBELLES[mode], { cle = "Meilleurs_" .. mode, c = a[2], i = a[1], t = 1.2 }, {
			Size = dim(1, 0, 0, 3.4),
		}, function()
			d.fermer()
			ctx.etat.critere = mode
			ctx.envoyer("EquipBest", mode)
		end)
		Kit.texte(z, a[3], { t = 0.9, couleur = Kit.SOURD, ajuste = true, x = Enum.TextXAlignment.Center }, {
			Position = dim(0, 0, 0, 3.7),
			Size = dim(1, 0, 0, 1.4),
		})
	end
end

-- téléphone : toutes les statistiques dans une fenêtre (la fiche n'a la place que pour deux jauges)
local function details(ctx: Fenetre.Ctx, e: Donnees.Dragon, mieux: { [string]: number })
	local d = Fenetre.dialogue(ctx.gui, { titre = e.sp.name, couleur = "dragons", l = 40, h = 24 })
	local p = Kit.puits(d.corps, en(0, 0, d.l, d.h - 4))
	Kit.marge(p, 0.8, 0.6)
	Kit.pile(p, 0.35)
	local hex = Color3.fromHex
	Kit.stat(p, 1, "coin", "Production", Donnees.fmt(e.v.parMin) .. " /min", e.v.parMin / mieux.parMin, hex("ffb300"))
	Kit.stat(p, 2, "orb", "Valeur d'une orbe", Donnees.fmt(e.v.orbe), e.v.orbe / mieux.orbe, hex("29b6f6"))
	Kit.stat(
		p,
		3,
		"speed",
		"Aller-retour",
		Donnees.dec(e.v.trajet, 1) .. " s",
		1 / e.v.trajet / mieux.vite,
		hex("f2c200")
	)
	Kit.stat(p, 4, "strength", "Puissance", tostring(e.v.puissance), e.v.puissance / mieux.puissance, hex("f2404f"))
	Kit.texte(
		p,
		string.format(
			"Niveau %d · vitesse %d · %s · Taille : %s",
			e.d.level or 1,
			e.d.speedLevel or 0,
			Donnees.nom(e.sp.archetype),
			Donnees.taille(e.d.size)
		),
		{ t = 1, couleur = Kit.SOURD, ajuste = true },
		{ LayoutOrder = 5, Size = dim(1, 0, 0, 1.6) }
	)
	Kit.bouton(d.corps, "Fermer", { cle = "FermerDetails", c = "blanc" }, {
		Position = dim(0, 0, 1, -3.4),
		Size = dim(1, 0, 0, 3.4),
	}, d.fermer)
end

function Dragons.liberer(ctx: Fenetre.Ctx, e: Donnees.Dragon)
	if e.d.locked then
		ctx.notifier("Error", e.sp.name .. " est protégé : retire d'abord son cadenas")
		return
	end
	Commun.confirmer(
		ctx,
		"Libérer " .. e.sp.name .. " ?",
		"dragons",
		"Il quittera ta collection. Tu ne pourras pas le récupérer.",
		"Libérer",
		"rouge",
		function()
			ctx.envoyer("ReleaseDragon", e.uid)
		end,
		function(f)
			Commun.carteDragon(f, Kit.px(8.6), e, { cle = "Apercu", sansRarete = true })
		end,
		"Le garder"
	)
end

function Dragons.construire(ctx: Fenetre.Ctx)
	local s, etat, c = ctx.s, ctx.etat, ctx.corps
	local tel = Kit.tel()
	etat.vue, etat.tri, etat.rarete = etat.vue or "tous", etat.tri or 1, etat.rarete or 0
	if etat.vue3D == nil then -- phase 2 : le vrai dragon en 3D, qui tourne et respire, dès l'ouverture
		etat.vue3D = true
	end
	local lf = 23
	local lg = ctx.l - lf - 1.1
	local tous = Donnees.dragons(s)
	local tri = TRIS[etat.tri][1]
	table.sort(tous, function(a, b)
		if tri == "production" and a.v.parMin ~= b.v.parMin then
			return a.v.parMin > b.v.parMin
		elseif tri == "niveau" and a.d.level ~= b.d.level then
			return (a.d.level or 1) > (b.d.level or 1)
		elseif tri == "mutation" and rangMutation(a) ~= rangMutation(b) then
			return rangMutation(a) > rangMutation(b)
		elseif a.rang ~= b.rang then
			return a.rang > b.rang
		end
		return a.uid < b.uid
	end)
	local r = Catalog.RarityList[etat.rarete]
	local montres = {}
	for _, e in tous do
		local ok = (not r or e.sp.rarity == r.id)
			and (
				etat.vue == "tous"
				or (etat.vue == "prod" and e.d.slot)
				or (etat.vue == "mut" and e.d.mutation ~= "Normal")
				or (etat.vue == "mont" and e.sp.saddleCompatible)
				or (etat.vue == "fav" and e.d.locked)
			)
		if ok then
			table.insert(montres, e)
		end
	end
	local choix: Donnees.Dragon? = nil
	for _, e in tous do
		if e.uid == etat.choix then
			choix = e
		end
	end
	if choix and not Commun.contient(cleRecherche(choix), etat.cherche or "") then
		choix = nil -- caché par la recherche : la fiche passe à un dragon visible
	end
	if not choix then -- d'abord un dragon visible avec la recherche en cours
		for _, e in montres do
			if not choix and Commun.contient(cleRecherche(e), etat.cherche or "") then
				choix = e
			end
		end
	end
	choix = choix or montres[1] or tous[1]

	-- outils
	local cartes: { any } = {} -- { carte, nom }
	local vide: Frame
	local function filtrer(t: string)
		local n = 0
		for _, x in cartes do
			local ok = Commun.contient(x[2], t)
			x[1].o.Visible = ok
			n += if ok then 1 else 0
		end
		vide.Visible = n == 0
		-- la fiche ne doit jamais montrer un dragon que la recherche vient de cacher
		if choix and not Commun.contient(cleRecherche(choix), t) and n > 0 then
			for _, x in cartes do
				if x[1].o.Visible then
					etat.choix = x[3]
					etat.garderFocus = true
					task.defer(ctx.refaire)
					break
				end
			end
		end
	end
	local lm = if tel then 9.5 else 12 -- bouton « Meilleurs »
	Commun.recherche(ctx, c, "Nom, rareté, mutation…", en(0, 0, lg - 20 - lm - 0.5, 2.8), filtrer)
	Kit.bouton(
		c,
		if tel then "Meilleurs" else "Équiper les meilleurs",
		{
			cle = "EquiperMeilleurs",
			c = "vert",
			i = "ok",
			t = if tel then 1 else 0.95,
		},
		en(lg - 20 - lm, -0.1, lm, 3),
		function()
			Dragons.meilleurs(ctx)
		end
	)
	Commun.suivant(c, "FiltreRarete", "filtre", if r then r.name else "Rareté", en(lg - 19.5, 0, 9.5, 2.8), function()
		repeat -- passe à la rareté suivante que le joueur possède
			etat.rarete = (etat.rarete + 1) % (#Catalog.RarityList + 1)
			local x = Catalog.RarityList[etat.rarete]
			local a = x == nil
			for _, e in tous do
				a = a or e.sp.rarity == x.id
			end
		until a
		ctx.refaire()
	end)
	Commun.suivant(c, "Tri", "tri", TRIS[etat.tri][2], en(lg - 9.5, 0, 9.5, 2.8), function()
		etat.tri = etat.tri % #TRIS + 1
		ctx.refaire()
	end)
	ctx.action("X", function()
		etat.rarete = 0
		local v = { tous = "prod", prod = "mut", mut = "mont", mont = "fav", fav = "tous" } :: { [string]: string }
		etat.vue = v[etat.vue]
		ctx.refaire()
	end)
	Commun.puces(ctx, c, "vue", {
		{ "tous", "Tous" },
		{ "prod", "Posés" },
		{ "mut", "Mutations" },
		{ "mont", "Montables" },
		{ "fav", "Favoris" },
	}, en(0, 3.4, lg, 2))
	local _, _, poses = Donnees.production(s)
	local compte = Kit.zone(c, en(lg - 26, 3.4, 26, 2))
	Kit.ligne(compte, 0.5, Enum.HorizontalAlignment.Right)
	Kit.puce(
		compte,
		string.format("%d / %d", poses, s.productionSlots) .. (if tel then "" else " en production"),
		"home",
		{ t = 0.95 }
	)
	if Kit.format == "PC" or Kit.format == "Console" then
		Kit.puce(compte, Donnees.pluriel(#tous, "dragon"), "dragon", { t = 0.95 }, { LayoutOrder = 2 })
	end
	local puits = Kit.puits(c, en(0, 6, lg, ctx.h - 6))
	local grille, lc = Kit.grille(puits, { Name = "Liste" }, Kit.px(lg), if tel then 4 else 5, 0.76)
	vide = Commun.vide(puits, "egg", "Aucun dragon ne correspond à ces filtres.")
	for i, e in montres do
		local k
		k = Commun.carteDragon(grille, lc, e, {
			ordre = i,
			choisi = choix ~= nil and choix.uid == e.uid,
			clic = function()
				if etat.choix == e.uid then
					Commun.grandeCarte(ctx, Commun.sujetDragon(e))
				end
				etat.choix = e.uid
				ctx.refaire()
			end,
		})
		table.insert(cartes, { k, cleRecherche(e), e.uid } :: { any })
	end
	filtrer(etat.cherche or "")

	-- fiche
	local f = Kit.boite(c, en(lg + 1.1, 0, lf, ctx.h), { coin = 1.3, trait = 0.17, couleur = Kit.TRAIT })
	if not choix then
		Commun.vide(f, "dragon", "Ton premier dragon t'attend dans la zone sauvage.")
		return
	end
	local e = choix :: Donnees.Dragon
	local m = if tel then 0.6 else 0.9
	local li = lf - 2 * m
	local stats = if tel then 2 else 4 -- téléphone : les quatre jauges sont dans « Détails »
	local ht = math.min(15, ctx.h - m * 2 - 4.6 - (stats * 2.45 + 1.3) - 8)
	Commun.fiche(ctx, f, { Position = dim(0, m, 0, m) }, li, ht, Commun.sujetDragon(e), {
		{ "Fermer", "blanc" },
		{
			"Libérer",
			"rouge",
			"x",
			function()
				Dragons.liberer(ctx, e)
			end,
		} :: { any },
	})
	local y = m + ht + 0.5
	Kit.titre(f, e.sp.name, 1.55, { Position = dim(0, m, 0, y), Size = dim(0, li - 5.4, 0, 2) }, { ajuste = true })
	Kit.plaque(
		f,
		"Niv. " .. (e.d.level or 1),
		Kit.ENCRE,
		Kit.BLANC,
		1.05,
		{ AnchorPoint = Vector2.new(1, 0), Position = dim(1, -m, 0, y + 0.1) }
	)
	Kit.texte(
		f,
		string.format(
			"%s · %s · Taille : %s",
			Donnees.nom(e.sp.element),
			Donnees.nom(e.sp.archetype),
			Donnees.taille(e.d.size)
		),
		{
			t = 0.95,
			couleur = Kit.SOURD,
			ajuste = true,
		},
		{ Position = dim(0, m, 0, y + 2.1), Size = dim(0, li, 0, 1.3) }
	)
	y += 3.8
	local p = Kit.puits(f, en(m, y, li, ctx.h - y - m - 7.4))
	Kit.marge(p, 0.8, 0.6)
	Kit.pile(p, 0.35)
	local mieux = { parMin = 1, orbe = 1, vite = 0.1, puissance = 1 }
	for _, x in tous do -- jauges : comparées à ton meilleur dragon
		mieux.parMin = math.max(mieux.parMin, x.v.parMin)
		mieux.orbe = math.max(mieux.orbe, x.v.orbe)
		mieux.vite = math.max(mieux.vite, 1 / x.v.trajet)
		mieux.puissance = math.max(mieux.puissance, x.v.puissance)
	end
	local hex = Color3.fromHex
	Kit.stat(p, 1, "coin", "Production", Donnees.fmt(e.v.parMin) .. " /min", e.v.parMin / mieux.parMin, hex("ffb300"))
	if not tel then -- téléphone : une jauge + « Détails » (place mesurée pour deux lignes)
		Kit.stat(p, 2, "orb", "Valeur d'une orbe", Donnees.fmt(e.v.orbe), e.v.orbe / mieux.orbe, hex("29b6f6"))
	end
	if tel then
		Kit.bouton(p, "Détails", { cle = "Details", c = "blanc", i = "stats", t = 1.05 }, {
			LayoutOrder = 3,
			Size = dim(1, 0, 0, 2.8),
		}, function()
			details(ctx, e, mieux)
		end)
	else
		Kit.stat(
			p,
			3,
			"speed",
			"Aller-retour",
			Donnees.dec(e.v.trajet, 1) .. " s",
			1 / e.v.trajet / mieux.vite,
			hex("f2c200")
		)
		Kit.stat(p, 4, "strength", "Puissance", tostring(e.v.puissance), e.v.puissance / mieux.puissance, hex("f2404f"))
	end
	-- actions
	local y1, y2 = ctx.h - m - 6.9, ctx.h - m - 3.3
	local function ameliorer(x: number, cout: number?, texte: string, genre: string)
		local pr = { Position = dim(0, x, 0, y1), Size = dim(0, (li - 0.6) / 2, 0, 3.3) }
		if cout then
			Commun.achat(
				ctx,
				f,
				{ texte = texte, cle = "Ameliorer" .. genre, t = 1.05 },
				pr,
				cout,
				"pour cette amélioration.",
				function()
					ctx.envoyer("UpgradeDragon", e.uid, genre)
				end
			)
		else
			Kit.bouton(
				f,
				(if genre == "Level" then "Niveau" else "Vitesse") .. " max",
				{ cle = "Ameliorer" .. genre, c = "gris", t = 1.05 },
				pr,
				function()
					ctx.notifier("Info", "Niveau maximal atteint")
				end
			)
		end
	end
	ameliorer(m, e.v.coutNiveau, "Niv. " .. ((e.d.level or 1) + 1), "Level")
	ameliorer(m + (li + 0.6) / 2, e.v.coutVitesse, "Vitesse", "Speed")
	local role = DragonRoles.roleOf(e.d)
	Kit.bouton(f, if e.d.slot then "Retirer" elseif ROLES[role] then "Poser (" .. ROLES[role] .. ")" else "Poser", {
		cle = "Poser",
		c = if e.d.slot then "blanc" else "bleu",
		i = if e.d.slot then nil else "home",
		t = if ROLES[role] then 0.95 else 1.15,
	}, { Position = dim(0, m, 0, y2), Size = dim(0, li - 8, 0, 3.3) }, function()
		if e.d.slot then
			ctx.envoyer("AssignDragon", e.uid, 0)
			return
		end
		local place = Donnees.placeLibre(ctx.s)
		if place then
			ctx.envoyer("AssignDragon", e.uid, place)
		else
			ctx.notifier("Error", "Toutes tes dalles sont prises : retire un dragon ou achète une place")
		end
	end)
	Kit.bouton(
		f,
		"",
		{ cle = "Cadenas", c = if e.d.locked then "vert" else "jaune", i = if e.d.locked then "ok" else "cad", t = 1.3 },
		{
			Position = dim(0, m + li - 7.4, 0, y2),
			Size = dim(0, 3.5, 0, 3.3),
		},
		function()
			ctx.envoyer("ToggleDragonLock", e.uid)
		end
	)
	Kit.bouton(
		f,
		"",
		{ cle = "VersFusion", c = "rose", i = "fusion", t = 1.3 },
		{ Position = dim(0, m + li - 3.5, 0, y2), Size = dim(0, 3.5, 0, 3.3) },
		function()
			etat.fusionA = e.uid
			ctx.ouvrir("Fusion")
		end
	)
	ctx.action("Y", function()
		ctx.envoyer("ToggleDragonLock", e.uid)
	end)
end

return Dragons
