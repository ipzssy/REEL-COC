--!strict
-- Liste des œufs possédés. Le même contenu sert à « Sac > Œufs » et à « Incubateurs > Mes œufs ».
local UI = script.Parent.Parent
local Shared = game.ReplicatedStorage.Shared
local Catalog = require(Shared.Catalog)
local Incubation = require(Shared.Logic.Incubation)
local Commun = require(UI.Commun)
local Cartes = require(UI.Cartes)
local Donnees = require(UI.Donnees)
local Fenetre = require(UI.Fenetre)
local Kit = require(UI.Kit)
local px, dim, en = Kit.px, Kit.dim, Kit.en

local MesOeufs = {}

function MesOeufs.signature(s: { [string]: any }, etat: { [string]: any }): string
	local l = { etat.oeuf or "" }
	local t = Donnees.maintenant()
	for uid, e in s.eggs do
		table.insert(
			l,
			uid .. e.state .. (e.guaranteedMutation or "") .. (if (e.readyAt or math.huge) <= t then "P" else "")
		)
	end
	table.sort(l)
	return table.concat(l, ",")
end

function MesOeufs.construire(ctx: Fenetre.Ctx)
	local s, etat, c = ctx.s, ctx.etat, ctx.corps
	local tel = Kit.tel()
	local liste = Donnees.oeufs(s)
	if #liste == 0 then
		Commun.vide(c, "egg", "Aucun œuf pour l'instant. Vole-en un dans la zone sauvage !")
		return
	end
	local choix = liste[1]
	for _, o in liste do
		if o.uid == etat.oeuf then
			choix = o
		end
	end
	local lf = 23
	local lg = ctx.l - lf - 1.1
	local puits = Kit.puits(c, en(0, 0, lg, ctx.h))
	local colonnes = if tel then 4 else 5
	local g, l, canevas = Kit.grille(puits, { Name = "Liste" }, px(lg), colonnes, 0.76)
	Commun.liste(ctx, g, canevas, colonnes, #liste, "", function(case, i)
		local o = liste[i]
		return Cartes.oeuf(case, l, o.e, {
			cle = "Oeuf_" .. o.uid,
			choisi = o == choix,
			clic = function()
				etat.oeuf = o.uid
				ctx.refaire()
			end,
		})
	end, nil, table.find(liste, choix)).change()
	local e = choix.e
	local _, image = Donnees.oeuf(e.eggId)
	local f = Kit.boite(c, en(lg + 1.1, 0, lf, ctx.h), { coin = 1 })
	local m = if tel then 0.7 else 0.9
	local li = lf - 2 * m
	local hv = if tel then 8 else 15
	local v = Commun.toile(f, { Size = dim(1, 0, 0, m + hv) }, 1, e.rarityHint)
	Kit.lueur(v, 1, 0.6)
	Kit.image(v, image, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = dim(0, hv + m, 0, hv + m),
	})
	local z = Kit.zone(v, { Position = dim(0, 0.6, 0, 0.6), Size = dim(1, -1.2, 0, 1.7), ZIndex = 3 })
	Kit.ligne(z, 0.35)
	Cartes.rarete(z, e.rarityHint, 0.95, { LayoutOrder = 1 })
	Cartes.mutation(z, e.guaranteedMutation, 0.95, { LayoutOrder = 2 })
	local y = m + hv + 0.5
	Kit.titre(
		f,
		Donnees.nomOeuf(e.eggId),
		1.4,
		{ Position = dim(0, m, 0, y), Size = dim(0, li, 0, 2) },
		{ ajuste = true }
	)
	local temps = Catalog.Incubation[e.rarityHint]
	local taille = Catalog.Sizes[e.size]
	local p = Kit.puits(f, en(m, y + 2.4, li, 6))
	Kit.marge(p, 0.8, 0.5)
	Kit.pile(p, 0.3, Enum.VerticalAlignment.Center)
	Kit.stat(p, 1, "egg", "Taille", Donnees.taille(e.size))
	Kit.stat(p, 2, "strength", "Poids", Donnees.net(taille.weightKg) .. " kg")
	local ib = s.indexBonus
	local secondes = Incubation.duration(temps.small, temps.big, taille.incubationT)
		/ (1 + (if ib then ib.incubation else 0))
	local duree = Kit.stat(p, 3, "day", "Incubation", Donnees.duree(secondes))
	local pret = (e.readyAt or math.huge) <= Donnees.maintenant()
	if e.state == "incubating" then
		ctx.vif(function()
			duree.Text = if pret then "Prêt !" else Donnees.duree(e.readyAt - Donnees.maintenant())
		end)
	end
	local yb = ctx.h - m - 3.7
	if e.state == "incubating" then
		Kit.bouton(
			f,
			if pret then "Faire éclore !" else "En incubation",
			{
				cle = "Eclore",
				c = if pret then "vert" else "gris",
				i = "egg",
				t = 1.2,
			},
			en(m, yb, li, 3.7),
			function()
				if pret then
					ctx.envoyer("HatchReady")
					ctx.fermer()
				else
					ctx.ouvrir("Oeufs")
				end
			end
		)
	else
		-- le bouton dit ce qu'il fait ICI : poser l'œuf, rentrer à la base, ou pourquoi c'est impossible
		local ETATS = {
			pret = { "Incuber", "vert", "incubation" },
			plein = { "Incubateurs occupés", "gris", "incubation" },
			base = { "Approche-toi d'un incubateur", "gris", "incubation" },
			loin = { "Aller aux incubateurs", "bleu", "home" },
		} :: { [string]: { string } }
		local etatB = ""
		local function agir()
			if etatB == "loin" then
				ctx.envoyer("Teleport", "Home")
				ctx.fermer()
			else
				ctx.envoyer("PlaceEgg", choix.uid) -- refusée, le serveur explique pourquoi
			end
		end
		local b = Kit.bouton(f, "", { cle = "Incuber", c = "gris", t = 1.2 }, en(m, yb, li, 3.7), agir)
		local function maj(t: { [string]: any })
			local v = Commun.couveuse(t)
			if v ~= etatB then
				etatB = v
				local x = ETATS[v]
				b.texte(x[1])
				b.couleur(x[2])
				b.icone(x[3])
			end
		end
		maj(s)
		ctx.vif(maj)
		ctx.action("Y", agir, "Incuber")
	end
end

function MesOeufs.ecran(titre: string, icone: string, couleur: string, groupe: string): Fenetre.Ecran
	return {
		titre = titre,
		icone = icone,
		couleur = couleur,
		groupe = groupe,
		signature = MesOeufs.signature,
		construire = MesOeufs.construire,
	}
end

return MesOeufs
