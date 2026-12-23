--!strict
-- HUD et menus (phase 8, direction « Grand Ciel »). Ce module tient la coque : boutons permanents, ouverture et
-- fermeture des écrans (UI/Ecrans), onglets, manette, réglages. Il n'affiche que l'état envoyé par le serveur.
-- Toute l'interface est mesurée en rem et reconstruite quand l'écran, la taille choisie ou la commande change.
local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = game.ReplicatedStorage.Shared
local Catalog = require(Shared.Catalog)
local GameConfig = require(Shared.Config.GameConfig)
local Net = require(Shared.Net)

local UI = script.Parent
local State = require(UI.Parent.Controllers.State)
local Visuals = require(UI.Parent.Controllers.Visuals)
local GraphicsProfile = require(UI.Parent.Controllers.GraphicsProfile)
local RisqueOeuf = require(UI.Parent.Controllers.RisqueOeuf)
local SensationsFx = require(UI.Parent.Controllers.SensationsFx)
local Apercu = require(UI.Apercu)
local Commun = require(UI.Commun)
local Donnees = require(UI.Donnees)
local Fenetre = require(UI.Fenetre)
local Kit = require(UI.Kit)
local Notifs = require(UI.Notifs)
local Royaume = require(UI.Royaume)
local E = UI.Ecrans
local MesOeufs = require(E.MesOeufs)
local Reglages = require(E.Reglages)
local Index = require(E.Index)

local dim, creer = Kit.dim, Kit.creer
local hex = Color3.fromHex

local Hud = {}
local player = Players.LocalPlayer

