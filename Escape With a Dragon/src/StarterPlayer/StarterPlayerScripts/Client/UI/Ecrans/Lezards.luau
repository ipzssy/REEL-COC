--!strict
-- Écran 4 : équipe de lézards (au travail, explorateurs, au repos). Le joueur peut mettre un lézard au repos, le
-- rappeler, ou l'envoyer explorer avec lui (phase 9 : jamais récolteur et explorateur en même temps).
local UI = script.Parent.Parent
local Shared = game.ReplicatedStorage.Shared
local Catalog = require(Shared.Catalog)
local SpeedBonus = require(Shared.Logic.SpeedBonus)
local GameConfig = require(Shared.Config.GameConfig)
local Commun = require(UI.Commun)
local Cartes = require(UI.Cartes)
local Donnees = require(UI.Donnees)
local Fenetre = require(UI.Fenetre)
local Kit = require(UI.Kit)
local px, dim, en = Kit.px, Kit.dim, Kit.en
local hex = Color3.fromHex

local Ecran = { titre = "Lézards", icone = "lizard", couleur = "lezards", groupe = "lezards" }

function Ecran.signature(s: { [string]: any }, etat: { [string]: any }): string
	local l = {}
	for uid, e in s.lizards do
		table.insert(l, uid .. e.species .. (if e.rest then "R" else "") .. (e.role or "") .. (e.level or 0))
	end
	table.sort(l)
	return table.concat({
		etat.lezard or "",
		Donnees.placesLezards(s),
		Donnees.placesExplorateurs(s),
		string.format("%.3f", Donnees.bonusRecolte(s)),
		table.concat(l, ","),
	}, "|")
end

