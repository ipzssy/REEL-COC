--!strict
-- Écran 9 : les cinq selles, leurs bonus réels et les corps compatibles.
local UI = script.Parent.Parent
local Shared = game.ReplicatedStorage.Shared
local Catalog = require(Shared.Catalog)
local GameConfig = require(Shared.Config.GameConfig)
local Vol = require(Shared.Config.Vol)
local DragonRoles = require(Shared.Logic.DragonRoles)
local Commun = require(UI.Commun)
local Donnees = require(UI.Donnees)
local Fenetre = require(UI.Fenetre)
local Kit = require(UI.Kit)
local dim, creer = Kit.dim, Kit.creer

local Ecran = { titre = "Selles", icone = "mount", couleur = "selles", groupe = "dragons" }
local FONDS =
	{ Cuir = "e9c08f", Voltige = "9fd0ff", Ondine = "8ce8dc", Course = "ff9d94", Royale = "ffd75c" } :: { [string]: string }

function Ecran.signature(s: { [string]: any }, _etat: { [string]: any }): string
	local l = {}
	for id in s.saddles or {} do
		table.insert(l, id)
	end
	table.sort(l)
	local _, m = Donnees.monture(s)
	return (s.saddle or "") .. "|" .. table.concat(l, ",") .. (if m then m.species else "")
end

function Ecran.construire(ctx: Fenetre.Ctx)
	local s, c = ctx.s, ctx.corps
	local tel = Kit.tel()
	local n = #GameConfig.Saddles
	local l = (ctx.l - (n - 1) * 0.9) / n
	local _, m = Donnees.monture(s)
	local possede = s.saddles or {}
	for i, z in GameConfig.Saddles do
		local a = possede[z.id] == true
		local eq = a and s.saddle == z.id
		local f = Kit.boite(c, {
			Name = "Cadre_" .. z.id,
			Position = dim(0, (i - 1) * (l + 0.9), 0, 0.3),
			Size = dim(0, l, 0, ctx.h - 0.5),
		}, { coin = 1.4, trait = if eq then 0.42 else 0.2, couleur = if eq then Kit.BOUTONS.vert[1] else nil })
		local hs = if tel then 5.4 else 6.3
		local hc = if tel then 2.7 else 4.4
		local hi = ctx.h - 0.5 - 2.4 - hs - hc - 3.3 - 3.2
		local fond = Color3.fromHex(FONDS[z.id] or "dfeaf6")
		local v = Kit.boite(
			f,
			{ Position = dim(0, 0.75, 0, 0.75), Size = dim(1, -1.5, 0, hi) },
			{ coin = 1, trait = 0.16 }
		)
		creer("UIGradient", v, { Rotation = 80, Color = ColorSequence.new(Kit.eclaircir(fond, 0.35), fond) })
		Kit.ecailles(v, 1, 0.3)
		Kit.image(v, "S_" .. z.id, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1.05, 1.05),
			SizeConstraint = if hi < l - 1.5 then Enum.SizeConstraint.RelativeYY else Enum.SizeConstraint.RelativeXX,
		})
		local y = hi + 1.2
		Kit.titre(
			f,
			z.name,
			1.35,
			{ Position = dim(0, 0.6, 0, y), Size = dim(1, -1.2, 0, 1.8) },
			{ ajuste = true, x = Enum.TextXAlignment.Center }
		)
		y += 2
		local p = Kit.puits(f, { Position = dim(0, 0.75, 0, y), Size = dim(1, -1.5, 0, hs) })
		Kit.marge(p, 0.6, 0.2)
		Kit.pile(p, 0.1, Enum.VerticalAlignment.Center)
		Kit.stat(p, 1, "speedPlayer", "Vitesse", "+" .. Donnees.pct(z.speed))
		Kit.stat(p, 2, "strength", "Force", if z.strength > 0 then "+" .. Donnees.pct(z.strength) else "0")
		-- « Plané : Oui / Non » datait d'avant le vrai vol : toutes les selles volent, leur vitesse en l'air diffère
		local air = Vol.Selles[z.id]
		Kit.stat(p, 3, "speed", "En vol", if air then "+" .. Donnees.pct(air.vol - 1) else "0")
		y += hs + 0.2
		local noms = {}
		for _, a2 in z.archetypes do
			table.insert(noms, Donnees.nom(a2))
		end
		local va = m ~= nil and DragonRoles.fits(z :: any, Catalog.Dragons[m.species].archetype)
		local t = Kit.texte(
			f,
			if z.archetypes[1] == "*"
				then "Tous les dragons montables"
				elseif tel and #noms > 3 then #noms .. " types de corps"
				else table.concat(noms, ", "),
			{ t = 0.95, couleur = if va then Kit.PLUS else Kit.SOURD, x = Enum.TextXAlignment.Center },
			{
				Name = "Corps",
				Position = dim(0, 0.5, 0, y),
				AutomaticSize = Enum.AutomaticSize.None,
				Size = dim(1, -1, 0, hc),
				TextWrapped = true,
				TextScaled = true,
			}
		)
		creer("UITextSizeConstraint", t, { MaxTextSize = Kit.corps(0.95) })
		local pb = { Position = dim(0, 0.75, 1, -4), Size = dim(1, -1.5, 0, 3.3) }
		if eq then
			Kit.bouton(f, "Équipée", { cle = "Selle_" .. z.id, c = "vert", i = "ok" }, pb, function()
				ctx.notifier("Info", z.name .. " est déjà équipée")
			end)
		elseif a then
			Kit.bouton(f, "Équiper", { cle = "Selle_" .. z.id, c = "bleu" }, pb, function()
				ctx.envoyer("EquipSaddle", z.id)
			end)
		else
			Commun.achat(ctx, f, { cle = "Selle_" .. z.id, c = "jaune" }, pb, z.price, "pour cette selle.", function()
				ctx.envoyer("BuySaddle", z.id)
			end)
		end
	end
end

return Ecran
