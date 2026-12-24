--!strict
-- Notifications : cartes de nuit à droite (3 au plus, 1 sur téléphone), la couleur du message dans un carré ; œuf rare en
-- bandeau, « Sac plein » près du sac. Rien ne couvre le centre de l'écran.
local joueur = game:GetService("Players").LocalPlayer
local Donnees = require(script.Parent.Donnees)
local Kit = require(script.Parent.Kit)
local SensationsFx = require(script.Parent.Parent.Controllers.SensationsFx)
local dim, creer = Kit.dim, Kit.creer
local hex = Color3.fromHex

local Notifs = {}

type Toast = {
	o: Frame,
	cle: string,
	n: number,
	sous: TextLabel,
	debut: number,
	vu: number,
	fin: number,
	genre: string,
	titre: string?,
	texte: string,
	opt: Kit.Props?,
	haut: number, -- hauteur, en rem
}
local zone: Frame
local bandeau: Frame? = nil
local plein: Frame? = nil
local liste: { Toast } = {}
local ancre, place = Vector2.one, UDim2.new()
local taille0 = UDim2.new() -- taille de la zone hors menu

-- couleur du bord, image, titre ; la phrase du serveur vient dessous
local GENRES = {
	Money = { "ffb300", "coin", "Vente" },
	Reward = { "45c21f", "sparkle", "Bravo !" },
	Success = { "45c21f", "sparkle", "C'est fait !" },
	Error = { "f2404f", "al", "Impossible" },
	Warning = { "ff8a1f", "al", "Attention" },
	Fuite = { "ff8a1f", "al", "Attention" }, -- œuf volé, ou ressorti du village : retirée par la capture ou l'abri
	Capture = { "f2404f", "al", "Attrapé !" }, -- audit F52 : une capture n'est pas une action « Impossible »
	Info = { "2490ff", "index", "À savoir" },
	Announce = { "8a3fe0", "sparkle", "Annonce" }, -- Admin (phase 9) : annonce de l'équipe
	Night = { "4a35d8", "night", "La nuit tombe" },
	Day = { "ffb300", "day", "Le jour se lève" },
	Egg = { "45c21f", "egg", "Œuf prêt à éclore" },
	Lizard = { "12a474", "lizard", "Nouveau lézard" },
	Dragon = { "ee4a2f", "dragon", "Nouveau dragon" },
	Equip = { "45c21f", "dragon", "Équipement" }, -- CQ V2 : résultat de « Équiper les meilleurs »
} :: { [string]: { string } }

-- audit F25 : pixels occupés à droite par un autre panneau (Roll des lézards) ; les notifications passent à sa gauche
local ecart = 0

