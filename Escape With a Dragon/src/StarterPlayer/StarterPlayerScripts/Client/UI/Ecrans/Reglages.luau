--!strict
-- Écran 14 : réglages (effets, affichage, commandes, aide). Chaque choix est validé et gardé par le serveur.
-- Refonte V2 : la page « Tutoriel » devient « Aide » (niveau d'assistance, chemin lumineux, grimoire permanent).
local UI = script.Parent.Parent
local Assistance = require(game.ReplicatedStorage.Shared.Logic.Assistance)
local AideTextes = require(UI.AideTextes)
local Fenetre = require(UI.Fenetre)
local Kit = require(UI.Kit)
local dim, en, creer = Kit.dim, Kit.en, Kit.creer

local Ecran = {
	titre = "Réglages",
	icone = "settings",
	couleur = "parametres",
	taille = { PC = { 68, 43 }, Tablet = { 68, 43 }, Phone = { 74, 34 }, Console = { 68, 43 } },
}
local PAGES = {
	{ "effets", "sparkle", "Effets" },
	{ "affichage", "day", "Affichage" },
	{ "son", "", "Son" }, -- audit (F47) : haut-parleur dessiné (la même étoile que « Effets » avant)
	{ "commandes", "", "Commandes" }, -- audit F309 : manette et « ? » dessinés (la selle et l'Index avant)
	{ "tutoriel", "", "Aide" },
} :: { { string } }

local hex = Color3.fromHex
local TEINTES = { son = hex("4fb8ff"), commandes = hex("a98bff"), tutoriel = hex("62d66b") }
-- Icônes absentes de la planche du kit, en formes simples, à la taille d'une icône.
local function forme(f: Instance, x: number, y: number, l: number, h: number, coin: number, couleur: Color3): Frame
	local o = creer("Frame", f, {
		BackgroundColor3 = couleur,
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(x, y),
		Size = UDim2.fromScale(l, h),
	})
	Kit.coin(o, coin)
	return o
end
local function iconeCommandes(parent: Instance, p: { [string]: any })
	local f = creer("Frame", parent, { Name = "Icone", BackgroundTransparency = 1, Size = dim(0, 2.2, 0, 2.2) })
	f.Position = p.Position
	local fond, clair = TEINTES.commandes, Kit.NOIR
	forme(f, 0.17, 0.62, 0.3, 0.46, 0.33, fond).Rotation = 16
	forme(f, 0.83, 0.62, 0.3, 0.46, 0.33, fond).Rotation = -16
	forme(f, 0.5, 0.5, 0.92, 0.48, 0.45, fond)
	forme(f, 0.28, 0.48, 0.26, 0.09, 0.05, clair)
	forme(f, 0.28, 0.48, 0.09, 0.26, 0.05, clair)
	forme(f, 0.66, 0.54, 0.12, 0.12, 0.2, clair)
	forme(f, 0.8, 0.42, 0.12, 0.12, 0.2, clair)
end
local function iconeAide(parent: Instance, p: { [string]: any })
	local f = creer("Frame", parent, { Name = "Icone", BackgroundTransparency = 1, Size = dim(0, 2.2, 0, 2.2) })
	f.Position = p.Position
	forme(f, 0.5, 0.5, 0.92, 0.92, 1.1, TEINTES.tutoriel)
	local t = Kit.titre(f, "?", 1.6, { Size = UDim2.fromScale(1, 1) }, { x = Enum.TextXAlignment.Center })
	t.TextColor3 = Kit.NOIR
end
-- haut-parleur et deux ondes
local function iconeSon(parent: Instance, p: { [string]: any })
	local encre = TEINTES.son
	local f = creer("Frame", parent, { Name = "Icone", BackgroundTransparency = 1, Size = dim(0, 2.2, 0, 2.2) })
	f.Position = p.Position
	local caisse = creer("Frame", f, {
		BackgroundColor3 = encre,
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0.05, 0.5),
		Size = UDim2.fromScale(0.26, 0.34),
	})
	Kit.coin(caisse, 0.2)
	-- pavillon : un losange dont seule la moitié gauche est visible
	local cone = creer("Frame", f, {
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.52, 0.5),
		Size = UDim2.fromScale(0.52, 0.52),
		Rotation = 45,
	})
	local coupe = Instance.new("UIGradient")
	coupe.Color = ColorSequence.new(encre)
	coupe.Rotation = -45
	coupe.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.5, 0),
		NumberSequenceKeypoint.new(0.501, 1),
		NumberSequenceKeypoint.new(1, 1),
	})
	coupe.Parent = cone
	for _, d in { 0.5, 0.86 } do -- ondes : anneaux dont seul le bord droit est visible
		local onde = creer("Frame", f, {
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(d, d),
		})
		local rond = Instance.new("UICorner")
		rond.CornerRadius = UDim.new(1, 0)
		rond.Parent = onde
		local trait = Instance.new("UIStroke")
		trait.Thickness = 2.5
		trait.Color = Color3.new(1, 1, 1)
		trait.Parent = onde
		local fondu = Instance.new("UIGradient")
		fondu.Color = ColorSequence.new(encre)
		fondu.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.82, 1),
			NumberSequenceKeypoint.new(0.83, 0),
			NumberSequenceKeypoint.new(1, 0),
		})
		fondu.Parent = trait
	end