-- ===== écrans et onglets =====
local ECRANS = (
	{
		Sac = require(E.Sac),
		SacOeufs = MesOeufs.ecran("Sac", "backpack", "sac", "sac"),
		Fioles = require(E.Fioles),
		Dragons = require(E.Dragons),
		Fusion = require(E.Fusion),
		Montures = require(E.Montures),
		Selles = require(E.Selles),
		Compagnons = require(E.Compagnons),
		Lezards = require(E.Lezards),
		Roll = require(E.Roll),
		Index = Index.Index,
		IndexLezards = Index.IndexLezards,
		IndexOeufs = Index.IndexOeufs,
		IndexMutations = Index.IndexMutations,
		Rebirth = require(E.Rebirth),
		Arene = require(E.Arene), -- finalisation : Colisée des Blasons
		Ameliorations = require(E.Ameliorations),
		Oeufs = require(E.Incubateurs),
		MesOeufs = MesOeufs.ecran("Incubateurs", "egg", "incubateurs", "oeufs"),
		Parametres = Reglages,
		BonRetour = require(E.Retour),
	} :: any
) :: { [string]: Fenetre.Ecran }
local ONGLETS = {
	sac = { { "Sac", "Orbes" }, { "SacOeufs", "Œufs" }, { "Fioles", "Fioles" } },
	dragons = {
		{ "Dragons", "Collection" },
		{ "Fusion", "Fusion" },
		{ "Montures", "Montures" },
		{ "Selles", "Selles" },
		{ "Compagnons", "Compagnons" },
	},
	lezards = { { "Lezards", "Mon équipe" } }, -- 2026-12-18 nuit : le Roll se fait sur les socles (SoclesFx)
	index = {
		{ "Index", "Dragons" },
		{ "IndexLezards", "Lézards" },
		{ "IndexOeufs", "Œufs" },
		{ "IndexMutations", "Mutations" },
	},
	oeufs = { { "Oeufs", "Incubation" }, { "MesOeufs", "Mes œufs" } },
} :: { [string]: { { string } } }
-- audit F158 : aucune action du jeu ne donne encore de fiole (seulement un cadeau de l'équipe) ; l'onglet, toujours vide,
-- promettait un objet introuvable. Il apparaît dès que le joueur en possède une.
local function ongletsDe(groupe: string): { { string } }
	local l = ONGLETS[groupe] or {}
	if groupe ~= "sac" then
		return l
	end
	for _, n in (State.Current and State.Current.items) or {} do
		if n > 0 then
			return l
		end
	end
	return { l[1], l[2] }
end
local ANCIENS = { Equipe = "Montures" } :: { [string]: string } -- noms utilisés avant la phase 8
local TAILLES =
	{ PC = { 86, 51.5 }, Tablet = { 75.5, 51 }, Phone = { 77, 35 }, Console = { 86, 45 } } :: { [string]: { number } }

-- ===== état local =====
local gui: ScreenGui
local coque: Frame -- éléments permanents, reconstruits avec l'interface
local remHud, remFen = 16, 16
local echelle = 1
local etats: { [string]: { [string]: any } } = {}
local function etatDe(groupe: string): { [string]: any }
	local e: { [string]: any }? = etats[groupe]
	if e then
		return e
	end
	local neuf: { [string]: any } = {}
	etats[groupe] = neuf
	return neuf
end
type Courant = {
	id: string,
	ecran: Fenetre.Ecran,
	fen: Fenetre.Fen,
	sig: string,
	ctx: Fenetre.Ctx,
	vifs: { ({ [string]: any }) -> () },
	actions: { [string]: () -> () },
	noms: { [string]: string }, -- nom de chaque action, pour le bandeau d'aide
}
local courant: Courant? = nil
local vifsHud: { ({ [string]: any }) -> () } = {}
local pointeur, enAttente = false, false
local tutoriel = false -- pendant le tutoriel : statistiques et objectif cachés
-- V324 (audit F5, F6) : étape de l'introduction en cours (nil : terminée). Une seule consigne à la fois : le HUD ne
-- garde alors que l'argent, la vitesse, Accueil / Sauvage, la monture et les réglages.
local function introduction(): string?
	local e = player:GetAttribute("IntroEtape")
	return if type(e) == "string" and e ~= "libre" then e else nil
end

Hud.Change = Instance.new("BindableEvent") -- menu ouvert, fermé, ou interface reconstruite

-- construit avec l'unité voulue, puis rend celle qui était en cours
local function avec(rem: number, f: () -> ())
	local avant = Kit.rem
	Kit.rem = rem
	f()
	Kit.rem = avant
end
function Hud.avec(f: () -> ())
	avec(remHud, f)
end
function Hud.gui(): ScreenGui
	return gui
end
-- F326 : le titre d'un gardien s'affiche à la place de la carte du sac, au lieu de la couvrir
local finTitre = 0
function Hud.titre(duree: number)
	finTitre = os.clock() + duree
	Hud.refresh()
	task.delay(duree + 0.05, Hud.refresh)
end
function Hud.menu(): (string?, Frame?)
	local c = courant
	if c then
		return c.id, c.fen.racine
	end
	return nil, nil
end
function Hud.cible(nom: string): GuiObject? -- bouton du HUD (tutoriel)
	return if coque then coque:FindFirstChild(nom, true) :: GuiObject? else nil
end
function Hud.enTutoriel(v: boolean)
	if v ~= tutoriel then
		tutoriel = v
		Hud.refresh()
	end
end
function Hud.deviceProfile(): Kit.Format
	return Kit.detecter()
end

function Hud.notify(genre: string, texte: string)
	avec(remHud, function()
		Notifs.montrer(genre, texte)
	end)
end

-- ===== menus =====
local function envoyer(nom: string, ...: any)
	Net.event(nom):FireServer(...)
end
local rendu: { [string]: boolean } = {} -- chat et liste des joueurs : état d'AVANT le menu (téléphone)
local function gameplay(visible: boolean)
	ProximityPromptService.Enabled = visible
	avec(remHud, function()
		Notifs.menu(not visible)
	end)
	if not UserInputService.TouchEnabled then
		return
	end
	GuiService.TouchControlsEnabled = visible
	for _, t in { Enum.CoreGuiType.Chat, Enum.CoreGuiType.PlayerList } do
		if visible then
			if rendu[t.Name] then
				StarterGui:SetCoreGuiEnabled(t, true)
			end
			rendu[t.Name] = nil
		elseif Kit.tel() and rendu[t.Name] == nil then
			-- audit F150 : une interface reconstruite menu ouvert repassait ici et notait « masqué » comme état
			-- d'origine : le chat ne revenait plus jamais après le premier menu
			rendu[t.Name] = StarterGui:GetCoreGuiEnabled(t)
			StarterGui:SetCoreGuiEnabled(t, false)
		end
	end
end

-- phase 2 : un écran « Royaume » est construit et rafraîchi avec la palette du Royaume
local function portee(c: Courant, f: () -> ())
	if Royaume.ecran(c.id) then
		Royaume.dans(f)
	else
		f()
	end
end

-- Validation CQ V3 : sur une matière sombre (antre, forge, autel), le texte posé directement sur le fond (hors des
-- cadres opaques) passe en clair avec un contour ; avant, « Choisir un compagnon » ou « Sur qui l'utiliser ? »
-- restaient brun foncé sur la grotte ou l'autel, illisibles.
local SOMBRES = { antre = true, forge = true, autel = true }
local function eclaircir(z: Instance, matiere: string?)
	if not (matiere and SOMBRES[matiere]) then
		return
	end
	for _, x in z:GetChildren() do
		if x:IsA("TextLabel") then
			x.TextColor3 = Color3.fromHex("fff6dc")
			local t = x:FindFirstChildOfClass("UIStroke") or Instance.new("UIStroke")
			t.Color, t.Thickness, t.Transparency = Color3.fromHex("1a0d05"), 1.5, 0
			t.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
			t.Parent = x
		elseif
			x:IsA("Frame")
			and x.BackgroundTransparency >= 0.99
			and not x:IsA("ScrollingFrame")
			and not x:FindFirstChildOfClass("UIStroke")
		then
			eclaircir(x, matiere) -- conteneur invisible : on descend ; un cadre visible garde ses couleurs
		end
	end
end

local function remplir(c: Courant)
	local s = State.Current
	if not s then
		return
	end
	local sel = GuiService.SelectedObject
	local nom = if sel and sel:IsDescendantOf(c.fen.racine) then sel.Name else nil
	local defil: { [string]: Vector2 } = {}
	for _, d in c.fen.corps:GetDescendants() do
		if d:IsA("ScrollingFrame") then
			defil[d.Name] = d.CanvasPosition
		end
	end
	Apercu.detacher(c.fen.racine) -- les aperçus 3D survivent à la reconstruction du menu
	for _, z in { c.fen.corps, c.fen.droite } do
		for _, x in z:GetChildren() do
			if x:IsA("GuiObject") then
				Kit.jeter(x)
			end
		end
	end
	Kit.rem = remFen
	Kit.nouvellesCles()
	table.clear(c.vifs)
	table.clear(c.actions)
	table.clear(c.noms)
	c.ctx.s = s
	c.ctx.defil = defil
	c.sig = c.ecran.signature(s, c.ctx.etat)
	portee(c, function()
		c.ecran.construire(c.ctx)
		if c.ecran.droite then
			c.ecran.droite(c.ctx, c.fen.droite)
		else
			Commun.bourse(c.ctx, c.fen.droite)
		end
		for _, f in c.vifs do
			f(s)
		end
	end)
	eclaircir(c.fen.corps, Royaume.matiere(c.id))
	local function replacer()
		for _, d in c.fen.corps:GetDescendants() do
			if d:IsA("ScrollingFrame") and defil[d.Name] then
				d.CanvasPosition = defil[d.Name]
			end
		end
	end
	if next(defil) then
		replacer()
		task.defer(replacer) -- après le calcul des tailles
	end
	if nom then
		task.defer(Fenetre.viser, c.fen.racine, nom)
	end
end

local function pastilles(id: string): string?
	local s = State.Current
	if not s then
		return nil
	end
	local n = 0
	if id == "Oeufs" then
		for _, e in s.eggs do
			if e.state == "incubating" and (e.readyAt or math.huge) <= Donnees.maintenant() then
				n += 1
			end
		end
	elseif id == "Fioles" then
		for _, q in s.items or {} do
			n += q
		end
	end
	return if n > 0 then tostring(n) else nil
end

-- ===== zones du HUD sous une fenêtre =====
-- audit F302 : une fenêtre coupait en deux les cases, la bourse ou la carte « Objectif » qui dépassaient de son bord. Une
-- zone du HUD que la fenêtre touche se cache tant qu'elle est ouverte ; les autres restent. `montrer` garde le choix du jeu.
local voulus: { [GuiObject]: boolean } = {}
local couverts: { [GuiObject]: boolean } = {}
local function montrer(o: GuiObject, v: boolean)
	voulus[o] = v
	o.Visible = v and not couverts[o]
end
-- une rangée ou une colonne sans fond prend la place de ses boutons
local function placeDe(o: GuiObject): (Vector2, Vector2)
	local a, b = o.AbsolutePosition, o.AbsolutePosition + o.AbsoluteSize
	if o.BackgroundTransparency < 1 then
		return a, b
	end
	local x0, y0, x1, y1 = math.huge, math.huge, -math.huge, -math.huge
	for _, e in o:GetChildren() do
		if e:IsA("GuiObject") and e.Visible then
			local p, q = e.AbsolutePosition, e.AbsolutePosition + e.AbsoluteSize
			x0, y0, x1, y1 = math.min(x0, p.X), math.min(y0, p.Y), math.max(x1, q.X), math.max(y1, q.Y)
		end
	end
	if x0 < x1 then
		return Vector2.new(x0, y0), Vector2.new(x1, y1)
	end
	return a, b
end
local function recouvrir()
	if not coque then
		return
	end
	local d = Fenetre.dialogueOuvert()
	local cadre = if courant then courant.fen.cadre elseif d then d.cadre else nil
	for _, o in coque:GetChildren() do
		-- « Ombre » et « …_Lisere » suivent leur plaque
		if not o:IsA("GuiObject") or o.Name == "Ombre" or string.find(o.Name, "_Lisere", 1, true) then
			continue
		end
		local cache = false
		if cadre then
			local a, b = placeDe(o)
			-- menu ouvert, les notifications prennent la place des statistiques (Notifs.menu)
			cache = o.Name == "Statistiques"
				or (a.X < cadre.Max.X - 2 and b.X > cadre.Min.X + 2 and a.Y < cadre.Max.Y - 2 and b.Y > cadre.Min.Y + 2)
		end
		if cache ~= (couverts[o] == true) then
			if voulus[o] == nil then
				voulus[o] = o.Visible
			end
			couverts[o] = cache
			o.Visible = voulus[o] == true and not cache
		end
	end
end

local ouvrir: (string, boolean?) -> ()
local function fermer(rapide: boolean?)
	local c = courant
	if not c then
		return
	end
	courant = nil
	Fenetre.fermerDialogues()
	c.fen.fermer(rapide)
	GuiService.SelectedObject = nil
	Kit.rem = remHud
	gameplay(true)
	recouvrir()
	Hud.aide()
	Hud.Change:Fire()
end

function ouvrir(nomVoulu: string, sansAnim: boolean?)
	local id = ANCIENS[nomVoulu] or nomVoulu
	local ecran = ECRANS[id]
	if not ecran or not State.Current then
		return
	end
	local avant = courant
	Fenetre.fermerDialogues()
	local groupe = ecran.groupe or id
	local etat = etatDe(groupe)
	if not avant or avant.id ~= id then
		etat.cherche = nil
		etat.compte = nil
	end
	local function titreDe(nom: string): string
		local e = ECRANS[nom] :: any
		return if Royaume.ecran(nom) and e.titreRoyaume then e.titreRoyaume else e.titre
	end
	local onglets = {}
	local gabarit = titreDe(id)
	for _, o in ongletsDe(groupe) do
		table.insert(onglets, { id = o[1], texte = o[2], pastille = pastilles(o[1]) })
		local tt = titreDe(o[1])
		if #tt > #gabarit then
			gabarit = tt
		end
	end
	local t = if ecran.taille then ecran.taille[Kit.format] else TAILLES[Kit.format]
	-- « Grande » ne doit pas faire sortir une fenêtre de l'écran
	local base = remHud / echelle
	remFen = math.min(remHud, gui.AbsoluteSize.X * 0.985 / t[1], gui.AbsoluteSize.Y * 0.965 / t[2])
	if Kit.manette and not Kit.tel() then -- place pour la barre d'aide
		remFen = math.min(remFen, (gui.AbsoluteSize.Y - 4 * base) / t[2])
	end
	Kit.rem = remFen
	Kit.nouvellesCles()
	local c: Courant = { id = id, ecran = ecran, sig = "", vifs = {}, actions = {}, noms = {} } :: any
	local memeGroupe = avant ~= nil and (avant.ecran.groupe or avant.id) == groupe
	local options: Fenetre.Options = {
		titre = titreDe(id),
		gabarit = gabarit,
		icone = ecran.icone,
		couleur = ecran.couleur,
		onglets = onglets,
		actif = id,
		l = t[1],
		h = t[2],
		sansAnim = sansAnim or memeGroupe,
		centre = ecran.centre,
		matiere = Royaume.matiere(id),
		fermer = fermer,
		onglet = function(autre)
			ouvrir(autre)
		end,
	}
	c.id = id
	portee(c, function()
		c.fen = Fenetre.creer(gui, options)
	end)
	c.fen.racine:SetAttribute("Menu", id)
	c.ctx = {
		corps = c.fen.corps,
		l = c.fen.l,
		h = c.fen.h,
		s = State.Current,
		etat = etat,
		gui = gui,
		vif = function(f)
			table.insert(c.vifs, f)
		end,
		refaire = function()
			if courant == c then
				remplir(c)
			end
		end,
		defil = {},
		partie = function(construire)
			local objet: GuiObject? = nil
			local suivis: { ({ [string]: any }) -> () } = {}
			return function()
				for _, f in suivis do -- les suivis en direct de l'ancienne partie s'en vont avec elle
					local i = table.find(c.vifs, f)
					if i then
						table.remove(c.vifs, i)
					end
				end
				if objet then
					Apercu.detacher(objet) -- même dragon : son aperçu 3D est gardé
					Kit.rendreCles(objet)
					objet:Destroy()
				end
				local n, r0 = #c.vifs, Kit.rem
				Kit.rem = remFen
				portee(c, function()
					objet = construire()
				end)
				Kit.rem = r0
				suivis = table.move(c.vifs, n + 1, #c.vifs, 1, {})
				task.defer(Hud.aide) -- « Y : Protéger » suit le dragon montré
			end
		end,
		ouvrir = ouvrir,
		fermer = fermer,
		envoyer = envoyer,
		notifier = Hud.notify,
		action = function(touche, f, nom)
			c.actions[touche] = f
			c.noms[touche] = nom or (if touche == "X" then "Filtrer" else "Action rapide")
		end,
	}
	courant = c
	remplir(c)
	if avant then
		avant.fen.fermer(memeGroupe or sansAnim)
	else
		gameplay(false)
	end
	recouvrir()
	if Kit.manette then
		task.defer(Fenetre.viser, c.fen.racine)
	end
	if id == "Index" then
		envoyer("IndexOpened")
	end
	Hud.aide()
	Hud.Change:Fire()
end
-- depuis le HUD, une invite ou la station de fusion : rouvrir le menu déjà ouvert le ferme
function Hud.open(nom: string)
	if courant and courant.id == (ANCIENS[nom] or nom) then
		fermer()
	else
		ouvrir(nom)
	end
end
function Hud.fermer()
	fermer()
end
-- écran « Dragons » ouvert sur un dragon précis
function Hud.montrerDragon(uid: string)
	etatDe("dragons").choix = uid
	ouvrir("Dragons")
end

-- petite fenêtre ouverte depuis le jeu, sans menu (cadeau du jour, audit F304) : même cadre, même voile, même croix et
-- même touche B que les autres. nil si un menu, une fenêtre ou une cinématique occupe l'écran. `o.construire` remplit la
-- fenêtre ; il est rappelé quand l'interface est reconstruite (écran tourné, manette branchée…).
type OptionsDialogue = {
	titre: string,
	couleur: string,
	l: number,
	h: number,
	construire: (Fenetre.Dialogue) -> (),
	ferme: () -> (),
}
local surHud: OptionsDialogue? = nil
function Hud.dialogue(o: OptionsDialogue): boolean
	if courant or Fenetre.dialogueOuvert() or not gui or not gui.Enabled then
		return false
	end
	local rem = math.min(remHud, gui.AbsoluteSize.X * 0.97 / (o.l + 1.8), gui.AbsoluteSize.Y * 0.95 / (o.h + 0.4))
	Kit.nouvellesCles() -- F323 : à la deuxième ouverture, « Recuperer_2 » : la manette choisissait « Plus tard »
	avec(rem, function()
		Royaume.dans(function()
			local d = Fenetre.dialogue(gui, {
				titre = o.titre,
				couleur = o.couleur,
				l = o.l,
				h = o.h,
				croix = true,
				ferme = function()
					surHud = nil
					o.ferme()
					gameplay(true)
					recouvrir()
					Hud.aide()
					Hud.Change:Fire()
				end,
			})
			surHud = o
			o.construire(d)
		end)
	end)
	gameplay(false)
	recouvrir()
	Hud.aide()
	Hud.Change:Fire()
	return true
end
-- cadeau du jour : sa case n'existe que si un cadeau attend
local cadeau = { attend = false, clic = function() end }
function Hud.cadeau(attend: boolean, clic: () -> ())
	cadeau.clic = clic
	if attend ~= cadeau.attend then
		cadeau.attend = attend
		Hud.refresh()
	end
end

-- monte ou descend si tout est prêt, sinon ouvre le menu pour choisir monture et selle
local function monter()
	local s = State.Current
	if not s then
		return
	end
	local uid = Donnees.monture(s)
	if s.mounted or (uid and Donnees.selle(s)) then
		envoyer("ToggleMount")
	else
		Hud.open("Montures")
	end
end

-- ===== éléments permanents =====
local function plaque(p: Kit.Props, rayon: number, violet: boolean?): Frame
	local q: Kit.Props = p
	local ombre = creer("Frame", coque, {
		AnchorPoint = q.AnchorPoint or Vector2.zero,
		Position = q.Position + dim(0, 0, 0, 0.22),
		Size = q.Size,
		BackgroundColor3 = Kit.ENCRE,
		BackgroundTransparency = 0.67,
		ZIndex = 1,
	})
	ombre.Name = "Ombre"
	Kit.coin(ombre, rayon)
	local dy = dim(0, 0, 0, 0.22)
	q.ZIndex = 2
	local f: Frame
	local cadre: Frame? = nil
	if Kit.theme == "royaume" and violet then
		f = Royaume.plaque(coque, q, rayon)
	else
		f = Kit.boite(coque, q, { coin = rayon, trait = 0.2 })
		if Kit.theme == "royaume" then -- parchemin cerclé d'or
			-- liseré posé PAR-DESSUS la plaque (cadre frère qui la suit) : un enfant serait rangé par la disposition
			-- automatique de la plaque et repousserait son contenu hors de l'écran (jour/nuit vide, vu le 2026-12-15)
			local c = creer("Frame", coque, {
				Name = (q.Name or "Plaque") .. "_Lisere",
				AnchorPoint = f.AnchorPoint,
				Position = f.Position,
				Size = f.Size,
				BackgroundTransparency = 1,
				ZIndex = 3,
			})
			local l = creer("Frame", c, {
				Name = "Lisere",
				BackgroundTransparency = 1,
				Position = dim(0, 0.2, 0, 0.2),
				Size = dim(1, -0.4, 1, -0.4),
				ZIndex = 3,
			})
			Kit.coin(l, math.max(0.3, rayon - 0.2))
			Kit.contour(l, 0.14, Royaume.LISERE)
			for _, prop in { "Position", "Size", "AnchorPoint" } do
				f:GetPropertyChangedSignal(prop):Connect(function()
					(c :: any)[prop] = (f :: any)[prop]
				end)
			end
			cadre = c
		end
	end
	-- audit F166 : « Objectif » replié gardait l'ombre du panneau déplié
	for _, prop in { "Position", "Size", "AnchorPoint" } do
		f:GetPropertyChangedSignal(prop):Connect(function()
			(ombre :: any)[prop] = if prop == "Position" then f.Position + dy else (f :: any)[prop]
		end)
	end
	local function suivre()
		ombre.Visible = f.Visible
		if cadre then
			cadre.Visible = f.Visible
		end
	end
	f:GetPropertyChangedSignal("Visible"):Connect(suivre)
	f.Destroying:Connect(function()
		if cadre then
			cadre:Destroy()
		end
	end)
	suivre()
	return f
end

-- ===== tailles du HUD =====
-- Cases V3 (UI/maquettes_hud_v3, PROPOSITION) : 140 px sur l'écran PC de 1920 px (7,3 rem), 109 px sur le téléphone
-- de 1688 px (5,15 rem). Écrans tactiles : jamais un bouton sous 48 px, jamais une icône de compteur sous 24 px
-- (planche UI/icones_v3/export/_lisibilite.png : 24 px réservé aux compteurs, 48 px et plus pour les boutons).
local MIN_BOUTON, MIN_COMPTEUR = 48, 24 -- pixels, PROVISOIRE
local function stylesV3(): boolean
	return Kit.theme == "royaume" and Kit.IconesV3.Actif
end
local function tactile(): boolean
	return Kit.format == "Phone" or Kit.format == "Tablet"
end
-- taille en rem, relevée au minimum en pixels sur écran tactile
local function auMoins(rem: number, pixels: number): number
	return if tactile() then math.max(rem, pixels / Kit.rem) else rem
end
local function tailleCase(): number
	local tel = Kit.tel()
	local t = if stylesV3() then (if tel then 5.15 else 7.3) else (if tel then 4.8 else 5.6)
	return auMoins(t, MIN_BOUTON)
end
-- première ligne libre sous Accueil / Sauvage, en rem depuis le haut de l'écran (à lire dans Hud.avec)
function Hud.sousNavigation(): number
	return if Kit.tel() then auMoins(3.6, MIN_BOUTON) + 1.3 else auMoins(4.2, MIN_BOUTON) + 1.7
end
-- Bandeau d'une phrase (introduction, recherche d'un adversaire), dans Hud.avec et Royaume.dans : sous cette ligne, entre
-- la plaque d'argent et la monture. Au téléphone, trop large pour la place entre les deux, il passe sous la vitesse, et
-- sous l'alerte des lézards (`alerte` : elle ne vient jamais pendant l'introduction).
function Hud.bandeau(g: ScreenGui, nom: string, liste: { Royaume.BoutonBandeau }, alerte: boolean): Royaume.Bandeau
	local haut, cote = Hud.sousNavigation(), 13.5
	if Kit.tel() then
		haut = 5.75 + auMoins(2.5, MIN_COMPTEUR + 6) + (if alerte then 0.35 + auMoins(1.9, MIN_COMPTEUR + 4) else 0)
		cote = 2 + tailleCase()
	end
	return Royaume.bandeau(g, nom, liste, haut, cote)
