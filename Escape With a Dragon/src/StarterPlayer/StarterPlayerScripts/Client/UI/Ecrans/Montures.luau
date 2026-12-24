--!strict
-- Écran 8 : choisir sa monture, voir sa selle et son gain de vitesse réel, monter ou descendre.
local UI = script.Parent.Parent
local Shared = game.ReplicatedStorage.Shared
local GameConfig = require(Shared.Config.GameConfig)
local DragonRoles = require(Shared.Logic.DragonRoles)
local Sensations = require(Shared.Config.Sensations)
local Vol = require(Shared.Config.Vol)
local VolMonture = require(Shared.Logic.VolMonture)
local Commun = require(UI.Commun)
local Cartes = require(UI.Cartes)
local Donnees = require(UI.Donnees)
local Fenetre = require(UI.Fenetre)
local Kit = require(UI.Kit)
local dim, en = Kit.dim, Kit.en

local Ecran = { titre = "Montures", icone = "mount", couleur = "montures", groupe = "dragons" }

function Ecran.signature(s: { [string]: any }, etat: { [string]: any }): string
	local l = {
		string.format(
			"%s|%s|%s|%.2f",
			etat.monture or "",
			s.saddle or "",
			tostring(s.mounted),
			Donnees.vitesseAPied(s)
		),
	}
	for uid, d in s.dragons do
		table.insert(l, uid .. d.mutation .. (d.role or "") .. (if d.slot then "P" else ""))
	end
	table.sort(l)
	return table.concat(l, ";")
end