function Ecran.construire(ctx: Fenetre.Ctx)
	local s, etat = ctx.s, ctx.etat
	local tel = Kit.tel()
	local actifs, repos, explos = Donnees.lezards(s)
	local places = Donnees.placesLezards(s)
	local placesExplo = Donnees.placesExplorateurs(s)
	local EX = GameConfig.Explorers :: any
	local lf = 23
	local lg = ctx.l - lf - 1.1
	local choix, auTravail, explore = actifs[1] or explos[1] or repos[1], #actifs > 0, #actifs == 0 and #explos > 0
	for i, l in { actifs, repos, explos } do
		for _, e in l do
			if e.uid == etat.lezard then
				choix, auTravail, explore = e, i == 1, i == 3
			end
		end
	end
	local rapport = if tel then 1.15 else 0.98
	local function carte(g: Instance, l: number, e: any, ordre: number, travaille: boolean, ex: boolean?): Cartes.Carte
		return Cartes.carte(g, l, e.sp, {
			lezard = true,
			hauteur = math.floor(l / rapport),
			sansRarete = tel,
			choisi = choix ~= nil and choix.uid == e.uid,
			production = travaille,
			picto = if ex then "speedPlayer" else "speedLizard",
			valeur = if ex
				then "+" .. Donnees.pct(Donnees.bonusExplorateur(e)) .. " · niv. " .. e.niveau
				else Donnees.net(e.sp.moveSpeed * Donnees.bonusRecolte(s)) .. " · ×" .. e.sp.capacity,
			cle = "Lezard_" .. e.uid,
			clic = function()
				etat.lezard = e.uid
				ctx.refaire()
			end,
		}, { LayoutOrder = ordre })
	end

	-- audit F142 / F153 : « Au travail » et « Explorateurs » prenaient toute la hauteur. Sur téléphone il restait 3 pixels
	-- pour « Au repos » : un lézard mis au repos ne pouvait plus être rappelé. Si une rangée entière ne tient pas, la
	-- colonne défile d'un bloc (une seule zone à faire glisser), sinon rien ne change.
	-- ligne de titre (boutons ronds plus hauts au doigt)
	local titre = if tel then Kit.auDoigt(3.1) elseif Kit.doigt() then 2.5 else 2.3
	local entete = titre + (if tel then 0.2 else 0.8) -- plus la place des ornements qui dépassent des cartes
	local cellule = ((lg - 1 - 4 * 0.85) / 5) / rapport
	local hl = cellule + 1 -- une rangée de cartes
	local rangs = math.max(1, math.ceil(places / 5))
	local ha = hl * rangs + (if rangs > 1 then 0.2 else 0)
	local ho = Kit.auDoigt(2.6) -- champ de recherche
	local yRepos = 2 * entete + ha + 0.7 + hl + 1 + ho + 0.5
	local rangsRepos = math.max(1, math.ceil(#repos / 5))
	local hRepos = rangsRepos * cellule + (rangsRepos - 1) + 2.5
	local deborde = ctx.h - yRepos < cellule + 2
	local c: GuiObject = ctx.corps
	if deborde then
		c = Kit.defile(ctx.corps, {
			Name = "ColonneLezards",
			Size = dim(0, lg + 0.8, 0, ctx.h),
			CanvasSize = dim(0, 0, 0, yRepos + hRepos + 0.3),
		})
	else
		hRepos = ctx.h - yRepos
	end
	local function fixe(g: ScrollingFrame) -- colonne qui défile : ses grilles ne défilent pas en plus
		g.ScrollingEnabled = not deborde
	end

	Kit.section(c, "Au travail", { Position = dim(0, 0.2, 0, titre / 2 - 1.05) })
	Kit.puce(
		c,
		string.format("%d %s sur %d", #actifs, if #actifs > 1 then "places" else "place", places),
		nil,
		{ t = 0.95 },
		{ AnchorPoint = Vector2.new(0, 0.5), Position = dim(0, 8.5, 0, titre / 2 - 0.15) }
	)
	if places < GameConfig.Lizards.MaxActiveSlots then
		Kit.puce(c, "Plus de places", "plus", {
			cle = "PlusDePlaces",
			t = 0.95,
			clic = function()
				ctx.ouvrir("Ameliorations")
			end,
		}, { AnchorPoint = Vector2.new(1, 0), Position = dim(0, lg, 0, 0.12) }) -- 0,12 : le liseré, sinon coupé
	end
	local ga, la = Kit.grille(Kit.zone(c, en(0, entete, lg, ha + 0.3)), { Name = "AuTravail" }, px(lg), 5, rapport, 0.5)
	fixe(ga)
	ga.ClipsDescendants = false -- audit F223 : toutes ses rangées sont visibles, et la découpe rognait les ornements
	for i, e in actifs do
		carte(ga, la, e, i, true)
	end
	for i = #actifs + 1, places do
		Commun.libre(ga, { LayoutOrder = i }, "lizard", "Place libre")
	end

	local y = entete + ha + 0.7
	-- Phase 9 : explorateurs (courent avec le joueur dans les biomes, bonus de vitesse plafonné)
	Kit.section(c, "Explorateurs", { Position = dim(0, 0.2, 0, y + titre / 2 - 0.75) })
	local total = 0
	for _, e in explos do
		total += Donnees.bonusExplorateur(e)
	end
	Kit.puce(
		c,
		string.format("%d sur %d · vitesse +%s", #explos, placesExplo, Donnees.pct(math.min(EX.Cap, total))),
		nil,
		{ t = 0.95 },
		{ AnchorPoint = Vector2.new(0, 0.5), Position = dim(0, 9.8, 0, y + titre / 2 - 0.15) }
	)
	local prixPlace = SpeedBonus.explorerSlotPrice(s.explorerSlots or 0, EX)
	if prixPlace then
		local achat = Kit.puce(c, "Emplacement · " .. Donnees.fmt(prixPlace), "plus", {
			cle = "PlaceExplorateur",
			t = 0.95,
			clic = function()
				if ctx.s.money >= prixPlace then
					ctx.envoyer("BuyExplorerSlot")
				else
					Commun.tropCher(ctx, prixPlace, "pour cet emplacement.")
				end
			end,
		}, { AnchorPoint = Vector2.new(1, 0), Position = dim(0, lg, 0, y + 0.12) })
		local function couleur(etatJoueur: { [string]: any }) -- vert comme tout achat à ta portée
			achat.BackgroundColor3 = if etatJoueur.money >= prixPlace then Kit.BOUTONS.vert[1] else Kit.PANNEAU
		end
		couleur(s)
		ctx.vif(couleur)
	end
	y += entete
	local ge, le = Kit.grille(Kit.zone(c, en(0, y, lg, hl + 0.3)), { Name = "Explorateurs" }, px(lg), 5, rapport, 0.5)
	fixe(ge)
	ge.ClipsDescendants = false
	for i, e in explos do
		carte(ge, le, e, i, false, true)
	end
	for i = #explos + 1, placesExplo do
		Commun.libre(ge, { LayoutOrder = i }, "lizard", "Place libre", "Explorateur")
	end
	y += hl + 1
	Kit.section(c, "Au repos", { Position = dim(0, 0.2, 0, y + 0.4) })
	local cartes: Commun.Liste
	local function filtrer(t: string)
		for i, x in cartes.cases do
			x.Visible = Commun.contient(repos[i].sp.name, t)
		end
		cartes.change()
	end
	Commun.recherche(ctx, c, "Chercher un lézard", en(lg - 19, y, 19, ho), filtrer)
	y += ho + 0.5
	local puits = Kit.puits(c, en(0, y, lg, hRepos))
	if #repos == 0 then
		Commun.vide(
			puits,
			"lizard",
			if choix
				then "Tous tes lézards travaillent. Lance un Roll pour en trouver d'autres !"
				else "Tes lézards au repos attendront ici."
		)
	end
	local g, l, canevas = Kit.grille(puits, { Name = "AuRepos" }, px(lg), 5, rapport)
	fixe(g)
	cartes = Commun.liste(ctx, g, canevas, 5, #repos, "", function(case, i)
		return carte(case, l, repos[i], i, false)
	end, if deborde then c :: any else nil, if choix then table.find(repos, choix) else nil)
	filtrer(etat.cherche or "")

	-- fiche
	local f = Kit.boite(ctx.corps, en(lg + 1.1, 0, lf, ctx.h), { coin = 1 })
	if not choix then
		Commun.vide(f, "roll", "Aucun lézard pour l'instant. Le Roll est gratuit !")
		return
	end
	local m = if tel then 0.7 else 0.9
	local li = lf - 2 * m
	local ht = if tel then 8.2 else 16
	local sp = choix.sp
	local vitesse = sp.moveSpeed * Donnees.bonusRecolte(s)
	local vmax, cmax = 1, 1
	for _, x in Catalog.LizardList do
		vmax, cmax = math.max(vmax, x.moveSpeed), math.max(cmax, x.capacity)
	end
	Commun.fiche(ctx, f, {}, lf, ht + m, {
		sp = sp,
		lezard = true,
		uid = choix.uid,
		stats = {
			{ "speedLizard", "Vitesse", Donnees.net(vitesse) },
			{ "orb", "Orbes portés", "× " .. sp.capacity },
		},
	}, { { "Fermer", "neutre" } })
	local y1 = m + ht + 0.6
	Kit.titre(f, sp.name, 1.55, { Position = dim(0, m, 0, y1), Size = dim(0, li, 0, 2) }, { ajuste = true })
	local desc = Kit.texte(
		f,
		sp.description,
		{ t = 0.95, couleur = Kit.SOURD, multi = true },
		{ Position = dim(0, m, 0, y1 + 2.1), Size = dim(0, li, 0, 0) }
	)
	desc.Name = "Description"
	local p = Kit.puits(f, en(m, math.min(y1 + 4.6, ctx.h - m - 3.9 - 6.9), li, 6.6))
	Kit.marge(p, 0.8, 0.6)
	Kit.pile(p, 0.4)
	Kit.stat(p, 1, "speedLizard", "Vitesse", Donnees.net(vitesse), sp.moveSpeed / vmax, hex("f2c200"))
	Kit.stat(p, 2, "orb", "Orbes portés", "× " .. sp.capacity, sp.capacity / cmax, hex("29b6f6"))
	local demi = (li - 0.5) / 2
	if explore then
		local prix = SpeedBonus.explorerUpgradePrice(Catalog.rarityRank(sp.rarity), choix.niveau, EX)
		local pr = en(m, ctx.h - m - 3.7, demi, 3.7)
		if prix then -- audit F377 : ce bouton restait vert sans l'argent ; comme partout, gris et « Il te manque… »
			Commun.achat(
				ctx,
				f,
				{ texte = "Niv. " .. (choix.niveau + 1), cle = "AmeliorerExplorateur", t = 1.05 },
				pr,
				prix,
				"pour cette amélioration.",
				function()
					ctx.envoyer("UpgradeExplorer", choix.uid)
				end
			)
		else
			Kit.bouton(f, "Niveau max", { cle = "AmeliorerExplorateur", c = "gris", t = 1.05 }, pr, function()
				ctx.notifier("Info", "Niveau maximal atteint")
			end)
		end
		Kit.bouton(
			f,
			"Retour à la récolte",
			{ cle = "Recolte", c = "neutre", t = 1.05 },
			en(m + demi + 0.5, ctx.h - m - 3.7, demi, 3.7),
			function()
				ctx.envoyer("SetLizardRole", choix.uid, "harvester")
			end
		)
		return
	end
	Kit.bouton(
		f,
		if auTravail then "Mettre au repos" else "Mettre au travail",
		{
			cle = "Travail",
			c = if auTravail then "neutre" else "vert",
			t = 1.05,
		},
		en(m, ctx.h - m - 3.7, demi, 3.7),
		function()
			ctx.envoyer("RestLizard", choix.uid, auTravail)
		end
	)
	Kit.bouton(
		f,
		if Kit.tel() then "Explorer" else "Explorer avec moi",
		{ cle = "Explorer", c = if #explos < placesExplo then "vert" else "gris", t = 1.05 },
		en(m + demi + 0.5, ctx.h - m - 3.7, demi, 3.7),
		function()
			ctx.envoyer("SetLizardRole", choix.uid, "explorer")
		end
	)
	ctx.action("Y", function()
		ctx.envoyer("RestLizard", choix.uid, auTravail)
	end, if auTravail then "Mettre au repos" else "Mettre au travail")
end

return Ecran