local function placeLibre(calque: Instance?): UDim2
	if ancre.Y == 1 then
		return place - UDim2.fromOffset(ecart, 0)
	end
	-- audit F165 : au téléphone, la carte passait sous la consigne de l'introduction
	local bas = Kit.basBandeau(calque)
	local y = math.max(place.Y.Offset, if bas then bas + Kit.px(0.8) else 0)
	if joueur:GetAttribute("CarryingEgg") == true then
		-- Lot 23 : pendant un transport, « Œuf Rare ! » et « Échappé ! » s'écrivaient sur la carte
		y = math.max(y, SensationsFx.basTitre(calque) + Kit.px(0.5))
	end
	-- et sous le panneau du Roll : elle se range à sa gauche (0,8 rem : sa marge au bord de l'écran)
	return UDim2.new(if ecart > 0 then UDim.new(1, -ecart - Kit.px(0.8)) else place.X, UDim.new(0, y))
end

-- place les notifications dans l'interface reconstruite. En rem : bas = marge sous la zone (hors téléphone),
-- sous = bas de la colonne de droite, que les cartes empilées ne dépassent jamais
local marge, colonne = 0, 0
function Notifs.monter(parent: Frame, bas: number, sous: number)
	local tel = Kit.tel()
	marge, colonne = bas, sous
	table.clear(liste)
	bandeau, plein = nil, nil
	ancre = Vector2.new(1, if tel then 0 else 1)
	place = if tel then dim(1, -8, 0, 13) else dim(1, -1.4, 1, -bas)
	zone = Kit.zone(parent, {
		Name = "Notifications",
		AnchorPoint = ancre,
		Position = placeLibre(parent),
		Size = dim(0, if tel then 24 else 26, 0, 17),
		ZIndex = 5,
	})
	taille0 = zone.Size
	Kit.pile(zone, 0.6, if tel then Enum.VerticalAlignment.Top else Enum.VerticalAlignment.Bottom)
end

-- CQ final phase 1 : menu ouvert. Avant, les notifications passaient en bas à gauche et cachaient « Adopter » ou
-- « Lancer le Roll ». Désormais : seules les réponses aux actions du joueur (vente, réussite, erreur) s'affichent,
-- une à la fois, en haut au centre de l'écran (au-dessus de la barre de titre des fenêtres, loin des boutons) ;
-- les annonces du monde (jour, nuit, œuf prêt, nouveau lézard…) attendent la fermeture du menu.
local menuOuvert = false
type Attente = { genre: string, titre: string?, texte: string, o: Kit.Props?, vu: number }
local VUE = 1.2 -- secondes à l'écran au-delà desquelles une annonce est tenue pour lue
local enAttente: { Attente } = {}
-- réponses à un geste du joueur : montrées tout de suite, même fenêtre ouverte. Audit F217 : « Info » attendait la
-- fermeture, et un bouton (« Piste 19 % », « Incuber » trop loin, niveau maximal) semblait ne rien faire
local ACTIONS = { Money = true, Reward = true, Success = true, Error = true, Equip = true, Capture = true, Info = true }

-- CQ intégration V2 : gestionnaire central. Menu ouvert, la notification va dans la bande libre à côté de la
-- fenêtre (en bas, sous Index/Rebirth ou sous Monture/Réglages), jamais sur un titre, un prix, un bouton ou une
-- confirmation. Sans bande assez large (téléphone), elle se met en haut au centre, au-dessus de la fenêtre.
local function placer()
	if not zone then
		return
	end
	local l = zone:FindFirstChildOfClass("UIListLayout")
	if not menuOuvert then
		zone.AnchorPoint, zone.Position, zone.Size = ancre, placeLibre(zone.Parent), taille0
		if l then
			l.VerticalAlignment = if ancre.Y == 0 then Enum.VerticalAlignment.Top else Enum.VerticalAlignment.Bottom
		end
		return
	end
	local gui = zone:FindFirstAncestorWhichIsA("ScreenGui")
	local fen = gui and gui:FindFirstChild("Fenetre")
	-- la place qu'elle aura une fois arrivée : pendant l'animation, la bande libre était mal mesurée
	local cadre: Rect? = if fen then fen:GetAttribute("Place") :: any else nil
	local minimum = 13 * Kit.rem
	if gui and cadre then
		local gaucheL = cadre.Min.X - gui.AbsolutePosition.X
		local droiteL = gui.AbsolutePosition.X + gui.AbsoluteSize.X - cadre.Max.X
		local largeur = math.max(gaucheL, droiteL) - Kit.rem
		if largeur >= minimum then
			local aGauche = gaucheL >= droiteL
			local bas = cadre.Max.Y - gui.AbsolutePosition.Y
			zone.AnchorPoint = Vector2.new(if aGauche then 0 else 1, 1)
			zone.Position = if aGauche
				then UDim2.fromOffset(Kit.rem * 0.5, bas)
				else UDim2.new(1, -Kit.rem * 0.5, 0, bas)
			zone.Size = UDim2.fromOffset(math.min(largeur, 26 * Kit.rem), 17 * Kit.rem)
			if l then
				l.VerticalAlignment = Enum.VerticalAlignment.Bottom
			end
			return
		end
	end
	zone.AnchorPoint, zone.Position, zone.Size = Vector2.new(0.5, 0), dim(0.5, 0, 0, 0.3), taille0
	if l then
		l.VerticalAlignment = Enum.VerticalAlignment.Top
	end
end

function Notifs.ecarter(pixels: number)
	if pixels ~= ecart then
		ecart = pixels
		placer()
	end
end
joueur:GetAttributeChangedSignal("CarryingEgg"):Connect(function()
	if joueur:GetAttribute("CarryingEgg") == true then
		placer() -- la carte déjà à l'écran laisse sa place au titre
	end
end)

function Notifs.menu(ouvert: boolean)
	menuOuvert = ouvert
	if ouvert then -- les annonces déjà affichées (nuit, jour…) attendent la fermeture au lieu de suivre le menu
		local gardees: { Toast } = {}
		for _, t in liste do -- de la plus ancienne à la plus récente : l'ordre d'arrivée est conservé
			if ACTIONS[t.genre] then
				table.insert(gardees, t)
			else
				-- audit F220 : « Le jour se lève » revenait à chaque fermeture de menu, quatre minutes durant
				local vu = t.vu + os.clock() - t.debut
				if vu < VUE then
					table.insert(enAttente, { genre = t.genre, titre = t.titre, texte = t.texte, o = t.opt, vu = vu })
				end
				t.o:Destroy()
			end
		end
		liste = gardees
	end
	placer()
	task.defer(placer) -- la fenêtre vient d'être construite : sa taille est connue au tour suivant
	if not ouvert and #enAttente > 0 then
		local a = enAttente
		enAttente = {}
		for i = math.max(1, #a - 2), #a do -- les 3 plus récentes, sans submerger
			Notifs.toast(a[i].genre, a[i].titre, a[i].texte, a[i].o, a[i].vu)
		end
	end
end

-- carte de nuit : pictogramme (ou portrait) dans un carré de la couleur du message, titre de cette couleur, phrase blanche
local function carte(parent: Instance, couleur: Color3, picto: string, image: string?, p: Kit.Props): Frame
	local f = Kit.boite(parent, p, { fond = Kit.FOND, coin = 0.8, trait = 0.2 })
	local b = Kit.boite(f, {
		Name = "Bord",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = dim(0, 0.8, 0.5, 0),
		Size = dim(0, 3.5, 0, 3.5),
	}, { fond = couleur, coin = 0.7, trait = 0.15 })
	local milieu = { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 2 }
	if image then
		Kit.image(b, image, milieu).Size = dim(0, 4.2, 0, 4.2)
	else
		Kit.picto(b, picto, 2.6, Kit.BLANC, milieu)
	end
	return f
end
local function clair(c: Color3): Color3 -- la couleur du message, lisible sur la nuit
	return c:Lerp(Kit.BLANC, 0.4)
end
local function entrer(o: Frame)
	local s = creer("UIScale", o, { Scale = if Kit.reduit then 1 else 0.7 })
	Kit.anime(s, 0.22, { Scale = 1 }, Enum.EasingStyle.Back)
end
local function sortir(o: Frame)
	local s = o:FindFirstChildOfClass("UIScale")
	if s then
		Kit.anime(s, 0.14, { Scale = 0.6 })
	end
	task.delay(if Kit.reduit then 0 else 0.14, o.Destroy, o)
end
local function retirer(t: Toast)
	local i = table.find(liste, t)
	if i then
		table.remove(liste, i)
		sortir(t.o)
	end
end

-- audit F200 : trois notifications de suite couvraient « Réglages ». Place libre sous la colonne de droite, en rem.
local function hauteurLibre(): number
	local ecran = (zone.Parent :: GuiObject).AbsoluteSize.Y / Kit.rem
	if Kit.tel() or menuOuvert or ecart > 0 or ecran <= 0 then
		return math.huge
	end
	return ecran - marge - colonne - 0.6
end

-- Une nouvelle annonce rend-elle fausse une carte déjà là ? Elle s'en va alors, à l'écran comme dans la file d'attente.
local function abri(genre: string, texte: string): boolean -- « Œuf Rare en sécurité ! »
	return genre == "Reward" and string.find(texte, "en sécurité", 1, true) ~= nil
end
local function contredit(genre: string, texte: string, g: string, t: string): boolean
	-- audit F210 : « La nuit tombe » s'affichait après le lever du jour (annonce gardée pendant qu'un menu était ouvert)
	return (genre == "Day" and g == "Night")
		or (genre == "Night" and g == "Day")
		or (genre == "Capture" and g == "Fuite") -- « Rapporte l'œuf dans ta base ! » n'a plus lieu d'être
		-- Lot 23 : « en sécurité » et « le gardien peut te poursuivre » se lisaient l'un sous l'autre
		or (genre == "Fuite" and abri(g, t))
		or (abri(genre, texte) and g == "Fuite")
end

local ordre = 0
local CORPS = 1.1 -- taille de la phrase, en rem
-- o : image (portrait), bouton { texte, fonction }, duree ; vu : secondes déjà passées à l'écran avant un menu
function Notifs.toast(genre: string, titre: string?, texte: string, o: Kit.Props?, vu: number?)
	local op: Kit.Props = o or {}
	local g = GENRES[genre] or GENRES.Info
	local cle = genre .. (titre or "") .. texte
	for i = #enAttente, 1, -1 do
		if contredit(genre, texte, enAttente[i].genre, enAttente[i].texte) then
			table.remove(enAttente, i)
		end
	end
	for i = #liste, 1, -1 do
		if contredit(genre, texte, liste[i].genre, liste[i].texte) then
			retirer(liste[i])
		end
	end
	if menuOuvert and not ACTIONS[genre] then
		table.insert(enAttente, { genre = genre, titre = titre, texte = texte, o = o, vu = 0 })
		return
	end
	if genre == "Fuite" and Kit.basConsigne(zone) then
		return -- introduction : la consigne dit déjà de rapporter l'œuf, une seule phrase suffit
	end
	placer()
	if genre == "Equip" then
		Kit.son("equipe") -- CQ V2 : dragons équipés
	end
	for _, t in liste do
		if t.cle == cle then -- même message : on compte au lieu d'empiler
			t.n += 1
			t.sous.Text = texte .. "  × " .. t.n
			t.fin = os.clock() + 3.5
			return
		end
	end
	local max = if Kit.tel() or menuOuvert then 1 else 3
	while #liste >= max do
		retirer(liste[1])
	end
	ordre += 1
	local lb = if op.bouton then 7.4 else 0.6
	local largeur = zone.AbsoluteSize.X
	if largeur <= 0 then
		largeur = taille0.X.Offset
	end
	largeur -= Kit.px(5.4 + lb)
	-- plusieurs lignes plutôt qu'un texte réduit. Audit F306 : phrase plus grande et à l'encre (brun clair, 0,98 avant)
	local long = Kit.mesure(texte, CORPS).X > largeur
	-- audit F26 : hauteur selon le nombre réel de lignes (une phrase longue débordait de la carte)
	local ht = if long then Kit.mesure(texte .. "  × 9", CORPS, nil, largeur).Y / Kit.rem else 1.6
	local haut = if long then math.max(6, ht + 2.9) else 4.7
	local libre = hauteurLibre() - haut
	for _, t in liste do
		libre -= t.haut + 0.6
	end
	while libre < 0 and #liste > 0 do -- les plus anciennes laissent la place
		libre += liste[1].haut + 0.6
		retirer(liste[1])
	end
	local y0 = (haut - ht - 1.75) / 2
	local couleur = hex(g[1])
	local f = carte(zone, couleur, g[2], op.image, {
		Name = "Toast",
		LayoutOrder = ordre,
		Size = dim(1, 0, 0, haut),
	})
	Kit.titre(
		f,
		titre or g[3],
		1.2,
		{ Position = dim(0, 5.1, 0, y0), Size = dim(1, -5.1 - lb, 0, 1.6), ZIndex = 2 },
		{ ajuste = true, couleur = clair(couleur) }
	)
	local sous = Kit.texte(f, texte, { t = CORPS, ajuste = not long, multi = long }, {
		Position = dim(0, 5.1, 0, y0 + 1.75),
		Size = dim(1, -5.1 - lb, 0, if long then 0 else 1.6),
		ZIndex = 2,
	})
	if op.bouton then
		Kit.bouton(f, op.bouton[1], { cle = "ActionToast", c = "vert", t = 1.1 }, {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = dim(1, -0.6, 0.5, 0),
			Size = dim(0, 6.4, 0, 3),
			ZIndex = 3,
		}, op.bouton[2])
	end
	entrer(f)
	local t: Toast = {
		o = f,
		cle = cle,
		n = 1,
		sous = sous,
		debut = os.clock(),
		vu = vu or 0,
		fin = os.clock() + (op.duree or 3.8),
		genre = genre,
		titre = titre,
		texte = texte,
		opt = o,
		haut = haut,
	}
	table.insert(liste, t)
	task.spawn(function()
		while os.clock() < t.fin do
			task.wait(0.2)
		end
		retirer(t)
	end)
end

-- audit F139 : pendant l'introduction, la consigne a cette place, et cet œuf est hors de portée d'un débutant
local function introduction(): boolean
	local e = joueur:GetAttribute("IntroEtape")
	return e ~= nil and e ~= "libre"
end

-- Lot 23 : sous Accueil / Sauvage, une seule chose à la fois, et l'œuf dont le joueur s'occupe passe d'abord : jauge du
-- gardien, carte « Transport », risque de l'œuf regardé. L'annonce dorée et « Bien joué » s'écrivaient par-dessus.
local function placePrise(): boolean
	if joueur:GetAttribute("CarryingEgg") == true then
		return true
	end
	local hud = zone:FindFirstAncestorWhichIsA("ScreenGui")
	if hud and not hud.Enabled then
		return true -- éclosion, fusion, duel : l'annonce passait sans être vue
	end
	local c = hud and hud:FindFirstChild("DifficulteOeuf", true)
	return c ~= nil and (c :: GuiObject).Visible
end

-- CQ final phase 1 : jusque-là, la bulle de conseil se retire (« Bien joué » et elle se chevauchaient)
Notifs.finReussite = 0
local RARE_DUREE, RARE_LUE = 6, 2.5 -- secondes à l'écran ; au-delà de la deuxième, l'annonce est tenue pour lue
local RARE_ATTENTE = 60 -- au-delà, elle est abandonnée : l'œuf annoncé n'est peut-être plus là
local numeroRare = 0 -- une nouvelle annonce, ou la nuit, remplace la précédente
local function afficherRare(texte: string): (Frame, () -> UDim2)
	local parent = zone.Parent :: Frame
	local tel = Kit.tel()
	-- au téléphone, sous la vitesse du joueur, qu'il couvrait (son dernier chiffre encore, sur iPhone 7, à 6,7 rem)
	local y0, haut, ecartHaut = Kit.px(if tel then 8.1 else 7.6), Kit.px(4.6), Kit.px(1)
	local function place(): UDim2
		return UDim2.new(0.5, 0, 0, Kit.sousRecherche(parent, y0, haut, ecartHaut))
	end
	local f = Kit.boite(parent, {
		Name = "OeufRare",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = place(),
		Size = dim(0, if tel then 28 else 34, 0, 4.6),
		ZIndex = 6,
	}, { fond = Kit.FOND, coin = 0.8, trait = 0.2, couleur = Kit.OR })
	bandeau = f
	Kit.image(f, "O_Cosmique", { Position = dim(0, -0.8, 0.5, -3.6), Size = dim(0, 7, 0, 7), ZIndex = 2 })
	Kit.titre(
		f,
		"Œuf rare repéré !",
		1.6,
		{ Position = dim(0, 6.4, 0.5, -2), Size = dim(1, -7.2, 0, 2.1) },
		{ contour = 0.13, ajuste = true, couleur = Kit.OR }
	)
	Kit.texte(f, texte, { t = 1.1, ajuste = true }, { Position = dim(0, 6.4, 0.5, 0.15), Size = dim(1, -7.2, 0, 1.6) })
	entrer(f)
	return f, place
end
local function oeufRare(texte: string)
	numeroRare += 1
	local n = numeroRare
	if bandeau then
		bandeau:Destroy()
		bandeau = nil
	end
	task.spawn(function()
		local limite, vu = os.clock() + RARE_ATTENTE, 0
		-- à l'arrivée, l'annonce précède parfois l'introduction
		while n == numeroRare and vu < RARE_LUE and os.clock() < limite and not introduction() do
			if placePrise() then
				task.wait(0.25)
				continue
			end
			local f, place = afficherRare(texte)
			local debut = os.clock()
			while
				n == numeroRare
				and vu + os.clock() - debut < RARE_DUREE
				and not introduction()
				and not placePrise()
			do
				f.Position = place() -- la recherche d'un adversaire peut commencer pendant l'annonce
				if Kit.format == "Phone" or Kit.format == "Tablet" then
					-- au doigt, la bulle de conseil se tient à la même place
					Notifs.finReussite = math.max(Notifs.finReussite, os.clock() + 0.3)
				end
				task.wait(0.1)
			end
			vu += os.clock() - debut
			if bandeau == f then
				bandeau = nil
				sortir(f)
			end
		end
	end)
end

function Notifs.sacPlein()
	if plein then
		return
	end
	local parent = zone.Parent :: Frame
	local tel = Kit.tel()
	local rouge = hex("f2404f")
	local f = carte(parent, rouge, "backpack", nil, {
		Name = "SacPlein",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = dim(0.5, 0, 1, if tel then -13.5 else -14.8),
		Size = dim(0, 29, 0, 4.4),
		ZIndex = 5,
	})
	plein = f
	Kit.titre(f, "Sac plein", 1.3, { Position = dim(0, 5.1, 0.5, -1.8), ZIndex = 2 }, { couleur = clair(rouge) })
	Kit.texte(
		f,
		"Vends tes orbes sur le tapis vert de ta base.",
		{ t = 1.05, ajuste = true },
		{ Position = dim(0, 5.1, 0.5, 0.05), Size = dim(1, -5.7, 0, 1.5), ZIndex = 2 }
	)
	entrer(f)
	task.delay(4, function()
		if plein == f then
			plein = nil
			sortir(f)
		end
	end)
end

-- petit mot au centre haut, une seconde et demie (étape du tutoriel réussie)
function Notifs.reussite(texte: string)
	local parent = zone and zone.Parent :: Frame?
	if not parent or placePrise() then
		return -- un œuf en main : « Échappé ! » félicite déjà
	end
	Notifs.finReussite = os.clock() + 2.2
	local f = Kit.boite(parent, {
		Name = "Reussite",
		AnchorPoint = Vector2.new(0.5, 0),
		-- sous Accueil / Sauvage
		Position = UDim2.new(
			0.5,
			0,
			0,
			Kit.sousRecherche(parent, Kit.px(if Kit.tel() then 6.4 else 6.2), Kit.px(3.4), Kit.px(0.8))
		),
		-- largeur d'après le texte : 11 titres de conseil sur 24 dépassaient des 19 rem de la pastille
		Size = dim(0, math.max(19, Kit.mesure(texte, 1.4, "titre").X / Kit.rem + 4.6), 0, 3.4),
		ZIndex = 7,
	}, { fond = Kit.BOUTONS.vert[1], coin = 0.8, trait = 0.2 })
	Kit.ligne(f, 0.6, Enum.HorizontalAlignment.Center)
	Kit.symbole(f, "ok", 1.8, Kit.BLANC, { LayoutOrder = 1 })
	Kit.titre(f, texte, 1.4, { LayoutOrder = 2 }, { contour = 0.12 })
	entrer(f)
	task.delay(1.6, sortir, f)
end

-- message du serveur (genre, texte) ou d'un écran
function Notifs.montrer(genre: string, texte: string)
	if genre == "RareEgg" then
		oeufRare(texte)
	elseif genre == "Info" and string.find(texte, "Sac plein", 1, true) then
		Notifs.sacPlein()
	elseif genre == "Money" then
		local n = tonumber((string.gsub(texte, "[^%d%.]", "")))
		Notifs.toast("Money", if n then "Vente : +" .. Donnees.fmt(n) else nil, "Tes orbes sont vendus")
	elseif string.find(texte, "Nouveau lézard", 1, true) then
		return -- la découverte ou l'arrivée est annoncée avec son portrait (Hud)
	elseif genre == "Reward" and introduction() and string.find(texte, "^Œuf ") then
		return -- audit F311 : la consigne de l'introduction le dit déjà (œuf à l'abri, œuf posé)
	elseif genre == "Night" or genre == "Day" then
		if genre == "Night" then
			numeroRare += 1 -- les œufs s'en vont avec le jour : l'annonce aussi
		end
		local t = string.gsub(texte, "^%u+ : ", "")
		Notifs.toast(genre, nil, string.upper(string.sub(t, 1, 1)) .. string.sub(t, 2), { duree = 5 })
	else
		Notifs.toast(genre, nil, texte, { duree = if #texte > 40 then 5 else 3.8 })
	end
end

return Notifs
