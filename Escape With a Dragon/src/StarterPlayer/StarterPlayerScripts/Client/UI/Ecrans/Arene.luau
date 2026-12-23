--!strict
-- Écran Arène (finalisation) : rang, points, médailles, équipe de 3 dragons, récompenses déterminées, classement ;
-- « Duel classé » (file du serveur, Reflet IA signalé après le délai) et « Entraînement » (mannequin IA, sans gain).
-- N'affiche que le profil d'arène envoyé par le serveur (ArenaProfile) ; n'envoie que des intentions. PROVISOIRE.
local UI = script.Parent.Parent
local Cfg = require(game.ReplicatedStorage.Shared.Config.Arene)
local AreneFx = require(UI.Parent.Controllers.AreneFx)
local Fenetre = require(UI.Fenetre)
local Kit = require(UI.Kit)
local Cartes = require(UI.Cartes)
local Donnees = require(UI.Donnees)
local dim, en, px, creer = Kit.dim, Kit.en, Kit.px, Kit.creer
local hex = Color3.fromHex

local Ecran = {
	titre = "Arène",
	icone = "arena",
	couleur = "dragons",
	taille = { PC = { 74, 45 }, Tablet = { 74, 45 }, Phone = { 74, 35 }, Console = { 74, 43 } },
}

local DIFFS = { "facile", "moyen", "difficile" }
local NOMS_DIFF = { facile = "Facile", moyen = "Moyen", difficile = "Difficile" } :: { [string]: string }

function Ecran.signature(_s: { [string]: any }, etat: { [string]: any }): string
	return AreneFx.version .. "|" .. (etat.vue or "equipe") .. "|" .. (etat.place or 1) .. "|" .. (etat.diff or "moyen")
end

local function condition(r: Cfg.Recompense): string
	if r.condition == "palier" then
		return "Atteindre " .. Cfg.Paliers[r.valeur].nom
	elseif r.condition == "victoires" then
		return r.valeur .. " victoires classées"
	elseif r.condition == "duels" then
		return "Terminer un duel classé"
	end
	return r.valeur .. " médailles draconiques"
end

