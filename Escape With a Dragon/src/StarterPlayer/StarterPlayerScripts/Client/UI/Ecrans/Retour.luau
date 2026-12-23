--!strict
-- Écran 15 : « Content de te revoir ! ». Affiche le récapitulatif calculé par OfflineService (etat.resume).
local UI = script.Parent.Parent
local GameConfig = require(game.ReplicatedStorage.Shared.Config.GameConfig)
local Donnees = require(UI.Donnees)
local Fenetre = require(UI.Fenetre)
local Kit = require(UI.Kit)
local dim, en = Kit.dim, Kit.en
local hex = Color3.fromHex

local Ecran = {
	titre = "Content de te revoir !",
	icone = "day",
	couleur = "roll",
	centre = true,
	taille = { PC = { 58, 42 }, Tablet = { 58, 42 }, Phone = { 58, 35 }, Console = { 58, 42 } },
}

function Ecran.signature(_s: { [string]: any }, _etat: { [string]: any }): string
	return ""
end
function Ecran.droite(_ctx: Fenetre.Ctx, _p: Frame) end

local function duree(s: number): string
	s = math.floor(s)
	if s >= 3600 then
		return string.format("%d h %02d min", s // 3600, (s % 3600) // 60)
	end
	return math.max(1, s // 60) .. " min"
end

function Ecran.construire(ctx: Fenetre.Ctx)
	local s, c = ctx.s, ctx.corps
	local tel = Kit.tel()
	local r = ctx.etat.resume
		or { awaySeconds = 0, countedSeconds = 0, money = 0, orbs = 0, orbsSold = 0, eggsReady = 0, eggsPending = 0 }
	local plafond = r.countedSeconds < r.awaySeconds - 1
	Kit.texte(
		c,
		string.format(
			"Tes dragons ont travaillé %s sans toi, à %s de leur rythme%s.",
			duree(r.countedSeconds),
			Donnees.pct(GameConfig.Offline.Efficiency),
			if plafond then " (maximum " .. duree(GameConfig.Offline.MaxSeconds) .. ")" else ""
		),
		{ t = 1.15, ajuste = true, x = Enum.TextXAlignment.Center },
		en(0, 0, ctx.l, 1.7)
	)
	local hb, hs = 4.2, if tel then 4.2 else 5
	local y, e = 2.4, if tel then 0.6 else 0.9
	local hv = ctx.h - y - hb - hs - 2 * e
	local v = Kit.boite(c, en(0, y, ctx.l, hv), { fond = hex("ffc22e"), coin = 1.4, trait = 0.2 })
	v.ClipsDescendants = true
	Kit.rayons(v, hex("ffd96e"), 1)
	-- tes deux meilleurs dragons encadrent le montant
	local d = Donnees.dragons(s)
	table.sort(d, function(a, b)
		if (a.d.slot ~= nil) ~= (b.d.slot ~= nil) then
			return a.d.slot ~= nil
		end
		return if a.v.parMin ~= b.v.parMin then a.v.parMin > b.v.parMin else a.uid < b.uid
	end)
	local t = hv * 0.92
	for i = 1, math.min(2, #d) do
		if d[i].d.depart then
			continue -- apparence exclusive sans portrait dessiné : pas l'image d'un autre dragon
		end
		Kit.image(v, "D_" .. d[i].sp.id, {
			AnchorPoint = Vector2.new(i - 1, 1),
			Position = dim(i - 1, if i == 1 then -1 else 1, 1, 0.4),
			Size = dim(0, t, 0, t),
			ZIndex = 2,
		})
	end
	Kit.titre(
		v,
		"Argent gagné",
		1.5,
		{ Position = dim(0, 0, 0.5, if tel then -3.6 else -4.6), Size = dim(1, 0, 0, 2), ZIndex = 3 },
		{
			x = Enum.TextXAlignment.Center,
			ajuste = true,
		}
	)
	local m = Kit.zone(v, {
		Position = dim(0, 0, 0.5, if tel then -1.6 else -2.2),
		Size = dim(1, 0, 0, if tel then 4.4 else 6),
		ZIndex = 3,
	})
	Kit.ligne(m, 0.5, Enum.HorizontalAlignment.Center)
	Kit.icone(m, "coin", if tel then 3.6 else 4.6, { LayoutOrder = 1 })
	local montant = Kit.titre(
		m,
		Donnees.fmt(r.money),
		if tel then 3.6 else 4.8,
		{ LayoutOrder = 2, Name = "Montant" },
		{ contour = 0.36 }
	)
	if not Kit.reduit and r.money > 0 and not ctx.etat.compte then -- le montant grimpe à l'ouverture
		ctx.etat.compte = true
		task.spawn(function()
			local t0 = os.clock()
			while montant.Parent and os.clock() - t0 < 0.9 do
				local x = (os.clock() - t0) / 0.9
				montant.Text = Donnees.fmt(math.floor(r.money * (1 - (1 - x) ^ 3)))
				task.wait()
			end
			montant.Text = Donnees.fmt(r.money)
		end)
	end
	local _, _, poses = Donnees.production(s)
	local ls = (ctx.l - 1.6) / 3
	y += hv + e
	for i, x in
		{
			{ "orb", r.orbsSold, if r.orbsSold > 1 then "orbes vendues" else "orbe vendue" },
			{
				"egg",
				if r.eggsReady > 0 then r.eggsReady else r.eggsPending,
				if r.eggsReady > 0 then "prêts à éclore" else "en incubation",
			},
			{ "dragon", poses, "au travail" },
		} :: { { any } }
	do
		local f = Kit.bande(c, en((i - 1) * (ls + 0.8), y, ls, hs))
		local ti = hs - 1.6
		Kit.icone(f, x[1], ti, { Position = dim(0, 0.7, 0, 0.8) })
		Kit.titre(
			f,
			Donnees.fmt(math.floor(x[2])),
			1.5,
			{ Position = dim(0, ti + 1.3, 0.5, -1.9), Size = dim(1, -ti - 1.8, 0, 1.9) },
			{
				ajuste = true,
			}
		)
		Kit.texte(
			f,
			x[3],
			{ t = 0.95, couleur = Kit.SOURD, ajuste = true },
			{ Position = dim(0, ti + 1.3, 0.5, 0.1), Size = dim(1, -ti - 1.8, 0, 1.5) }
		)
	end
	y += hs + e
	Kit.bouton(
		c,
		"Continuer",
		{ cle = "Continuer", c = "vert", gros = true },
		en(0, y, ctx.l * 0.58 - 0.5, hb),
		ctx.fermer
	)
	Kit.bouton(
		c,
		"Voir mes œufs",
		{ cle = "VoirOeufs", c = "jaune", i = "egg", gros = true, t = 1.3 },
		en(ctx.l * 0.58 + 0.5, y, ctx.l * 0.42 - 0.5, hb),
		function()
			ctx.ouvrir("Oeufs")
		end
	)
	ctx.action("Y", function()
		ctx.ouvrir("Oeufs")
	end, "Voir mes œufs")
end

return Ecran
