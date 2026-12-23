--!strict
-- Écran 2 : sac à dos. Le serveur garde un nombre d'orbes et leur valeur totale (pas d'élément par orbe) :
-- les orbes affichées ont donc toutes la valeur moyenne réelle du sac.
local UI = script.Parent.Parent
local Donnees = require(UI.Donnees)
local Fenetre = require(UI.Fenetre)
local Kit = require(UI.Kit)
local dim, en, creer = Kit.dim, Kit.en, Kit.creer
local hex = Color3.fromHex

local Ecran = { titre = "Sac", icone = "backpack", couleur = "sac", groupe = "sac" }

function Ecran.signature(s: { [string]: any }, _etat: { [string]: any }): string
	return string.format("%d|%d|%d", s.backpack, s.backpackCapacity, math.floor(s.backpackValue or 0))
end

function Ecran.construire(ctx: Fenetre.Ctx)
	local s, c = ctx.s, ctx.corps
	local tel = Kit.tel()
	local n, max = s.backpack, s.backpackCapacity
	local total = s.backpackValue or 0
	local lf = 23
	local lg = ctx.l - lf - 1.1
	local tete = Kit.bande(c, en(0, 0, lg, 4.4))
	Kit.icone(tete, "backpack", 3.2, { Position = dim(0, 0.9, 0, 0.6) })
	Kit.titre(
		tete,
		string.format("%d %s sur %d", n, if n > 1 then "orbes" else "orbe", max),
		1.35,
		{ Position = dim(0, 4.8, 0, 0.5) }
	)
	Kit.texte(
		tete,
		if n >= max then "Sac plein" else "Encore " .. Donnees.pluriel(max - n, "place"),
		{ t = 0.95, couleur = if n >= max then Kit.MOINS else Kit.SOURD },
		{ AnchorPoint = Vector2.new(1, 0), Position = dim(1, -1, 0, 0.7) }
	)
	Kit.jauge(
		tete,
		n / max,
		if n >= max then Kit.BOUTONS.rouge[1] else hex("29b6f6"),
		{ Position = dim(0, 4.8, 0, 2.7), Size = dim(1, -5.8, 0, 1.05) }
	)
	local puits = Kit.puits(c, en(0, 5.2, lg, ctx.h - 5.2))
	local rangs = math.ceil(max / 5)
	local h = (ctx.h - 5.2 - 2 - (rangs - 1) * 0.9) / rangs
	local l = (lg - 2 - 4 * 0.9) / 5
	local orbe = math.min(h - (if tel then 2.2 else 3.2), 7.4)
	for i = 1, max do
		local x, y = 1 + (i - 1) % 5 * (l + 0.9), 1 + (i - 1) // 5 * (h + 0.9)
		local f = Kit.boite(puits, en(x, y, l, h), { coin = 1.1, trait = 0.17, couleur = Kit.TRAIT })
		f.Name = "Case" .. i
		if i <= n then
			-- audit F222 : l'image « orbe » est une boule blanche ; ici l'orbe a la même icône que partout ailleurs
			Kit.icone(f, "orb", orbe, {
				AnchorPoint = Vector2.new(0.5, 0),
				Position = dim(0.5, 0, 0, if tel then 0.4 else 0.8),
			})
			local z = Kit.zone(f, { Position = dim(0, 0, 1, if tel then -1.9 else -2.3), Size = dim(1, 0, 0, 1.6) })
			Kit.ligne(z, 0, Enum.HorizontalAlignment.Center)
			Kit.pieceMontant(z, Donnees.fmt(total / n), 1.1)
		else
			f.BackgroundTransparency = 0.6
		end
	end
	-- fiche
	local f = Kit.boite(c, en(lg + 1.1, 0, lf, ctx.h), { coin = 1.3, trait = 0.17, couleur = Kit.TRAIT })
	local m, li = 0.9, lf - 1.8
	local hv = if tel then 7.4 else 14
	local v = Kit.boite(f, en(m, m, li, hv), { coin = 1, trait = 0.17 })
	creer("UIGradient", v, { Rotation = 80, Color = ColorSequence.new(hex("e2f8ff"), hex("4fcff5")) })
	Kit.ecailles(v, 1, 0.3)
	local milieu = { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) }
	if n > 0 then
		Kit.icone(v, "orb", hv * 0.75, milieu)
	else
		Kit.icone(v, "backpack", hv * 0.6, milieu) -- sac vide : l'image semblait manquer
	end
	local y = m + hv + 0.5
	Kit.titre(
		f,
		if n > 0 then "Orbes de tes dragons" else "Sac vide",
		1.5,
		{ Position = dim(0, m, 0, y), Size = dim(0, li, 0, 2) },
		{ ajuste = true }
	)
	if n == 0 or not tel then
		Kit.texte(
			f,
			if n > 0
				then "Tout se vend sur le tapis vert « Vente » de ta base."
				else "Prends les orbes au collecteur, au milieu de ta base.",
			{ t = 0.95, couleur = Kit.SOURD, multi = true },
			{ Position = dim(0, m, 0, y + 2.1), Size = dim(0, li, 0, 0) }
		)
	end
	local yb = ctx.h - m - 3.7
	local p = Kit.puits(f, en(m, yb - 6.2, li, 5.7))
	Kit.marge(p, 0.8, 0.5)
	Kit.pile(p, 0.25, Enum.VerticalAlignment.Center)
	Kit.stat(p, 1, "orb", "Dans le sac", n .. " / " .. max)
	Kit.stat(p, 2, "coin", "Par orbe", if n > 0 then Donnees.fmt(total / n) else "0")
	local vt = Kit.stat(p, 3, "backpack", "Valeur du sac", Donnees.fmt(total))
	vt.Name = "ValeurSac"
	Kit.bouton(
		f,
		"Aller à la vente",
		{ cle = "Comptoir", c = "vert", i = "home", t = 1.2 },
		en(m, yb, li, 3.7),
		function()
			ctx.envoyer("Teleport", "Home")
			ctx.fermer()
		end
	)
end

return Ecran
