--!strict
-- Grande carte de révélation (éclosion, fusion) : elle se retourne à côté du dragon en 3D, devant des rayons de
-- lumière. Les statistiques comptent de l'ancienne valeur à la nouvelle. Le réglage « Réduire les animations » la pose
-- directement ; « Effets : aucun » enlève rayons et éclats.
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local UI = script.Parent
local GraphicsProfile = require(UI.Parent.Controllers.GraphicsProfile)
local Cartes = require(UI.Cartes)
local Donnees = require(UI.Donnees)
local Hud = require(UI.Hud)
local Kit = require(UI.Kit)
local dim, creer, px = Kit.dim, Kit.creer, Kit.px

local Resultat = {}
export type Options = {
	titre: string,
	sous: string?,
	couleur: Color3, -- rayons et titre
	sp: any,
	mutation: string?,
	niveau: number?,
	taille: string?,
	depart: boolean?, -- dragon de départ : apparence exclusive
	stats: { { any } }, -- pictogramme, nom, valeur finale, valeur de départ (facultative), suffixe
	boutons: { { any } }, -- texte, couleur, pictogramme, clic
	duree: number, -- secondes avant la fermeture automatique
}

-- audit F305 : au téléphone, ces boutons ne faisaient que 28 pixels de haut ; 42 au moins, à la taille du doigt
local DOIGT = 42

-- Bouton « Passer » des cinématiques ; Échap, retour arrière et B de la manette font comme lui. Audit F371 : chaque scène
-- écoutait B de son côté, sauf la fusion et la bienvenue, où « Passer (B) » ne passait rien.
local TOUCHES = { Enum.KeyCode.Escape, Enum.KeyCode.ButtonB, Enum.KeyCode.Backspace }
-- Une demi-seconde de délai : l'appui qui a lancé la scène ne la passe pas, celui qui l'a passée ne ferme pas sa carte.
local function auxTouches(f: () -> ()): RBXScriptConnection
	local debut = os.clock()
	return UserInputService.InputBegan:Connect(function(i: InputObject)
		if table.find(TOUCHES, i.KeyCode) and os.clock() - debut >= 0.5 then
			f()
		end
	end)
end
function Resultat.passer(gui: ScreenGui, clic: () -> ()): GuiButton
	local b: GuiButton = nil :: any
	Hud.avec(function()
		b = Kit.bouton(
			gui,
			if Kit.manette then "Passer (B)" else "Passer",
			{ cle = "PasserScene", c = "neutre", t = 1.3 },
			{
				AnchorPoint = Vector2.new(1, 1),
				Position = dim(1, -1.6, 1, -1.6),
				Size = dim(0, 10, 0, Kit.auDoigt(3.6, DOIGT)),
				ZIndex = 8,
			},
			clic
		).o
	end)
	if Kit.manette then
		GuiService.SelectedObject = b
	end
	local ecoute = auxTouches(clic)
	b.Destroying:Connect(function()
		ecoute:Disconnect()
	end)
	return b
end

-- en rem : écran (W, H), échelle, largeur et hauteur de la carte, et son centre : à droite, ou au milieu d'un écran étroit
local function mise(gui: ScreenGui): (number, number, number, number, number, number)
	local tel = Kit.tel()
	local W, H = gui.AbsoluteSize.X / Kit.rem, gui.AbsoluteSize.Y / Kit.rem
	local ech = math.clamp((H - (if tel then 7.5 else 15)) / 30, 0.6, 1.2)
	local l = 21 * ech
	return W, H, ech, l, 30 * ech, if W > 60 then W - l / 2 - (if tel then 9 else 8) else W / 2
