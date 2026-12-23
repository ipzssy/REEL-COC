--!strict
-- Assistance contextuelle (refonte V2, phase 1 ; ancien tutoriel interactif de la phase 8) : bulle de Lézardeau,
-- zone mise en évidence, flèche et, si le joueur l'active, chemin lumineux au sol.
-- Il montre l'indication choisie par le serveur (AssistanceService, State.assist) et ne valide jamais rien lui-même.
-- Aucun ordre, aucun blocage, aucun assombrissement : le joueur fait ce qu'il veut, l'aide suit.
-- Niveaux : « complet » (bulle + flèche), « discret » (bulle repliée seule), « aucun » (rien ; grimoire dans Réglages).
-- Dans le jeu, la bulle se replie après quelques secondes ; un menu ouvert sans rapport la cache : la vue reste libre.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = game.ReplicatedStorage.Shared
local Catalog = require(Shared.Catalog)
local GameConfig = require(Shared.Config.GameConfig)
local Layout = require(Shared.Config.Layout)
local RollSocles = require(Shared.Logic.RollSocles)
local Assistance = require(Shared.Logic.Assistance)
local CheminLumiere = require(Shared.Logic.CheminLumiere)
local Net = require(Shared.Net)

local UI = script.Parent
local State = require(UI.Parent.Controllers.State)
local VolFx = require(UI.Parent.Controllers.VolFx)
local CheminSol = require(UI.Parent.Controllers.CheminSol)
local Nids = require(UI.Parent.Controllers.Nids)
local Cartes = require(UI.Cartes)
local Donnees = require(UI.Donnees)
local Fenetre = require(UI.Fenetre)
local Hud = require(UI.Hud)
local Kit = require(UI.Kit)
local Royaume = require(UI.Royaume)
local Notifs = require(UI.Notifs)
local AideTextes = require(UI.AideTextes)

local dim, creer = Kit.dim, Kit.creer
local Tutoriel = {}
local ID = Assistance.Index
local lp = Players.LocalPlayer
local JAUNE = Color3.fromHex("ffb300")
local DUREE_DEPLIEE = 5 -- secondes avant que la bulle se replie pendant le jeu (CQ V8 : 8 -> 5, moins de place à l'écran)

local ETAPES = AideTextes

-- ===== cibles =====
-- sol : chemin de lumière au sol jusqu'à elle ; chemin : but du chemin quand la flèche montre une étape (l'arche)
type Cible = { ui: GuiObject?, monde: Vector3?, sol: boolean?, chemin: Vector3? }
-- conseils d'achat -> amélioration à montrer dans le menu « Améliorer »
local ACHATS: { [number]: string } = {
	[ID.ameliorer_lezards] = "LizardHarvestSpeed",
	[ID.agrandir_base] = "ProductionSlots",
	[ID.valeur_orbes] = "OrbSellValue",
	[ID.plus_de_lezards] = "LizardSlots",
}
local function dans(menu: Frame, ...: string): GuiObject?
	for _, nom in { ... } do
		local o = menu:FindFirstChild(nom, true)
		if o and o:IsA("GuiObject") and o.Visible then
			return o
		end
	end
	return nil
end
-- Ce dragon attend-il une place ? Celui qui porte le joueur n'en cherche pas : « Habitat libre : poser ici » s'affichait
-- à chaque balade, et le serveur refusait (audit F348).
local function attend(s: { [string]: any }, uid: string?): boolean
	local d = if uid then s.dragons[uid] else nil
	return d ~= nil and not d.slot and not d.role and not (s.mounted and lp:GetAttribute("MontureDepart") == uid)
end
local function aPoser(s: { [string]: any }): (string?, any)
	for uid, d in s.dragons do
		if attend(s, uid) then
			return uid, Catalog.Dragons[d.species]
		end
	end
	return nil, nil
end
-- œuf du tutoriel en incubation : emplacement, secondes restantes, part faite
local function couve(s: { [string]: any }): (number?, number, number)
	local mieux: any = nil
	for _, e in s.eggs do
		if e.state == "incubating" and (not mieux or (e.readyAt or math.huge) < (mieux.readyAt or math.huge)) then
			mieux = e
		end
	end
	if not mieux then
		return nil, 0, 0
	end
	local t = Donnees.maintenant()
	local reste = math.max(0, (mieux.readyAt or t) - t)
	local total = math.max(1, (mieux.readyAt or t) - (mieux.startedAt or t))
	return mieux.incubator or 1, reste, 1 - reste / total
end
-- nid garni le plus proche dans le premier biome (recherche faite une fois par seconde) ; un nid perché n'est montré
-- qu'à un joueur en selle
local nid: Vector3? = nil
local function chercherNid(pos: Vector3)
	local p = Nids.proche(1, pos, lp:GetAttribute("Monture") == nil)
	nid = if p then p.Position else Layout.biomeCenter(1) + Layout.nestLocal(2) -- pas encore chargé : nid du milieu
end

-- lézard tiré le moins cher qui attend son adoption : socle, prix, nom
local function socleAdoptable(s: { [string]: any }): (number?, number?, string?)
	local socle, mieux, nom = nil :: number?, nil :: number?, nil :: string?
	for i = 1, GameConfig.Roll.MaxRollSlots do
		local r = (s.rollSlots or {})[tostring(i)]
		local l = if RollSocles.adoptable(r) then Catalog.Lizards[r.lizard] else nil
		if l then
			local prix = RollSocles.prixAdoption(l.price, s.rebirths, GameConfig.Roll :: any)
			if not mieux or prix < mieux then
				socle, mieux, nom = i, prix, l.name
			end
		end
	end
	return socle, mieux, nom
