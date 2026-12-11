--!strict
-- Écran 4 : équipe de lézards (au travail, au repos). Le joueur peut mettre un lézard au repos ou le rappeler.
local UI = script.Parent.Parent
local Shared = game.ReplicatedStorage.Shared
local Catalog = require(Shared.Catalog)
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
		table.insert(l, uid .. e.species .. (if e.rest then "R" else ""))
	end
	table.sort(l)
	return table.concat({
		etat.lezard or "",
		Donnees.placesLezards(s),
		string.format("%.3f", Donnees.bonusRecolte(s)),
		table.concat(l, ","),
	}, "|")
end

function Ecran.construire(ctx: Fenetre.Ctx)
	local s, etat, c = ctx.s, ctx.etat, ctx.corps
	local tel = Kit.tel()
	local actifs, repos = Donnees.lezards(s)
	local places = Donnees.placesLezards(s)
	local lf = 23
	local lg = ctx.l - lf - 1.1
	local choix, auTravail = actifs[1] or repos[1], #actifs > 0
	for i, l in { actifs, repos } do
		for _, e in l do
			if e.uid == etat.lezard then
				choix, auTravail = e, i == 1
			end
		end
	end
	local rapport = if tel then 1.15 else 0.98
	local function carte(g: Instance, l: number, e: any, ordre: number, travaille: boolean): Cartes.Carte
		return Cartes.carte(g, l, e.sp, {
			lezard = true,
			hauteur = math.floor(l / rapport),
			sansRarete = tel,
			choisi = choix ~= nil and choix.uid == e.uid,
			production = travaille,
			picto = "speed",
			valeur = Donnees.net(e.sp.moveSpeed * Donnees.bonusRecolte(s)) .. " · ×" .. e.sp.capacity,
			cle = "Lezard_" .. e.uid,
			clic = function()
				etat.lezard = e.uid
				ctx.refaire()
			end,
		}, { LayoutOrder = ordre })
	end

	Kit.titre(c, "Au travail", 1.35, { Position = dim(0, 0.2, 0, 0.1) })
	Kit.puce(
		c,
		string.format("%d %s sur %d", #actifs, if #actifs > 1 then "places" else "place", places),
		nil,
		{ t = 0.95 },
		{ Position = dim(0, 8.5, 0, 0) }
	)
	if places < GameConfig.Lizards.MaxActiveSlots then
		Kit.puce(c, "Plus de places", "plus", {
			cle = "PlusDePlaces",
			t = 0.95,
			clic = function()
				ctx.ouvrir("Ameliorations")
			end,
		}, { AnchorPoint = Vector2.new(1, 0), Position = dim(0, lg, 0, 0) })
	end
	local hl = ((lg - 1 - 4 * 0.85) / 5) / rapport + 1 -- une rangée de cartes
	local rangs = if places > 5 and not tel then 2 else 1
	local ha = hl * rangs + (if rangs > 1 then 0.2 else 0)
	local ga, la = Kit.grille(Kit.zone(c, en(0, 2.3, lg, ha + 0.3)), { Name = "AuTravail" }, px(lg), 5, rapport, 0.5)
	for i, e in actifs do
		carte(ga, la, e, i, true)
	end
	for i = #actifs + 1, places do
		Commun.libre(ga, { LayoutOrder = i }, "Place libre")
	end

	local y = 2.3 + ha + 0.7
	Kit.titre(c, "Au repos", 1.35, { Position = dim(0, 0.2, 0, y + 0.4) })
	local cartes: { any } = {} -- { carte, nom }
	Commun.recherche(ctx, c, "Chercher un lézard", en(lg - 19, y, 19, 2.6), function(t)
		for _, x in cartes do
			x[1].o.Visible = Commun.contient(x[2], t)
		end
	end)
	y += 3.1
	local puits = Kit.puits(c, en(0, y, lg, ctx.h - y))
	if #repos == 0 then
		Commun.vide(puits, "lizard", "Tous tes lézards travaillent. Lance un Roll pour en trouver d'autres !")
	end
	local g, l = Kit.grille(puits, { Name = "AuRepos" }, px(lg), 5, rapport)
	for i, e in repos do
		table.insert(cartes, { carte(g, l, e, i, false), e.sp.name } :: { any })
	end
	for _, x in cartes do
		x[1].o.Visible = Commun.contient(x[2], etat.cherche or "")
	end

	-- fiche
	local f = Kit.boite(c, en(lg + 1.1, 0, lf, ctx.h), { coin = 1.3, trait = 0.17, couleur = Kit.TRAIT })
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
	Commun.fiche(ctx, f, { Position = dim(0, m, 0, m) }, li, ht, {
		sp = sp,
		lezard = true,
		uid = choix.uid,
		stats = {
			{ "speed", "Vitesse", Donnees.net(vitesse) },
			{ "orb", "Orbes portées", "× " .. sp.capacity },
		},
	}, { { "Fermer", "blanc" } })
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
	Kit.stat(p, 1, "speed", "Vitesse", Donnees.net(vitesse), sp.moveSpeed / vmax, hex("f2c200"))
	Kit.stat(p, 2, "orb", "Orbes portées", "× " .. sp.capacity, sp.capacity / cmax, hex("29b6f6"))
	Kit.bouton(
		f,
		if auTravail then "Mettre au repos" else "Mettre au travail",
		{
			cle = "Travail",
			c = if auTravail then "blanc" else "vert",
			t = 1.2,
		},
		en(m, ctx.h - m - 3.7, li, 3.7),
		function()
			ctx.envoyer("RestLizard", choix.uid, auTravail)
		end
	)
	ctx.action("Y", function()
		ctx.envoyer("RestLizard", choix.uid, auTravail)
	end)
end

return Ecran
