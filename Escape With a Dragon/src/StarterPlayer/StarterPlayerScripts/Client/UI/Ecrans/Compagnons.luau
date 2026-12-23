--!strict
-- Écran 10 : trois compagnons au plus, bonus réels et plafond.
local UI = script.Parent.Parent
local Shared = game.ReplicatedStorage.Shared
local GameConfig = require(Shared.Config.GameConfig)
local DragonRoles = require(Shared.Logic.DragonRoles)
local Commun = require(UI.Commun)
local Donnees = require(UI.Donnees)
local Fenetre = require(UI.Fenetre)
local Kit = require(UI.Kit)
local px, dim, en = Kit.px, Kit.dim, Kit.en

local Ecran = { titre = "Compagnons", icone = "friends", couleur = "compagnons", groupe = "dragons" }
local MAX = GameConfig.Companions.Max

function Ecran.signature(s: { [string]: any }, etat: { [string]: any }): string
	local l = { etat.stat or "" }
	for uid, d in s.dragons do
		table.insert(l, uid .. d.mutation .. (d.role or "") .. (if d.slot then "P" else ""))
	end
	table.sort(l)
	return table.concat(l, ";")
end
local function compagnons(s: { [string]: any }): { Donnees.Dragon }
	local l = {}
	for _, e in Donnees.dragons(s) do
		if DragonRoles.roleOf(e.d) == "companion" then
			table.insert(l, e)
		end
	end
	table.sort(l, function(a, b)
		return a.uid < b.uid
	end)
	return l