end

-- « Bien joué : récolte tes orbes » (audit F306 : majuscule après les deux-points)
local function minuscule(t: string): string
	local n = utf8.offset(t, 2) or #t + 1
	local c = string.sub(t, 1, n - 1)
	return (if c == "À" then "à" elseif c == "É" then "é" else string.lower(c)) .. string.sub(t, n)
end

local ARCHE = Vector3.new(0, 5, Layout.WildEntranceZ)
local function viser(n: number, s: { [string]: any }, pos: Vector3): Cible?
	local menu, fen = Hud.menu()
	if fen and menu then
		-- menu ouvert : on ne guide que s'il sert à l'étape
		if ACHATS[n] then
			return { ui = if menu == "Ameliorations" then dans(fen, "Acheter_" .. ACHATS[n]) else dans(fen, "Fermer") }
		elseif n == ID.roll or n == ID.adopter_lezard then
			return { ui = dans(fen, "Fermer") } -- le Roll se lance sur les socles de la base
		elseif n == ID.ouvrir_index then
			return { ui = dans(fen, "Fermer") }
		end
		return nil
	end
	-- CQ V8 : pendant une poursuite (œuf porté), aucune flèche sauf celle qui ramène l'œuf à la base
	if lp:GetAttribute("CarryingEgg") and n ~= ID.oeuf_a_l_abri then
		return nil
	end
	local b = s.baseIndex
	local function base(p: Vector3): Cible
		return { monde = Layout.toWorld(b, p), sol = true }
	end
	local L = Layout.Local
	if n == ID.rejoindre_base then
		return base(Vector3.new(0, 4, 4))
	elseif n == ID.poser_dragon then
		local i = Donnees.placeLibre(s)
		return if i then base(Layout.slotLocal(i) + Vector3.new(0, 4, 0)) else { ui = Hud.cible("dragons") }
	elseif n == ID.caresser_dragon then
		-- V253 : vers le premier dragon posé (dragon de départ, habitat 1)
		local mieux: number? = nil
		for _, d in s.dragons do
			if d.slot and (not mieux or d.slot < mieux) then
				mieux = d.slot
			end
		end
		return base(Layout.slotLocal(mieux or 1) + Vector3.new(0, 5, 0))
	elseif n == ID.bapteme then
		-- V253 : vers l'habitat du dragon qui emmène le joueur (invite « Voler » de Controllers/BaptemeFx)
		local uid = lp:GetAttribute("BaptemeDispo")
		local d = if type(uid) == "string" then s.dragons[uid] else nil
		if d and d.slot then
			return base(Layout.slotLocal(d.slot) + Vector3.new(0, 5, 0))
		end
		return nil
	elseif n == ID.monter_dragon then
		return { ui = Hud.cible("monture") } -- V253 suite : bouton Monture du HUD
	elseif n == ID.voler_libre then
		return if s.mounted then nil else { ui = Hud.cible("monture") } -- en selle : aucune flèche, la vue reste libre
	elseif n == ID.premiere_orbe then
		return { monde = Layout.toWorld(b, L.Vortex - Vector3.new(0, 12, 0)) }
	elseif n == ID.lezard_transporte then
		return { monde = Layout.toWorld(b, L.Collector + Vector3.new(0, 5, 0)) }
	elseif n == ID.ramasser_orbes then
		return base(L.Collector + Vector3.new(0, 4, 0))
	elseif n == ID.vendre then
		return base(L.SellZone + Vector3.new(0, 7, 0))
	elseif n == ID.economies then
		return { ui = Hud.cible("argent") }
	elseif ACHATS[n] then
		return { ui = Hud.cible("ameliorer") }
	elseif n == ID.roll then
		return base(Layout.rollLocal(1) + Vector3.new(-7.5, 5, 3)) -- V324 : le levier (SoclesFx.construireLevier)
	elseif n == ID.adopter_lezard then
		-- audit F51 : le socle du lézard qui attend (avant : toujours le premier, même déjà adopté)
		local i = socleAdoptable(s)
		return if i then base(Layout.rollLocal(i) + Vector3.new(0, 6, 0)) else nil
	elseif n == ID.oeuf_a_l_abri then
		return { monde = ARCHE }
	elseif n == ID.zone_sauvage or n == ID.voler_oeuf or n == ID.deuxieme_oeuf then
		if not nid then
			return nil
		elseif pos.Z > Layout.WildEntranceZ then
			return { monde = ARCHE, sol = true, chemin = nid }
		end
		return { monde = nid + Vector3.new(0, 6, 0), sol = true, chemin = nid }
	elseif n == ID.incuber then
		local occupes = {}
		for _, e in s.eggs do
			if e.incubator and e.state == "incubating" then
				occupes[e.incubator] = true
			end
		end
		local i = 1
		while occupes[i] and i < GameConfig.Eggs.MaxIncubators do
			i += 1
		end
		return base(Layout.incubatorLocal(i) + Vector3.new(0, 6, 0))
	elseif n == ID.eclosion then
		return base(Layout.incubatorLocal(couve(s) or 1) + Vector3.new(0, 7, 0))
	end
	return { ui = Hud.cible("index") }
end

