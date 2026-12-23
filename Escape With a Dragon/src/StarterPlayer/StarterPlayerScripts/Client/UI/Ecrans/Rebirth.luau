--!strict
-- Écran 11 : Rebirth. Conditions, gain, ce qui est gardé et ce qui recommence (mêmes règles que RebirthService).
local UI = script.Parent.Parent
local GameConfig = require(game.ReplicatedStorage.Shared.Config.GameConfig)
local Commun = require(UI.Commun)
local Donnees = require(UI.Donnees)
local Fenetre = require(UI.Fenetre)
local Kit = require(UI.Kit)
local dim, en = Kit.dim, Kit.en
local hex = Color3.fromHex

local Ecran = {
	titre = "Rebirth",
	icone = "rebirth",
	couleur = "rebirth",
	taille = { PC = { 74, 45 }, Tablet = { 74, 45 }, Phone = { 74, 35 }, Console = { 74, 43 } },
}

function Ecran.signature(s: { [string]: any }, _etat: { [string]: any }): string
	return s.rebirths .. "|" .. s.productionSlots
end

function Ecran.construire(ctx: Fenetre.Ctx)
	local s, c = ctx.s, ctx.corps
	local tel = Kit.tel()
	local rb, base = GameConfig.Rebirth, GameConfig.Base
	local cout, places = Donnees.rebirth(s)
	local lg = (ctx.l - 1.1) * 0.488
	local v = Kit.boite(c, en(0, 0, lg, ctx.h), { fond = hex("ff8a1f"), coin = 1 })
	v.ClipsDescendants = true
	Kit.rayons(v, hex("ffb52e"), 1)
	-- audit F49 : le multiplicateur cachait la tête du phénix. La tête est en haut, bien visible ; le multiplicateur
	-- passe en bas, sur un voile sombre.
	local t = math.max(lg, ctx.h * 0.86) -- au moins la largeur du panneau : aucun bord coupé visible
	local portrait = Kit.image(v, "D_PhenixDraconique", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = dim(0.5, 0, 0, if tel then 0 else 0.4),
		Size = dim(0, t, 0, t),
		ZIndex = 2,
	})
	Kit.coin(portrait, 1)
	local hm = if tel then 6.2 else 8.6
	local voile = Kit.boite(v, {
		Name = "Voile",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = dim(1, 0, 0, hm + 2.4),
		ZIndex = 3,
	}, { fond = hex("3a0d05"), coin = 1 })
	Kit.creer("UIGradient", voile, {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.35, 0.3),
			NumberSequenceKeypoint.new(1, 0),
		}),
	})
	local bas = Kit.zone(v, {
		Name = "Multiplicateur",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = dim(1, 0, 0, hm),
		ZIndex = 4,
	})
	Kit.titre(bas, "Multiplicateur permanent", 1.25, {
		Size = dim(1, 0, 0, 1.6),
	}, { contour = 0.12, x = Enum.TextXAlignment.Center, ajuste = true })
	local m =
		Kit.zone(bas, { Position = dim(0, 0, 0, if tel then 1.6 else 2), Size = dim(1, 0, 0, if tel then 4 else 5.6) })
	Kit.ligne(m, if tel then 0.5 else 0.9, Enum.HorizontalAlignment.Center)
	local tm = if tel then 3.2 else 4.4
	local avant = 1 + s.rebirths * rb.MultiplierPerRebirth
	Kit.titre(m, "×" .. Donnees.net(avant), tm, { LayoutOrder = 1, Name = "Avant" }, { contour = 0.34 })
	Kit.versDroite(m, tm * 0.85, 2)
	Kit.titre(
		m,
		"×" .. Donnees.net(avant + rb.MultiplierPerRebirth),
		tm,
		{ LayoutOrder = 3, Name = "Apres" },
		{ contour = 0.34 }
	)

	-- conditions
	local x0, ld = lg + 1.1, ctx.l - lg - 1.1
	local hc = if tel then 8.2 else 10.4
	local f = Kit.bande(c, en(x0, 0, ld, hc))
	Kit.section(f, "Conditions", { Position = dim(0, 1, 0, if tel then 0.4 else 0.8) })
	local function ligne(y: number, texte: string): (TextLabel, Frame)
		local z = Kit.zone(f, { Position = dim(0, 1, 0, y), Size = dim(1, -2, 0, 1.8) })
		Kit.texte(z, texte, { t = 1.1, ajuste = true }, { Position = dim(0, 2.3, 0, 0), Size = dim(0.56, -2.3, 1, 0) })
		local l = Kit.texte(
			z,
			"",
			{ t = 1.1, police = "gras", ajuste = true, x = Enum.TextXAlignment.Right },
			{ Name = "Valeur", Position = dim(0.56, 0, 0, 0), Size = dim(0.44, 0, 1, 0) }
		)
		return l, z
	end
	local placesOk = s.productionSlots >= places
	local y1 = if tel then 2.4 else 3.2
	local l1, z1 = ligne(y1, places .. " habitats de dragons")
	l1.Text = s.productionSlots .. " / " .. places
	if placesOk then
		Kit.symbole(z1, "ok", 1.6, Kit.PLUS)
	else
		Kit.icone(z1, "dragon", 1.7)
	end
	local y2 = y1 + (if tel then 2 else 2.6)
	local l2, z2 = ligne(y2, "Argent")
	Kit.icone(z2, "coin", 1.7)
	local _, remplir =
		Kit.jauge(f, 0, Kit.BOUTONS.jaune[1], { Position = dim(0, 1, 0, y2 + 2), Size = dim(1, -2, 0, 1.05) })

	-- gardé / recommencé
	local hb = 4.2
	local yk = hc + 0.8
	local hk = ctx.h - yk - hb - 0.8
	local lk = (ld - 0.8) / 2
	local grand = not tel and hk > 19
	local achetees = math.max(0, s.productionSlots - base.StartingProductionSlots)
	for i, x in
		{
			{
				"Tu gardes",
				Kit.PLUS,
				"ok",
				{
					"Dragons, niveaux, mutations",
					"Lézards et œufs",
					"Index et ses bonus",
					"Améliorations du panneau",
				},
			},
			{
				"Tu recommences",
				Kit.MOINS,
				"tour",
				{
					"Ton argent",
					"Tes habitats achetés" .. (if achetees > 0 then " (" .. achetees .. ")" else ""),
					-- phrases courtes : sur un petit téléphone, elles descendaient à 8 pixels
					"Habitats "
						.. Donnees.pct(base.SlotRebirthPriceIncrease)
						.. " plus chers",
					"Lézards plus chers à adopter", -- GameConfig.Roll.PrixParRenaissance : jamais annoncé avant
				},
			},
		} :: { { any } }
	do
		local k = Kit.boite(c, en(x0 + (i - 1) * (lk + 0.8), yk, lk, hk), { coin = 0.8 })
		k.Name = if i == 1 then "Garde" else "Recommence"
		Kit.marge(k, if tel then 0.6 else 0.9, if tel then 0.5 else 0.9)
		Kit.pile(k, if tel then 0.15 else 0.45)
		Kit.titre(k, x[1], if grand then 1.5 else 1.3, { LayoutOrder = 0 }, { couleur = x[2] })
		for j, texte in x[4] do
			local hz = if tel then 1.75 elseif grand then 3.3 else 2.5
			local z = Kit.zone(k, { LayoutOrder = j, Size = dim(1, 0, 0, hz) })
			Kit.symbole(z, x[3], if grand then 1.35 else 1.1, x[2], { Position = dim(0, 0, 0, 0.1) })
			-- audit F145 / F152 : sans retour à la ligne, Roblox coupe aussi la réduction du texte : sur téléphone la
			-- dernière ligne sortait de sa carte
			local xt = if grand then 1.9 else 1.6
			Kit.texte(z, texte, { t = if grand then 1.2 else 1, ajuste = true }, {
				Position = dim(0, xt, 0, 0),
				Size = dim(1, -xt, 1, 0),
				TextYAlignment = Enum.TextYAlignment.Top,
			})
		end
	end

	-- bouton
	local bouton: Kit.Bouton
	local function lancer()
		local argent = ctx.s.money
		if ctx.s.productionSlots < places then
			Commun.confirmer(
				ctx,
				"Il manque des habitats",
				"rebirth",
				"Débloque " .. places .. " habitats avant ton Rebirth. Tu en as " .. ctx.s.productionSlots .. ".",
				"Améliorations",
				"vert",
				function()
					ctx.ouvrir("Ameliorations")
				end,
				nil,
				"Plus tard"
			)
		elseif argent < cout then
			Commun.tropCher(ctx, cout, "pour ce Rebirth.")
		else
			Commun.confirmer(
				ctx,
				"Faire ton Rebirth ?",
				"rebirth",
				"Tu perds "
					.. Donnees.fmt(argent)
					.. " pièces et "
					.. Donnees.pluriel(achetees, "habitat")
					.. ". Tes ventes passent à ×"
					.. Donnees.net(avant + rb.MultiplierPerRebirth)
					.. " pour toujours.",
				"Rebirth !",
				"jaune",
				function()
					ctx.envoyer("Rebirth")
					ctx.fermer()
				end
			)
		end
	end
	bouton = Kit.bouton(
		c,
		"",
		{ cle = "Rebirth", c = "gris", gros = true, t = if tel then 1.3 else 1.5 },
		en(x0, ctx.h - hb, ld, hb),
		lancer
	)
	local etatB = ""
	ctx.vif(function(x)
		l2.Text = Donnees.fmt(x.money) .. " / " .. Donnees.fmt(cout)
		remplir(x.money / cout)
		local e, texte = "ok", "Faire mon Rebirth"
		if not placesOk then
			e, texte = "places", "Débloque " .. places .. " habitats"
		elseif x.money < cout then
			e, texte = "argent", "Il te manque " .. Donnees.fmt(cout - x.money)
		end
		bouton.texte(texte)
		if e ~= etatB then
			etatB = e
			bouton.couleur(if e == "ok" then "jaune" else "gris")
			bouton.icone(if e == "ok" then "rebirth" else "cad")
		end
	end)
	ctx.action("Y", lancer, "Faire mon Rebirth")
end

return Ecran
