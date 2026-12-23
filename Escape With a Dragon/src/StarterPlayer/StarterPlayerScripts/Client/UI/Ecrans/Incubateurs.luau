--!strict
-- Écran 13 : les trois incubateurs de la base et les œufs en réserve.
local UI = script.Parent.Parent
local GameConfig = require(game.ReplicatedStorage.Shared.Config.GameConfig)
local Commun = require(UI.Commun)
local Cartes = require(UI.Cartes)
local Donnees = require(UI.Donnees)
local Fenetre = require(UI.Fenetre)
local Kit = require(UI.Kit)
local MesOeufs = require(script.Parent.MesOeufs)
local dim, en, creer = Kit.dim, Kit.en, Kit.creer
local hex = Color3.fromHex

local Ecran = { titre = "Incubateurs", icone = "incubation", couleur = "incubateurs", groupe = "oeufs" }

function Ecran.signature(s: { [string]: any }, etat: { [string]: any }): string
	return MesOeufs.signature(s, etat) .. tostring(etat.triOeufs)
end

function Ecran.construire(ctx: Fenetre.Ctx)
	local s, etat, c = ctx.s, ctx.etat, ctx.corps
	local tel = Kit.tel()
	local par: { [number]: any } = {}
	local reserve = {}
	for _, o in Donnees.oeufs(s) do
		if o.e.state == "incubating" then
			par[o.e.incubator] = o
		else
			table.insert(reserve, o)
		end
	end
	local n = GameConfig.Eggs.MaxIncubators
	local hr = if tel then 5 else 8 -- réserve
	local hi = ctx.h - hr - 4.2
	local l = (ctx.l - (n - 1) * 1.1 - 0.6) / n
	local hb = if tel then 5.6 else 7.2
	for i = 1, n do
		local x = 0.3 + (i - 1) * (l + 1.1)
		local o = par[i]
		if not o then
			Commun.libre(
				c,
				en(x, 0.3, l, hi),
				"Incubateur libre",
				if #reserve > 0 then "Choisis un œuf ci-dessous" else "Vole un œuf pour le remplir"
			).Name = "Libre_"
				.. i
			continue
		end
		local e = o.e
		local _, image = Donnees.oeuf(e.eggId)
		local pret = (e.readyAt or math.huge) <= Donnees.maintenant()
		local f = Kit.boite(c, en(x, 0.3, l, hi), {
			coin = 1.4,
			trait = if pret then 0.42 else 0.2,
			couleur = if pret then Kit.BOUTONS.jaune[1] else nil,
		})
		f.Name = "Incubateur_" .. i
		local hv = hi - hb
		local v = Kit.boite(
			f,
			en(0.2, 0.2, l - 0.4, hv),
			{ fond = if pret then hex("ffc53d") else nil, coin = 1.2, trait = 0.15 }
		)
		v.ClipsDescendants = true
		if pret then
			Kit.rayons(v, hex("ffdf85"), 1)
		else
			local couleur = Kit.RARETE[e.rarityHint] or Kit.RARETE.Commun
			creer("UIGradient", v, { Rotation = 80, Color = ColorSequence.new(Kit.eclaircir(couleur, 0.3), couleur) })
			Kit.ecailles(v, 1.2, 0.3)
		end
		local t = math.min(hv, l) * 1.05
		local img = Kit.image(v, image, {
			Name = "Oeuf",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.52),
			Size = dim(0, t, 0, t),
			Rotation = if pret then -7 else 0,
		})
		if pret and not Kit.reduit then -- l'œuf prêt se balance
			game:GetService("TweenService")
				:Create(
					img,
					TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
					{ Rotation = 7 }
				)
				:Play()
		end
		local h = Kit.zone(v, { Position = dim(0, 0.6, 0, 0.5), Size = dim(1, -1.2, 0, 1.8), ZIndex = 3 })
		Kit.ligne(h, 0.35)
		Cartes.rarete(h, e.rarityHint, 0.95, { LayoutOrder = 1 })
		Cartes.mutation(h, e.guaranteedMutation, 0.95, { LayoutOrder = 2 })
		Kit.plaque(v, Donnees.taille(e.size), Kit.ENCRE, Kit.BLANC, 0.95, {
			AnchorPoint = Vector2.new(1, 0),
			Position = dim(1, -0.6, 0, 0.6),
			ZIndex = 3,
		})
		Kit.titre(
			f,
			Donnees.nomOeuf(e.eggId),
			1.3,
			{ Position = dim(0, 0.6, 0, hv + 0.5), Size = dim(1, -1.2, 0, 1.7) },
			{
				ajuste = true,
				x = Enum.TextXAlignment.Center,
			}
		)
		if pret then
			Kit.bouton(f, "Faire éclore !", {
				cle = "Eclore_" .. i,
				c = "jaune",
				i = "egg",
				t = if tel then 1.2 else 1.5,
				gros = not tel,
			}, {
				Position = dim(0, 0.8, 1, if tel then -3.5 else -4.8),
				Size = dim(1, -1.6, 0, if tel then 3 else 4.1),
			}, function()
				ctx.envoyer("HatchReady")
				ctx.fermer()
			end)
		else
			local z = Kit.zone(f, { Position = dim(0, 0.9, 0, hv + 2.5), Size = dim(1, -1.8, 0, 1.7) })
			local ic = Kit.icone(z, "day", 1.7)
			local _, remplir =
				Kit.jauge(z, 0, hex("29b6f6"), { Position = dim(0, 2.1, 0.5, -0.5), Size = dim(1, -7.2, 0, 1) })
			local reste = Kit.texte(
				z,
				"",
				{ t = 1.2, police = "gras", x = Enum.TextXAlignment.Right, ajuste = true },
				{ Name = "Reste", Position = dim(1, -4.8, 0, 0), Size = dim(0, 4.8, 1, 0) }
			)
			local nuitAvant: boolean? = nil
			ctx.vif(function()
				local t0 = Donnees.maintenant()
				reste.Text = Donnees.duree((e.readyAt or t0) - t0)
				local debut = e.startedAt or t0
				remplir((t0 - debut) / math.max(1, (e.readyAt or t0) - debut))
				local nuit = Donnees.jourNuit()
				if nuit ~= nuitAvant then
					nuitAvant = nuit
					ic:Destroy()
					ic = Kit.icone(z, if nuit then "night" else "day", 1.7)
				end
			end)
			if not tel then
				Kit.texte(
					f,
					"La nuit, l'incubation va deux fois plus vite",
					{ t = 0.95, couleur = Kit.SOURD, ajuste = true, x = Enum.TextXAlignment.Center },
					{ Position = dim(0, 0.6, 1, -2), Size = dim(1, -1.2, 0, 1.4) }
				)
			end
		end
	end
	-- réserve
	local y = hi + 1
	Kit.titre(c, "En réserve", 1.35, { Position = dim(0, 0.2, 0, y + 0.3) })
	Kit.puce(c, Donnees.pluriel(#reserve, "œuf"), nil, { t = 0.95 }, { Position = dim(0, 8.7, 0, y + 0.2) })
	if #reserve > 1 then
		Commun.suivant(
			c,
			"TriOeufs",
			"tri",
			if etat.triOeufs then "Récents" else "Rareté",
			en(ctx.l - 10, y, 10, 2.5),
			function()
				etat.triOeufs = not etat.triOeufs
				ctx.refaire()
			end
		)
	end
	if etat.triOeufs then
		table.sort(reserve, function(a, b)
			return (tonumber(a.uid) or 0) > (tonumber(b.uid) or 0)
		end)
	end
	y += 3
	local z = Kit.defile(c, en(0, y, ctx.l, ctx.h - y))
	z.Name = "Reserve"
	z.ScrollingDirection = Enum.ScrollingDirection.X
	z.HorizontalScrollBarInset = Enum.ScrollBarInset.None
	if #reserve == 0 then
		Commun.libre(c, en(0.3, y + 0.2, ctx.l - 0.6, ctx.h - y - 0.4), "Aucun œuf en réserve")
		return
	end
	local lc, hc = (ctx.l - 3 * 0.9 - 0.6) / 4, ctx.h - y - 1
	for i, o in reserve do
		local e = o.e
		local nom, image = Donnees.oeuf(e.eggId)
		local b = creer("TextButton", nil, {
			Text = "",
			Position = dim(0, 0.3 + (i - 1) * (lc + 0.9), 0, 0.3),
			Size = dim(0, lc, 0, hc),
		})
		Kit.coin(b, 1)
		Kit.contour(b, 0.2, Kit.RARETE[e.rarityHint])
		Kit.image(b, image, { Position = dim(0, -0.1, 0.5, -hc * 0.55), Size = dim(0, hc * 1.1, 0, hc * 1.1) })
		local tx = hc * 1.02
		Kit.titre(
			b,
			nom,
			1.1,
			{ Position = dim(0, tx, 0.5, -1.7), Size = dim(1, -tx - 0.5, 0, 1.5) },
			{ ajuste = true }
		)
		local r = Kit.zone(b, { Position = dim(0, tx, 0.5, 0.2), Size = dim(1, -tx - 0.5, 0, 1.6) })
		Kit.ligne(r, 0.4)
		Cartes.rarete(r, e.rarityHint, 0.85, { LayoutOrder = 1 })
		if e.guaranteedMutation then
			Cartes.mutation(r, e.guaranteedMutation, 0.85, { LayoutOrder = 2 })
		else
			Kit.texte(r, Donnees.taille(e.size), { t = 0.95, couleur = Kit.SOURD }, { LayoutOrder = 2 })
		end
		Kit.cliquable(b, "Reserve_" .. o.uid, function()
			ctx.envoyer("PlaceEgg", o.uid)
		end)
		b.Parent = z
	end
	z.CanvasSize = dim(0, #reserve * (lc + 0.9) - 0.3, 0, 0)
end

return Ecran
