--!strict
-- Écran 12 : les huit améliorations, par 1, par 5 ou au maximum. Le serveur recalcule chaque prix.
local UI = script.Parent.Parent
local GameConfig = require(game.ReplicatedStorage.Shared.Config.GameConfig)
local Commun = require(UI.Commun)
local Donnees = require(UI.Donnees)
local Fenetre = require(UI.Fenetre)
local Kit = require(UI.Kit)
local dim, en, creer = Kit.dim, Kit.en, Kit.creer
local hex = Color3.fromHex

local Ecran = { titre = "Améliorations", icone = "upgrade", couleur = "ameliorations" }

-- id, icône, nom, couleur du fond
local LISTE = {
	{ "OrbSellValue", "orb", "Valeur des orbes", "29b6f6" },
	{ "LizardHarvestSpeed", "speed", "Vitesse des lézards", "12a474" },
	{ "LizardSlots", "lizard", "Lézards actifs", "7fd35a" },
	{ "ProductionSlots", "dragon", "Dragons producteurs", "ff8d6b" },
	{ "Strength", "strength", "Force", "ff9aa3" },
	{ "Speed", "speed", "Vitesse du joueur", "ffd75c" },
	{ "RollLuck", "sparkle", "Chance de Roll", "58cfc0" },
	{ "RollSlots", "roll", "Stations de Roll", "ffc27a" },
} :: { { string } }

local function valeur(id: string, n: number): string
	local u = GameConfig.Upgrades[id]
	if id == "LizardSlots" then
		return tostring(GameConfig.Lizards.StartingActiveSlots + n)
	elseif id == "ProductionSlots" then
		return tostring(GameConfig.Base.StartingProductionSlots + n)
	elseif id == "RollSlots" then
		return tostring(GameConfig.Roll.StartingRollSlots + n)
	elseif id == "RollLuck" then
		return "Niv. " .. n
	elseif u.Unit == "%" then
		return "+" .. math.floor(n * u.PerLevel * 100 + 0.5) .. " %"
	end
	return "+" .. Donnees.net(n * u.PerLevel)
end
-- l'avantage concret (phase 6)
local function avantage(id: string, n: number, s: any): string
	local u = GameConfig.Upgrades[id]
	local function bonus(stat: string): number -- Index + compagnons, comme le serveur
		return 1 + ((s.indexBonus or {})[stat] or 0) + ((s.companionBonus or {})[stat] or 0)
	end
	if id == "Strength" then
		return "Œuf porté sans ralentir : " .. Donnees.net((5 + n * u.PerLevel) * bonus("strength") * 0.5) .. " kg"
	elseif id == "Speed" then
		return "Tu cours à " .. Donnees.net((GameConfig.Player.BaseWalkSpeed + n * u.PerLevel) * bonus("speed"))
	elseif id == "RollLuck" then
		return "Raretés hautes : +" .. math.floor(n * GameConfig.Roll.LuckPerLevel * 100 + 0.5) .. " % par rang"
	elseif id == "OrbSellValue" then
		return "Chaque orbe vendue rapporte plus"
	elseif id == "LizardHarvestSpeed" then
		return "Tes lézards livrent plus vite"
	elseif id == "LizardSlots" then
		return "Plus de lézards au travail"
	elseif id == "ProductionSlots" then
		return "Une dalle de plus pour un dragon"
	end
	return "Un Roll de plus en même temps"
end

function Ecran.signature(s: { [string]: any }, etat: { [string]: any }): string
	local l = { tostring(etat.quantite or 1), tostring(s.rebirths) }
	for _, x in LISTE do
		table.insert(l, tostring((Donnees.amelioration(s, x[1]))))
	end
	return table.concat(l, "|")
end

function Ecran.droite(ctx: Fenetre.Ctx, p: Frame)
	Kit.segments(
		p,
		"Quantite",
		{ { 1, "×1" }, { 5, "×5" }, { 99, "Max" } },
		ctx.etat.quantite or 1,
		{ LayoutOrder = 1 },
		function(v)
			ctx.etat.quantite = v
			ctx.refaire()
		end
	)
	Commun.bourse(ctx, p)
end

