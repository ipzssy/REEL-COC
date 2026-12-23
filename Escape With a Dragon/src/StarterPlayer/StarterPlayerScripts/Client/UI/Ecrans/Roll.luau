--!strict
-- Écran 6 : Roll de lézards. Tirage et chances viennent du serveur ; ici on les montre.
local UI = script.Parent.Parent
local Shared = game.ReplicatedStorage.Shared
local Catalog = require(Shared.Catalog)
local GameConfig = require(Shared.Config.GameConfig)
local Net = require(Shared.Net)
local Commun = require(UI.Commun)
local Cartes = require(UI.Cartes)
local Donnees = require(UI.Donnees)
local Fenetre = require(UI.Fenetre)
local Kit = require(UI.Kit)
local dim, en, creer = Kit.dim, Kit.en, Kit.creer
local hex = Color3.fromHex

local Ecran = { titre = "Roll de lézards", icone = "roll", couleur = "roll", groupe = "lezards" }
local R = GameConfig.Roll

local chances: { [string]: number }? = nil
local chancesPour = ""
local function cleChance(s: { [string]: any }): string
	return string.format(
		"%d|%.3f|%.3f",
		s.upgrades.RollLuck or 0,
		if s.indexBonus then s.indexBonus.luck else 0,
		if s.companionBonus then s.companionBonus.luck else 0
	)
end
local function stations(s: { [string]: any }): number
	return math.min(R.MaxRollSlots, R.StartingRollSlots + (s.upgrades.RollSlots or 0))
end

function Ecran.signature(s: { [string]: any }, etat: { [string]: any }): string
	local n = etat.station or 1
	local cur = s.rollSlots[tostring(n)]
	local prises = {}
	for i = 1, R.MaxRollSlots do
		table.insert(prises, if s.rollSlots[tostring(i)] then "1" else "0")
	end
	return table.concat({
		n,
		stations(s),
		if cur then cur.lizard .. cur.rolledAt else "",
		cleChance(s),
		tostring(chances ~= nil),
		table.concat(prises),
	}, "|")
end