end

-- réglages lus au même endroit partout ; l'ancien « Réduire les effets » devient « Légers »
function Ecran.lire(settings: { [string]: any }): { [string]: any }
	return {
		reduceMotion = settings.reduceMotion == true,
		effects = settings.effects or (if settings.reducedEffects then "legers" else "complets"),
		shake = settings.shake ~= false,
		skipCutscenes = settings.skipCutscenes == true,
		hideOthers = settings.hideOthers == true,
		uiScale = settings.uiScale or 1,
		graphics = settings.graphics or "auto",
		volAmbiance = settings.volAmbiance or 0.5,
		volEffets = settings.volEffets or 1,
	}
end

function Ecran.droite(_ctx: Fenetre.Ctx, _p: Frame) end

function Ecran.signature(s: { [string]: any }, etat: { [string]: any }): string
	local l = { etat.page or "effets" }
	for k, v in Ecran.lire(s.settings or {}) do
		table.insert(l, k .. tostring(v))
	end
	table.sort(l)
	local a = s.assist
	local g = 0
	for _ in (a and a.grimoire) or {} do
		g += 1
	end
	return table.concat(l, "|") .. (if a then tostring(a.level) .. tostring(a.path) .. g else "")
end

local DESSINS: { [string]: (Instance, { [string]: any }) -> () } =
	{ son = iconeSon, commandes = iconeCommandes, tutoriel = iconeAide }