end
local function ecartCase(): number
	return if stylesV3() then (if Kit.tel() then 1.25 else 1.2) else 1 -- 1,2 : quatre cases tiennent au-dessus des statistiques
end

-- bouton carré du HUD : couleur du menu, icône qui dépasse, nom
local function carre(
	parent: Instance,
	cle: string,
	icone: string,
	nom: string,
	menu: string,
	ordre: number,
	clic: () -> ()
): ((string?) -> (), GuiObject)
	local tel = Kit.tel()
	local t = tailleCase()
	local m = Kit.MENU[menu]
	if Kit.theme == "royaume" then -- maquettes V2 : écusson à pointe, liseré d'or
		return Royaume.ecusson(parent, cle, icone, nom, m, ordre, t, clic)
	end
	local b = creer("TextButton", nil, {
		Text = "",
		LayoutOrder = ordre,
		Size = dim(0, t, 0, t),
		BackgroundColor3 = Kit.assombrir(m, 0.6),
	})
	Kit.coin(b, 1.4)
	Kit.contour(b, 0.2)
	local f = creer("Frame", b, { Name = "Face", Size = dim(1, 0, 1, -0.36) })
	Kit.coin(f, 1.4)
	creer("UIGradient", f, { Rotation = 90, Color = ColorSequence.new(Kit.eclaircir(m, 0.7), m) })
	Kit.ecailles(f, 1.4, 0.2)
	local ti = if tel then 3 else 3.6
	Kit.icone(b, icone, ti, { AnchorPoint = Vector2.new(0.5, 0), Position = dim(0.5, 0, 0, -0.55), ZIndex = 2 })
	Kit.titre(b, nom, 1, {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = dim(0.5, 0, 1, if tel then -0.35 else -0.6),
		Size = dim(1, 0.5, 0, 1.4),
		ZIndex = 3,
	}, { contour = 0.13, ajuste = true, x = Enum.TextXAlignment.Center })
	Kit.cliquable(b, cle, clic)
	b.Parent = parent
	return Kit.pastille(b), b
end

local function colonne(x: number, droite: boolean, y: number): Frame
	local z = Kit.zone(coque, {
		Name = if droite then "Droite" else "Gauche",
		AnchorPoint = Vector2.new(if droite then 1 else 0, 0),
		Position = dim(if droite then 1 else 0, if droite then -x else x, 0, y),
		Size = dim(0, tailleCase(), 0, 14),
		ZIndex = 2,
	})
	Kit.pile(z, ecartCase(), nil, if droite then Enum.HorizontalAlignment.Right else nil)
	return z
end

local function lignesStats(parent: Instance): ({ [string]: any }) -> ()
	local l = {}
	for i, x in
		{
			{ "strength", "Force" },
			{ "speedPlayer", "Vitesse" }, -- les ailes (« speed ») sont gardées pour le vol
			{ "rebirth", "Rebirth" },
			{ "friends", "Bonus d'amis" },
		} :: { { string } }
	do
		l[i] = Kit.stat(parent, i, x[1], x[2], "")
	end
	return function(s)
		l[1].Text = Donnees.net(s.strength)
		l[2].Text = Donnees.dec(s.speed, 1)
		l[3].Text = tostring(s.rebirths)
		l[4].Text = "+" .. Donnees.pct(s.friendBonus)
	end
end

local statsOuvertes = false
local bandeUtilisee: Rect? = nil -- place des boutons Roblox lors de la dernière construction
local objectifReplie: boolean? = nil -- choix du joueur gardé pendant la session
-- audit F198, F308 : le panneau du Roll se pose sur la carte « Objectif », à moitié cachée : elle se retire (le nouveau
-- panneau, plus haut, la touche aussi au téléphone et sur tablette)
local coin = { carte = nil :: GuiObject?, voulue = false, prise = false }
local function majCoin()
	if coin.carte then
		montrer(coin.carte, coin.voulue and not coin.prise)
	end
end
function Hud.coin(prise: boolean)
	if prise ~= coin.prise then
		coin.prise = prise
		majCoin()
	end