end
-- audit F305 : caméra tournée pour que le dragon visé soit au milieu de la place libre à gauche de la carte, donc sous
-- le titre (il restait au milieu de l'écran, le titre à côté). part : 0 (aucun décalage) à 1
-- Lot 24 (F438) : et relevée d'un vingtième de la hauteur, la scène descend d'autant. Les cornes et les ailes passaient
-- derrière « Il rejoint ton Index », illisible.
function Resultat.cadrer(gui: ScreenGui, vue: CFrame, fov: number, part: number?): CFrame
	local angle, haut = 0, 0
	Hud.avec(function()
		local W, H, _, l, _, cx = mise(gui)
		if W > 60 then
			local x = (cx - l / 2 - 1) / 2 - W / 2
			angle = math.atan(x * math.tan(math.rad(fov) / 2) / (H / 2))
			haut = math.atan(2 * 0.055 * math.tan(math.rad(fov) / 2))
		end
	end)
	local k = part or 1
	return CFrame.new(vue.Position) * CFrame.Angles(0, angle * k, 0) * vue.Rotation * CFrame.Angles(haut * k, 0, 0)
end

-- Lot 25 : à appeler tôt dans une scène qui finira par cette carte. Le vrai modèle d'un dragon muté y attend, à la place de la
-- carte et derrière tout le reste, pour être dessiné dès qu'elle s'ouvre (Cartes.preparer).
function Resultat.preparer(gui: ScreenGui, sp: any, mutation: string?, depart: boolean?)
	if not gui.Parent or gui:FindFirstChild("Resultat") then
		return -- scène passée : la carte est déjà ouverte
	end
	Hud.avec(function()
		local _, H, _, l, h, cx = mise(gui)
		local place = Kit.zone(gui, {
			Name = "Preparation",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = dim(0, cx, 0, H / 2 - h * 0.2),
			Size = dim(0, l, 0, h * 0.57),
			ZIndex = 0,
		})
		Cartes.preparer(place, sp, mutation, depart)
	end)
end

-- affiche la carte et attend le choix du joueur ; renvoie faux si personne n'a répondu à temps
function Resultat.montrer(gui: ScreenGui, o: Options): boolean
	local fini, choisi = false, false
	local boucle: RBXScriptConnection
	local anime = not Kit.reduit
	Hud.avec(function()
		local tel = Kit.tel()
		local W, H, ech, l, h, cx = mise(gui)
		local cy = H / 2 + (if tel then -2.2 else 0.6)
		local fond = Kit.zone(gui, { Name = "Resultat", ZIndex = 5 })
		-- pénombre du côté de la carte seulement : le dragon reste en pleine lumière
		local nuit = creer("Frame", fond, {
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Kit.NOIR,
			BackgroundTransparency = 1,
		})
		creer("UIGradient", nuit, {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.42, 1),
				NumberSequenceKeypoint.new(0.75, 0),
				NumberSequenceKeypoint.new(1, 0),
			}),
		})
		Kit.anime(nuit, 0.4, { BackgroundTransparency = 0.35 })
		local centre = Kit.zone(fond, {
			Name = "Centre",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = dim(0, cx, 0, cy),
			Size = dim(0, l, 0, h),
			ZIndex = 2,
		})
		local rayons: Frame? = nil
		if not GraphicsProfile.sansEffets then
			rayons = Kit.zone(centre, { Name = "Rayons", ZIndex = 1 })
			-- faisceaux qui s'éteignent en douceur : aucun bord net ne coupe le dragon
			local long, n = px(h * 1.25), 14
			for i = 1, n do
				local a = (i / n) * math.pi * 2
				local f = creer("Frame", rayons, {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.new(0.5, math.sin(a) * long / 2, 0.5, -math.cos(a) * long / 2),
					Size = UDim2.fromOffset(px(h * 0.13), long),
					Rotation = math.deg(a),
					BackgroundColor3 = o.couleur,
				})
				creer("UIGradient", f, {
					Rotation = 90,
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 1),
						NumberSequenceKeypoint.new(0.35, 0.82),
						NumberSequenceKeypoint.new(1, 0.25),
					}),
				})
			end
			Kit.lueur(centre, 2, 0.7, o.couleur).ZIndex = 1
		end
		-- la carte se retourne : sa largeur passe de zéro à la taille réelle
		local pli = Kit.zone(centre, {
			Name = "Pli",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			ZIndex = 3,
		})
		local stats = {}
		for i, s in o.stats do
			stats[i] = { s[1], s[2], (if s[4] and anime then Donnees.fmt(s[4]) else Donnees.fmt(s[3])) .. (s[5] or "") }
		end
		local carte = Cartes.grande(pli, ech, o.sp, {
			mutation = o.mutation,
			niveau = o.niveau,
			taille = o.taille,
			depart = o.depart,
			stats = stats,
		})
		local e = creer("UIScale", pli, { Scale = if anime then 0.3 else 1 })
		Kit.anime(e, 0.55, { Scale = 1 }, Enum.EasingStyle.Back)
		if anime then
			pli.Rotation = -14
			Kit.anime(pli, 0.6, { Rotation = 0 }, Enum.EasingStyle.Back)
		end
		-- reflet qui traverse la carte
		local reflet =
			creer("Frame", carte, { Name = "Reflet", Size = UDim2.fromScale(1, 1), ZIndex = 6, Visible = anime })
		Kit.coin(reflet, 1.3 * ech)
		local bande = creer("UIGradient", reflet, {
			Rotation = 24,
			Offset = Vector2.new(-1.2, 0),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.4, 1),
				NumberSequenceKeypoint.new(0.5, 0.35),
				NumberSequenceKeypoint.new(0.6, 1),
				NumberSequenceKeypoint.new(1, 1),
			}),
		})
		local cadre = carte:FindFirstChild("Cadre", true) :: UIGradient? -- bord d'une mutation

		-- titre au-dessus du dragon
		local zt = Kit.zone(fond, {
			Name = "Titre",
			Position = dim(0, 0, 0, if tel then 1 else 3.2),
			Size = if W > 60 then dim(0, cx - l / 2 - 1, 0, 8) else dim(1, 0, 0, 8),
			ZIndex = 4,
		})
		if tel and W > 60 then
			-- audit F163 : les boutons de Roblox cachaient la première lettre. Leur largeur change (discussion masquée)
			local function placer()
				local x = math.max(0, GuiService.TopbarInset.Min.X - gui.AbsolutePosition.X) + px(1)
				zt.Position = UDim2.fromOffset(x, px(1))
				zt.Size = UDim2.fromOffset(math.max(px(12), px(cx - l / 2 - 1) - x), px(8))
			end
			placer()
			local c = GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(placer)
			zt.Destroying:Connect(function()
				c:Disconnect()
			end)
		end
		local titre = Kit.titre(
			zt,
			o.titre,
			if tel then 3 else 4.4,
			{ Position = dim(0.04, 0, 0, 0), Size = dim(0.92, 0, 0, if tel then 3.8 else 5.4) },
			{ contour = 0.3, ajuste = true, x = Enum.TextXAlignment.Center }
		)
		local et = creer("UIScale", titre, { Scale = if anime then 0.4 else 1 })
		Kit.anime(et, 0.5, { Scale = 1 }, Enum.EasingStyle.Back)
		if o.sous then
			Kit.texte(zt, o.sous, {
				t = if tel then 1.3 else 1.6,
				police = "gras",
				contour = 0.16,
				ajuste = true,
				x = Enum.TextXAlignment.Center,
			}, { Position = dim(0.04, 0, 0, if tel then 3.8 else 5.4), Size = dim(0.92, 0, 0, 2.2) })
		end

		-- boutons sous la carte
		local hb = Kit.auDoigt(if tel then 3.6 else 4.2, DOIGT)
		local bas = Kit.zone(fond, {
			Name = "Boutons",
			AnchorPoint = Vector2.new(0.5, 0),
			Position = dim(0, cx, 0, cy + h / 2 + (if tel then 0.9 else 1.3)),
			Size = dim(0, math.max(l, 24), 0, hb),
			ZIndex = 4,
		})
		Kit.ligne(bas, 0.8, Enum.HorizontalAlignment.Center)
		for i, b in o.boutons do
			local x = Kit.bouton(
				bas,
				b[1],
				{ cle = "Resultat_" .. i, c = b[2], i = b[3], gros = not tel, t = if tel then 1.25 else 1.45 },
				{ LayoutOrder = i, Size = dim(0, 0, 0, hb) },
				function()
					if not fini then
						fini, choisi = true, true
						if b[4] then
							b[4]()
						end
					end
				end
			)
			if i == 1 and Kit.manette then
				GuiService.SelectedObject = x.o
			end
		end

		-- éclats autour de la carte
		local eclats: { { o: ImageLabel, a: number, v: number } } = {}
		if anime and not GraphicsProfile.sansEffets then
			for i = 1, if GraphicsProfile.reducedEffects or tel then 10 else 22 do
				local g = Kit.icone(centre, "sparkle", 1.2 + (i % 3) * 0.6, {
					AnchorPoint = Vector2.new(0.5, 0.5),
					ZIndex = 2,
				})
				table.insert(eclats, { o = g, a = i * 2.399, v = 0.7 + (i * 7 % 10) / 14 })
			end
		end
		local valeurs = {}
		for i in o.stats do
			local z = carte:FindFirstChild("Stat" .. i, true)
			valeurs[i] = z and z:FindFirstChild("Valeur") :: TextLabel?
		end
		local t0 = os.clock()
		local compte = false
		boucle = RunService.RenderStepped:Connect(function()
			local t = os.clock() - t0
			if rayons and anime then
				rayons.Rotation = t * 14
			end
			if cadre and o.mutation and o.mutation ~= "Normal" and anime then
				cadre.Rotation = 35 + t * 40
			end
			bande.Offset = Vector2.new(-1.2 + ((t - 0.5) % 3.2) * 1.6, 0)
			if eclats[1] and t > 1.4 then -- Lot 23 : invisibles depuis 1,3 s, les éclats étaient encore déplacés à chaque image
				for _, x in eclats do
					x.o:Destroy()
				end
				table.clear(eclats)
			end
			for _, x in eclats do
				local k = math.clamp(t / 1.1, 0, 1)
				local d = 1 - (1 - k) ^ 3
				x.o.Position = UDim2.new(
					0.5,
					math.cos(x.a) * d * x.v * px(l * 1.05),
					0.5,
					math.sin(x.a) * d * x.v * px(h * 0.72) + px(3) * k * k
				)
				x.o.ImageTransparency = math.clamp((t - 0.7) / 0.6, 0, 1)
				x.o.Rotation = t * 120
			end
			if not compte then
				local k = if anime then math.clamp((t - 0.7) / 0.9, 0, 1) else 1
				compte = k >= 1
				for i, s in o.stats do
					local v = valeurs[i]
					if v and s[4] then
						v.Text = Donnees.fmt(s[4] + (s[3] - s[4]) * k) .. (s[5] or "")
						if compte and s[3] > s[4] then
							v.TextColor3 = Kit.PLUS
							local ev = creer("UIScale", v, { Scale = 1.25 })
							Kit.anime(ev, 0.3, { Scale = 1 })
						end
					end
				end
			end
		end)
	end)
	local ecoute = auxTouches(function()
		fini = true
	end)
	local fin = os.clock() + o.duree
	while not fini and os.clock() < fin and gui.Parent do
		RunService.Heartbeat:Wait()
	end
	fini = true
	ecoute:Disconnect()
	boucle:Disconnect()
	if Kit.manette then
		GuiService.SelectedObject = nil
	end
	return choisi
end

return Resultat
