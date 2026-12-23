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
local Royaume = require(UI.Royaume)
local dim, en, creer = Kit.dim, Kit.en, Kit.creer
local hex = Color3.fromHex

local Ecran = { titre = "Améliorations", icone = "upgrade", couleur = "ameliorations" }

-- id, icône, nom, couleur (la même que sur les deux panneaux de la base)
local LISTE = {
	{ "OrbSellValue", "orb", "Valeur des orbes", "1fa2ff" },
	{ "LizardHarvestSpeed", "speedLizard", "Vitesse des lézards", "00c9a7" },
	{ "LizardSlots", "lizard", "Lézards actifs", "6fd321" },
	{ "ProductionSlots", "production", "Habitats de dragons", "ff4a2a" },
	{ "Strength", "strength", "Force", "f2a30f" },
	{ "RollLuck", "chance", "Chance de Roll", "9b4dff" },
	{ "RollSlots", "roll", "Socles de Roll", "ff3d8b" },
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
-- ce que la Force change vraiment : le ralentissement d'un œuf Gros, règle du serveur (poids ET plancher de taille). Avant,
-- « Œuf porté sans ralentir : 16,5 kg » alors qu'un œuf de 16 kg ralentissait encore de 15 %.
local function ralentiGros(force: number, niveau: number): string
	local g = Catalog.Sizes.Gros
	return Donnees.net((1 - ProgressionInfo.facteur(g.weightKg, BAL.CarryFloor.Gros or 0, force, niveau, CFG)) * 100)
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
-- l'avantage concret (phase 6). `de` : niveau d'aujourd'hui, si `n` est celui d'après
local function avantage(id: string, n: number, s: any, de: number?): string
	local u = GameConfig.Upgrades[id]
	local function bonus(stat: string): number -- Index + compagnons, comme le serveur
		return 1 + ((s.indexBonus or {})[stat] or 0) + ((s.companionBonus or {})[stat] or 0)
	end
	if id == "Strength" then
		local function perte(k: number): string
			return "−" .. ralentiGros((5 + k * u.PerLevel) * bonus("strength"), k) .. " %"
		end
		-- audit F300 : la carte donnait le chiffre du niveau suivant et « Détails » celui d'aujourd'hui, sans le dire
		if de and de < n then
			return "Œuf Gros : vitesse " .. perte(de) .. " → " .. perte(n)
		end
		return "Œuf Gros : vitesse " .. perte(n)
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

local function mesures(s: any, dv: number, df: number): (number, number, number)
	return Donnees.mesuresPortage(s, dv, df)
end

local function biomeTaille(v: number, f: number, nf: number, taille: string): number
	local sz = Catalog.Sizes[taille]
	local k = ProgressionInfo.facteur(sz.weightKg, BAL.CarryFloor[taille] or 0, f, nf, CFG)
	return ProgressionInfo.biomeMax(v * k, CFG)
end

local function txtBiome(b: number): string
	return if b <= 0 then "trop lourd" else "biome " .. b
end

-- audit F103 : ce que montre « Détails » : jusqu'où chaque taille d'œuf se rapporte, puis trois phrases courtes
type Portee = { nom: string, kg: number, biome: number }
type Progression = { portees: { Portee }, vitesse: string, force: string, note: string, conseil: string, picto: string }

local function progression(s: any): Progression
	local v, f, nf = mesures(s, 0, 0)
	local moyen = biomeTaille(v, f, nf, "Moyen")
	local note = "Un œuf Gros te ralentit de " .. ralentiGros(f, nf) .. " %."
	if moyen < CFG.Biomes then
		local sz = Catalog.Sizes.Moyen
		local k = ProgressionInfo.facteur(sz.weightKg, BAL.CarryFloor.Moyen or 0, f, nf, CFG)
		local besoin = ProgressionInfo.vitesseRequise(moyen + 1, k, CFG)
		note = string.format(
			"Biome %d avec un œuf Moyen : il faut %s de vitesse, tu as %s. %s",
			moyen + 1,
			Donnees.net(besoin),
			Donnees.net(v),
			note
		)
	end
	local portees: { Portee } = {}
	for _, sz in Catalog.SizeList do
		table.insert(portees, { nom = sz.name, kg = sz.weightKg, biome = biomeTaille(v, f, nf, sz.id) })
	end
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
		lf = "Force : un niveau de plus, œuf Gros "
			.. (if g1 > g0 then txtBiome(g0) .. " → " .. txtBiome(g1) else "toujours " .. txtBiome(g0))
	end
	-- CQ intégration V2 : un conseil court pour le débutant ; les calculs restent dans « Détails »
	local conseil: string
	local picto = "strength"
	if moyen >= CFG.Biomes then
		picto = "orb"
		conseil = "Tous les biomes sont à ta portée avec un œuf Moyen. Vise la Valeur des orbes."
	elseif niveauxVitesse then
		picto = "speedPlayer"
		conseil = string.format(
			"Encore %d niveau%s de Piste draconique pour atteindre le biome %d avec un œuf Moyen.",
			niveauxVitesse,
			if niveauxVitesse > 1 then "x" else "",
			moyen + 1
		)
	else
		conseil = string.format("La Force et l'entraînement t'aideront à atteindre le biome %d.", moyen + 1)
	end
	return { portees = portees, vitesse = lv, force = lf, note = note, conseil = conseil, picto = picto }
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
	-- sept améliorations et, dans la huitième case, un conseil ; les calculs détaillés sont facultatifs (« Détails »)
	local l, h = (ctx.l - 3 * e) / 4, (ctx.h - e) / 2
	local prog = progression(s)
	local bp = Kit.puits(c, en(3 * (l + e), h + e, l, h))
	bp.Name = "Progression"
	Kit.section(bp, "Conseil", { Position = dim(0, 0.9, 0, if tel then 0.4 else 0.9) })
	Kit.texte(bp, prog.conseil, { t = 1.15, multi = true }, {
		Name = "Conseil",
		Position = dim(0, 0.9, 0, if tel then 2.4 else 3.4),
		Size = dim(1, -1.8, 0, 0),
	})
	local taille = math.min(7, h - 14.6) -- le milieu de la case restait vide
	if taille >= 3 then
		Kit.icone(bp, prog.picto, taille, { AnchorPoint = Vector2.new(0.5, 1), Position = dim(0.5, 0, 1, -5) })
	end
	Kit.bouton(bp, "Détails", { cle = "DetailsForge", c = "neutre", i = "stats", t = 1.15 }, {
		Position = dim(0, 0.8, 1, if tel then -3.5 else -4.3),
		Size = dim(1, -1.6, 0, if tel then 3 else 3.5),
	}, function()
		local d =
			Fenetre.dialogue(ctx.gui, { titre = "Tes œufs et tes biomes", couleur = "ameliorations", l = 52, h = 27 })
		-- une carte par taille : l'œuf dessiné à sa taille, son poids, le biome le plus loin d'où il se rapporte
		local n = #prog.portees
		local lc = (d.l - (n - 1) * 0.6) / n
		for k, x in prog.portees do
			local f = Kit.boite(d.corps, en((k - 1) * (lc + 0.6), 0, lc, 10), { coin = 0.8 })
			f.Name = "Taille" .. k
			Kit.icone(f, "egg", 2.6 + 0.45 * k, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = dim(0.5, 0, 0, 2.5),
			})
			local centre = { t = 1.05, police = "gras", ajuste = true, x = Enum.TextXAlignment.Center }
			-- audit F143 : la pastille du biome touchait le poids
			Kit.texte(f, x.nom, centre, { Position = dim(0, 0.3, 0, 4.75), Size = dim(1, -0.6, 0, 1.4) })
			Kit.texte(
				f,
				x.kg .. " kg",
				{ t = 0.85, couleur = Kit.SOURD, ajuste = true, x = Enum.TextXAlignment.Center },
				{ Position = dim(0, 0.3, 0, 6), Size = dim(1, -0.6, 0, 1.25) }
			)
			Kit.plaque(
				f,
				if x.biome <= 0 then "Trop lourd" else "Biome " .. x.biome,
				if x.biome <= 0 then Kit.BOUTONS.gris[1] else Kit.BOUTONS.vert[1],
				Kit.BLANC,
				0.95,
				{ AnchorPoint = Vector2.new(0.5, 1), Position = dim(0.5, 0, 1, -0.4) }
			)
		end
		for k, x in
			{ { "speedPlayer", prog.vitesse }, { "strength", prog.force }, { "stats", prog.note } } :: { { string } }
		do
			local z = Kit.zone(d.corps, { Position = dim(0, 0, 0, 8 + 2.1 * k), Size = dim(1, 0, 0, 1.9) })
			Kit.icone(z, x[1], 1.7, { AnchorPoint = Vector2.new(0, 0.5), Position = dim(0, 0.2, 0.5, 0) })
			Kit.texte(z, x[2], { t = 1, ajuste = true }, {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = dim(0, 2.4, 0.5, 0),
				Size = dim(1, -2.6, 0, 1.4),
			})
		end
		Kit.bouton(d.corps, "Fermer", { cle = "FermerDetailsForge", c = "neutre" }, {
			Position = dim(0, 0, 1, -3.4),
			Size = dim(1, 0, 0, 3.4),
		}, d.fermer)
	end)
	local hb = if tel then 8.1 else 11.3
	for i, x in LISTE do
		local id = x[1]
		local n, max = Donnees.amelioration(s, id)
		local couleur = hex(x[4])
		local f = Kit.boite(c, en((i - 1) % 4 * (l + e), (i - 1) // 4 * (h + e), l, h), {
			fond = couleur:Lerp(Kit.NOIR, 0.7),
			coin = 1,
			trait = 0.17,
		})
		f.Name = "Carte_" .. id
		local v = creer("TextButton", nil, { Text = "", Size = dim(1, 0, 0, h - hb) })
		Kit.coin(v, 1, "haut")
		Royaume.degrade(v, 90, 0, couleur:Lerp(Kit.BLANC, 0.3), 0.6, couleur, 1, couleur:Lerp(Kit.NOIR, 0.2))
		local ti = math.min(if tel then 4 else 8, h - hb - 0.8)
		Kit.icone(v, x[2], ti, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) })
		local plaque = Kit.plaque(
			v,
			n .. " / " .. max,
			Kit.NOIR,
			Kit.BLANC,
			1.05,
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
				avantage(id, math.min(max, n + 1), s, n),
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
				ctx.notifier("Info", "Force et vitesse : cours gratuitement sur la Piste draconique de ta base.")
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