function Ecran.construire(ctx: Fenetre.Ctx)
	local c, etat = ctx.corps, ctx.etat
	AreneFx.surProfil = ctx.refaire
	local p = AreneFx.profil
	local tel = Kit.tel()
	if not p then
		Kit.titre(c, "Chargement de l'arène…", 1.6, { Position = dim(0, 1, 0, 1) })
		return
	end
	local pal = Cfg.Paliers[p.palier]
	local suivant = Cfg.Paliers[p.palier + 1]

	-- ===== colonne de gauche : rang et actions =====
	local lg = ctx.l * 0.34
	local cadre = Kit.boite(c, en(0, 0, lg, ctx.h), { fond = hex("7a1f1f"), coin = 1.4, trait = 0.2 })
	Kit.rayons(cadre, hex(pal.couleur), 0.6)
	-- contenu dans une zone à part : sinon la pile range aussi les rayons et pousse les boutons hors de l'écran
	-- (vu au format téléphone le 2026-12-18)
	local g = Kit.zone(cadre, { ZIndex = 2 })
	Kit.marge(g, 1, if tel then 0.6 else 1)
	Kit.pile(g, if tel then 0.3 else 0.5, nil, Enum.HorizontalAlignment.Center)
	Kit.titre(g, pal.nom, if tel then 2 else 2.4, { LayoutOrder = 1, Size = dim(1, 0, 0, if tel then 2.4 else 3) }, {
		contour = 0.2,
		ajuste = true,
		x = Enum.TextXAlignment.Center,
		couleur = hex(pal.couleur):Lerp(Kit.BLANC, 0.6), -- audit F34 : bronze sur rayons bruns, illisible
	})
	local titrePorte = "« " .. pal.titre .. " de l'arène »"
	if p.titre then
		for _, r in Cfg.Recompenses do
			if r.id == p.titre then
				titrePorte = "« " .. r.nom .. " »"
			end
		end
	end
	Kit.texte(
		g,
		titrePorte,
		{ t = 1.1, couleur = Kit.BLANC, contour = true, ajuste = true, x = Enum.TextXAlignment.Center },
		{ LayoutOrder = 2 }
	)
	Kit.texte(
		g,
		-- audit F300 : « 1000 points · Argent à 1025 » : ni unité ni séparateur
		Donnees.milliers(p.points)
			.. " points · "
			.. (
				if suivant
					then "rang " .. suivant.nom .. " à " .. Donnees.milliers(suivant.seuil) .. " points"
					else "rang maximal"
			),
		{ t = 1.05, couleur = Kit.BLANC, contour = true, ajuste = true, x = Enum.TextXAlignment.Center },
		{ LayoutOrder = 3 }
	)
	-- éclaircie : le bronze sur le panneau rouge sombre ne se voyait pas
	local _, rj = Kit.jauge(g, 0, hex(pal.couleur):Lerp(Kit.BLANC, 0.35), { LayoutOrder = 4, Size = dim(1, 0, 0, 1.1) })
	rj(if suivant then (p.points - pal.seuil) / math.max(1, suivant.seuil - pal.seuil) else 1)
	Kit.texte(
		g,
		"Médailles draconiques : "
			.. p.medailles
			.. " ("
			.. p.medaillesSemaine
			.. " / "
			.. Cfg.Medailles.PlafondSemaine
			.. " cette semaine)",
		{ t = 1, couleur = hex("ffe6a8"), contour = true, ajuste = true, x = Enum.TextXAlignment.Center },
		{ LayoutOrder = 5 }
	)
	Kit.texte(
		g,
		Donnees.pluriel(p.victoires, "victoire")
			.. " · "
			.. Donnees.pluriel(p.defaites, "défaite")
			.. " · "
			.. Donnees.pluriel(p.nuls, "nul"),
		{ t = 1, couleur = Kit.BLANC, contour = true, ajuste = true, x = Enum.TextXAlignment.Center },
		{ LayoutOrder = 6 }
	)
	Kit.texte(
		g,
		"Seule ta maîtrise compte : tous les dragons ont la même force. Une défaite retire quelques points de rang, jamais de pièces ni de dragon.",
		{ t = 1.1, couleur = Kit.BLANC, multi = true, contour = 0.09, x = Enum.TextXAlignment.Center },
		{ LayoutOrder = 7 }
	)
	Kit.ressort(g, 8)
	local hb = if tel then 3.2 else 4
	local libre = not p.enDuel
	local bClasse = Kit.bouton(
		g,
		if p.enFile
			then "Annuler la recherche"
			elseif p.occupe then "Colisée occupé : rejoindre la file"
			else "Duel classé",
		{ cle = "AreneClasse", c = if p.enFile then "gris" else "jaune", gros = true },
		{ LayoutOrder = 9, Size = dim(1, 0, 0, hb) },
		function()
			if not libre then
				return
			end
			if p.enFile then
				ctx.envoyer("ArenaCancel")
			else
				ctx.envoyer("ArenaQueue", "classe")
				ctx.fermer()
			end
		end
	)
	local _ = bClasse
	local diff = etat.diff or "moyen"
	local ligne = Kit.zone(g, { LayoutOrder = 10, Size = dim(1, 0, 0, hb) })
	Kit.bouton(ligne, "Entraînement", { cle = "AreneEntrainement", c = "bleu" }, {
		Size = dim(0.62, -0.3, 1, 0),
	}, function()
		if libre then
			ctx.envoyer("ArenaQueue", "entrainement", diff)
			ctx.fermer()
		end
	end)
	Kit.bouton(ligne, NOMS_DIFF[diff], { cle = "AreneDifficulte", c = "blanc", t = 1 }, {
		Position = dim(0.62, 0.3, 0, 0),
		Size = dim(0.38, -0.3, 1, 0),
	}, function()
		local i = table.find(DIFFS, diff) or 2
		etat.diff = DIFFS[i % #DIFFS + 1]
		ctx.refaire()
	end)

	-- ===== partie droite : onglets =====
	local x0 = lg + 1
	local ld = ctx.l - x0
	local vue = etat.vue or "equipe"
	local onglets = Kit.zone(c, { Position = dim(0, x0, 0, 0), Size = dim(0, ld, 0, 3) })
	Kit.ligne(onglets, 0.6)
	for i, o in { { "equipe", "Équipe" }, { "recompenses", "Récompenses" }, { "classement", "Classement" } } do
		Kit.bouton(
			onglets,
			o[2],
			{ cle = "AreneVue" .. o[1], c = if vue == o[1] then "rouge" else "blanc", t = 1.05 },
			{
				LayoutOrder = i,
				Size = dim(0.333, -0.4, 1, 0),
			},
			function()
				etat.vue = o[1]
				ctx.refaire()
			end
		)
	end
	local zone = Kit.bande(c, en(x0, 3.6, ld, ctx.h - 3.6))
	local liste =
		Kit.defile(zone, { Name = "ListeArene", Position = dim(0, 0.6, 0, 0.6), Size = dim(1, -1.2, 1, -1.2) })
	liste.AutomaticCanvasSize = Enum.AutomaticSize.Y
	Kit.pile(liste, 0.4)
	Kit.marge(liste, 0.15, 0.15) -- le contour des lignes et de la place choisie était coupé à gauche

	local function rangee(ordre: number, h: number, fond: Color3?): Frame
		local r = Kit.boite(
			liste,
			{ LayoutOrder = ordre, Size = dim(1, -0.8, 0, h) },
			{ fond = fond or hex("fff4e0"), coin = 0.8, trait = 0.12 }
		)
		return r
	end

	if vue == "equipe" then
		local place = etat.place or 1
		Kit.texte(liste, "Ton équipe (3 dragons) : touche une place, puis un dragon de ta collection.", {
			t = 1,
			multi = true,
		}, { LayoutOrder = 0 })
		-- audit F144 : trois cases jaunes vides et des noms sans image. Chaque place et chaque ligne montre le dragon.
		local parUid: { [string]: Donnees.Dragon } = {}
		for _, e in Donnees.dragons(ctx.s) do
			parUid[e.uid] = e
		end
		local function portrait(parent: Instance, uid: string, l: number, h: number, pos: UDim2)
			local e = parUid[uid]
			if not e then
				return -- l'état du joueur arrive juste après : la ligne garde son texte
			end
			Cartes.vue(parent, px(l), px(h), {
				rarete = e.sp.rarity,
				mutation = e.d.mutation,
				cle = "D_" .. e.sp.id,
				depart = e.d.depart,
				zoom = 1.12,
			}).Position =
				pos
		end
		local hs = if tel then 6.6 else 8.6
		local ls = (ld - 1.2 - 0.8 - 2 * 0.5) / Cfg.Match.TailleEquipe -- largeur d'une place, en rem
		local lp = math.min(hs - 0.8, ls * 0.46)
		local slots = Kit.zone(liste, { LayoutOrder = 1, Size = dim(1, -0.8, 0, hs) })
		Kit.ligne(slots, 0.5)
		for i = 1, Cfg.Match.TailleEquipe do
			local d = p.equipe[i]
			local choisi = i == place
			local b = creer("TextButton", nil, {
				Text = "",
				LayoutOrder = i,
				Size = dim(0, ls, 1, 0),
				BackgroundColor3 = if choisi then hex("ffd75c") else Kit.BLANC,
			})
			Kit.coin(b, 1)
			Kit.contour(b, if choisi then 0.3 else 0.17, if choisi then hex("ff9d1f") else Kit.TRAIT)
			local xt = 0.8
			if d and parUid[d.uid] then
				portrait(b, d.uid, lp, hs - 0.8, dim(0, 0.4, 0, 0.4))
				xt = lp + 0.9
			end
			local mots = Kit.zone(b, { Position = dim(0, xt, 0, 0), Size = dim(1, -xt - 0.4, 1, 0) })
			Kit.pile(mots, 0.1, Enum.VerticalAlignment.Center)
			Kit.texte(mots, "Place " .. i, { t = 0.95, couleur = Kit.SOURD, ajuste = true }, {
				LayoutOrder = 1,
				Size = dim(1, 0, 0, 1.4),
			})
			Kit.titre(mots, if d then d.nom else "Libre", 1.2, {
				LayoutOrder = 2,
				Size = dim(1, 0, 0, 1.6),
			}, { ajuste = true, couleur = if d then nil else Kit.SOURD })
			if d then
				Kit.texte(mots, Cfg.NomsElements[d.element] or d.element, { t = 0.95, ajuste = true }, {
					LayoutOrder = 3,
					Size = dim(1, 0, 0, 1.4),
				})
			end
			Kit.cliquable(b, "ArenePlace" .. i, function()
				etat.place = i
				ctx.refaire()
			end)
			b.Parent = slots
		end
		local sel = p.equipe[place]
		if sel then
			Kit.texte(
				liste,
				`Place {place} : {Donnees.nom(sel.famille)} · {Cfg.NomsElements[sel.element] or sel.element} — capacité « {sel.capacite} », ultime « {sel.ultime} »`,
				{ t = 1.05, multi = true },
				{ LayoutOrder = 2 }
			)
		end
		for i, d in p.candidats do
			local dans = false
			for _, e in p.equipe do
				dans = dans or e.uid == d.uid
			end
			local hr = if tel then 3.4 else 3.8
			local r = rangee(10 + i, hr, if dans then hex("ffe08a") else nil)
			portrait(r, d.uid, hr - 0.5, hr - 0.5, dim(0, 0.25, 0, 0.25))
			local xt = hr + 0.4
			Kit.texte(r, d.nom, { t = 1.1, police = "gras", ajuste = true }, {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = dim(0, xt, 0.5, 0),
				Size = dim(0.38, -xt, 0, 1.6),
			})
			Kit.texte(r, Donnees.nom(d.famille) .. " · " .. (Cfg.NomsElements[d.element] or d.element), {
				t = 0.95,
				ajuste = true,
			}, {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = dim(0.38, 0.5, 0.5, 0),
				Size = dim(0.41, -0.5, 0, 1.5),
			})
			Kit.bouton(
				r,
				if dans then "Engagé" else "Placer",
				{ cle = "AreneDragon" .. d.uid, c = if dans then "gris" else "vert", t = 1 },
				{
					AnchorPoint = Vector2.new(1, 0.5),
					Position = dim(1, -0.4, 0.5, 0),
					Size = dim(0.2, 0, 0.8, 0),
				},
				function()
					if not dans then
						ctx.envoyer("ArenaSetTeam", place, d.uid)
					end
				end
			)
		end
	elseif vue == "recompenses" then
		Kit.texte(
			liste,
			"Récompenses déterminées : condition fixe, aucun tirage, rien à acheter. Honorifiques seulement.",
			{
				t = 1,
				multi = true,
			},
			{ LayoutOrder = 0 }
		)
		for i, r in Cfg.Recompenses do
			local a = p.possede[r.id] == true
			local row = rangee(i, if tel then 3 else 3.2, if a then hex("e2f7d8") else nil)
			Kit.texte(row, (if r.type == "titre" then "Titre « " .. r.nom .. " »" else r.nom), {
				t = 1.05,
				police = "gras",
				ajuste = true,
			}, { AnchorPoint = Vector2.new(0, 0.5), Position = dim(0, 0.8, 0.5, 0), Size = dim(0.45, 0, 0, 1.6) })
			Kit.texte(row, condition(r), { t = 0.95, ajuste = true }, {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = dim(0.45, 1.2, 0.5, 0),
				Size = dim(0.33, -1, 0, 1.5),
			})
			local txt, coul = "Verrouillé", "gris"
			if a and r.type == "titre" then
				txt, coul = if p.titre == r.id then "Porté" else "Porter", if p.titre == r.id then "jaune" else "vert"
			elseif a then
				txt, coul = "Obtenu", "gris"
			elseif r.condition == "medailles" then
				txt, coul = "Échanger", if p.medailles >= r.valeur then "jaune" else "gris"
			end
			Kit.bouton(row, txt, { cle = "AreneRec" .. r.id, c = coul, t = 1 }, {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = dim(1, -0.4, 0.5, 0),
				Size = dim(0.2, 0, 0.8, 0),
			}, function()
				if (a and r.type == "titre") or (not a and r.condition == "medailles") then
					ctx.envoyer("ArenaClaimReward", r.id)
				end
			end)
		end
	else
		Kit.texte(
			liste,
			"Saison " .. p.saison .. " : points de rang. Aucun classement de dépenses ni de temps de jeu.",
			{
				t = 1,
				multi = true,
			},
			{ LayoutOrder = 0 }
		)
		local function bloc(ordre: number, titre: string, l: { { nom: string, points: number } })
			Kit.titre(liste, titre, 1.3, { LayoutOrder = ordre })
			if #l == 0 then
				Kit.texte(liste, "—", { t = 1 }, { LayoutOrder = ordre + 1 })
			end
			for i, e in l do
				if i > 10 then
					break
				end
				local row = rangee(ordre + i, if tel then 2.2 else 2.6)
				local pe = Cfg.Paliers[1]
				for _, t in Cfg.Paliers do
					if e.points >= t.seuil then
						pe = t
					end
				end
				Kit.texte(row, i .. ". " .. e.nom, { t = 1, police = "gras", ajuste = true }, {
					Position = dim(0, 0.8, 0, 0.1),
					Size = dim(0.55, 0, 1, -0.2),
				})
				Kit.texte(row, pe.nom .. " · " .. e.points, { t = 1, ajuste = true, x = Enum.TextXAlignment.Right }, {
					Position = dim(0.55, 0, 0, 0.1),
					Size = dim(0.45, -0.8, 1, -0.2),
				})
			end
		end
		bloc(10, "Classement global", p.classement)
		bloc(40, "Joueurs présents", p.serveur)
	end
end

return Ecran