-- progression montrée sous la consigne : part, texte
local function avance(n: number, s: { [string]: any }): (number?, string?)
	if n == ID.eclosion then
		local i, reste, part = couve(s)
		if i and reste > 0 then
			return part, "Prêt dans " .. Donnees.duree(reste)
		end
	end
	return nil, nil
end
-- consigne adaptée à la situation : nuit, œuf qui couve encore
local function consigne(n: number, s: { [string]: any }): string
	if n == ID.zone_sauvage or n == ID.voler_oeuf then
		local nuit, reste = Donnees.jourNuit()
		if nuit then
			return "C'est la nuit : l'arche rouvre dans " .. Donnees.duree(reste) .. "."
		end
	elseif n == ID.eclosion then
		local i, reste = couve(s)
		if i and reste > 0 then
			return "Ton œuf couve. Continue à vendre des orbes en l'attendant."
		end
	elseif n == ID.voler_libre and not s.mounted then
		local decoller = if Kit.doigt()
			then "touche « Voler »"
			else "appuie sur " .. (if Kit.manette then "Y" else "F")
		return "Monte sur ton dragon (bouton Monture), puis " .. decoller .. " ou maintiens le saut."
	elseif n == ID.adopter_lezard then
		local _, prix, nom = socleAdoptable(s)
		if prix and nom then
			return nom .. " attend sur son socle : adopte-le pour " .. Donnees.fmt(prix) .. " pièces."
		end
	end
	local e = ETAPES[n]
	return if Kit.doigt() then e.xTactile or e.x else e.x
end

-- ===== affichage =====
local vue: Frame? = nil
local bulle: GuiButton? = nil
local halo: Frame
local voiles: { Frame } = {}
local fleche: ImageLabel
local pan: Frame
local carte: GuiObject? = nil
local montree, depliee, finDepliee = 0, true, 0
local majBulle: (({ [string]: any }) -> ())? = nil
local repereInvite: Attachment? = nil -- V253 : point de l'invite « Poser », au-dessus du lit (visible)
local uidInvite: string? = nil -- dragon proposé par cette invite

local function envoyer(action: string)
	Net.event("Assistance"):FireServer(action)
end
local function plusTard() -- ce conseil revient plus tard ; un autre peut apparaître
	envoyer("plus_tard")
end
local function passer() -- sans confirmation : l'aide se réactive dans Réglages, rien n'est perdu
	envoyer("aucun")
	Hud.notify("Info", "Aide masquée : réactive-la dans Réglages. Le grimoire y reste consultable.")
	Hud.aide()
end
local function niveau(s: { [string]: any }?): string
	local a = s and s.assist
	return if a and Assistance.validLevel(a.level) then a.level else "complet"
end

local dessiner: () -> ()
local function deplier(v: boolean)
	depliee = v
	finDepliee = os.clock() + DUREE_DEPLIEE
	dessiner()
end

