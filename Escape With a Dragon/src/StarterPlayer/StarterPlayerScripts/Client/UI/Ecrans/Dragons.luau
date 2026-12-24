--!strict
-- Écran 3 : collection de dragons (recherche, filtres, fiche, améliorations, production, cadenas, fusion, libérer).
local UI = script.Parent.Parent
local Catalog = require(game.ReplicatedStorage.Shared.Catalog)
local DragonRoles = require(game.ReplicatedStorage.Shared.Logic.DragonRoles)
local MeilleursDragons = require(game.ReplicatedStorage.Shared.Logic.MeilleursDragons)
local Commun = require(UI.Commun)
local Donnees = require(UI.Donnees)
local Fenetre = require(UI.Fenetre)
local Cartes = require(UI.Cartes)
local Kit = require(UI.Kit)
local dim, en = Kit.dim, Kit.en

local Dragons = { titre = "Dragons", icone = "dragon", couleur = "dragons", groupe = "dragons" }

local TRIS =
	{ { "production", "Production" }, { "rarete", "Rareté" }, { "mutation", "Mutation" }, { "niveau", "Niveau" } }
local ROLES = { companion = "Compagnon", mount = "Monture" } :: { [string]: string }

function Dragons.signature(s: { [string]: any }): string -- le choix n'y est pas : il ne refait que la fiche (F333)
	local l = { string.format("%d|%.4f", s.productionSlots, Donnees.multiplicateurVente(s)) }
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
	local d = Fenetre.dialogue(
		ctx.gui,
		{ titre = "Équiper les meilleurs", couleur = "dragons", l = 44, h = 25, croix = true }
	)
	Kit.texte(
		d.corps,
		"Choisis ce qui compte le plus. Tes favoris (cadenas) déjà posés restent en place ; montures et compagnons ne bougent pas. Aucun dragon n'est supprimé.",
		{ t = 1.2, multi = true },
		{ Position = dim(0, 0, 0, 0.2), Size = dim(1, 0, 0, 0) }
	)
	local AIDE = {
		production = { "coin", "Le plus de pièces par minute" },
		vitesse = { "speed", "Le plus d'orbes par minute" },
		puissance = { "strength", "La plus grande puissance" },
		general = { "sparkle", "Le meilleur équilibre des trois" },
	}
	local g = Kit.zone(d.corps, en(0, 5.6, d.l, d.h - 5.6))
	for i, mode in MeilleursDragons.MODES do
		local a = AIDE[mode]
		local x, y = (i - 1) % 2, (i - 1) // 2
		local z = Kit.zone(g, {
			Position = UDim2.new(x * 0.5, if x == 1 then Kit.px(0.4) else 0, 0, Kit.px(y * 6.4)),
			Size = UDim2.new(0.5, -Kit.px(0.4), 0, Kit.px(6)),
		})
		Kit.bouton(z, MeilleursDragons.LIBELLES[mode], { cle = "Meilleurs_" .. mode, c = "vert", i = a[1], t = 1.2 }, {
			Size = dim(1, 0, 0, 3.4),
		}, function()
			d.fermer()
			ctx.etat.critere = mode
			ctx.envoyer("EquipBest", mode)
		end)
		Kit.texte(z, a[2], { t = 1, couleur = Kit.SOURD, ajuste = true, x = Enum.TextXAlignment.Center }, {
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
	Kit.stat(p, 1, "coin", "Production", Donnees.fmt(e.v.parMin) .. "/min", e.v.parMin / mieux.parMin, hex("ffb300"))
	Kit.stat(p, 2, "orb", "Valeur d'un orbe", Donnees.fmt(e.v.orbe), e.v.orbe / mieux.orbe, hex("29b6f6"))
	Kit.stat(
		p,
		3,
		"speed",
		"Vitesse",
		Donnees.dec(e.v.trajet, 1) .. " s par orbe",
		1 / e.v.trajet / mieux.vite,
		hex("f2c200")
	)
	Kit.stat(p, 4, "strength", "Puissance", tostring(e.v.puissance), e.v.puissance / mieux.puissance, hex("f2404f"))
	Kit.texte(
		p,
		string.format(
			"Niveau %d · Vitesse %d · Famille %s · Taille : %s",
			e.d.level or 1,
			e.d.speedLevel or 0,
			Donnees.nom(e.sp.archetype),
			Donnees.taille(e.d.size)
		),
		{ t = 1, couleur = Kit.SOURD, ajuste = true },
		{ LayoutOrder = 5, Size = dim(1, 0, 0, 1.6) }
	)
	Kit.bouton(d.corps, "Fermer", { cle = "FermerDetails", c = "neutre" }, {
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
	for _, e in montres do -- jamais un dragon absent de la liste (audit F380)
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
	local liste: Commun.Liste
	local cles: { string } = {} -- ce que la recherche lit, par dragon montré
	local rang: number? = nil -- sa place dans la liste
	for i, e in montres do
		cles[i] = cleRecherche(e)
		rang = if choix and choix.uid == e.uid then i else rang
	end
	local vide: Frame
	local choisir: ((number) -> ())? = nil -- montre dans la fiche le dragon de la énième case
	local function filtrer(t: string)
		local premier: number? = nil
		for i, x in liste.cases do
			x.Visible = Commun.contient(cles[i], t)
			premier = premier or (if x.Visible then i else nil)
		end
		vide.Visible = premier == nil
		liste.change()
		-- la fiche ne doit jamais montrer un dragon que la recherche vient de cacher
		if choisir and premier and choix and not Commun.contient(cleRecherche(choix), t) then
			choisir(premier)
		end
	end
	local lm = if tel then 13 else 12 -- bouton « Équiper les meilleurs »
	local ho = Kit.auDoigt(2.8)
	Commun.recherche(ctx, c, "Nom, rareté, mutation…", en(0, 0, lg - 20 - lm - 0.5, ho), filtrer)
	Kit.bouton(
		c,
		"Équiper les meilleurs", -- « Meilleurs », au téléphone, passait pour un filtre
		{
			cle = "EquiperMeilleurs",
			c = "vert",
			i = if tel then nil else "ok",
			t = if tel then 1 else 0.95,
		},
		en(lg - 20 - lm, 0, lm, ho),
		function()
			Dragons.meilleurs(ctx)
		end
	)
	Commun.suivant(c, "FiltreRarete", "filtre", if r then r.name else "Rareté", en(lg - 19.5, 0, 9.5, ho), function()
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
	Commun.suivant(c, "Tri", "tri", TRIS[etat.tri][2], en(lg - 9.5, 0, 9.5, ho), function()
		etat.tri = etat.tri % #TRIS + 1
		ctx.refaire()
	end)
	ctx.action("X", function()
		etat.rarete = 0
		local v = { tous = "prod", prod = "mut", mut = "mont", mont = "fav", fav = "tous" } :: { [string]: string }
		etat.vue = v[etat.vue]
		ctx.refaire()
	end)
	-- chaque filtre dit combien il en montre (avant : une seconde rangée de compteurs ; les espèces sont dans l'Index)
	local _, _, poses = Donnees.production(s)
	local mutes, montables, favoris = 0, 0, 0
	for _, e in tous do
		mutes += if e.d.mutation ~= "Normal" then 1 else 0
		montables += if e.sp.saddleCompatible then 1 else 0
		favoris += if e.d.locked then 1 else 0
	end
	-- au doigt, les filtres sont plus hauts : deux rangées de même écart, sans se toucher
	local ey, hp = if tel then 0.5 else 0.6, if Kit.doigt() then math.max(Kit.corps(1) * 2.5, 30) / Kit.rem else 2
	Commun.puces(ctx, c, "vue", {
		{ "tous", "Tous " .. #tous },
		{ "prod", string.format("Posés %d/%d", poses, s.productionSlots) },
		{ "mut", "Mutations " .. mutes },
		{ "mont", "Montables " .. montables },
		{ "fav", "Favoris " .. favoris },
	}, en(0, ho + ey, lg, hp))
	local yl = ho + hp + 2 * ey
	local puits = Kit.puits(c, en(0, yl, lg, ctx.h - yl))
	-- CQ intégration V2 : 6 colonnes sur PC (cartes un peu plus petites), 5 sur tablette et console, 4 sur téléphone
	local colonnes = if tel then 4 elseif Kit.format == "PC" then 6 else 5
	local grille, lc, canevas = Kit.grille(puits, { Name = "Liste" }, Kit.px(lg), colonnes, 0.76)
	vide = Commun.vide(
		puits,
		"egg",
		if etat.vue == "fav" and favoris == 0
			then "Aucun favori. Touche le cadenas d'un dragon pour le garder ici."
			else "Aucun dragon ne correspond à ces filtres."
	)
	liste = Commun.liste(
		ctx,
		grille,
		canevas,
		colonnes,
		#montres,
		`{etat.vue} {etat.rarete} {etat.tri}`,
		function(case, i): Cartes.Carte
			local e = montres[i]
			return Commun.carteDragon(case, lc, e, {
				choisi = choix ~= nil and choix.uid == e.uid,
				clic = function()
					if etat.choix == e.uid then
						Commun.grandeCarte(ctx, Commun.sujetDragon(e))
					elseif choisir then
						choisir(i)
					end
				end,
			})
		end,
		nil,
		rang
	)
	filtrer(etat.cherche or "")

	-- fiche : refaite seule quand on choisit un autre dragon (F333). Avant, toute la fenêtre l'était : 92 ms d'arrêt et la
	-- liste qui clignotait dès qu'on l'avait fait défiler.
	local fiche = ctx.partie(function()
		local f = Kit.boite(c, en(lg + 1.1, 0, lf, ctx.h), { coin = 1 })
		if choix then
			Dragons.fiche(ctx, f, lf, choix, tous)
		else
			Commun.vide(f, "dragon", "Ton premier dragon t'attend dans la zone sauvage.")
		end
		return f
	end)
	choisir = function(i: number)
		choix = montres[i]
		etat.choix = montres[i].uid
		for k, x in liste.cartes do
			x.choisir(k == i)
		end
		fiche()
	end
	fiche()
end

function Dragons.fiche(ctx: Fenetre.Ctx, f: Frame, lf: number, e: Donnees.Dragon, tous: { Donnees.Dragon })
	local etat, tel = ctx.etat, Kit.tel()
	local m = if tel then 0.6 else 0.9
	local li = lf - 2 * m
	-- audit F156 : le portrait laisse exactement la place des lignes de texte, des actions et du panneau des jauges
	-- (téléphone : une jauge et « Détails » ; ailleurs quatre jauges). Sur console, « Puissance » sortait du panneau.
	local panneau = if tel then 2.45 + 0.35 + 3.1 + 1.2 else 4 * 2.45 + 3 * 0.35 + 1.2
	local ht = math.min(15, ctx.h - (2 * m + 0.5 + 5.1 + 7.4) - panneau)
	Commun.fiche(ctx, f, {}, lf, ht + m, Commun.sujetDragon(e), {
		{ "Fermer", "neutre" },
		{
			"Libérer",
			"rouge",
			"wild", -- audit F309 : il repart dans la nature (croix de fermeture avant)
			function()
				Dragons.liberer(ctx, e)
			end,
		} :: { any },
	})
	local y = m + ht + 0.5
	Kit.titre(f, e.sp.name, 1.55, { Position = dim(0, m, 0, y), Size = dim(0, li - 5.4, 0, 2) }, { ajuste = true })
	Kit.titre(
		f,
		"Niv. " .. (e.d.level or 1),
		1.25,
		{ AnchorPoint = Vector2.new(1, 0), Position = dim(1, -m, 0, y + 0.25) },
		{ couleur = Kit.OR }
	)
	-- CQ V2 : chaque information est nommée (la famille « Astral » se confondait avec la mutation Astral)
	-- CQ V3 : deux lignes plus grandes au lieu d'une ligne réduite (lisibilité)
	Kit.texte(
		f,
		string.format(
			"%s · Taille : %s",
			if (e.d.mutation or "Normal") == "Normal"
				then "Sans mutation"
				else "Mutation " .. Donnees.mutation(e.d.mutation),
			Donnees.taille(e.d.size)
		),
		{ t = 1.05, ajuste = true },
		{ Position = dim(0, m, 0, y + 2.1), Size = dim(0, li, 0, 1.4) }
	)
	Kit.texte(
		f,
		string.format("Élément %s · Famille %s", Donnees.nom(e.sp.element), Donnees.nom(e.sp.archetype)),
		{ t = 1.05, couleur = Kit.SOURD, ajuste = true },
		{ Position = dim(0, m, 0, y + 3.5), Size = dim(0, li, 0, 1.4) }
	)
	y += 5.1
	local hp = ctx.h - y - m - (if tel then 7.4 else 7.8)
	local p = Kit.puits(f, en(m, y, li, hp))
	Kit.marge(p, 0.8, 0.6)
	Kit.pile(p, if tel then 0.35 else math.clamp((hp - 1.2 - 4 * 2.45) / 3, 0.35, 1.4)) -- quatre lignes réparties
	local mieux = { parMin = 1, orbe = 1, vite = 0.1, puissance = 1 }
	for _, x in tous do -- jauges : comparées à ton meilleur dragon
		mieux.parMin = math.max(mieux.parMin, x.v.parMin)
		mieux.orbe = math.max(mieux.orbe, x.v.orbe)
		mieux.vite = math.max(mieux.vite, 1 / x.v.trajet)
		mieux.puissance = math.max(mieux.puissance, x.v.puissance)
	end
	local hex = Color3.fromHex
	Kit.stat(p, 1, "coin", "Production", Donnees.fmt(e.v.parMin) .. "/min", e.v.parMin / mieux.parMin, hex("ffb300"))
	if not tel then -- téléphone : une jauge + « Détails » (place mesurée pour deux lignes)
		Kit.stat(p, 2, "orb", "Valeur d'un orbe", Donnees.fmt(e.v.orbe), e.v.orbe / mieux.orbe, hex("29b6f6"))
	end
	if tel then
		Kit.bouton(p, "Détails", { cle = "Details", c = "neutre", i = "stats", t = 1.05 }, {
			LayoutOrder = 3,
			Size = dim(1, 0, 0, 3.1),
		}, function()
			details(ctx, e, mieux)
		end)
	else
		Kit.stat(
			p,
			3,
			"speed",
			"Vitesse", -- le même mot que le bouton qui l'améliore (audit F381)
			Donnees.dec(e.v.trajet, 1) .. " s par orbe",
			1 / e.v.trajet / mieux.vite,
			hex("f2c200")
		)
		Kit.stat(p, 4, "strength", "Puissance", tostring(e.v.puissance), e.v.puissance / mieux.puissance, hex("f2404f"))
	end
	-- actions
	local y1, y2 = ctx.h - m - (if tel then 6.9 else 7.2), ctx.h - m - 3.3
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
	local lc = Kit.auDoigt(3.5) -- cadenas et fusion : jamais plus étroits qu'un doigt
	Kit.bouton(f, if e.d.slot then "Retirer" elseif ROLES[role] then "Poser (" .. ROLES[role] .. ")" else "Poser", {
		cle = "Poser",
		c = if e.d.slot then "neutre" else "vert",
		i = if e.d.slot then nil else "home",
		t = if ROLES[role] then 0.95 else 1.15,
	}, { Position = dim(0, m, 0, y2), Size = dim(0, li - 2 * lc - 1, 0, 3.3) }, function()
		if e.d.slot then
			ctx.envoyer("AssignDragon", e.uid, 0)
			return
		end
		local place = Donnees.placeLibre(ctx.s)
		if place then
			ctx.envoyer("AssignDragon", e.uid, place)
		else
			ctx.notifier(
				"Error",
				if ctx.s.perchoir
					then "L'habitat vide attend le dragon que tu montes"
					else "Tous tes habitats sont pris : retire un dragon ou achète un habitat"
			)
		end
	end)
	Kit.bouton(
		f,
		"",
		{ cle = "Cadenas", c = if e.d.locked then "jaune" else "neutre", i = "cad", t = 1.3 }, -- or : protégé
		{
			Position = dim(0, m + li - 2 * lc - 0.4, 0, y2),
			Size = dim(0, lc, 0, 3.3),
		},
		function()
			ctx.envoyer("ToggleDragonLock", e.uid)
		end
	)
	Kit.bouton(
		f,
		"",
		{ cle = "VersFusion", c = "neutre", i = "fusion", t = 1.3 },
		{ Position = dim(0, m + li - lc, 0, y2), Size = dim(0, lc, 0, 3.3) },
		function()
			etat.fusionA = e.uid
			ctx.ouvrir("Fusion")
		end
	)
	ctx.action("Y", function()
		ctx.envoyer("ToggleDragonLock", e.uid)
	end, if e.d.locked then "Retirer le cadenas" else "Protéger")
end

return Dragons