end
local connexionsHud: { RBXScriptConnection } = {}
local function construireHud()
	local tel, touche = Kit.tel(), Kit.format == "Phone" or Kit.format == "Tablet"
	local aide = Kit.manette
	local bas = if aide then 4.8 elseif tel then 0.8 else 1.4
	table.clear(vifsHud)
	for _, c in connexionsHud do
		c:Disconnect()
	end
	table.clear(connexionsHud)
	table.clear(voulus)
	table.clear(couverts)
	Kit.nouvellesCles()
	if coque then
		coque:Destroy()
	end
	coque = Kit.zone(gui, { Name = "Interface", ZIndex = 1 })
	local bandeRoblox = GuiService.TopbarInset -- place des boutons Roblox, en pixels
	bandeUtilisee = bandeRoblox
	local hautR = bandeRoblox.Max.Y / Kit.rem

	-- argent et gain par minute ; toucher la plaque montre les statistiques
	local xa = if tel then math.max(1.4, bandeRoblox.Min.X / Kit.rem + 0.4) else 1.4
	local ya = if tel then 0.8 else math.max(4.2, hautR + 0.3)
	local royal = Kit.theme == "royaume"
	local pa = plaque({ Name = "PlaqueArgent", Position = dim(0, xa, 0, ya), Size = dim(0, 11.5, 0, 4) }, 2, true)
	local ba = creer("TextButton", pa, { Text = "", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) })
	Kit.icone(ba, "coin", 3.1, { Position = dim(0, 0.4, 0.5, -1.55) })
	local argent = Kit.titre(
		ba,
		"0",
		1.8,
		{ Name = "Montant", Position = dim(0, 3.9, 0, 0.3), Size = dim(1, -4.6, 0, 1.95) },
		{ ajuste = true, contour = if royal then 0.13 else nil }
	)
	local gain = Kit.texte(ba, "", {
		t = 0.98,
		police = "gras",
		couleur = if royal then hex("8dff6a") else Kit.PLUS,
		ajuste = true,
		contour = if royal then 0.1 else nil,
	}, { Name = "Gain", Position = dim(0, 3.9, 0, 2.1), Size = dim(1, -4.6, 0, 1.25) }) -- loin du liseré du bas
	-- V324 (brief §8) : compteur PERMANENT de vitesse sous l'argent : icône illustrée, valeur seule (pas de « studs/s »),
	-- couleur bleu électrique distincte de l'or, courte animation à chaque gain. Compact (lisible au téléphone).
	-- audit : vitesse et alerte des lézards sur une même ligne (l'alerte passait derrière le bouton Index)
	local rangee = Kit.zone(pa, {
		Name = "SousArgent",
		Position = dim(0, 0.2, 1, 0.35),
		Size = dim(0, 0, 0, auMoins(2.5, MIN_COMPTEUR + 6)),
		AutomaticSize = Enum.AutomaticSize.X,
	})
	Kit.ligne(rangee, 0.5)
	local pv = Kit.boite(rangee, {
		Name = "CompteurVitesse",
		LayoutOrder = 1,
		Size = dim(0, 0, 0, auMoins(2.5, MIN_COMPTEUR + 6)),
		AutomaticSize = Enum.AutomaticSize.X,
	}, { fond = hex("1d6fd1"), coin = 0.95, trait = 0.13 })
	if stylesV3() then
		Royaume.degrade(pv, 90, 0, hex("63d4ff"), 0.5, hex("2a8ff0"), 1, hex("1546a8"))
		local trait = pv:FindFirstChildOfClass("UIStroke")
		if trait then
			trait.Color = Royaume.CONTOUR
		end
	end
	Kit.marge(pv, 0.25, 0, 0.8, 0)
	Kit.ligne(pv, 0.35)
	Kit.icone(pv, "speedPlayer", auMoins(2.1, MIN_COMPTEUR + 2), { LayoutOrder = 1 })
	local vitesse = Kit.texte(pv, "16", {
		t = 1.15,
		police = "gras",
		couleur = Kit.BLANC,
		contour = if royal then 0.12 else nil,
	}, { Name = "Vitesse", LayoutOrder = 2, Size = dim(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X })
	local derniereVitesse = -1
	table.insert(vifsHud, function(s)
		local v = tonumber(s.speed) or 0
		vitesse.Text = Donnees.dec(v, 1)
		if derniereVitesse >= 0 and v > derniereVitesse + 0.01 and not Kit.reduit then
			local e = pv:FindFirstChildOfClass("UIScale") or creer("UIScale", pv)
			e.Scale = 1.18
			Kit.anime(e, 0.3, { Scale = 1 })
		end
		derniereVitesse = v
	end)
	-- CQ final phase 1 : les lézards ne suivent plus la production (les orbes s'accumulent au collecteur)
	local dernierEtat: any = {}
	-- CQ intégration V2 : pastille compacte (icône lézard + débit) au lieu d'une grande barre rouge ; un clic explique
	-- au téléphone, « Accueil » couvrait le haut de la pastille (audit F93) : elle a sa ligne, centrée sous l'argent
	local alerteLezards = Kit.boite(if tel then pa else rangee, {
		Name = "AlerteLezards",
		LayoutOrder = 2,
		AnchorPoint = Vector2.new(if tel then 0.5 else 0, 0),
		Position = dim(0.5, 0, 1, 0.7 + auMoins(2.5, MIN_COMPTEUR + 6)),
		Size = dim(0, 0, 0, auMoins(1.9, MIN_COMPTEUR + 4)),
		AutomaticSize = Enum.AutomaticSize.X,
		Visible = false,
	}, { fond = hex("ff8a1f"), coin = 0.95, trait = 0.13 })
	if stylesV3() then -- maquettes V3 : pastille d'alerte rouge-orange, contour sombre, liseré d'or
		Royaume.degrade(alerteLezards, 90, 0, hex("ffb07a"), 0.5, hex("f2563a"), 1, hex("a8201a"))
		local trait = alerteLezards:FindFirstChildOfClass("UIStroke")
		if trait then
			trait.Color = Royaume.CONTOUR
		end
	end
	Kit.marge(alerteLezards, 0.25, 0, 0.7, 0)
	Kit.ligne(alerteLezards, 0.3)
	Kit.icone(alerteLezards, "lizard", auMoins(1.6, MIN_COMPTEUR), { LayoutOrder = 1 })
	local texteAlerte = Kit.texte(
		alerteLezards,
		"Lézards débordés",
		{ t = if tel then 1.1 else 0.85, police = "gras", couleur = Kit.BLANC },
		{ LayoutOrder = 2, Size = dim(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X }
	)
	alerteLezards.Active = true
	alerteLezards.InputBegan:Connect(function(entree: InputObject)
		if
			entree.UserInputType ~= Enum.UserInputType.MouseButton1
			and entree.UserInputType ~= Enum.UserInputType.Touch
		then
			return
		end
		local etat, orbes, debit = Donnees.transport(dernierEtat)
		Hud.notify(
			"Warning",
			string.format(
				"Tes lézards transportent %s orbes/min sur %s produites%s. Améliore la vitesse des lézards ou ajoute un lézard actif (Améliorer).",
				Donnees.fmt(debit),
				Donnees.fmt(orbes),
				if etat == "deborde" then " : le surplus attend au collecteur" else ""
			)
		)
	end)

	-- Accueil / Sauvage (au moins 48 px de haut sur écran tactile)
	local hNav = auMoins(if tel then 3.6 else 4.2, MIN_BOUTON)
	-- audit F204 : sur un petit téléphone, « Accueil » couvrait le bord de la plaque d'argent ; les deux boutons se
	-- décalent (plaque de 11,5 rem, puis 0,7 d'écart, puis la moitié de leurs 21,2 rem)
	local milieu = math.max(gui.AbsoluteSize.X / Kit.rem / 2, if tel then xa + 11.5 + 0.7 + 10.6 else 0)
	local nav = Kit.zone(coque, {
		Name = "Navigation",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = if tel then dim(0, milieu, 0, 0.7) else dim(0.5, 0, 0, 0.9),
		Size = dim(0, if tel then 22 else 27, 0, hNav),
		ZIndex = 2,
	})
	Kit.ligne(nav, 0.8, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Top)
	local tb = dim(0, if tel then 10.2 else 12.6, 0, hNav)
	-- V253 : avec les cases V3, Accueil et Sauvage prennent le même cadre léger (liseré d'or, émail bleu / vert des
	-- maquettes, icônes V3 home / wild) ; gris = indisponible (transport d'un œuf, zone sauvage fermée la nuit)
	local function boutonNav(texte: string, o: { [string]: any }, p: { [string]: any }, clic: () -> ()): Kit.Bouton
		if stylesV3() then
			return Royaume.navV3(nav, o.cle, texte, { c = o.c, i = o.i, h = hNav, tt = o.t }, p, clic)
		end
		return Kit.bouton(nav, texte, o, p, clic)
	end
	local accueil = boutonNav(
		"Accueil",
		{ cle = "accueil", c = "bleu", i = "home", gros = not tel, t = if tel then 1.3 else 1.45 },
		{
			LayoutOrder = 1,
			Size = tb,
		},
		function()
			if player:GetAttribute("CarryingEgg") then -- le serveur refuse aussi : on explique sans attendre
				Hud.notify("Error", "Pas pendant le transport d'un œuf : rapporte-le d'abord")
				return
			end
			envoyer("Teleport", "Home")
		end
	)
	local sauvage = boutonNav(
		"Sauvage",
		{ cle = "sauvage", c = "vert", i = "wild", gros = not tel, t = if tel then 1.3 else 1.45 },
		{ LayoutOrder = 2, Size = tb },
		function()
			if player:GetAttribute("CarryingEgg") then
				Hud.notify("Error", "Pas pendant le transport d'un œuf : rapporte-le d'abord")
				return
			end
			envoyer("Teleport", "Wild")
		end
	)
	local nuitSauvage = false
	local navAvant = "?"

	-- jour et nuit : sur une ligne, à la hauteur des boutons Roblox (la liste des joueurs est juste dessous)
	local hj = if tel then 3 else math.clamp(hautR - 0.5, 2.2, 3.2)
	-- audit F303 : centrée sur ces boutons (elle touchait presque le bord du haut)
	local yj = math.max(0.3, (bandeRoblox.Min.Y + bandeRoblox.Max.Y) / 2 / Kit.rem - hj / 2)
	local pj = plaque({
		Name = "JourNuit",
		AnchorPoint = Vector2.new(1, 0),
		Position = dim(1, -1.4, 0, if tel then 0.8 else yj),
		Size = dim(0, 19, 0, hj), -- 16 au téléphone : la jauge n'y faisait plus que 11 pixels (audit F303)
	}, hj / 2)
	Kit.marge(pj, 0.6, 0)
	Kit.ligne(pj, 0.45)
	local ti = auMoins(math.min(2.2, hj - 0.5), MIN_COMPTEUR)
	local i1 = Kit.icone(pj, "day", ti, { LayoutOrder = 1 })
	local i1n = Kit.icone(pj, "night", ti, { LayoutOrder = 1, Visible = false })
	local lj = Kit.texte(pj, "", { t = 1 }, { LayoutOrder = 2, Name = "Quand" })
	local mj = Kit.texte(pj, "", { t = 1.1, police = "gras" }, { LayoutOrder = 3, Name = "Compte" })
	local zj = Kit.zone(pj, { LayoutOrder = 4, Size = dim(0, 0, 0, 0.85) })
	Kit.etire(zj)
	local jj, remplirJ = Kit.jauge(zj, 0, hex("ffb300"), { Size = UDim2.fromScale(1, 1) })
	local plein = jj:FindFirstChild("Plein") :: Frame
	local i2 = Kit.icone(pj, "night", ti, { LayoutOrder = 5 })
	local i2j = Kit.icone(pj, "day", ti, { LayoutOrder = 5, Visible = false })
	local nuitAvant: boolean? = nil
	table.insert(vifsHud, function()
		local nuit, reste, part = Donnees.jourNuit()
		reste = math.ceil(reste)
		local impose = game.ReplicatedStorage:GetAttribute("AdminCycle") -- Admin : jour/nuit imposé, horloge figée
		mj.Text = if impose == "jour" or impose == "nuit"
			then "figé"
			else string.format("%d:%02d", reste // 60, reste % 60)
		remplirJ(part)
		if nuit ~= nuitAvant then
			nuitAvant = nuit
			lj.Text = if nuit then "Jour dans" else "Nuit dans"
			i1.Visible, i1n.Visible, i2.Visible, i2j.Visible = not nuit, nuit, not nuit, nuit
			plein.BackgroundColor3 = if nuit then hex("6a5cff") else hex("ffb300")
			nuitSauvage = nuit -- la zone sauvage est fermée la nuit (couleur appliquée avec le transport, plus bas)
		end
		-- CQ V10 final : cycle imposé par un admin, « Jour imposé » au lieu de « Nuit dans figé » (mesuré dans Studio)
		if impose == "jour" or impose == "nuit" then
			lj.Text = if impose == "jour" then "Jour" else "Nuit"
			mj.Text = "imposé"
		elseif lj.Text == "Jour" or lj.Text == "Nuit" then
			lj.Text = if nuit then "Jour dans" else "Nuit dans"
		end
	end)

	-- colonnes ; sur ordinateur, à droite, sous la liste des joueurs de Roblox
	-- sous l'alerte des lézards (ya + 4,4 à ya + 6,6) : en tablette, elle passait sous l'écusson Index
	-- audit F101 : + 0,6 pour que l'anneau d'un conseil autour d'Index ne touche plus le compteur de vitesse
	local gauche = colonne(1.4, false, if tel then 6 else ya + 7.6)
	local yd = if tel then 6 elseif touche then 7 else math.max(7, hautR + 175 / Kit.rem)
	local droite = colonne(1.4, true, yd)
	local pIndex = carre(gauche, "index", "index", "Index", "index", 1, function()
		Hud.open("Index")
	end)
	local pRebirth = carre(gauche, "rebirth", "rebirth", "Rebirth", "rebirth", 2, function()
		Hud.open("Rebirth")
	end)
	-- finalisation : accès à l'Arène (sous Index et Rebirth ; aucun bouton existant déplacé)
	carre(gauche, "arene", "arena", "Arène", "dragons", 3, function()
		Hud.open("Arene")
	end)
	-- audit F304 : le cadeau du jour avait un bouton à part, plus petit, sans nom ni « ! ». Quatrième case de la colonne sur
	-- PC ; au doigt (joystick), à la manette (bande d'aide) et dans une petite fenêtre de PC (elle passait sous les
	-- statistiques), la place manque dessous : à droite d'« Arène »
	local finColonne = ya + 7.6 + 4 * tailleCase() + 3 * ecartCase()
	local hautStats = gui.AbsoluteSize.Y / Kit.rem - bas - 8.4
	local aCote = touche or aide or finColonne + 0.6 > hautStats
	local pCadeau, bCadeau = carre(
		if aCote then coque else gauche,
		"cadeau",
		"cadeau",
		"Cadeau",
		"compagnons",
		4,
		function()
			cadeau.clic()
		end
	)
	pCadeau("!")
	bCadeau.Visible = false
	if aCote then
		local cote = tailleCase()
		bCadeau.Position = dim(0, 1.4 + cote + 1.1, 0, (if tel then 6 else ya + 7.6) + 2 * (cote + ecartCase()))
		bCadeau.ZIndex = 2
	end
	local _, bMonture = carre(droite, "monture", "mount", "Monture", "montures", 1, monter)
	-- phase 2 : état de la monture à gauche de l'écusson (montée, à pied, aucune) ; dessous, il cachait le nom
	local etatMonture = Kit.plaque(bMonture, "", Kit.ENCRE, Kit.BLANC, 0.78, {
		Name = "EtatMonture",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(0, -Kit.px(1.2), 0.4, 0), -- hors du halo des conseils (audit F182)
		ZIndex = 6,
	})
	local texteMonture = etatMonture:FindFirstChildWhichIsA("TextLabel", true)
	if stylesV3() then -- maquettes V3 : étiquette sombre cerclée d'or, comme les compteurs
		local trait = etatMonture:FindFirstChildOfClass("UIStroke")
		if trait then
			trait.Color = hex("e09a1c")
		end
	end
	carre(droite, "reglages", "settings", "Réglages", "parametres", 2, function()
		Hud.open("Parametres")
	end)
	pIndex(nil)

	-- barre du bas
	local t = tailleCase()
	local barre = Kit.zone(coque, {
		Name = "Barre",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = dim(0.5, 0, 1, -bas + (if tel then 0 else 0.4)),
		Size = dim(0, t * 5 + 4, 0, t),
		ZIndex = 2,
	})
	Kit.ligne(barre, 0.8, Enum.HorizontalAlignment.Center)
	local pastilleOeufs
	for i, x in
		{
			{ "sac", "backpack", "Sac", "sac", "Sac" },
			{ "dragons", "dragon", "Dragons", "dragons", "Dragons" },
			{ "lezards", "lizard", "Lézards", "lezards", "Lezards" },
			{ "oeufs", "egg", "Œufs", "incubateurs", "Oeufs" },
			{ "ameliorer", "upgrade", "Améliorer", "ameliorations", "Ameliorations" },
		} :: { { string } }
	do
		local p, bouton = carre(barre, x[1], x[2], x[3], x[4], i, function()
			Hud.open(x[5])
		end)
		if x[1] == "oeufs" then
			pastilleOeufs = p
			-- V256 : la case Œufs pulse quand on attrape un œuf (SensationsFx.PriseOeuf)
			if typeof(bouton) == "Instance" and bouton:IsA("GuiObject") then
				table.insert(
					connexionsHud,
					SensationsFx.PriseOeuf.Event:Connect(function()
						SensationsFx.pulser(bouton, 1.25)
					end)
				)
			end
		end
	end

	-- sac à dos
	local ls = if tel then 23 else 28
	local ps = plaque({
		Name = "sacados",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = dim(0.5, 0, 1, -bas - t - (if tel then 0.8 else 0.7)),
		Size = dim(0, ls, 0, if tel then 3.3 else 3.7),
	}, 1.3)
	local tis = if tel then 2.6 else 2.9
	Kit.icone(ps, "backpack", tis, { Position = dim(0, 0.5, 0.5, -tis / 2) })
	Kit.titre(ps, "Sac à dos", 1.1, { Position = dim(0, 4, 0, 0.25) })
	local nsac = Kit.texte(
		ps,
		"",
		{ t = 1.1, police = "gras", x = Enum.TextXAlignment.Right },
		{ Name = "Compte", AnchorPoint = Vector2.new(1, 0), Position = dim(1, -1, 0, 0.25) }
	)
	local seg = Kit.zone(ps, { Position = dim(0, 4, 1, -1.4), Size = dim(1, -5, 0, 0.9) })
	Kit.ligne(seg, 0.18)
	local cases: { Frame } = {}
	for i = 1, GameConfig.Backpack.Capacity do
		local f = creer("Frame", seg, { LayoutOrder = i, Size = UDim2.fromScale(0, 1) })
		Kit.etire(f)
		Kit.coin(f, 0.25)
		Kit.contour(f, 0.1)
		cases[i] = f
	end

	-- statistiques (toujours visibles sur PC et console, sur demande ailleurs) et objectif
	local pst = plaque({
		Name = "Statistiques",
		AnchorPoint = if touche then Vector2.zero else Vector2.new(0, 1),
		Position = if touche then dim(0, xa, 0, ya + 4.6) else dim(0, 1.4, 1, -bas),
		Size = dim(0, 15.5, 0, if tel then 8.6 else 8.4),
		Visible = false,
	}, 1.3)
	Kit.marge(pst, 0.9, 0.55)
	Kit.pile(pst, 0.25, Enum.VerticalAlignment.Center)
	local majStats = lignesStats(pst)
	if touche then
		pst.ZIndex = 4
		Kit.cliquable(ba, "argent", function()
			statsOuvertes = not statsOuvertes
			montrer(pst, statsOuvertes)
		end)
	else
		ba.Name = "argent"
		ba.Selectable = false
		ba.Active = false
	end
	local po: Frame? = nil
	local majObjectif: ((any) -> ())? = nil
	local replier: ((boolean) -> ())? = nil
	do -- phase 2 : objectif facultatif et rétractable (aussi sur téléphone, replié par défaut)
		local largeur = if tel then 17 else 21
		local f = plaque({
			Name = "Objectif",
			AnchorPoint = if touche then Vector2.new(1, 0) else Vector2.new(1, 1),
			-- sous la colonne de droite, quelle que soit la taille des cases
			Position = if touche
				then dim(1, -1.4, 0, yd + 2 * tailleCase() + ecartCase() + (if tel then 1.4 else 1.6))
				else dim(1, -1.4, 1, -bas),
			Size = dim(0, largeur, 0, 5.8),
			Visible = false,
			ClipsDescendants = true,
		}, 1.3)
		po = f
		Kit.icone(f, "stats", 1.9, { Position = dim(0, 0.8, 0, 0.5) })
		Kit.titre(f, "Objectif", 1.25, { Position = dim(0, 3.1, 0, 0.6) })
		local function basculer()
			local v = not objectifReplie
			objectifReplie = v
			if replier then
				replier(v)
			end
		end
		local fleche = Kit.bouton(f, "", { cle = "ObjectifReplier", c = "blanc", i = "bas", t = 0.9 }, {
			AnchorPoint = Vector2.new(1, 0),
			Position = dim(1, -0.5, 0, 0.45),
			Size = dim(0, 2.4, 0, 2.1),
			ZIndex = 4,
		}, basculer)
		if touche then -- audit F205 : 21 × 19 px au téléphone, trop petit pour un doigt ; tout l'en-tête répond
			fleche.o.Interactable = false
			local entete = creer("TextButton", f, {
				Text = "",
				BackgroundTransparency = 1,
				Size = dim(1, 0, 0, 3),
				ZIndex = 6,
			})
			Kit.cliquable(entete, "ObjectifEntete", basculer)
		end
		local detail = Kit.zone(f, { Name = "Detail" }) -- caché une fois replié : sa première ligne dépassait en bas
		local function plier(v: boolean)
			f.Size = dim(0, largeur, 0, if v then 3 else 5.8)
			detail.Visible = not v
			for _, d in fleche.o:GetDescendants() do -- flèche vers le bas : déplier ; vers le haut : replier
				if d:IsA("ImageLabel") and d.Name == "P_bas" then -- F327 : nom donné par Kit.symbole
					-- audit F203 : une liste ignore la rotation de ses éléments ; l'image est donc lue à l'envers
					local r = d.ImageRectSize
					if (r.Y < 0) == v then
						d.ImageRectOffset += Vector2.new(0, r.Y)
						d.ImageRectSize = Vector2.new(r.X, -r.Y)
					end
				end
			end
		end
		replier = plier
		if objectifReplie == nil then
			objectifReplie = tel
		end
		plier(objectifReplie == true)
		local no = Kit.texte(
			f,
			"",
			{ t = 1.1, police = "gras" },
			{ Name = "Compte", AnchorPoint = Vector2.new(1, 0), Position = dim(1, -3.4, 0, 0.75) }
		)
		local to = Kit.texte(
			detail,
			"",
			{ t = 1, ajuste = true },
			{ Position = dim(0, 0.9, 0, 2.4), Size = dim(1, -1.8, 0, 1.5) }
		)
		local jo, ro = Kit.jauge(detail, 0, nil, { Position = dim(0, 0.9, 0, 4.3), Size = dim(1, -1.8, 0, 0.9) })
		majObjectif = function(o)
			local pl = jo:FindFirstChild("Plein") :: Frame
			if o.achat then -- audit F53 : le prochain achat utile, avec les pièces qui manquent
				local pret = o.argent >= o.cout
				no.Text = if pret then "Prêt !" else Donnees.fmt(o.argent) .. " / " .. Donnees.fmt(o.cout)
				to.Text = (if pret then "Achète : " else "Prochain achat : ") .. o.nom
				pl.BackgroundColor3 = if pret then hex("45c21f") else hex("ffb300")
				ro(math.clamp(o.argent / math.max(1, o.cout), 0, 1))
				return
			end
			no.Text = o.found .. " / " .. o.total
			to.Text = "Complète les dragons "
				.. (
					if o.label == "Primordial"
						then "primordiaux"
						elseif o.label == "Epique" then "épiques" -- string.lower laisse « É »
						else string.lower(Donnees.rarete(o.label)) .. "s"
				)
				.. " de l'Index"
			pl.BackgroundColor3 = Kit.RARETE[o.label]
			ro(o.found / o.total)
		end
	end

	-- phase 2 : indicateur de difficulté de l'œuf regardé (ou transporté), sous Accueil / Sauvage
	local COULEURS_RISQUE = { Accessible = hex("2fbf4a"), Risque = hex("ff8a1f"), TresDifficile = hex("e0303a") }
	local pr = plaque({
		Name = "DifficulteOeuf",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = dim(0.5, 0, 0, Hud.sousNavigation()),
		Size = dim(0, if tel then 21 else 24, 0, 2.6),
		Visible = false,
	}, 1.3)
	Kit.icone(pr, "egg", 2, { Position = dim(0, 0.5, 0.5, -1) })
	local texteRisque = Kit.texte(
		pr,
		"",
		{ t = 1, police = "gras", ajuste = true },
		{ Name = "Texte", Position = dim(0, 3, 0, 0.35) }
	)
	local pastilleRisque = Kit.plaque(pr, "", Kit.ENCRE, Kit.BLANC, 0.9, {
		Name = "Niveau",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = dim(1, -0.5, 0.5, 0),
	})
	-- audit F172 : « Accessible », « Très difficile » couvraient la fin du texte. Le mot de droite prend sa place d'abord.
	local gauche0, haut0 = Kit.px(3.9), Kit.px(1.9)
	local function largeurTexte()
		texteRisque.Size = UDim2.new(1, -gauche0 - pastilleRisque.AbsoluteSize.X, 0, haut0)
	end
	pastilleRisque:GetPropertyChangedSignal("AbsoluteSize"):Connect(largeurTexte)
	largeurTexte()
	-- audit F4 : pendant une poursuite, l'indicateur de distance prend la place de cette carte (ils se superposaient)
	SensationsFx.placerIndicateur(Kit.px(Hud.sousNavigation()), Kit.px(if tel then 19 else 18), Kit.px(2.9))
	local motRisque = pastilleRisque:FindFirstChildWhichIsA("TextLabel", true)
	local yRisque, ecartRisque = Kit.px(Hud.sousNavigation()), Kit.px(0.8)
	local vuRisque: { mot: string, niveau: string, oeuf: string }? = nil
	local function majRisque()
		local porte = player:GetAttribute("CarryingEgg") == true
		local r = vuRisque or (if porte then RisqueOeuf.dernier else nil)
		montrer(pr, r ~= nil and not tutoriel and not introduction() and player:GetAttribute("Poursuite") == nil)
		if r then
			-- F340 : la recherche d'un adversaire se pose à la même place et la cachait entièrement
			local y = Kit.sousRecherche(gui, yRisque, pr.AbsoluteSize.Y, ecartRisque)
			pr.Position = UDim2.new(0.5, 0, 0, y)
			texteRisque.Text = (if porte and not vuRisque then "Transport · " else "") .. r.oeuf
			pastilleRisque.BackgroundColor3 = COULEURS_RISQUE[r.niveau] or Kit.ENCRE
			if motRisque then
				motRisque.Text = r.mot
			end
		end
	end
	table.insert(connexionsHud, player:GetAttributeChangedSignal("Poursuite"):Connect(majRisque))
	table.insert( -- début ou fin d'un transport : le HUD s'allège tout de suite (sans attendre la seconde suivante)
		connexionsHud,
		player:GetAttributeChangedSignal("CarryingEgg"):Connect(function()
			task.defer(Hud.refresh)
		end)
	)
	table.insert(
		connexionsHud,
		player:GetAttributeChangedSignal("IntroEtape"):Connect(function()
			task.defer(Hud.refresh)
		end)
	)
	table.insert(
		connexionsHud,
		RisqueOeuf.Change.Event:Connect(function(mot: string?, niveau: string?, oeuf: string?)
			vuRisque = if mot and niveau and oeuf then { mot = mot, niveau = niveau, oeuf = oeuf } else nil
			majRisque()
		end)
	)

	local dernier = -1
	table.insert(vifsHud, function(s)
		argent.Text = Donnees.fmt(s.money)
		if dernier >= 0 and s.money > dernier and not Kit.reduit then
			local e = argent:FindFirstChildOfClass("UIScale") or creer("UIScale", argent)
			e.Scale = 1.12
			Kit.anime(e, 0.25, { Scale = 1 })
		end
		dernier = s.money
		local parMin = Donnees.production(s)
		if Donnees.jourNuit() then -- le jeu annonce « production x2 » : le gain affiché double aussi
			parMin *= GameConfig.DayNight.NightProductionMult
		end
		gain.Text = "+" .. Donnees.fmt(parMin) .. " /min"
		local etat = Donnees.transport(s)
		alerteLezards.Visible = etat ~= "ok" and next(s.lizards) ~= nil -- audit F12 : jamais sans lézard
		alerteLezards.BackgroundColor3 = if etat == "deborde" then hex("f2404f") else hex("ff8a1f")
		dernierEtat = s
		texteAlerte.Text = if etat == "deborde"
			then (if tel then "Débordés" else "Lézards débordés")
			else (if tel then "Presque pleins" else "Lézards presque pleins")
		local n, max = s.backpack, s.backpackCapacity
		nsac.Text = n .. " / " .. max
		nsac.TextColor3 = if n >= max then Kit.MOINS else Kit.ENCRE
		for i, f in cases do
			f.BackgroundColor3 = if i > n then Kit.PUITS elseif n >= max then hex("f2404f") else hex("29b6f6")
		end
		local pret = pastilles("Oeufs")
		pastilleOeufs(pret)
		if courant then -- audit F219 : l'onglet « Fioles » affichait encore 3 après usage des trois
			for id, changer in courant.fen.pastilles do
				changer(pastilles(id))
			end
		end
		local cout, places = Donnees.rebirth(s)
		pRebirth(if s.money >= cout and s.productionSlots >= places then "!" else nil)
		majStats(s)
		-- phase 2 : HUD allégé pendant le transport d'un œuf, la poursuite et à dos de monture.
		-- Restent toujours visibles : argent, Accueil / Sauvage (verrouillés mais présents), monture, menus du bas, sac.
		local porte = player:GetAttribute("CarryingEgg") == true
		local leger = porte or s.mounted == true
		local intro = introduction()
		-- la nuit, la zone reste ouverte au débutant pour son premier œuf (Session.introNuit)
		local nuitFermee = nuitSauvage and intro ~= "oeuf" and intro ~= "fuite"
		local etatNav = (if porte then "p" else "") .. (if nuitFermee then "n" else "")
		if etatNav ~= navAvant then -- seulement quand l'état change (une icône recréée chaque seconde clignoterait)
			navAvant = etatNav
			accueil.couleur(if porte then "gris" else "bleu")
			accueil.icone(if porte then "cad" else "home")
			sauvage.couleur(if porte or nuitFermee then "gris" else "vert")
			sauvage.icone(if porte then "cad" else "wild")
		end
		montrer(gauche, not porte and not intro)
		montrer(bCadeau, cadeau.attend and not porte and not intro)
		montrer(barre, not intro)
		montrer(ps, not intro and os.clock() >= finTitre)
		montrer(pst, (if touche then statsOuvertes else not tutoriel and not intro) and not leger)
		local o = Donnees.prochainAchat(s) or Donnees.objectif(s)
		if po and majObjectif then
			coin.carte, coin.voulue = po, o ~= nil and not tutoriel and not leger and not intro
			majCoin()
			if o then
				majObjectif(o)
			end
		end
		majRisque()
		local uid = Donnees.monture(s)
		etatMonture.Visible = not intro -- audit : l'anneau de l'introduction entoure déjà le bouton
		if texteMonture then
			texteMonture.Text = if s.mounted then "En selle" elseif uid then "À pied" else "Aucune"
		end
		etatMonture.BackgroundColor3 = if s.mounted then hex("2fbf4a") elseif uid then Kit.ENCRE else hex("8e8a80")
	end)

	-- au-dessus des menus : la réponse du serveur à un bouton doit se voir pendant qu'un menu est ouvert
	local couche = gui:FindFirstChild("Messages")
	if couche then
		couche:Destroy()
	end
	-- audit F200 : notifications au-dessus de la carte « Objectif », ou du sac quand l'écran est étroit (tablette, fenêtre
	-- presque carrée : elles couvraient son compteur), et jamais plus haut que la colonne de droite
	local etroit = touche or gui.AbsoluteSize.X / Kit.rem < 84
	Notifs.monter(
		Kit.zone(gui, { Name = "Messages", ZIndex = 35 }),
		bas + (if etroit then t + 5.1 else 7.4),
		yd + 2 * tailleCase() + ecartCase() + (if touche then 7.4 else 0)
	)

	-- aide de la manette, toujours au-dessus des menus
	local ancienne = gui:FindFirstChild("Aide")
	if ancienne then
		ancienne:Destroy()
	end
	if aide then
		local f = creer("Frame", gui, {
			Name = "Aide",
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.fromScale(0, 1),
			Size = dim(1, 0, 0, 3.6),
			ZIndex = 40,
		})
		creer("Frame", f, { Size = dim(1, 0, 0, 0.2), BackgroundColor3 = Kit.ENCRE })
		local z = Kit.zone(f, { Name = "Touches" })
		Kit.ligne(z, 2, Enum.HorizontalAlignment.Center)
	end
end

-- invites du monde affichées en ce moment (« Adopter », « Poser l'œuf », rangées d'un panneau...)
local invites: { [ProximityPrompt]: boolean } = {}
ProximityPromptService.PromptShown:Connect(function(p: ProximityPrompt)
	invites[p] = true
end)
ProximityPromptService.PromptHidden:Connect(function(p: ProximityPrompt)
	invites[p] = nil
end)
-- audit F181 : une invite sur Y (« Adopter », rangée du haut d'un panneau) passe avant « Monture » : le même appui
-- adoptait le lézard ET faisait monter sur le dragon
local function inviteY(): ProximityPrompt?
	for p in invites do
		if p.Enabled and p.GamepadKeyCode == Enum.KeyCode.ButtonY then
			return p
		end
	end
	return nil
end
local function texteY(): string
	local p = inviteY()
	return if p then string.split(p.ActionText, " · ")[1] else "Monture"
end
-- audit F183 : une invite est-elle affichée sous ce rectangle ? (coordonnées d'écran ; une invite de Roblox mesure 72 px
-- de haut et jusqu'à 230 px de large)
function Hud.inviteSous(x: number, y: number, w: number, h: number): boolean
	local cam = Workspace.CurrentCamera
	for p in invites do
		local o: any = p.Parent
		if cam and o and p.Enabled then
			local pos = if o:IsA("Attachment")
				then o.WorldPosition
				elseif o:IsA("Model") then o:GetPivot().Position
				else o.Position
			local v, devant = cam:WorldToScreenPoint(pos)
			local dx, dy = v.X + p.UIOffset.X - x - w / 2, v.Y + p.UIOffset.Y - y - h / 2
			if devant and math.abs(dx) < w / 2 + 115 and math.abs(dy) < h / 2 + 38 then
				return true
			end
		end
	end
	return false
end

local aideTexte = ""
Hud.aideTutoriel = nil :: { { string } }? -- posée par le tutoriel quand sa bulle est affichée
function Hud.aide()
	local f = gui and gui:FindFirstChild("Aide")
	local z = f and f:FindFirstChild("Touches") :: Frame?
	if not z then
		return
	end
	local l: { { string } } = (if not courant and not Fenetre.dialogueOuvert() then Hud.aideTutoriel else nil)
		or (
			if Fenetre.dialogueOuvert()
				then { { "A", "Valider" }, { "B", "Retour" } }
				elseif courant then {
					{ "A", "Choisir" },
					{ "B", "Fermer" },
					if #ongletsDe(courant.ecran.groupe or "") > 1 then { "RB", "Onglet suivant" } else { "", "" },
					if courant.actions.X then { "X", courant.noms.X } else { "", "" },
					if courant.actions.Y then { "Y", courant.noms.Y } else { "", "" },
				}
				elseif player:GetAttribute("EnVol") then {
					{ "A", "Monter" },
					{ "B", "Descendre" },
					{ "R2", "Élan" },
					{ "Y", "Se poser" },
				}
				elseif player:GetAttribute("Monture") ~= nil then {
					{ "Y", if inviteY() then texteY() else "Décoller" },
					{ "Bas", "Quitter le dragon" },
					{ "LB", "Menus" },
				}
				else { { "Y", texteY() }, { "X", "Agir" }, { "LB", "Menus" }, { "A", "Sauter" } }
		)
	local cle = ""
	for _, x in l do
		cle ..= x[1] .. x[2]
	end
	if cle == aideTexte and z:GetAttribute("Fait") then
		return
	end
	aideTexte = cle
	z:SetAttribute("Fait", true)
	for _, x in z:GetChildren() do
		if x:IsA("GuiObject") then
			x:Destroy()
		end
	end
	avec(remHud, function()
		for i, x in l do
			if x[1] ~= "" then
				local g =
					Kit.zone(z, { LayoutOrder = i, Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X })
				Kit.ligne(g, 0.5)
				Kit.touche(g, x[1], 1)
				Kit.texte(g, x[2], { t = 1.1, police = "gras" }, { LayoutOrder = 2 })
			end
		end
	end)
end

-- ===== reconstruction =====
local function toutRefaire()
	local ouvert = if courant then courant.id else nil
	local petite = surHud
	if petite then
		Fenetre.fermerDialogues()
	end
	if courant then
		Fenetre.fermerDialogues()
		Apercu.detacher(courant.fen.racine) -- audit F352 : l'aperçu 3D sert à la fenêtre refaite
		courant.fen.fermer(true)
		courant = nil
	end
	local base = Kit.detecter() :: Kit.Format
	if base == "Console" then
		Kit.manette = true
	end
	Kit.mesurer(base :: any, gui.AbsoluteSize, echelle)
	-- les boutons permanents gardent toujours leur place à l'écran
	remHud = Kit.rem
	gui:SetAttribute("Profile", base)
	gui:SetAttribute("ProfileViewport", Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize)
	Royaume.dans(construireHud)
	if ouvert then
		ouvrir(ouvert, true)
		gameplay(false)
	elseif petite then
		Hud.dialogue(petite)
	end
	Hud.refresh()
	Hud.Change:Fire()
end

local function appliquerReglages(settings: { [string]: any })
	local r = Reglages.lire(settings)
	Kit.reduit = r.reduceMotion
	Apercu.reduit = r.reduceMotion
	Visuals.Settings.hideOthers = r.hideOthers
	Visuals.Settings.reducedEffects = r.effects ~= "complets"
	GraphicsProfile.reducedEffects = r.effects ~= "complets"
	GraphicsProfile.sansEffets = r.effects == "aucun"
	GraphicsProfile.secousses = r.shake
	GraphicsProfile.passerCinematiques = r.skipCutscenes
	GraphicsProfile.choix = r.graphics
	if r.uiScale ~= echelle then
		echelle = r.uiScale
		task.defer(toutRefaire)
	end
end

-- découvertes : annoncées avec leur portrait (comparaison de deux états du serveur)
local connus: { [string]: { [string]: boolean } }? = nil
local prets: { [string]: boolean } = {}
local lezardsVus: { [string]: boolean } = {}
local function nouveautes(s: { [string]: any })
	local avant = connus
	connus = { dragons = table.clone(s.index.dragons), lizards = table.clone(s.index.lizards) }
	avec(remHud, function()
		for uid, l in s.lizards do
			if avant and not lezardsVus[uid] then
				local sp = Catalog.Lizards[l.species]
				if sp then
					Notifs.toast(
						"Lizard",
						"Nouveau lézard",
						sp.name .. (if avant.lizards[l.species] then " rejoint ton équipe" else " entre dans l'Index"),
						{ image = "L_" .. sp.id }
					)
				end
			end
			lezardsVus[uid] = true
		end
		if avant then
			for id in s.index.dragons do
				local sp = Catalog.Dragons[id]
				if sp and not avant.dragons[id] then
					-- audit F13 : le premier dragon a une apparence exclusive, sans portrait : pas celui du catalogue
					local premier = false
					for _, d in s.dragons do
						premier = premier or (d.depart == true and d.species == id)
					end
					Notifs.toast(
						"Dragon",
						"Nouveau dragon",
						sp.name .. " entre dans l'Index",
						if premier then nil else { image = "D_" .. id }
					)
				end
			end
		end
		for uid, e in s.eggs do
			if e.state == "incubating" and (e.readyAt or math.huge) <= Donnees.maintenant() then
				if not prets[uid] and introduction() then
					prets[uid] = true -- audit F311 : le premier œuf éclot tout seul, l'annonce clignotait juste avant
				elseif not prets[uid] then
					prets[uid] = true
					local _, image = Donnees.oeuf(e.eggId)
					Notifs.toast("Egg", nil, "Incubateur " .. tostring(e.incubator or 1), {
						image = image,
						duree = 7,
						bouton = {
							"Y aller",
							function()
								envoyer("Teleport", "Home")
							end,
						} :: { any },
					})
				end
			else
				prets[uid] = nil
			end
		end
	end)
end

function Hud.refresh()
	local s = State.Current
	if not s or not coque then
		return
	end
	appliquerReglages(s.settings or {})
	avec(remHud, function()
		Royaume.dans(function()
			for _, f in vifsHud do
				f(s)
			end
		end)
	end)
	recouvrir() -- interface reconstruite sous une fenêtre ouverte : ses rangées n'ont leur place qu'à l'image suivante
	nouveautes(s)
	local c = courant
	if not c then
		return
	end
	c.ctx.s = s
	if c.ecran.signature(s, c.ctx.etat) ~= c.sig then
		-- Reconstruire pendant qu'un doigt est appuyé détruirait le bouton visé : le clic serait perdu
		-- (vu en Studio). Même précaution pendant la saisie d'une recherche.
		local champ = UserInputService:GetFocusedTextBox()
		if pointeur or (champ and champ:IsDescendantOf(c.fen.racine)) then
			enAttente = true
		else
			enAttente = false
			remplir(c)
		end
	else
		portee(c, function()
			for _, f in c.vifs do
				f(s)
			end
		end)
	end
end

local function appui(v: boolean)
	return function(input: InputObject)
		local t = input.UserInputType
		if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then
			pointeur = v
			if not v and enAttente then
				task.delay(0.1, Hud.refresh) -- laisse d'abord le bouton recevoir son clic
			end
		end
	end
end
UserInputService.InputBegan:Connect(appui(true))
UserInputService.InputEnded:Connect(appui(false))
UserInputService.TextBoxFocusReleased:Connect(function()
	if enAttente then
		task.delay(0.1, Hud.refresh)
	end
end)

-- ===== invites de la base (panneau d'amélioration, stations de Roll) =====
local function bindBasePrompts(baseIndex: number)
	local base = Workspace:WaitForChild("Monde"):WaitForChild("Base" .. baseIndex)
	-- StreamingEnabled : les pièces arrivent et repartent. On ne bloque jamais sur WaitForChild (rendement infini vu
	-- en Studio) et on recrée l'invite à chaque retour de la pièce.
	local function essayer(child: Instance)
		-- V324 (corrections) : plus d'invite « Améliorations » au milieu de l'entrée (demande du propriétaire) ;
		-- on améliore aux panneaux physiques PRODUCTION / PROGRESSION ou par le bouton « Améliorer » du HUD
		if child.Name == "PanneauAmeliorations" then
			return
		end
		-- 2026-12-18 nuit : plus de fenêtre de Roll ; le lancement se fait sur les socles (Controllers/SoclesFx)
	end
	for _, child in base:GetChildren() do
		essayer(child)
	end
	base.ChildAdded:Connect(essayer)
end

-- ===== manette et clavier =====
-- audit F72 : sur son dragon, Y décolle et se pose, B descend en vol (Controllers/VolFx) ; on quitte le dragon avec la
-- croix vers le bas. Avant, Y faisait tomber le joueur de sa monture au lieu de le faire décoller.
local function enSelle(): boolean
	return player:GetAttribute("Monture") ~= nil and player:GetAttribute("VolPermis") == true
end
Hud.touches = {} :: { [string]: () -> boolean } -- B et Y pris par le tutoriel quand sa bulle est affichée
local function onglet(sens: number)
	local c = courant
	if not c then
		return
	end
	local l = ongletsDe(c.ecran.groupe or "")
	if #l < 2 then -- audit F347 : un seul onglet : rien à changer
		return
	end
	for i, o in l do
		if o[1] == c.id then
			ouvrir(l[(i - 1 + sens) % #l + 1][1])
			return
		end
	end
end
local function touches()
	local COULE, PASSE = Enum.ContextActionResult.Sink, Enum.ContextActionResult.Pass
	ContextActionService:BindActionAtPriority(
		"InterfaceHud",
		function(_, etat, input)
			if etat ~= Enum.UserInputState.Begin then
				return PASSE
			end
			local k = input.KeyCode
			local d = Fenetre.dialogueOuvert()
			if k == Enum.KeyCode.ButtonB then
				if d then
					d.fermer()
				elseif courant then
					fermer()
				elseif GuiService.SelectedObject then
					GuiService.SelectedObject = nil
				elseif player:GetAttribute("EnVol") or not (Hud.touches.B and Hud.touches.B()) then
					return PASSE
				end
				return COULE
			elseif d then
				return PASSE
			elseif k == Enum.KeyCode.ButtonR1 or k == Enum.KeyCode.ButtonL1 then
				if courant then
					onglet(if k == Enum.KeyCode.ButtonR1 then 1 else -1)
				elseif k == Enum.KeyCode.ButtonL1 then
					GuiService.SelectedObject = if GuiService.SelectedObject then nil else Hud.cible("dragons")
				else
					return PASSE
				end
				return COULE
			elseif k == Enum.KeyCode.ButtonX or k == Enum.KeyCode.ButtonY then
				local c = courant
				if c then
					local f = c.actions[if k == Enum.KeyCode.ButtonX then "X" else "Y"]
					if f then
						f()
					end
					return COULE
				elseif k == Enum.KeyCode.ButtonY and inviteY() then
					return PASSE
				elseif k == Enum.KeyCode.ButtonY and not enSelle() then
					if not (Hud.touches.Y and Hud.touches.Y()) then
						monter()
					end
					return COULE
				end
			elseif k == Enum.KeyCode.DPadDown then
				if not courant and not GuiService.SelectedObject and player:GetAttribute("Monture") ~= nil then
					monter()
					return COULE
				end
			elseif k == Enum.KeyCode.G then
				if not courant and not UserInputService:GetFocusedTextBox() then
					monter()
				end
			end
			return PASSE
		end,
		false,
		3000,
		Enum.KeyCode.ButtonB,
		Enum.KeyCode.ButtonX,
		Enum.KeyCode.ButtonY,
		Enum.KeyCode.ButtonL1,
		Enum.KeyCode.ButtonR1,
		Enum.KeyCode.DPadDown,
		Enum.KeyCode.G
	)
	UserInputService.LastInputTypeChanged:Connect(function(t: any)
		local m = Kit.manette
		if string.sub(t.Name, 1, 7) == "Gamepad" then
			m = true
		elseif
			Kit.format ~= "Console"
			and (
				t == Enum.UserInputType.Keyboard
				or t == Enum.UserInputType.MouseButton1
				or t == Enum.UserInputType.Touch
			)
		then
			m = false
		end
		if m ~= Kit.manette then
			Kit.manette = m
			if not m then
				GuiService.SelectedObject = nil
			end
			task.delay(0.15, toutRefaire) -- laisse le clic en cours aboutir
		end
	end)
	Workspace:GetAttributeChangedSignal("FormatEssai"):Connect(toutRefaire) -- essais Studio (voir Kit.detecter)
end

function Hud.start()
	-- Au tout premier frame la caméra n'a pas encore la taille réelle de l'écran : une tablette était classée
	-- « Phone » (simulateur iPad 10e gén., 2026-12-09). On attend une taille plausible (10 s max).
	local t0 = os.clock()
	while (not Workspace.CurrentCamera or Workspace.CurrentCamera.ViewportSize.Y < 100) and os.clock() - t0 < 10 do
		task.wait()
	end
	gui = Instance.new("ScreenGui")
	gui.Name = "HUD"
	gui.ResetOnSpawn = false
	gui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets -- jamais sous l'encoche ; les boutons Roblox sont évités
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = player:WaitForChild("PlayerGui")
	Kit.HALO.Parent = nil
	gui:GetPropertyChangedSignal("Enabled"):Connect(function() -- masqué pendant les cinématiques
		Fenetre.cinema(not gui.Enabled)
	end)
	-- Admin (phase 9) : mode tournage sans HUD (attribut posé par le serveur, rôle vérifié côté serveur)
	player:GetAttributeChangedSignal("Tournage"):Connect(function()
		gui.Enabled = player:GetAttribute("Tournage") ~= true
	end)
	t0 = os.clock()
	while gui.AbsoluteSize.Y < 100 and os.clock() - t0 < 5 do
		task.wait()
	end
	GuiService.AutoSelectGuiEnabled = false -- la sélection de la manette est choisie ici
	toutRefaire()

	local prevu = false
	local function change()
		if not prevu then
			prevu = true
			task.delay(0.25, function()
				prevu = false
				toutRefaire()
			end)
		end
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(change)
	-- audit F150 : le chat masqué pendant un menu rétrécit la barre Roblox ; tout était alors reconstruit un quart de
	-- seconde après chaque ouverture. La barre ne compte que sans menu, et si elle a vraiment changé.
	-- F322 : ni pendant la petite fenêtre des cadeaux, qui se fermait puis se rouvrait toute seule au téléphone.
	-- F332 : Roblox fait glisser sa barre pendant 0,3 s ; mesurée en route, elle paraissait changée et toute l'interface
	-- était refaite après chaque fermeture de fenêtre au téléphone. On attend sa place finale. Rien à refaire non plus
	-- quand l'interface est cachée (duel, éclosion) : la barre reprend sa place au retour.
	local function bandeChangee(): boolean
		local a, b = GuiService.TopbarInset, bandeUtilisee
		return courant == nil and surHud == nil and gui.Enabled and (b == nil or a.Min ~= b.Min or a.Max ~= b.Max)
	end
	local glisse = 0
	GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(function()
		glisse += 1
		local n = glisse
		task.delay(0.35, function()
			if n == glisse and bandeChangee() then
				change()
			end
		end)
	end)
	touches()
	State.Changed.Event:Connect(Hud.refresh)
	Net.event("Notify").OnClientEvent:Connect(Hud.notify)
	-- Refonte V2 (assistance non bloquante) : le récapitulatif d'absence n'ouvre plus de menu à la connexion (il
	-- désactivait toutes les invites) ; simple notification. L'écran « Content de te revoir » reste dans le code.
	Net.event("OfflineSummary").OnClientEvent:Connect(function(resume)
		etats.BonRetour = { resume = resume }
		local morceaux = {}
		if (resume.money or 0) > 0 then
			table.insert(morceaux, "+" .. Donnees.fmt(resume.money) .. " pièces")
		end
		if (resume.eggsReady or 0) > 0 then
			table.insert(
				morceaux,
				resume.eggsReady .. (if resume.eggsReady > 1 then " œufs prêts" else " œuf prêt") .. " à éclore"
			)
		end
		if #morceaux > 0 then
			Hud.notify("Reward", "Pendant ton absence : " .. table.concat(morceaux, " · "))
		end
	end)
	task.spawn(function()
		local idx = player:GetAttribute("BaseIndex")
		while not idx do
			player:GetAttributeChangedSignal("BaseIndex"):Wait()
			idx = player:GetAttribute("BaseIndex")
		end
		bindBasePrompts(idx :: number)
	end)
	-- comptes à rebours : heure du serveur synchronisée, recalculée ici chaque seconde
	task.spawn(function()
		while true do
			-- chacun dans son fil : une seule erreur arrêtait cette horloge pour toute la partie (comptes à rebours figés,
			-- bande d'aide de la manette vide ; audit F171)
			task.spawn(Hud.refresh)
			task.spawn(Hud.aide)
			task.wait(1)
		end
	end)
end

return Hud