local function construireBulle(n: number, s: { [string]: any })
	local e = ETAPES[n]
	local tel = Kit.tel()
	-- V315 : repliée = simple pastille (guide + titre de quelques mots), aucun texte à lire
	-- audit : la pastille s'élargit avec son titre (« Des orbes plus précieuses » était réduit à un texte minuscule)
	local mini, maxi = if tel then 15 else 16, if tel then 19 else 22
	local l = if depliee
		then (if tel then 24 else 26)
		else math.clamp(Kit.mesure(e.t, 1.2, "titre").X * 1.04 / Kit.rem + 6.2, mini, maxi)
	local b = creer("TextButton", vue, {
		Name = "Bulle",
		Text = "",
		Size = dim(0, l, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		ZIndex = 5,
	})
	bulle = b
	b:SetAttribute("Depliee", depliee) -- lu par Kit.conseilDeplie
	Kit.coin(b, 1.6)
	Kit.contour(b, 0.24)
	if Royaume.actif then
		-- CQ V3 : bulle de parchemin médiévale (cerclage brun, liseré d'or), même famille que les fenêtres Royaume
		b.BackgroundColor3 = Color3.fromHex("f6e7c6")
		local tr = b:FindFirstChildOfClass("UIStroke")
		if tr then
			tr.Color = Royaume.CONTOUR
		end
		creer("UIGradient", b, {
			Rotation = 90,
			Color = ColorSequence.new(Color3.fromHex("fff6dc"), Color3.fromHex("e6cd98")),
		})
		local lg = creer("Frame", b, {
			Name = "Lisere",
			BackgroundTransparency = 1,
			Position = dim(0, 0.3, 0, 0.3),
			Size = dim(1, -0.6, 1, -0.6),
			ZIndex = 5,
		})
		Kit.coin(lg, 1.3)
		Kit.contour(lg, 0.14, Royaume.LISERE)
	end
	b.SelectionImageObject = Kit.HALO
	b.Activated:Connect(function()
		deplier(not depliee)
	end)
	local g = if depliee then 8 else 5
	Kit.image(b, "L_Lezardeau", {
		Name = "Guide",
		Position = if depliee then dim(0, -1, 0, -4.4) else dim(0, -0.6, 0, -1.2),
		Size = dim(0, g, 0, g),
		ZIndex = 3,
	})
	local c = Kit.zone(b, { Name = "Contenu", Size = UDim2.fromScale(1, 0), AutomaticSize = Enum.AutomaticSize.Y })
	Kit.marge(c, 1.2, 0.8, 1.2, 0.9)
	Kit.pile(c, 0.35)
	local tete = Kit.zone(c, { LayoutOrder = 1, Size = dim(1, 0, 0, 1.9) })
	Kit.marge(tete, if depliee then 6.4 else 3.6, 0, 0, 0)
	Kit.ligne(tete, 0.5)
	if depliee then
		Kit.plaque(tete, "Conseil", Kit.ENCRE, Kit.BLANC, 1, { LayoutOrder = 1 })
		if e.puce then
			Kit.puce(tete, e.puce, nil, { t = 0.9 }, { LayoutOrder = 2 })
		end
	else
		local tt = Kit.titre(tete, e.t, 1.2, { LayoutOrder = 2 }, { ajuste = true })
		Kit.etire(tt)
	end
	if depliee then
		Kit.titre(c, e.t, 1.65, { LayoutOrder = 2, Size = dim(1, 0, 0, 2.1) }, { ajuste = true })
	end
	local x = Kit.texte(c, consigne(n, s), { t = 1.2, multi = true }, { LayoutOrder = 3, Name = "Consigne" })
	x.Visible = depliee -- V315 : la consigne écrite seulement si le joueur ouvre la bulle (flèches et chemins guident)
	local ligne = Kit.zone(c, { LayoutOrder = 4, Size = dim(1, 0, 0, 1.7), Name = "Progression", Visible = false })
	Kit.ligne(ligne, 0.7)
	local zj = Kit.zone(ligne, { LayoutOrder = 1, Size = dim(0, 0, 0, 1) })
	Kit.etire(zj)
	local _, remplir = Kit.jauge(zj, 0, Color3.fromHex("29b6f6"), { Size = UDim2.fromScale(1, 1) })
	local compte = Kit.texte(ligne, "", { t = 1.15, police = "gras" }, { LayoutOrder = 2 })
	if depliee then
		local q = Kit.boite(
			c,
			{ LayoutOrder = 5, Size = UDim2.fromScale(1, 0), AutomaticSize = Enum.AutomaticSize.Y },
			{
				fond = Kit.PUITS,
				coin = 0.8,
			}
		)
		Kit.marge(q, 0.8, 0.5)
		local precision = if Kit.doigt() then e.qTactile or e.q else e.q
		Kit.texte(q, precision, { t = 1.05, multi = true, couleur = Color3.fromHex("33496c") })
	end
	if n == ID.bapteme then
		-- V253 : l'intention « commencer » est envoyée au serveur, qui décide de tout (BaptemeService)
		local haut = Kit.zone(c, { LayoutOrder = 6, Size = dim(1, 0, 0, if tel then 3.4 else 3.1) })
		Kit.bouton(haut, "Voler !", { cle = "VolerBapteme", c = "vert", t = 1.2 }, {
			Name = "VolerBapteme",
			Size = UDim2.fromScale(1, 1),
		}, function()
			Net.event("Bapteme"):FireServer("commencer")
		end)
	end
	if n == ID.monter_dragon or n == ID.voler_libre then
		-- V253 suite : intentions seulement (le serveur décide : MountService, ToggleMount / VolMonture)
		local haut = Kit.zone(c, { LayoutOrder = 6, Size = dim(1, 0, 0, if tel then 3.4 else 3.1) })
		local enSelle = s.mounted == true
		Kit.bouton(
			haut,
			if n == ID.voler_libre and enSelle then "Décoller !" else "Monter !",
			{ cle = "MonterDragon", c = "vert", t = 1.2 },
			{ Name = "MonterDragon", Size = UDim2.fromScale(1, 1) },
			function()
				local etat = State.Current
				if n == ID.voler_libre and etat and etat.mounted then
					VolFx.demanderDecollage()
				elseif not (etat and etat.mounted) then
					Net.event("ToggleMount"):FireServer()
				end
			end
		)
	end
	if depliee then
		local bas = Kit.zone(c, { LayoutOrder = 7, Size = dim(1, 0, 0, if tel then 3.2 else 2.9) })
		Kit.bouton(
			bas,
			"Plus tard",
			{ cle = "PlusTard", c = "blanc", t = 1.05 },
			{ Size = UDim2.new(0.42, -Kit.px(0.3), 1, 0) },
			plusTard
		)
		Kit.bouton(bas, "Masquer l'aide", { cle = "PasserTutoriel", c = "blanc", t = 1.05 }, {
			Position = UDim2.new(0.42, Kit.px(0.3), 0, 0),
			Size = UDim2.new(0.58, -Kit.px(0.3), 1, 0),
		}, passer)
	end
	local function maj(etat: { [string]: any })
		x.Text = consigne(n, etat)
		local part, texte = avance(n, etat)
		ligne.Visible = part ~= nil
		if part and texte then
			remplir(part)
			compte.Text = texte
		end
	end
	maj(s)
	majBulle = maj
end

local function effacer()
	if vue then
		vue:Destroy()
		vue = nil
	end
	bulle, carte, majBulle = nil, nil, nil
	Hud.aideTutoriel = nil
	Hud.touches = {}
end

local function etape(): (number?, { [string]: any }?)
	local s = State.Current
	local a = s and s.assist
	local n = a and a.hint and ID[a.hint]
	-- V324 (brief §3) : pendant l'introduction, une seule aide à la fois : celle de l'introduction (Controllers/IntroFx)
	if s and type(s.intro) == "table" and s.intro.etape ~= "libre" then
		return nil, nil
	end
	if not s or not n or niveau(s) == "aucun" then
		return nil, nil
	end
	return n, s
end

-- Invite « Poser » directement sur la dalle libre dès qu'un dragon attend d'être posé.
-- CQ final phase 1 : TOUJOURS présente, que l'aide soit active, ignorée, retirée ou masquée (avant, elle disparaissait
-- avec le conseil « Pose ton premier dragon » au bout de 60 s : une action essentielle ne dépend plus d'un conseil).
local function majInvite(s: { [string]: any })
	local i = Donnees.placeLibre(s)
	local uid, sp = aPoser(s)
	local monde = Workspace:FindFirstChild("Monde")
	local base = monde and monde:FindFirstChild("Base" .. tostring(s.baseIndex))
	local dalle = if i and uid and base then base:FindFirstChild("Perchoir" .. i) else nil
	if not dalle or not uid or not i then
		if repereInvite then
			repereInvite:Destroy() -- emporte l'invite et le repère
			repereInvite = nil
		end
		return
	end
	-- l'invite reste tant que SON dragon attend encore une place (fusionné, libéré ou devenu monture : elle en propose un
	-- autre ; avant, elle gardait l'ancien et la touche E ne faisait plus rien)
	if repereInvite and repereInvite.Parent == dalle and attend(s, uidInvite) then
		return
	end
	if repereInvite then
		repereInvite:Destroy()
	end
	-- V253 (CQ V248 : invite invisible même à 5 studs, E fonctionnait). Cause : l'invite était au centre du perchoir,
	-- pièce invisible au ras du lit (sol − 0,5) ; vue de derrière le personnage, ce point tombe en bas de l'écran,
	-- sous la barre du sac et les boutons du HUD (une ScreenGui passe devant l'invite), ou sous le toit d'un habitat
	-- couvert. Elle est désormais portée par un repère 4,5 studs au-dessus du lit, avec un marqueur « Poser ici ».
	local repere = Instance.new("Attachment")
	repere.Name = "RepereInvitePoser"
	repere.Position = Vector3.new(0, 4.5, 0)
	local p = Instance.new("ProximityPrompt")
	p.Name = "InvitePoser"
	p.ActionText = "Poser"
	p.ObjectText = sp.name
	p.MaxActivationDistance = 14
	p.RequiresLineOfSight = false
	p.Exclusivity = Enum.ProximityPromptExclusivity.AlwaysShow -- jamais masquée par une autre invite sur E
	p.Triggered:Connect(function()
		Net.event("AssignDragon"):FireServer(uid, i)
	end)
	p.Parent = repere
	local marque = Instance.new("BillboardGui")
	marque.Name = "MarquePoser"
	marque.AlwaysOnTop = true
	marque.LightInfluence = 0
	marque.Size = UDim2.fromOffset(150, 34)
	marque.StudsOffsetWorldSpace = Vector3.new(0, 2.6, 0)
	marque.MaxDistance = 90
	local etiquette = Instance.new("TextLabel")
	etiquette.Size = UDim2.fromScale(1, 1)
	etiquette.BackgroundColor3 = JAUNE
	etiquette.BackgroundTransparency = 0.1
	etiquette.Font = Enum.Font.FredokaOne
	etiquette.TextScaled = true
	etiquette.TextColor3 = Color3.fromRGB(60, 35, 10)
	etiquette.Text = "Habitat libre : poser ici"
	local coin = Instance.new("UICorner")
	coin.CornerRadius = UDim.new(0.5, 0)
	coin.Parent = etiquette
	etiquette.Parent = marque
	marque.Parent = repere
	repere.Parent = dalle
	repereInvite, uidInvite = repere, uid
end

function dessiner()
	effacer()
	local n, s = etape()
	Hud.enTutoriel(n ~= nil and niveau(s) == "complet")
	if not n or not s then
		montree = 0
		return
	end
	if n ~= montree then
		montree = n
		-- V312 (2026-12-19, test joueur) : plus de grande fenêtre. La bulle reste REPLIÉE (une ligne) ; la flèche, la
		-- mise en évidence et le chemin lumineux guident dans le monde ; le détail s'ouvre seulement si on la touche.
		depliee = false
		finDepliee = os.clock() + DUREE_DEPLIEE
	end
	Hud.avec(function()
		local v = Kit.zone(Hud.gui(), { Name = "Tutoriel", ZIndex = 25, Visible = false })
		vue = v
		for i = 1, 4 do -- assombrissement autour de la zone, sans jamais bloquer les clics
			voiles[i] =
				creer("Frame", v, { BackgroundColor3 = Kit.ENCRE, BackgroundTransparency = 0.55, Visible = false })
		end
		halo = Kit.zone(v, { Name = "Halo", ZIndex = 2, Visible = false })
		Kit.coin(halo, 1.7)
		Kit.contour(halo, 0.72, JAUNE)
		local int = Kit.zone(halo, { Name = "Blanc" })
		Kit.coin(int, 1.7)
		Kit.contour(int, 0.34, Kit.BLANC)
		fleche = Kit.image(v, "fleche", {
			Name = "Fleche",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = dim(0, if Kit.tel() then 5 else 6, 0, if Kit.tel() then 5 else 6),
			ZIndex = 4,
		})
		pan = Kit.boite(v, {
			Name = "Panneau",
			AnchorPoint = Vector2.new(0.5, 1),
			Size = dim(0, 9, 0, 2.8),
			ZIndex = 3,
			Visible = false,
		}, { fond = Color3.fromHex("2f8bff"), coin = 1, trait = 0.2 })
		Kit.ligne(pan, 0.4, Enum.HorizontalAlignment.Center)
		Kit.icone(pan, "home", 2.2, { LayoutOrder = 1 })
		Kit.titre(pan, ETAPES[n].pan or "", 1.5, { LayoutOrder = 2 }, { contour = 0.12 })
		if n == ID.poser_dragon then
			local _, sp = aPoser(s)
			if sp then
				carte = Cartes.carte(v, Kit.px(if Kit.tel() then 8 else 11), sp, { niveau = 1 }, {
					Name = "CarteAPoser",
					AnchorPoint = Vector2.new(1, 0.5),
					Rotation = -6,
					ZIndex = 3,
					Visible = false,
				}).o
			end
		end
		-- CQ phase 1 (petits écrans) : toute la bulle est agrandie sur téléphone pour garder une consigne lisible
		-- (Assistance.bubbleScale : au moins 12 px, au plus la moitié de la largeur de l'écran)
		local remAvant = Kit.rem
		local cam = workspace.CurrentCamera
		local largeur = if depliee then (if Kit.tel() then 24 else 26) elseif Kit.tel() then 15 else 16
		Kit.rem = remAvant
			* Assistance.bubbleScale(remAvant, Kit.tel(), if cam then cam.ViewportSize.X else 800, largeur)
		local ok, err: any = pcall(function()
			Royaume.dans(function() -- palette Royaume (encre brune, boutons en relief) quand le thème est actif
				construireBulle(n, s)
			end)
		end)
		Kit.rem = remAvant
		if not ok then
			warn(err)
		end
	end)
end

-- ===== à chaque image =====
local function cacherVoiles()
	for _, v in voiles do
		v.Visible = false
	end
end
-- coin de l'écran où la bulle gêne le moins la cible
local function placer(b: GuiObject, g: ScreenGui, r: { number }?, menu: boolean)
	local W, H = g.AbsoluteSize.X, g.AbsoluteSize.Y
	local m = Kit.px(1.4)
	local w, h = b.AbsoluteSize.X, b.AbsoluteSize.Y
	local haut = if depliee then Kit.px(5) else Kit.px(1.6) -- la tête du guide dépasse
	local bas = if Kit.manette then Kit.px(4.6) else m
	if Kit.format == "Phone" or Kit.format == "Tablet" then
		-- au doigt : toujours en haut au centre, jamais au milieu de l'écran (CQ V8 : pouces et vue libres). Audit F175 :
		-- quand le conseil visait un bouton, elle allait dans un coin et couvrait le cadeau du jour et le joystick.
		-- F342 : sous la consigne de l'introduction, ou sous la recherche d'un adversaire si elles se touchent ; toujours
		-- entière à l'écran (dépliée au téléphone, ses boutons sortaient par le bas)
		local x, y = (W - w) / 2, math.max(Kit.px(5), Kit.basConsigne(g) or 0)
		if not (depliee and Kit.tel()) then -- dépliée au téléphone, elle efface la recherche : rien à éviter
			y = Kit.sousRecherche(g, y, haut + h, 0)
		end
		y = math.min(y + haut, math.max(haut, H - h - m))
		if Kit.tel() and y + h > Kit.px(13) then -- avec un bouton, elle descend au niveau des notifications (Notifs)
			x = math.min(x, W - Kit.px(32.6) - w)
		end
		b.Position = UDim2.fromOffset(x, y)
		-- audit F183 : posée sur « Adopter », la bulle prenait le toucher ; elle s'efface tant qu'elle couvre une invite
		if Hud.inviteSous(x + g.AbsolutePosition.X, y + g.AbsolutePosition.Y, w, h) then
			b.Visible = false
		end
		return
	end
	if not menu and not r then -- dans le jeu, sur grand écran : en bas à gauche
		b.Position = UDim2.fromOffset(m, H - h - bas)
		return
	end
	local gx, yBas = m + Kit.px(0.6), H - h - bas
	local mieux, note = Vector2.new(gx, yBas), -math.huge
	for _, p in
		{
			Vector2.new(gx, yBas),
			Vector2.new(W - w - m, yBas),
			Vector2.new(gx, haut + Kit.px(1)),
			Vector2.new(W - w - m, haut + Kit.px(1)),
		}
	do
		local v = 0
		if r then
			local dx = math.max(p.X - (r[1] + r[3]), r[1] - (p.X + w), 0)
			local dy = math.max(p.Y - (r[2] + r[4]), r[2] - (p.Y + h), 0)
			v = math.min(math.max(dx, dy), Kit.px(8)) -- au-delà de 8 rem, tout se vaut : premier coin gardé
		end
		if v > note then
			mieux, note = p, v
		end
	end
	b.Position = UDim2.fromOffset(mieux.X, mieux.Y)
end

-- chemin au sol vers la cible : par la porte de la base, la route et l'arche (Controllers/CheminSol, partagé avec
-- l'introduction ; avant l'audit, les flèches allaient tout droit et pointaient de côté)
local function sol(b: number, cible: Vector3?)
	if not cible then
		CheminSol.ranger("conseil")
		return
	end
	local base = Layout.Bases[b]
	local function reperes(x: number, z: number): CheminLumiere.P
		local p = (base * CFrame.new(x, 0, z)).Position
		return { x = p.X, z = p.Z }
	end
	local but = { x = cible.X, z = cible.Z }
	CheminSol.montrer(
		"conseil",
		if cible.Z < Layout.WildEntranceZ
			then CheminLumiere.versNid(reperes, but)
			else CheminLumiere.versBase(reperes, but),
		Kit.reduit
	)
end

local function image()
	local v, b = vue, bulle
	local n, s = etape()
	if not n or not s then
		CheminSol.ranger("conseil")
		return
	end
	if not v or not b then
		return
	end
	local g = Hud.gui()
	local char = lp.Character
	local racine = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	local cam = Workspace.CurrentCamera
	if not g.Enabled or Fenetre.dialogueOuvert() or not racine or not cam then
		v.Visible = false
		sol(s.baseIndex, nil)
		return
	end
	local menu = Hud.menu()
	local c = viser(n, s, racine.Position)
	-- CQ final phase 1 : menu ouvert = ni bulle ni flèche (elles cachaient « Adopter », des cartes et des titres).
	-- Seul un contour lumineux, posé AUTOUR du bouton visé, reste visible ; la bulle revient à la fermeture du menu.
	b.Visible = menu == nil and os.clock() > Notifs.finReussite
	if menu then
		fleche.Visible, pan.Visible = false, false
		if carte then
			carte.Visible = false
		end
		cacherVoiles()
		sol(s.baseIndex, nil)
		local ui = c and c.ui
		if niveau(s) == "complet" and ui and ui.AbsoluteSize.X > 2 then
			local m = Kit.px(0.6)
			local p = ui.AbsolutePosition - g.AbsolutePosition
			halo.Position = UDim2.fromOffset(p.X - m, p.Y - m)
			halo.Size = UDim2.fromOffset(ui.AbsoluteSize.X + 2 * m, ui.AbsoluteSize.Y + 2 * m)
			halo.Visible = true
		else
			halo.Visible = false
		end
		v.Visible = halo.Visible
		Hud.aideTutoriel = nil
		Hud.touches = {}
		return
	end
	if niveau(s) == "discret" or (not c and n == ID.voler_libre and s.mounted) then
		-- discret : seulement la bulle (repliée par défaut), ni flèche, ni halo, ni chemin. De même une fois en selle : la
		-- bulle doit rester pour dire comment décoller (elle disparaissait à ce moment-là)
		v.Visible = true
		halo.Visible, fleche.Visible, pan.Visible = false, false, false
		if carte then
			carte.Visible = false
		end
		cacherVoiles()
		sol(s.baseIndex, nil)
		placer(b, g, nil, menu ~= nil)
		Hud.aideTutoriel = nil
		Hud.touches = {}
		return
	end
	v.Visible = c ~= nil
	if not c then
		sol(s.baseIndex, nil)
		return
	end
	local W, H = g.AbsoluteSize.X, g.AbsoluteSize.Y
	local bat = if Kit.reduit then 0 else math.sin(os.clock() * 5) * Kit.px(0.5)
	local tf = fleche.AbsoluteSize.X / 2 + Kit.px(0.7)
	local r: { number }? = nil
	local ui = c.ui
	if ui and ui.AbsoluteSize.X > 2 then
		local m = Kit.px(0.6)
		local p = ui.AbsolutePosition - g.AbsolutePosition
		local x, y, w, h = p.X - m, p.Y - m, ui.AbsoluteSize.X + 2 * m, ui.AbsoluteSize.Y + 2 * m
		r = { x, y, w, h }
		halo.Position, halo.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h)
		halo.Visible = true
		-- la flèche se place où elle ne cache rien d'utile :
		-- boutons des colonnes du bord (Index, argent…) : sur le côté, sinon elle couvre l'argent au-dessus ;
		-- dans un menu : dessous, sinon elle couvre le titre et l'effet de la carte ; ailleurs : dessus
		local cx, cy = x + w / 2, y + h / 2
		local bord = cx < W * 0.2 or cx > W * 0.8
		local dessous = menu ~= nil and H - y - h > 2.4 * tf and w < W / 3
		if bord or dessous then
			if bord then
				local droite = cx < W / 2
				-- « À pied » (à gauche du bouton Monture) reste lisible : la flèche se place avant l'étiquette
				local etat = ui:FindFirstChild("EtatMonture") :: GuiObject?
				local x0 = if etat and etat.Visible then etat.AbsolutePosition.X - g.AbsolutePosition.X - m else x
				fleche.Rotation = if droite then 90 else -90
				fleche.Position = UDim2.fromOffset(if droite then x + w + tf - bat else math.min(x, x0) - tf + bat, cy)
			else
				fleche.Rotation = 180
				fleche.Position = UDim2.fromOffset(math.clamp(cx, tf, W - tf), y + h + tf - bat)
			end
		elseif y > 2.4 * tf then
			-- bouton très large (Lancer le Roll…) : la flèche vise son bout droit, pas le titre centré au-dessus
			local fx = if w >= W / 3 then x + w - 3 * tf else cx
			fleche.Rotation = 0
			fleche.Position = UDim2.fromOffset(math.clamp(fx, tf, W - tf), y - tf + bat)
		elseif H - y - h > 2.4 * tf and w < W / 3 then
			fleche.Rotation = 180
			fleche.Position = UDim2.fromOffset(math.clamp(cx, tf, W - tf), y + h + tf - bat)
		else
			local droite = cx < W / 2
			fleche.Rotation = if droite then 90 else -90
			fleche.Position = UDim2.fromOffset(if droite then x + w + tf - bat else x - tf + bat, cy)
		end
		fleche.Visible = true
		pan.Visible = false
		-- refonte V2 : plus de zone assombrie autour de la cible (rien n'est imposé)
		cacherVoiles()
		sol(s.baseIndex, nil)
	else
		halo.Visible = false
		cacherVoiles()
		local w = c.monde
		if w then
			local p, devant = cam:WorldToScreenPoint(w)
			local x, y = p.X - g.AbsolutePosition.X, p.Y - g.AbsolutePosition.Y
			-- reste entre les colonnes de boutons du HUD (Index, Rebirth à gauche ; Monture, Réglages à droite), même si la
			-- cible se trouve derrière elles : la flèche semblait montrer « Rebirth » (audit F189)
			local gauche, droite = 0, W
			for _, nom in { "index", "rebirth" } do
				local bt = Hud.cible(nom)
				if bt and bt.AbsoluteSize.X > 2 then
					gauche = math.max(gauche, bt.AbsolutePosition.X - g.AbsolutePosition.X + bt.AbsoluteSize.X)
				end
			end
			for _, nom in { "monture", "reglages" } do
				local bt = Hud.cible(nom)
				if bt and bt.AbsoluteSize.X > 2 then
					droite = math.min(droite, bt.AbsolutePosition.X - g.AbsolutePosition.X)
				end
			end
			local marge = tf + math.max(Kit.px(1), gauche, W - droite)
			local dedans = devant and x > marge and x < W - marge and y > tf + Kit.px(5) and y < H - Kit.px(12)
			if dedans then
				fleche.Rotation = 0
				fleche.Position = UDim2.fromOffset(x, y - tf + bat)
			else -- hors de la vue : flèche au bord de l'écran, tournée vers la cible
				local dx, dy = x - W / 2, y - H / 2
				if not devant then
					dx, dy = -dx, math.abs(dy) + H
				end
				local a = math.atan2(dy, dx)
				local ex, ey = W / 2 - marge, H / 2 - Kit.px(13)
				-- vers le bas : s'arrête au-dessus de la jauge du sac à dos
				local sac = Hud.cible("sacados")
				if sac and sac.AbsoluteSize.Y > 2 and math.sin(a) > 0 then
					ey = math.min(ey, sac.AbsolutePosition.Y - g.AbsolutePosition.Y - tf - H / 2)
				end
				local k =
					math.min(ex / math.max(1e-3, math.abs(math.cos(a))), ey / math.max(1e-3, math.abs(math.sin(a))))
				fleche.Rotation = math.deg(a) - 90
				fleche.Position = UDim2.fromOffset(W / 2 + math.cos(a) * (k + bat), H / 2 + math.sin(a) * (k + bat))
			end
			-- tout près de la cible, l'invite du jeu suffit : la flèche ne la couvre pas
			local pres = (Vector3.new(w.X, racine.Position.Y, w.Z) - racine.Position).Magnitude < 9
			fleche.Visible = not (pres and dedans)
			pan.Visible = dedans and ETAPES[n].pan ~= nil
			pan.Position = UDim2.fromOffset(x, y - 2 * tf - Kit.px(0.6))
			if carte then
				carte.Visible = dedans and depliee
				carte.Position = UDim2.fromOffset(x - tf - Kit.px(0.6), y - tf)
			end
			sol(s.baseIndex, if c.sol and s.assist and s.assist.path then c.chemin or w else nil)
		end
	end
	placer(b, g, r, menu ~= nil)
	if depliee and os.clock() > finDepliee and not (menu or ETAPES[n].interface) then
		deplier(false)
		return
	end
	if depliee and not menu and lp:GetAttribute("Monture") == nil then -- en selle, Y et B servent à voler
		Hud.aideTutoriel = { { "Y", "Plus tard" }, { "B", "Masquer l'aide" } }
		Hud.touches = {
			Y = function()
				plusTard()
				return true
			end,
			B = function()
				passer()
				return true
			end,
		}
	else
		Hud.aideTutoriel = nil
		Hud.touches = {}
	end
end

function Tutoriel.start()
	local signature = ""
	local function changer()
		if State.Current then
			majInvite(State.Current)
		end
		local n, s = etape()
		-- en selle, « Monter ! » devient « Décoller ! » : la bulle est redessinée
		local sig = tostring(n) .. (if n == ID.voler_libre and s and s.mounted then ".0" else "")
		if n == nil or not s then
			if signature ~= "" then
				signature = ""
				dessiner()
			end
			return
		end
		if sig ~= signature then
			local avant = tonumber(signature)
			local a = s.assist
			if avant and a and a.done and a.done[Assistance.Hints[avant].id] and not Kit.reduit then
				Hud.avec(function()
					Notifs.reussite("Bien joué : " .. minuscule(ETAPES[avant].t))
				end)
			end
			signature = sig
			dessiner()
		else
			if majBulle then
				majBulle(s)
			end
		end
	end
	State.Changed.Event:Connect(changer)
	Hud.Change.Event:Connect(dessiner) -- menu ouvert ou fermé, taille d'écran, manette
	RunService.RenderStepped:Connect(image)
	task.spawn(function()
		while true do
			local n, s = etape()
			local char = lp.Character
			if n and s and char then
				if n == ID.voler_oeuf or n == ID.zone_sauvage or n == ID.deuxieme_oeuf then
					chercherNid(char:GetPivot().Position)
				end
				if majBulle then
					majBulle(s)
				end
			end
			if State.Current then
				majInvite(State.Current)
			end
			task.wait(1)
		end
	end)
	changer()
end

return Tutoriel