function Ecran.construire(ctx: Fenetre.Ctx)
	local s, etat, c = ctx.s, ctx.etat, ctx.corps
	local tel = Kit.tel()
	local e = if tel then 0.6 else 0.9
	local l, h = (ctx.l - 3 * e) / 4, (ctx.h - e) / 2
	local hb = if tel then 8.1 else 11.3
	for i, x in LISTE do
		local id = x[1]
		local n, max = Donnees.amelioration(s, id)
		local f = Kit.boite(c, en((i - 1) % 4 * (l + e), (i - 1) // 4 * (h + e), l, h), { coin = 1.3, trait = 0.2 })
		f.Name = "Carte_" .. id
		local couleur = hex(x[4])
		local v =
			creer("TextButton", nil, { Text = "", Position = dim(0, 0.1, 0, 0.1), Size = dim(1, -0.2, 0, h - hb) })
		Kit.coin(v, 1.2)
		Kit.contour(v, 0.15)
		creer("UIGradient", v, { Rotation = 80, Color = ColorSequence.new(Kit.eclaircir(couleur, 0.25), couleur) })
		Kit.ecailles(v, 1.2, 0.3)
		local ti = math.min(if tel then 4 else 8, h - hb - 0.8)
		Kit.icone(v, x[2], ti, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) })
		Kit.plaque(
			v,
			n .. " / " .. max,
			Kit.ENCRE,
			Kit.BLANC,
			1,
			{ AnchorPoint = Vector2.new(1, 0), Position = dim(1, -0.5, 0, 0.5) }
		)
		Kit.cliquable(v, "Info_" .. id, function()
			ctx.notifier("Info", x[3] .. " : " .. avantage(id, n, s))
		end)
		v.Parent = f
		local y = h - hb + (if tel then 0.4 else 0.6)
		Kit.titre(
			f,
			x[3],
			1.3,
			{ Position = dim(0, 0.5, 0, y), Size = dim(1, -1, 0, 1.75) },
			{ ajuste = true, x = Enum.TextXAlignment.Center }
		)
		y += if tel then 1.8 else 2
		local z = Kit.zone(f, { Position = dim(0, 0, 0, y), Size = dim(1, 0, 0, 1.7) })
		Kit.ligne(z, 0.4, Enum.HorizontalAlignment.Center)
		Kit.texte(z, valeur(id, n), { t = 1.2, couleur = Kit.SOURD }, { LayoutOrder = 1, Name = "Avant" })
		local apres: TextLabel? = nil
		if n < max then
			Kit.symbole(z, "fd", 1.1, nil, { LayoutOrder = 2 })
			apres = Kit.texte(
				z,
				valeur(id, n + 1),
				{ t = 1.2, police = "gras", couleur = Kit.PLUS },
				{ LayoutOrder = 3, Name = "Apres" }
			)
		end
		local effet: TextLabel? = nil
		if not tel then
			effet = Kit.texte(
				f,
				avantage(id, math.min(max, n + 1), s),
				{ t = 0.92, couleur = Kit.SOURD, ajuste = true, x = Enum.TextXAlignment.Center },
				{ Position = dim(0, 0.5, 0, y + 1.9), Size = dim(1, -1, 0, 1.35) }
			)
		end
		local pb =
			{ Position = dim(0, 0.8, 1, if tel then -3.5 else -4.3), Size = dim(1, -1.6, 0, if tel then 3 else 3.5) }
		if n >= max then
			Kit.bouton(f, "Maximum", { cle = "Acheter_" .. id, c = "gris", i = "ok" }, pb, function()
				ctx.notifier("Info", "Niveau maximal atteint")
			end)
			continue
		end
		local quantite, cout = Donnees.achats(s, id, etat.quantite or 1)
		local b: Kit.Bouton
		b = Kit.bouton(f, "", { cle = "Acheter_" .. id, c = "vert", prix = Donnees.fmt(cout) }, pb, function()
			local q, total = Donnees.achats(ctx.s, id, etat.quantite or 1)
			if ctx.s.money >= total then
				ctx.envoyer("BuyUpgrade", id, q)
			else
				Commun.tropCher(ctx, total, "pour cette amélioration.")
			end
		end)
		local avant: boolean?, qAvant = nil, 0
		ctx.vif(function(t)
			quantite, cout = Donnees.achats(t, id, etat.quantite or 1)
			local ok = t.money >= cout
			if ok ~= avant then
				avant = ok
				b.couleur(if ok then "vert" else "gris")
				b.icone(if ok then nil else "cad")
				b.o:SetAttribute("Abordable", ok)
			end
			if quantite ~= qAvant then
				qAvant = quantite
				b.prix(Donnees.fmt(cout))
				b.texte(if quantite > 1 then "+" .. quantite else "")
				if apres then
					apres.Text = valeur(id, n + quantite)
				end
				if effet then
					effet.Text = avantage(id, n + quantite, t)
				end
			end
		end)
	end
end

return Ecran
