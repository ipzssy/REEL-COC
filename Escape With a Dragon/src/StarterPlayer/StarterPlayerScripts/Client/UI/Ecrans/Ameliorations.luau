--!strict
-- Écran 12 : les sept améliorations (V318 : la Vitesse du joueur ne s'achète plus, Piste draconique), par 1, par 5 ou au maximum. Le serveur recalcule chaque prix.
local UI = script.Parent.Parent
local GameConfig = require(game.ReplicatedStorage.Shared.Config.GameConfig)
local Catalog = require(game.ReplicatedStorage.Shared.Catalog)
local ProgressionInfo = require(game.ReplicatedStorage.Shared.Logic.ProgressionInfo)
local PisteDraconique = require(game.ReplicatedStorage.Shared.Config.PisteDraconique) :: any -- V318 : vitesse par la piste
local Commun = require(UI.Commun)
local Donnees = require(UI.Donnees)
local Fenetre = require(UI.Fenetre)
local Kit = require(UI.Kit)
local dim, en, creer = Kit.dim, Kit.en, Kit.creer
local hex = Color3.fromHex

local Ecran = { titre = "Améliorations", titreRoyaume = "La forge", icone = "upgrade", couleur = "ameliorations" }

-- id, icône, nom, couleur du fond
local LISTE = {
	{ "OrbSellValue", "orb", "Valeur des orbes", "29b6f6" },
	{ "LizardHarvestSpeed", "speedLizard", "Vitesse des lézards", "12a474" },
	{ "LizardSlots", "lizard", "Lézards actifs", "7fd35a" },
	{ "ProductionSlots", "production", "Dragons producteurs", "ff8d6b" },
	{ "Strength", "strength", "Force", "ff9aa3" },
	{ "RollLuck", "chance", "Chance de Roll", "58cfc0" },
	{ "RollSlots", "roll", "Stations de Roll", "ffc27a" },
} :: { { string } }

-- CQ V3 : dernier achat envoyé (l'écran est reconstruit quand le serveur confirme : l'effet est joué sur la nouvelle carte)
local dernier: { id: string, n0: number, t: number }? = nil
local OR, BRAISE = hex("ffd75c"), hex("ff9a3c")

-- CQ V3 : célébration d'un niveau acheté. Courte (≤ 0,7 s), purement décorative (Active = false : aucun clic
-- intercepté, rien n'attend sa fin) et absente si « Réduire les animations » est actif (Kit.reduit).
local function celebrer(f: Frame, v: GuiObject, plaque: GuiObject, avant: TextLabel, ancien: string, gain: number)
	if Kit.reduit then
		return
	end
	-- étincelles d'enclume : des éclats d'or jaillissent de l'icône
	local cx, cy = 0.5, 0.62
	for k = 1, 12 do
		local a = math.rad(-180 + (k - 0.5) * 180 / 12 + math.random(-8, 8))
		local d = 0.28 + math.random() * 0.2
		local e = creer("Frame", v, {
			Name = "Etincelle",
			Active = false,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(cx, cy),
			Size = dim(0, 0.45, 0, 0.45),
			Rotation = 45,
			BackgroundColor3 = if k % 3 == 0 then BRAISE else OR,
			BorderSizePixel = 0,
			ZIndex = 6,
		})
		Kit.anime(e, 0.5, {
			Position = UDim2.fromScale(cx + math.cos(a) * d, cy + math.sin(a) * d * 1.3),
			BackgroundTransparency = 1,
			Size = dim(0, 0.15, 0, 0.15),
		}, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		task.delay(0.55, e.Destroy, e)
	end
	-- l'ancienne valeur s'efface vers le haut, la nouvelle grossit puis se pose
	local fantome = creer("TextLabel", f, {
		Name = "AncienneValeur",
		Active = false,
		BackgroundTransparency = 1,
		Text = ancien,
		Font = avant.Font,
		TextSize = avant.TextSize,
		TextColor3 = avant.TextColor3,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(
			avant.AbsolutePosition.X - f.AbsolutePosition.X + avant.AbsoluteSize.X / 2,
			avant.AbsolutePosition.Y - f.AbsolutePosition.Y + avant.AbsoluteSize.Y / 2
		),
		Size = UDim2.fromOffset(avant.AbsoluteSize.X + Kit.px(4), avant.AbsoluteSize.Y),
		ZIndex = 6,
	})
	Kit.anime(fantome, 0.35, {
		Position = fantome.Position - UDim2.fromOffset(0, Kit.px(1.6)),
		TextTransparency = 1,
	})
	task.delay(0.4, fantome.Destroy, fantome)
	local couleur = avant.TextColor3
	avant.TextColor3 = Kit.PLUS
	local echelle = creer("UIScale", avant, { Scale = 1.45 })
	Kit.anime(echelle, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
	task.delay(0.6, function()
		if avant.Parent then
			Kit.anime(avant, 0.25, { TextColor3 = couleur })
		end
	end)
	-- le niveau de la carte pulse en or ; « +n niveau(x) » monte au-dessus de la carte
	local pe = creer("UIScale", plaque, { Scale = 1.4 })
	Kit.anime(pe, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
	local tr = f:FindFirstChildOfClass("UIStroke")
	if tr then
		local c0, e0 = tr.Color, tr.Thickness
		tr.Color, tr.Thickness = OR, e0 * 2
		Kit.anime(tr, 0.6, { Color = c0, Thickness = e0 })
	end
	local gainTxt = Kit.texte(
		v,
		string.format("+%d niveau%s", gain, if gain > 1 then "x" else ""),
		{ t = 1.15, police = "gras", couleur = OR, contour = 0.12 },
		{
			Name = "Gain",
			Active = false,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.3),
			Size = dim(0, 10, 0, 1.6),
			ZIndex = 7,
		}
	)
	Kit.anime(gainTxt, 0.7, { Position = UDim2.fromScale(0.5, 0.08), TextTransparency = 1 })
	local gc = gainTxt:FindFirstChildOfClass("UIStroke")
	if gc then
		Kit.anime(gc, 0.7, { Transparency = 1 })
	end
	task.delay(0.75, gainTxt.Destroy, gainTxt)
end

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
		return "Un habitat de plus pour un dragon"
	end
	return "Un Roll de plus en même temps"
end

-- CQ V10 final : progression (même règle que le simulateur F4 ; à pied, sans monture). ESTIMATION affichée comme telle.
local BAL = GameConfig.Balance.Profiles[GameConfig.Balance.Active] or GameConfig.Balance.Profiles.Ancien
local CFG: ProgressionInfo.Cfg = {
	PenaltyPerKg = GameConfig.Eggs.CarrySpeedPenaltyPerKg,
	MinFactor = GameConfig.Eggs.MinCarrySpeedFactor,
	MaxStrengthLevel = GameConfig.Upgrades.Strength.Max,
	Relief = BAL.FloorStrengthRelief,
	GuardianBase = GameConfig.Guardian.BaseSpeed,
	GuardianPerBiome = BAL.GuardianSpeedPerBiome,
	Marge = 0.9,
	Biomes = 12,
	Seuils = GameConfig.Guardian.RiskThresholds, -- même règle que le mot affiché sur l'œuf
}
local COURT = { Petit = "Petit", Moyen = "Moyen", DemiGrand = "Demi", Grand = "Grand", Gros = "Gros" }

local function mesures(s: any, dv: number, df: number): (number, number, number)
	return Donnees.mesuresPortage(s, dv, df)
end

local function biomeTaille(v: number, f: number, nf: number, taille: string): number
	local sz = Catalog.Sizes[taille]
	local k = ProgressionInfo.facteur(sz.weightKg, BAL.CarryFloor[taille] or 0, f, nf, CFG)
	return ProgressionInfo.biomeMax(v * k, CFG)
end

local function txtBiome(b: number): string
	return if b <= 0 then "aucun" else "biome " .. b
end

local function progression(s: any): { string }
	local v, f, nf = mesures(s, 0, 0)
	local moyen = biomeTaille(v, f, nf, "Moyen")
	local l1: string
	if moyen >= CFG.Biomes then
		l1 = "Avec un œuf Moyen, les œufs sont « Accessibles » jusqu'au biome 12 (nids 2 et 3)."
	else
		local sz = Catalog.Sizes.Moyen
		local k = ProgressionInfo.facteur(sz.weightKg, BAL.CarryFloor.Moyen or 0, f, nf, CFG)
		local besoin = ProgressionInfo.vitesseRequise(moyen + 1, k, CFG)
		l1 = string.format(
			"Œuf Moyen « Accessible » (nids 2 et 3) : %s. Biome %d : il faut %s de vitesse (tu as %s).",
			if moyen <= 0 then "aucun biome" else "jusqu'au biome " .. moyen,
			moyen + 1,
			Donnees.net(besoin),
			Donnees.net(v)
		)
	end
	local parts = {}
	for _, sz in Catalog.SizeList do
		table.insert(
			parts,
			(COURT[sz.id] or sz.name) .. " " .. sz.weightKg .. " kg → " .. txtBiome(biomeTaille(v, f, nf, sz.id))
		)
	end
	local l2 = "Œufs : "
		.. table.concat(parts, " · ")
		.. " · sans ralentir ≤ "
		.. Donnees.net(ProgressionInfo.poidsSansRalentir(f))
		.. " kg"
	-- Vitesse (V318 : Piste draconique) : combien de niveaux de piste pour le biome suivant (œuf Moyen)
	local nv = if type(s.piste) == "table" then s.piste.level or 0 else 0
	local restant = math.max(0, PisteDraconique.Max - nv)
	local lv: string
	local niveauxVitesse: number? = nil -- niveaux de Vitesse du joueur qui ouvrent le biome suivant (conseil)
	if moyen >= CFG.Biomes then
		lv = "Vitesse : tous les biomes sont accessibles"
	else
		lv = "Vitesse : piste au maximum, insuffisante pour le biome "
			.. (moyen + 1)
			.. " (monture et compagnons aident)"
		for k = 1, restant do
			local a, b2, c2 = mesures(s, k, 0)
			if biomeTaille(a, b2, c2, "Moyen") > moyen then
				niveauxVitesse = k
				lv = string.format(
					"Vitesse : encore %d niveau%s de piste pour le biome %d",
					k,
					if k > 1 then "x" else "",
					moyen + 1
				)
				break
			end
		end
	end
	local lf: string
	if Donnees.amelioration(s, "Strength") >= GameConfig.Upgrades.Strength.Max then
		lf = "Force : niveau maximal"
	else
		local v3, f3, nf3 = mesures(s, 0, 1)
		local g0, g1 = biomeTaille(v, f, nf, "Gros"), biomeTaille(v3, f3, nf3, "Gros")
		lf = "Force +1 : +"
			.. Donnees.net(ProgressionInfo.poidsSansRalentir(f3 - f))
			.. " kg sans ralentir, œuf Gros "
			.. (if g1 > g0 then txtBiome(g0) .. " → " .. txtBiome(g1) else "toujours " .. txtBiome(g0))
	end
	local l3 = lv .. "  ·  " .. lf
	-- CQ intégration V2 : un conseil court pour le débutant ; les calculs restent dans « Détails »
	local conseil: string
	if moyen >= CFG.Biomes then
		conseil = "Conseil : tous les biomes sont à ta portée avec un œuf Moyen. Vise la Valeur des orbes."
	elseif niveauxVitesse then
		conseil = string.format(
			"Conseil : encore %d niveau%s de Piste draconique pour atteindre le biome %d avec un œuf Moyen.",
			niveauxVitesse,
			if niveauxVitesse > 1 then "x" else "",
			moyen + 1
		)
	else
		conseil = string.format("Conseil : la Force et l'entraînement t'aideront à atteindre le biome %d.", moyen + 1)
	end
	return { l1, l2, l3, conseil }
end

function Ecran.signature(s: { [string]: any }, etat: { [string]: any }): string
	local l = { tostring(etat.quantite or 1), tostring(s.rebirths), tostring(s.training and s.training.level or 0) }
	for _, x in LISTE do
		table.insert(l, tostring((Donnees.amelioration(s, x[1]))))
	end
	return table.concat(l, "|")
end

function Ecran.droite(ctx: Fenetre.Ctx, p: Frame)
	Kit.segments(
		p,
		"Quantite",
		{ { 1, "×1" }, { 5, "×5" }, { 10, "×10" }, { 99, "Max" } },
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
	-- CQ intégration V2 : une seule ligne de conseil ; les calculs détaillés sont facultatifs (bouton « Détails »)
	local bande = if tel then 2.9 else 3.2
	local l, h = (ctx.l - 3 * e) / 4, (ctx.h - 2 * e - bande) / 2
	local lignes = progression(s)
	local bp = Kit.boite(c, en(0, ctx.h - bande, ctx.l, bande), {
		coin = 1,
		trait = 0.15,
		fond = if Kit.theme == "royaume" then Kit.PAPIER else hex("eef5ff"),
	})
	bp.Name = "Progression"
	local lb = if tel then 7.5 else 8.5
	Kit.texte(bp, lignes[4], {
		t = if tel then 0.9 else 1.05,
		police = "gras",
		couleur = Kit.ENCRE,
		ajuste = true,
	}, {
		Name = "Conseil",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = dim(0, 0.8, 0.5, 0),
		Size = dim(1, -lb - 1.6, 0, 1.6),
	})
	Kit.bouton(bp, "Détails", { cle = "DetailsForge", c = "blanc", i = "stats", t = 0.95 }, {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = dim(1, -0.4, 0.5, 0),
		Size = dim(0, lb, 0, bande - 0.7),
	}, function()
		local d =
			Fenetre.dialogue(ctx.gui, { titre = "Tes œufs et tes biomes", couleur = "ameliorations", l = 52, h = 24 })
		local pu = Kit.puits(d.corps, en(0, 0, d.l, d.h - 4))
		Kit.marge(pu, 0.8, 0.6)
		Kit.pile(pu, 0.6)
		for k = 1, 3 do
			Kit.texte(pu, lignes[k], { t = 1, multi = true, couleur = if k == 1 then Kit.ENCRE else Kit.SOURD }, {
				LayoutOrder = k,
				Size = dim(1, 0, 0, 0),
			})
		end
		Kit.texte(pu, "Estimation, à pied, sans monture.", { t = 0.9, couleur = Kit.SOURD }, {
			LayoutOrder = 4,
			Size = dim(1, 0, 0, 1.4),
		})
		Kit.bouton(d.corps, "Fermer", { cle = "FermerDetailsForge", c = "blanc" }, {
			Position = dim(0, 0, 1, -3.4),
			Size = dim(1, 0, 0, 3.4),
		}, d.fermer)
	end)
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
		local plaque = Kit.plaque(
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
		local avantTxt = Kit.texte(
			z,
			valeur(id, n),
			{ t = 1.2, couleur = Kit.SOURD },
			{ LayoutOrder = 1, Name = "Avant" }
		)
		local da = dernier
		if da and da.id == id and n > da.n0 and os.clock() - da.t < 5 then
			dernier = nil
			task.defer(celebrer, f, v, plaque, avantTxt, valeur(id, da.n0), n - da.n0) -- après la mise en page
		end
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
		-- 2026-12-18 : la Force se gagne GRATUITEMENT sur la Piste draconique devant la base (Services/PisteService) ;
		-- la carte montre la progression au lieu d'un prix.
		if
			GameConfig.Upgrades[id] == GameConfig.Upgrades.Strength
			and (GameConfig.Upgrades.Strength :: any).Entrainement
		then
			local function station(): string
				local lp = game:GetService("Players").LocalPlayer
				local pr = (lp:GetAttribute("PisteProgres") :: number?) or 0
				return string.format("Piste %d %%", math.floor(pr * 100))
			end
			local bs = Kit.bouton(f, station(), { cle = "Acheter_" .. id, c = "bleu", i = "strength" }, pb, function()
				ctx.notifier("Info", "Force et vitesse : cours gratuitement sur la Piste draconique devant ta base.")
			end)
			bs.o:SetAttribute("Entrainement", true)
			ctx.vif(function()
				bs.texte(station())
			end)
			continue
		end
		local quantite, cout = Donnees.achats(s, id, etat.quantite or 1)
		local b: Kit.Bouton
		b = Kit.bouton(f, "", { cle = "Acheter_" .. id, c = "vert", prix = Donnees.fmt(cout) }, pb, function()
			local q, total = Donnees.achats(ctx.s, id, etat.quantite or 1)
			if ctx.s.money < total then
				Kit.son("refus") -- CQ V2 : refus sourd et bref
				Commun.tropCher(ctx, total, "pour cette amélioration.")
			elseif q > 1 then -- phase 2 : le coût total est montré et confirmé avant un achat multiple
				local n0 = Donnees.amelioration(ctx.s, id)
				Commun.confirmer(
					ctx,
					string.format("%s : +%d niveaux", x[3], q),
					"ameliorations",
					string.format(
						"%s → %s\nCoût total : %s pièces (chaque niveau est payé à son propre prix).",
						valeur(id, n0),
						valeur(id, n0 + q),
						Donnees.fmt(total)
					),
					"Acheter",
					"vert",
					function()
						Kit.son("enclume")
						dernier = { id = id, n0 = Donnees.amelioration(ctx.s, id), t = os.clock() }
						ctx.envoyer("BuyUpgrade", id, q)
					end
				)
			else
				Kit.son("enclume") -- CQ V2 : marteau sur l'enclume
				dernier = { id = id, n0 = Donnees.amelioration(ctx.s, id), t = os.clock() }
				ctx.envoyer("BuyUpgrade", id, q)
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