function Ecran.construire(ctx: Fenetre.Ctx)
	local s, etat, c = ctx.s, ctx.etat, ctx.corps
	local tel = Kit.tel()
	etat.page = etat.page or "effets"
	local lg = 17
	for i, x in PAGES do
		local a = x[1] == etat.page
		local b = creer("TextButton", nil, {
			Text = "",
			Position = dim(0, 0, 0, (i - 1) * 4.4),
			Size = dim(0, lg, 0, 3.8),
			BackgroundColor3 = Kit.PANNEAU,
		})
		Kit.coin(b, 0.8)
		Kit.contour(b, if a then 0.32 else 0.13, if a then Kit.OR else nil)
		local dessin = DESSINS[x[1]]
		if dessin then
			dessin(b, { Position = dim(0, 0.9, 0.5, -1.1) })
		else
			Kit.icone(b, x[2], 2.2, { Position = dim(0, 0.9, 0.5, -1.1) })
		end
		Kit.titre(
			b,
			x[3],
			1.25,
			{ Position = dim(0, 3.8, 0, 0), Size = dim(1, -4.4, 1, 0) },
			{ ajuste = true, couleur = if a then Kit.OR else nil }
		)
		Kit.cliquable(b, "Page_" .. x[1], function()
			etat.page = x[1]
			ctx.refaire()
		end)
		b.Parent = c
	end
	local x0, ld = lg + 1.1, ctx.l - lg - 1.1
	local r = Ecran.lire(s.settings or {})
	local h = if tel then 5.2 else 6.2
	local function ligne(i: number, titre: string, sous: string): Frame
		local f = Kit.bande(c, en(x0, (i - 1) * (h + 0.7), ld, h))
		Kit.texte(
			f,
			titre,
			{ t = 1.2, police = "gras", ajuste = true },
			{ Position = dim(0, 1.1, 0.5, -1.9), Size = dim(1, -20.5, 0, 1.8) }
		)
		Kit.texte(
			f,
			sous,
			{ t = 0.95, couleur = Kit.SOURD, ajuste = true },
			{ Position = dim(0, 1.1, 0.5, 0.1), Size = dim(1, -20.5, 0, 1.5) }
		)
		return f
	end
	local function regler(cle: string, v: any)
		ctx.envoyer("SetSetting", cle, v)
	end
	local droite = { AnchorPoint = Vector2.new(1, 0.5), Position = dim(1, -1, 0.5, 0) }
	local function bascule(i: number, cle: string, titre: string, sous: string)
		Kit.interrupteur(ligne(i, titre, sous), "Regler_" .. cle, r[cle], droite, function()
			regler(cle, not r[cle])
		end)
	end
	local function choix(i: number, cle: string, titre: string, sous: string, options: { { any } })
		Kit.segments(ligne(i, titre, sous), "Regler_" .. cle, options, r[cle], droite, function(v)
			regler(cle, v)
		end)
	end
	if etat.page == "effets" then
		bascule(1, "reduceMotion", "Réduire les animations", "Les menus s'ouvrent sans rebond.")
		choix(2, "effects", "Effets visuels", "Particules, halos des mutations, traînées de vol.", {
			{ "aucun", "Aucun" },
			{ "legers", "Légers" },
			{ "complets", "Complets" },
		})
		bascule(3, "shake", "Secousses de caméra", "Réveil du gardien, capture, éclosion.")
		choix(4, "skipCutscenes", "Cinématiques", "Éclosion et fusion.", { { false, "Voir" }, { true, "Passer" } })
	elseif etat.page == "affichage" then
		choix(1, "hideOthers", "Dragons des autres joueurs", "Les masquer améliore la fluidité.", {
			{ false, "Visibles" },
			{ true, "Masqués" },
		})
		choix(2, "uiScale", "Taille de l'interface", "S'applique tout de suite.", {
			{ 0.85, "Petite" },
			{ 1, "Normale" },
			{ 1.15, "Grande" },
		})
		choix(3, "graphics", "Qualité graphique", "Auto : s'adapte à ton appareil et à la fluidité.", {
			{ "auto", "Auto" },
			{ "faible", "Faible" },
			{ "moyen", "Moyen" },
			{ "eleve", "Élevé" },
			{ "ultra", "Ultra" },
		})
	elseif etat.page == "son" then
		choix(
			1,
			"volAmbiance",
			"Ambiance des biomes",
			"Vent, eau, lave, résonances… (%).",
			{ { 0, "0" }, { 0.25, "25" }, { 0.5, "50" }, { 0.75, "75" }, { 1, "100" } }
		)
		choix(
			2,
			"volEffets",
			"Effets sonores",
			"Gardiens, éclosion, fusion (%).",
			{ { 0, "0" }, { 0.25, "25" }, { 0.5, "50" }, { 0.75, "75" }, { 1, "100" } }
		)
	elseif etat.page == "commandes" then
		local console = Kit.manette or Kit.format == "Console"
		local aide: { { string } } = if console
			then {
				{ "LB", "Choisir un menu, puis changer d'onglet avec RB" },
				{ "A", "Valider et sauter" },
				{ "B", "Fermer le menu" },
				{ "X", "Agir près d'un objet, filtrer dans un menu" },
				{ "Y", "Monter sur ton dragon, puis décoller et te poser" },
				{ "R2", "En vol : élan. A pour monter, B pour descendre" },
				{ "Bas", "Quitter le dragon (croix directionnelle)" },
			}
			elseif Kit.tel() or Kit.format == "Tablet" then {
				{ "", "Joystick à gauche pour marcher, bouton à droite pour sauter" },
				{ "", "Touche l'invite près d'un objet pour agir" },
				{ "", "Sur ton dragon : « Voler », « Monter », « Descendre », « Élan », « Atterrir »" },
				{ "", "Touche ton argent pour voir tes statistiques" },
				{ "", "Touche à côté d'un menu pour le fermer" },
			}
			else {
				{ "E", "Agir : voler un œuf, récolter, incuber, améliorer (ou la touche affichée)" },
				{ "G", "Monter sur ton dragon ou en descendre" },
				{ "F", "Sur ton dragon : décoller, puis te poser" },
				{ "Espace", "Sauter ; en vol : monter" },
				{ "C", "En vol : descendre ou piquer (aussi Ctrl)" },
				{ "Maj", "En vol : élan" },
				{ "Échap", "Menu Roblox : volume, qualité graphique" },
			}
		local ha = math.min(if tel then 4.4 else 5.2, ctx.h / #aide - 0.6)
		for i, a in aide :: { { string } } do
			local f = Kit.bande(c, en(x0, (i - 1) * (ha + 0.6), ld, ha))
			local x = 1.1
			if a[1] ~= "" then
				x = 6.4
				if console then
					local z = Kit.zone(f, { Position = dim(0, 1.1, 0.5, -1.2), Size = dim(0, 4.6, 0, 2.4) })
					Kit.ligne(z, 0, Enum.HorizontalAlignment.Center)
					Kit.touche(z, a[1], 1, 2.3)
				else
					local z = Kit.zone(f, { Position = dim(0, 0.8, 0.5, -1.3), Size = dim(0, 5, 0, 2.6) })
					Kit.ligne(z, 0, Enum.HorizontalAlignment.Center)
					Kit.plaque(z, a[1], Kit.BLANC, Kit.NOIR, 1.15)
				end
			end
			Kit.texte(f, a[2], { t = 1.15, ajuste = true }, { Position = dim(0, x, 0, 0), Size = dim(1, -x - 1, 1, 0) })
		end
	else
		local a = s.assist or { level = "complet", path = false, grimoire = {} }
		local NOMS = { complet = "Complète", discret = "Discrète", aucun = "Aucune" }
		Kit.section(c, "Aide du jeu", { Position = dim(0, x0, 0, 0), Size = dim(0, ld, 0, 2.2) }, { ajuste = true })
		local lb = (ld - 1.2) / 3
		for i, niv in Assistance.Levels do
			local actif = a.level == niv
			Kit.bouton(
				c,
				NOMS[niv],
				{ cle = "Aide_" .. niv, c = if actif then "vert" else "neutre", t = 1.2 },
				en(x0 + (i - 1) * (lb + 0.6), 2.6, lb, 3.4),
				function()
					ctx.envoyer("Assistance", niv)
				end
			)
		end
		Kit.texte(
			c,
			if a.level == "complet"
				then "Un conseil à la fois, avec une flèche. Il disparaît dès que c'est fait."
				elseif a.level == "discret" then "Un petit conseil replié dans un coin, sans flèche."
				else "Aucun conseil. Le grimoire ci-dessous reste disponible.",
			{ t = 1.05, multi = true, couleur = Kit.SOURD },
			{ Position = dim(0, x0, 0, 6.4), Size = dim(0, ld, 0, 2.4) }
		)
		Kit.bouton(
			c,
			if a.path then "Chemin lumineux : activé" else "Chemin lumineux : désactivé",
			{ cle = "Chemin", c = if a.path then "bleu" else "neutre", t = 1.15 },
			en(x0, 9, ld, 3.2),
			function()
				ctx.envoyer("Assistance", if a.path then "chemin_off" else "chemin_on")
			end
		)
		-- grimoire (CQ phase 1) : TOUTES les pages sont consultables, même celles pas encore découvertes
		local y = 12.8
		local total, vues = 0, 0
		for i, conseil in Assistance.Hints do
			if AideTextes[i] then
				total += 1
				if a.grimoire and a.grimoire[conseil.id] then
					vues += 1
				end
			end
		end
		Kit.section(
			c,
			`Grimoire · {vues}/{total} découvertes`,
			{ Position = dim(0, x0, 0, y), Size = dim(0, ld, 0, 2) },
			{ ajuste = true }
		)
		local liste =
			Kit.defile(c, { Name = "Grimoire", Position = dim(0, x0, 0, y + 2.3), Size = dim(0, ld, 1, -(y + 2.3)) })
		local pile = Kit.pile(liste, 0.5)
		for i, conseil in Assistance.Hints do
			local e = AideTextes[i]
			if e then
				local vue = a.grimoire and a.grimoire[conseil.id] == true
				local f =
					Kit.bande(liste, { LayoutOrder = i, Size = dim(1, -1, 0, 0), AutomaticSize = Enum.AutomaticSize.Y })
				Kit.marge(f, 1, 0.6)
				Kit.pile(f, 0.2)
				Kit.titre(
					f,
					if vue then e.t else e.t .. " · à découvrir",
					1.15,
					{ LayoutOrder = 1, Size = dim(1, 0, 0, 1.7) },
					{ ajuste = true, couleur = if vue then nil else Kit.SOURD }
				)
				local x = if Kit.doigt() then e.xTactile or e.x else e.x
				local q = if Kit.doigt() then e.qTactile or e.q else e.q
				Kit.texte(f, x .. " " .. q, { t = 1, multi = true, couleur = Kit.SOURD }, { LayoutOrder = 2 })
			end
		end
		local function canevas()
			liste.CanvasSize = UDim2.fromOffset(0, pile.AbsoluteContentSize.Y + 8)
		end
		pile:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(canevas)
		canevas()
	end
end

return Ecran