end
function Ecran.droite(ctx: Fenetre.Ctx, p: Frame)
	Kit.puce(p, #compagnons(ctx.s) .. " / " .. MAX, "friends", { t = 1.2 })
end
local function bonus(d: { [string]: any }): (string, string)
	local st, v = Donnees.compagnon(d)
	local i = Donnees.STATS[st]
	return i[1] .. " +" .. Donnees.pct(v), i[2]
end

-- l'équipe est complète : le joueur choisit lequel laisse sa place
local function remplacer(ctx: Fenetre.Ctx, actifs: { Donnees.Dragon }, suivre: (string?) -> ())
	local d = Fenetre.dialogue(ctx.gui, {
		titre = "Qui laisse sa place ?",
		couleur = "compagnons",
		l = 52,
		h = if Kit.tel() then 27 else 29,
	})
	local z = Kit.zone(d.corps)
	Kit.ligne(z, 1.2, Enum.HorizontalAlignment.Center)
	for j, a in actifs do
		local t, p = bonus(a.d)
		-- trois cartes et leurs écarts tiennent dans la boîte : elles en touchaient les bords
		Commun.carteDragon(z, px(math.min((d.h - 1) * 0.76, (d.l - 2 * 1.2 - 1) / 3)), a, {
			ordre = j,
			sansNiveau = true,
			valeur = t,
			picto = p,
			cle = "Remplacer_" .. j,
			clic = function()
				d.fermer()
				suivre(a.uid)
			end,
		})
	end
end

function Ecran.construire(ctx: Fenetre.Ctx)
	local s, etat, c = ctx.s, ctx.etat, ctx.corps
	local tel = Kit.tel()
	local actifs = compagnons(s)
	local lf = if tel then 22 else 24
	local lg = ctx.l - lf - 1.1
	local ht = (ctx.h - 3.6) * (if tel then 0.52 else 0.6)
	local scene = Kit.puits(c, en(0, 0, lg, ht))
	Kit.coin(Kit.lueur(scene, 1, 0.5, Kit.MENU.compagnons), 0.8)
	local rang = Kit.zone(scene)
	local ecart = if tel then 1.5 else 3
	Kit.ligne(rang, ecart, Enum.HorizontalAlignment.Center)
	-- audit F345 : sur iPad, trois cartes de 15 débordaient de la scène, jusque sous « Bonus actifs »
	local lc = math.min(15, (ht - 1.8) * 0.76, (lg - 2 * ecart - 2.4) / MAX)
	for i = 1, MAX do
		local e = actifs[i]
		if e then
			local t, p = bonus(e.d)
			Commun.carteDragon(rang, px(lc), e, {
				ordre = i,
				sansNiveau = true,
				valeur = t,
				picto = p,
				cle = "Compagnon_" .. i,
				clic = function()
					Commun.confirmer(
						ctx,
						"Rappeler " .. e.sp.name .. " ?",
						"compagnons",
						"Il arrête de te suivre et retourne travailler s'il reste un habitat libre.",
						"Rappeler",
						"jaune",
						function()
							ctx.envoyer("SetDragonRole", e.uid, "none")
						end
					)
				end,
			})
		else
			Commun.libre(
				rang,
				{ LayoutOrder = i, Size = dim(0, lc, 0, lc / 0.76) },
				"dragon",
				"Place libre",
				"Choisis en bas"
			)
		end
	end
	local y = ht + 0.6
	Kit.section(
		c,
		if #actifs < MAX then "Choisir un compagnon" else "Remplacer par",
		{ Position = dim(0, 0.2, 0, y + 0.4) }
	)
	local noms =
		{ [""] = "Toutes les statistiques", strength = "Force", speed = "Vitesse", luck = "Chance" } :: { [string]: string }
	local ordre = { "", "strength", "speed", "luck" }
	etat.stat = etat.stat or ""
	local function filtreSuivant()
		etat.stat = ordre[(table.find(ordre, etat.stat) or 1) % #ordre + 1]
		ctx.refaire()
	end
	local ho = Kit.hauteurChamp(2.6)
	Commun.suivant(c, "FiltreStat", "filtre", noms[etat.stat], en(lg - 17, y, 17, ho), filtreSuivant)
	ctx.action("X", filtreSuivant)
	local libres = {}
	for _, e in Donnees.dragons(s) do
		local st = Donnees.compagnon(e.d)
		if DragonRoles.roleOf(e.d) ~= "companion" and (etat.stat == "" or st == etat.stat) then
			table.insert(libres, e)
		end
	end
	table.sort(libres, function(a, b)
		local _, va = Donnees.compagnon(a.d)
		local _, vb = Donnees.compagnon(b.d)
		return if va ~= vb then va > vb else a.uid < b.uid
	end)
	y += ho + 0.4
	local puits = Kit.puits(c, en(0, y, lg, ctx.h - y))
	if #libres == 0 then
		Commun.vide(puits, "dragon", "Aucun autre dragon disponible pour cette statistique.")
	end
	local colonnes = if tel then 5 else 6
	local g, lg2, canevas = Kit.grille(puits, { Name = "Liste" }, px(lg), colonnes, 0.76)
	Commun.liste(ctx, g, canevas, colonnes, #libres, etat.stat, function(case, i)
		local e = libres[i]
		local t, p = bonus(e.d)
		return Commun.carteDragon(case, lg2, e, {
			sansNiveau = true,
			valeur = t,
			picto = p,
			clic = function()
				local function suivre(remplace: string?) -- F317 : un seul message, le serveur fait l'échange
					ctx.envoyer("SetDragonRole", e.uid, "companion", remplace)
				end
				local function choisir()
					-- audit F194 : en selle, le serveur refuse ce dragon et dit pourquoi : ne renvoyer personne avant
					local depart = game.Players.LocalPlayer:GetAttribute("MontureDepart")
					if s.mounted and (DragonRoles.roleOf(e.d) == "mount" or depart == e.uid) then
						suivre()
						return
					end
					for _, a in actifs do -- même espèce : une seule place possible, la sienne
						if a.d.species == e.d.species then
							suivre(a.uid)
							return
						end
					end
					if #actifs >= MAX then
						remplacer(ctx, actifs, suivre)
					else
						suivre()
					end
				end
				if e.d.slot or DragonRoles.roleOf(e.d) == "mount" then
					Commun.confirmer(
						ctx,
						"Emmener " .. e.sp.name .. " ?",
						"compagnons",
						"Il quitte "
							.. (if e.d.slot then "son habitat et ne produira plus d'orbes" else "son rôle de monture")
							.. " tant qu'il te suit.",
						"Emmener",
						"vert",
						choisir
					)
				else
					choisir()
				end
			end,
		})
	end).change()
	-- bonus
	local f = Kit.boite(c, en(lg + 1.1, 0, lf, ctx.h), { coin = 1 })
	Kit.section(f, "Bonus actifs", { Position = dim(0, 1, 0, 0.8) })
	local cap = GameConfig.Companions.CapPerStat
	Kit.texte(
		f,
		"Plafond de " .. Donnees.pct(cap) .. " par statistique",
		{ t = 0.95, couleur = Kit.SOURD },
		{ Position = dim(0, 1, 0, 2.8) }
	)
	local b = s.companionBonus or { strength = 0, speed = 0, luck = 0 }
	-- les trois bonus prennent la hauteur libre (un tiers de la colonne restait vide)
	local hh = if tel then 4.3 else math.min(9, (ctx.h - 10.4) / 3 - 0.6)
	local k = if tel then 1 else math.clamp(hh / 5.4, 1, 1.6)
	local ym = (hh - (if tel then 1.4 else 2.2)) / 2 + 0.2 -- milieu de la ligne, au-dessus de la jauge
	local centre = Vector2.new(0, 0.5)
	for i, st in { "strength", "speed", "luck" } do
		local inf = Donnees.STATS[st]
		local p = Kit.puits(f, en(1, 4.8 + (i - 1) * (hh + 0.6), lf - 2, hh))
		Kit.icone(p, inf[2], 2.4 * k, { AnchorPoint = centre, Position = dim(0, 0.8, 0, ym) })
		Kit.titre(p, inf[1], 1.1 + 0.15 * k, { AnchorPoint = centre, Position = dim(0, 1.2 + 2.4 * k, 0, ym) })
		Kit.texte(p, "+" .. Donnees.pct(b[st]), {
			t = 1.4 * k,
			police = "gras",
			x = Enum.TextXAlignment.Right,
			ajuste = true,
		}, {
			Name = "Bonus_" .. st,
			AnchorPoint = centre,
			Position = dim(0.55, 0, 0, ym),
			Size = dim(0.45, -0.8, 0, 2 * k),
		})
		Kit.jauge(
			p,
			b[st] / cap,
			inf[3],
			{ Position = dim(0, 0.8, 1, if tel then -1.4 else -1.8), Size = dim(1, -1.6, 0, 1) }
		)
	end
	if ctx.h - (5 + 3 * (hh + 0.6)) > 4.5 then
		local n = Kit.puits(f, en(1, ctx.h - 5.6, lf - 2, 4.7))
		Kit.icone(n, "home", 2, { Position = dim(0, 0.7, 0, 0.7) })
		Kit.texte(
			n,
			"Un compagnon ne produit pas d'orbes tant qu'il te suit.",
			{ t = 1, multi = true },
			{ Position = dim(0, 3.3, 0, 0.7), Size = dim(1, -4, 0, 0) }
		)
	end
end

return Ecran