function Ecran.construire(ctx: Fenetre.Ctx)
	local s, etat, c = ctx.s, ctx.etat, ctx.corps
	local tel = Kit.tel()
	local uidM = Donnees.monture(s)
	local selle = Donnees.selleAchetee(s)
	local liste = {}
	for _, e in Donnees.dragons(s) do
		if e.sp.saddleCompatible then
			table.insert(liste, e)
		end
	end
	table.sort(liste, function(a, b)
		if (a.uid == uidM) ~= (b.uid == uidM) then
			return a.uid == uidM
		end
		return if a.rang ~= b.rang then a.rang > b.rang else a.uid < b.uid
	end)
	if #liste == 0 then
		Commun.vide(
			c,
			"mount",
			"Aucun de tes dragons ne peut te porter. Vole des œufs plus loin dans la zone sauvage : la plupart des dragons Rares ou mieux se montent."
		)
		return
	end
	local choix = liste[1]
	for _, e in liste do
		if e.uid == etat.monture then
			choix = e
		end
	end
	-- audit F11 : selle réellement utilisée sur un dragon donné ; le dragon de départ porte son harnais gratuit quand
	-- aucune selle ne lui va (avant : « Aucune selle », « Il t'en faut une »). Audit F215 : tant qu'on montait le dragon
	-- de départ, ce harnais était annoncé pour tous les autres, puis une selle était réclamée après le choix
	local harnais = Sensations.Monture.Depart
	local function selleDe(e: any): any
		if selle and DragonRoles.fits(selle, e.sp.archetype) then
			return selle
		end
		return if Donnees.harnaisVa(e.d) then harnais.Selle else selle
	end
	local lg = if tel then 24 else 22
	local cartes: Commun.Liste
	local function filtrer(t: string)
		for i, x in cartes.cases do
			x.Visible = Commun.contient(liste[i].sp.name, t)
		end
		cartes.change()
	end
	local ho = Kit.auDoigt(2.8)
	Commun.recherche(ctx, c, "Chercher une monture", en(0, 0, lg, ho), filtrer)
	local puits = Kit.puits(c, en(0, ho + 0.6, lg, ctx.h - ho - 0.6))
	local g, lc, canevas = Kit.grille(puits, { Name = "Liste" }, Kit.px(lg), 2, 0.76)
	cartes = Commun.liste(ctx, g, canevas, 2, #liste, "", function(case, i)
		local e = liste[i]
		local sienne = selleDe(e)
		local va = sienne and DragonRoles.fits(sienne, e.sp.archetype)
		return Commun.carteDragon(case, lc, e, {
			sansNiveau = true,
			choisi = e == choix,
			valeur = if e.uid == uidM
				-- « Harnais d'apprenti » descendait à 8 pixels sur une carte de téléphone
				then (if not va then "Sans selle" elseif sienne == harnais.Selle then "Harnais" else sienne.name)
				elseif va then "Selle compatible"
				elseif selle then "Autre selle"
				else "Sans selle",
			clic = function()
				etat.monture = e.uid
				ctx.refaire()
			end,
		})
	end, nil, table.find(liste, choix))
	filtrer(etat.cherche or "") -- le texte cherché reste dans son champ quand l'écran se refait

	local x0, ld = lg + 1.1, ctx.l - lg - 1.1
	local hi = if tel then 5.8 else 7.2
	local ht = ctx.h - hi - 4.4 - 1.6
	local v = Kit.boite(c, en(x0, 0, ld, ht), { coin = 1 })
	-- CQ V3 (image de secours) : l'illustration attend l'aperçu 3D, comme sur la fiche de l'Antre ; avant, le cadre restait
	-- vide pendant le téléchargement du modèle (ou si son maillage arrivait après le premier dessin)
	local sujet = Commun.sujetDragon(choix)
	Cartes.vue(v, Kit.px(ld), Kit.px(ht), {
		rarete = choix.sp.rarity,
		mutation = sujet.mutation,
		cle = "D_" .. choix.sp.id,
		depart = choix.d.depart,
		place = "monture",
		sansModele = true,
		coin = 1,
		entier = true,
	})
	Commun.apercu3D(v, "Monture", sujet)
	local e = Kit.zone(v, { Position = dim(0, 1, 0, 1), Size = dim(1, -2, 0, 2.1), ZIndex = 4 })
	Kit.ligne(e, 0.5)
	Cartes.element(e, choix.sp.element, 2.1, { LayoutOrder = 1 })
	Cartes.rarete(e, choix.sp.rarity, 1, { LayoutOrder = 2 })
	Cartes.mutation(e, choix.d.mutation, 1, { LayoutOrder = 3 })
	Kit.titre(
		v,
		choix.sp.name,
		if tel then 2 else 2.7,
		{ Position = dim(0, 1.2, 1, if tel then -4.4 else -5.2), ZIndex = 4 },
		{ contour = 0.16 }
	)
	Kit.titre(
		v,
		"Famille " .. Donnees.nom(choix.sp.archetype) .. " · " .. Donnees.nom(choix.sp.element),
		1.1,
		{ Position = dim(0, 1.2, 1, -2), ZIndex = 4 },
		{ contour = 0.12 }
	)

	-- selle
	local equipee = selleDe(choix)
	local va = equipee ~= nil and DragonRoles.fits(equipee, choix.sp.archetype)
	local l1 = (ld - 0.9) * (if tel then 0.52 else 0.565) -- au téléphone, « 18, comme à pied » descendait à 8 pixels
	local lb = if tel then 6.6 else 8 -- bouton de la selle
	local f1 = Kit.bande(c, en(x0, ht + 0.8, l1, hi))
	local ti = if tel then 4 else hi - 1.4
	if equipee then
		Kit.image(
			f1,
			Donnees.imageSelle(equipee),
			{ Position = dim(0, 0.6, 0, (hi - ti) / 2), Size = dim(0, ti, 0, ti) }
		)
	else
		Kit.icone(f1, "mount", ti * 0.8, { Position = dim(0, 0.9, 0, 1) })
	end
	Kit.titre(
		f1,
		if equipee then equipee.name else "Aucune selle",
		1.3,
		{ Position = dim(0, ti + 1.2, 0, if tel then 0.5 else 1), Size = dim(1, -(ti + 2.4 + lb), 0, 1.7) },
		{ ajuste = true }
	)
	Kit.puce(
		f1,
		if not equipee
			then "Il t'en faut une"
			elseif not va then "Incompatible"
			elseif equipee.speed > 0 then "Vitesse +" .. Donnees.pct(equipee.speed)
			else "Gratuit",
		if va and equipee.speed > 0 then "speedPlayer" else nil,
		{ t = 0.95 },
		{ Position = dim(0, ti + 1.2, 0, if tel then 2.6 else 3.4) }
	)
	Kit.bouton(f1, if equipee then "Changer" else "Choisir", { cle = "ChangerSelle", c = "bleu", t = 1.1 }, {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = dim(1, -0.7, 0.5, 0),
		Size = dim(0, lb, 0, 3.3),
	}, function()
		ctx.ouvrir("Selles")
	end)
	-- gain de vitesse réel
	local f2 = Kit.bande(c, en(x0 + l1 + 0.9, ht + 0.8, ld - l1 - 0.9, hi))
	local mo = GameConfig.Mounts
	local bonus = if va then equipee.speed else 0
	Kit.marge(f2, 0.9, if tel then 0.3 else 0.5)
	Kit.pile(f2, if tel then 0.1 else 0.3, Enum.VerticalAlignment.Center)
	local auSol = 0
	local function gain(o: number, picto: string, nom: string, oeuf: boolean)
		local pied = Donnees.vitesseAPied(s, oeuf)
		local monte = DragonRoles.rideSpeed(pied, bonus, oeuf, mo.CarryFactor, mo.MaxSpeed)
		-- « 20 > 20 » se lisait comme une erreur : une seule valeur quand la monture n'apporte rien
		local avant, apres = Donnees.net(pied), Donnees.net(monte)
		Kit.stat(f2, o, picto, nom, if avant == apres then apres .. ", comme à pied" else avant .. " → " .. apres)
		if not oeuf then
			auSol = monte
		end
	end
	gain(1, "speedPlayer", "Vitesse", false)
	gain(3, "egg", "Avec un œuf", true)
	if va then
		-- audit F214 : rien ne disait que la monture est bien plus rapide en vol (même calcul qu'EggService.refreshFlight)
		local selleVol = Vol.Selles[equipee.id] or Vol.Selles[Vol.SelleParDefaut]
		local vol = VolMonture.vitesses(selleVol, auSol, nil, Vol.Oeuf, Vol.VitesseMax)
		Kit.stat(f2, 2, "speed", "En vol", Donnees.net(math.floor(vol.croisiere + 0.5)))
	end
	-- actions
	local y = ctx.h - 4.4
	local estM = choix.uid == uidM
	-- V253 suite : dragon de départ monté sans rôle (harnais d'apprenti) : « Ne plus monter » n'a pas de sens
	local balade = estM and Donnees.montureDepart(s)
	local principal, coul = "Choisir comme monture", "vert"
	local act = function()
		local function choisir()
			ctx.envoyer("SetDragonRole", choix.uid, "mount")
		end
		if not choix.d.slot or choix.d.depart then
			choisir()
			return
		end
		-- comme pour un compagnon : ce choix retire le dragon de son habitat, il faut le dire avant
		Commun.confirmer(
			ctx,
			"Choisir " .. choix.sp.name .. " ?",
			"montures",
			"Il quitte son habitat : comme monture, il produit la moitié de ses orbes."
				.. (if va then "" else " Il te faudra aussi une selle qui lui va."),
			"Choisir",
			"vert",
			choisir
		)
	end
	if s.mounted and estM then
		principal = "Descendre"
		act = function()
			ctx.envoyer("ToggleMount")
		end
	elseif estM and va then
		principal = "Monter"
		act = function()
			ctx.envoyer("ToggleMount")
			ctx.fermer()
		end
	elseif estM then
		principal, coul = if equipee then "Changer de selle" else "Choisir une selle", "bleu"
		act = function()
			ctx.ouvrir("Selles")
		end
	end
	Kit.bouton(
		c,
		principal,
		{ cle = "Monter", c = coul, i = "mount", gros = true, t = if tel then 1.3 else 1.5 },
		en(x0, y, ld * 0.6 - 0.4, 4.2),
		act
	)
	Kit.bouton(
		c,
		if estM and not balade then "Ne plus monter" else "Voir les selles",
		{ cle = "Desseller", c = "neutre", gros = true, t = 1.2 },
		en(x0 + ld * 0.6 + 0.4, y, ld * 0.4 - 0.4, 4.2),
		function()
			if estM and not balade then
				ctx.envoyer("SetDragonRole", choix.uid, "none")
			else
				ctx.ouvrir("Selles")
			end
		end
	)
	ctx.action("Y", act, principal)
end

return Ecran