function Ecran.construire(ctx: Fenetre.Ctx)
	local s, etat, c = ctx.s, ctx.etat, ctx.corps
	local tel = Kit.tel()
	local nb = stations(s)
	local n = math.clamp(etat.station or 1, 1, nb)
	etat.station = n
	local cur = s.rollSlots[tostring(n)]
	local sp = cur and Catalog.Lizards[cur.lizard]
	if chancesPour ~= cleChance(s) then
		chancesPour, chances = cleChance(s), nil
		task.spawn(function()
			local ok, r = pcall(function()
				return Net.func("GetCatalogOdds"):InvokeServer("Lizards")
			end)
			if ok and type(r) == "table" then
				chances = r
				ctx.refaire()
			else
				chancesPour = "" -- nouvel essai à la prochaine ouverture
			end
		end)
	end

	local lf = 21
	local lg = ctx.l - lf - 1.1
	local hb = if tel then 5 else 6.6
	local couleur = if sp then Kit.RARETE[sp.rarity] else hex("7fb2dd")
	local v = Kit.boite(c, en(0, 0, lg, ctx.h - hb), { fond = couleur, coin = 1.4, trait = 0.2 })
	v.ClipsDescendants = true
	Kit.rayons(v, Kit.eclaircir(couleur, 0.62), 1)
	local hv = ctx.h - hb
	local t = hv * (if tel then 0.8 else 0.82)
	local bas = if tel then -1 else -0.7
	-- socle sous les pattes : les portraits ont leurs pattes vers le tiers bas de l'image
	-- (seulement sous un lézard : vide, il ressemblait à une barre de progression vide)
	local socle: { Color3 } = if sp and cur then { Kit.assombrir(couleur, 0.55), Kit.BLANC } else {}
	for i, x in socle do
		local e = creer("Frame", v, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = dim(0.5, 0, 1, bas - t * 0.3 + (if i == 1 then 0.5 else 0)),
			Size = dim(0, if tel then 20 else 26, 0, if tel then 3.6 else 5),
			BackgroundColor3 = x,
			ZIndex = i + 1,
		})
		creer("UICorner", e, { CornerRadius = UDim.new(0.5, 0) })
		Kit.contour(e, 0.2)
	end
	if sp and cur then
		local i = Kit.image(v, "L_" .. sp.id, {
			Name = "Lezard",
			AnchorPoint = Vector2.new(0.5, 1),
			Position = dim(0.5, 0, 1, bas),
			Size = dim(0, t, 0, t),
			ZIndex = 4,
		})
		if etat.vu ~= n .. "|" .. cur.rolledAt then -- nouveau tirage : il surgit
			etat.vu = n .. "|" .. cur.rolledAt
			if not Kit.reduit then
				local e = creer("UIScale", i, { Scale = 0.25 })
				Kit.anime(e, 0.45, { Scale = 1 }, Enum.EasingStyle.Back)
			end
		end
		Cartes.rarete(v, sp.rarity, 1.15, { Position = dim(0, 1.1, 0, 1), ZIndex = 5 })
		local d = Kit.zone(v, {
			AnchorPoint = Vector2.new(1, 0),
			Position = dim(1, -1, 0, 1),
			Size = dim(0, 14, 0, 10),
			ZIndex = 5,
		})
		Kit.pile(d, 0.4, nil, Enum.HorizontalAlignment.Right)
		Kit.puce(d, "Vitesse " .. Donnees.net(sp.moveSpeed), "speedLizard", { t = 1.05 }, { LayoutOrder = 1 })
		Kit.puce(d, "Porte × " .. sp.capacity, "orb", { t = 1.05 }, { LayoutOrder = 2 })
		if chances and chances[sp.id] then
			Kit.puce(d, "Chance " .. Donnees.chance(chances[sp.id]), "sparkle", { t = 1.05 }, { LayoutOrder = 3 })
		end
	else
		Kit.titre(v, "?", if tel then 8 else 13, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = dim(0.5, 0, 0.42, 0),
			ZIndex = 4,
		}, { contour = 0.5 })
	end
	Kit.titre(v, if sp then sp.name else "Quel lézard va arriver ?", if tel then 1.9 else 2.5, {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = dim(0.5, 0, 1, if sp and not tel then -1.5 else -0.4),
		Size = dim(1, -2, 0, if tel then 2.4 else 3.1),
		ZIndex = 5,
	}, { contour = 0.2, ajuste = true, x = Enum.TextXAlignment.Center })
	if sp and not tel then
		Kit.texte(v, sp.description, {
			t = 1,
			contour = 0.1,
			ajuste = true,
			x = Enum.TextXAlignment.Center,
		}, {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = dim(0.5, 0, 1, -0.3),
			Size = dim(1, -2, 0, 1.3),
			ZIndex = 5,
		})
	end

	-- actions
	local y = ctx.h - hb + 0.7
	local function lancer()
		ctx.envoyer("RollLizard", n)
	end
	local attente = 0
	local function reste(): number
		return if cur
			then math.max(0, math.ceil(R.RerollCooldownSeconds - (Donnees.maintenant() - cur.rolledAt)))
			else 0
	end
	local relance: Kit.Bouton
	local function clic()
		if reste() > 0 then
			ctx.notifier("Info", "Prochain lancer dans " .. reste() .. " s")
		else
			lancer()
		end
	end
	if sp and cur then
		local tb = if tel then 1.3 else 1.5
		Commun.achat(
			ctx,
			c,
			{ texte = "Adopter", cle = "Adopter", gros = true, t = tb },
			en(0, y, lg * 0.565 - 0.4, 4.2),
			sp.price,
			"pour ce lézard.",
			function()
				ctx.envoyer("BuyRolledLizard", n)
			end
		)
		relance = Kit.bouton(
			c,
			"Relancer",
			{ cle = "Relancer", c = "jaune", i = "roll", gros = true, t = tb },
			en(lg * 0.565 + 0.4, y, lg * 0.435 - 0.4, 4.2),
			clic
		)
		attente = -1
		ctx.vif(function()
			local r = reste()
			if r ~= attente then
				attente = r
				relance.texte(if r > 0 then "Relancer (" .. r .. " s)" else "Relancer")
				relance.couleur(if r > 0 then "gris" else "jaune")
			end
		end)
	else
		Kit.bouton(c, "Lancer le Roll (gratuit)", {
			cle = "Lancer",
			c = "jaune",
			i = "roll",
			gros = true,
			t = if tel then 1.4 else 1.6,
		}, en(0, y, lg, 4.2), lancer)
	end
	ctx.action("Y", clic, if sp and cur then "Relancer" else "Lancer le Roll")
	if not tel then
		Kit.texte(
			c,
			"Le Roll est gratuit : un lancer toutes les " .. R.RerollCooldownSeconds .. " secondes par station.",
			{ t = 0.95, couleur = Kit.SOURD, ajuste = true, x = Enum.TextXAlignment.Center },
			en(0, ctx.h - 1.3, lg, 1.3)
		)
	end

	-- chances par rareté et stations
	local f = Kit.boite(c, en(lg + 1.1, 0, lf, ctx.h), { coin = 1.3, trait = 0.17, couleur = Kit.TRAIT })
	Kit.titre(f, "Tes chances", 1.4, { Position = dim(0, 0.9, 0, 0.6) })
	Kit.texte(
		f,
		"Chance de Roll niveau " .. (s.upgrades.RollLuck or 0),
		{ t = 0.95, couleur = Kit.SOURD },
		{ Position = dim(0, 0.9, 0, 2.3) }
	)
	local hs = 5.7
	local zone =
		Kit.defile(f, { Name = "Chances", Position = dim(0, 0.9, 0, 4), Size = dim(1, -1.3, 1, -(4 + hs + 0.4)) })
	local liste = Kit.pile(zone, 0.28)
	local par: { [string]: number } = {}
	local connues: { [string]: number } = chances or {}
	for id, p in connues do
		local l = Catalog.Lizards[id]
		if l then
			par[l.rarity] = (par[l.rarity] or 0) + p
		end
	end
	if not chances then
		Kit.texte(zone, "Chargement des chances…", { t = 1, couleur = Kit.SOURD })
	end
	for i, r in Catalog.RarityList do
		if par[r.id] then
			local lig = creer("Frame", zone, {
				Name = "Chance_" .. r.id,
				LayoutOrder = i,
				Size = dim(1, -0.7, 0, 2.05),
				BackgroundColor3 = if sp and sp.rarity == r.id then hex("ffe9a8") else Kit.PUITS,
			})
			Kit.coin(lig, 0.6)
			local pt = creer("Frame", lig, {
				Position = dim(0, 0.7, 0.5, -0.6),
				Size = dim(0, 1.2, 0, 1.2),
				BackgroundColor3 = Kit.RARETE[r.id],
			})
			Kit.coin(pt, 0.35)
			Kit.contour(pt, 0.12)
			Kit.texte(
				lig,
				r.name,
				{ t = 1, ajuste = true },
				{ Position = dim(0, 2.4, 0, 0), Size = dim(0.55, -2.4, 1, 0) }
			)
			Kit.texte(
				lig,
				Donnees.chance(par[r.id]),
				{ t = 1.02, police = "gras", ajuste = true, x = Enum.TextXAlignment.Right },
				{ Name = "Part", Position = UDim2.fromScale(0.55, 0), Size = dim(0.45, -0.7, 1, 0) }
			)
		end
	end
	local function canevas()
		zone.CanvasSize = UDim2.fromOffset(0, liste.AbsoluteContentSize.Y + 4)
	end
	liste:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(canevas)
	canevas()
	Kit.texte(f, "Socles de Roll", { t = 0.95, couleur = Kit.SOURD }, { Position = dim(0, 0.9, 1, -(hs + 0.1)) })
	local lst = (lf - 1.8 - (R.MaxRollSlots - 1) * 0.4) / R.MaxRollSlots
	for i = 1, R.MaxRollSlots do
		local ouverte = i <= nb
		local b = creer("TextButton", nil, {
			Text = "",
			Position = dim(0, 0.9 + (i - 1) * (lst + 0.4), 1, -4.2),
			Size = dim(0, lst, 0, 3.4),
			BackgroundColor3 = if i == n then Kit.BOUTONS.jaune[1] elseif ouverte then Kit.BLANC else hex("c3d4e6"),
		})
		Kit.coin(b, 0.8)
		Kit.contour(b, 0.15)
		if ouverte then
			Kit.titre(b, tostring(i), 1.3, { Size = UDim2.fromScale(1, 1), AutomaticSize = Enum.AutomaticSize.None }, {
				x = Enum.TextXAlignment.Center,
			})
			if s.rollSlots[tostring(i)] and i ~= n then
				Kit.pastille(b)("!")
			end
		else
			Kit.icone(b, "lock", 1.6, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) })
		end
		Kit.cliquable(b, "Station_" .. i, function()
			if ouverte then
				etat.station = i
				ctx.refaire()
			else
				ctx.notifier("Info", "Débloque cette station dans Améliorations")
			end
		end)
		b.Parent = f
	end
end

return Ecran
