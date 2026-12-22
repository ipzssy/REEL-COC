--!strict
-- Ultimate Admin Control, interface (phase 9, lot 2). Maquettes validées : REFERENCES/maquettes_phase9/v2/admin/.
-- N'existe que pour l'équipe : le panneau n'est construit qu'après la réponse « hello » du SERVEUR (un joueur ordinaire
-- ne reçoit jamais de réponse). Le client n'envoie que des intentions ; le serveur revérifie tout (AdminService).
-- PC : barre latérale, recherche (Ctrl+K), formulaire, journal des réponses, raccourcis personnalisables.
-- Téléphone : rail au pouce à gauche, grandes cibles (≥ 46 px), recherche, favoris en tuiles, feuille de confirmation
-- en bas avec appui long de 2 s pour les actions sensibles.
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = game.ReplicatedStorage.Shared
local Appareil = require(Shared.Util.Appareil)
local Net = require(Shared.Net)
local Catalog = require(Shared.Catalog)
local GameConfig = require(Shared.Config.GameConfig)
local AdminRules = require(Shared.Logic.AdminRules)
local Guardians = require(Shared.Config.Guardians)
local GuardianHit = require(Shared.Logic.GuardianHit)

local player = Players.LocalPlayer
local AdminPanel = {}

-- ===== Thème sombre (seule exception à la charte « Grand Ciel », réservée à l'équipe) =====
local C = {
	fond = Color3.fromHex("0b1020"),
	panneau = Color3.fromHex("121a2e"),
	carte = Color3.fromHex("18223a"),
	ligne = Color3.fromHex("26324f"),
	accent = Color3.fromHex("3fd2ff"),
	accent2 = Color3.fromHex("8a6bff"),
	texte = Color3.fromHex("e8eefc"),
	sous = Color3.fromHex("8da0c4"),
	danger = Color3.fromHex("ff5a6a"),
	ok = Color3.fromHex("45d483"),
	alerte = Color3.fromHex("ffb547"),
}
local POLICE = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Medium)
local POLICE_G = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Bold)

local CATEGORIES = {
	{ id = "Accueil", label = "Accueil", icone = "⌂" },
	{ id = "Spawn", label = "Spawn universel", icone = "◆" },
	{ id = "Distribution", label = "Distribution", icone = "▼" },
	{ id = "Monde", label = "Contrôle du monde", icone = "◐" },
	{ id = "Événements", label = "Événements", icone = "●" },
	{ id = "Joueurs", label = "Joueurs", icone = "☺" },
	{ id = "Système", label = "Système", icone = "≡" },
	{ id = "Propriétaire", label = "Mode propriétaire", icone = "★" },
	{ id = "Tournage", label = "Tournage", icone = "▶" },
	{ id = "Raccourcis", label = "Raccourcis", icone = "⌘" },
}
local RAIL_TEL = { "Accueil", "Spawn", "Joueurs", "Monde", "Système" }

-- ===== État =====
local role: string? = nil
local testPlace = false
local prefs = { favoris = {} :: { string }, raccourcis = {} :: { [string]: string } }
local gui: ScreenGui? = nil
local ouvert = false
local tel = false
local categorie = "Accueil"
local commande: string? = nil
local valeurs: { [string]: any } = {}
local journalLocal: { { texte: string, ok: boolean } } = {}
local corps: Frame? = nil
local sortie: ScrollingFrame? = nil
local feuille: Frame? = nil
local captureTouche: string? = nil -- commande en attente d'un nouveau raccourci

-- ===== Petits outils =====
local function creer(classe: string, parent: Instance?, p: { [string]: any }?): any
	local o = Instance.new(classe)
	for k, v in (p or {}) :: { [string]: any } do
		(o :: any)[k] = v
	end
	if parent then
		o.Parent = parent
	end
	return o
end

local function coin(o: Instance, r: number)
	creer("UICorner", o, { CornerRadius = UDim.new(0, r) })
end

local function contour(o: Instance, c: Color3?, e: number?)
	creer("UIStroke", o, { Color = c or C.ligne, Thickness = e or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
end

local function marge(o: Instance, g: number, h: number)
	creer("UIPadding", o, {
		PaddingLeft = UDim.new(0, g),
		PaddingRight = UDim.new(0, g),
		PaddingTop = UDim.new(0, h),
		PaddingBottom = UDim.new(0, h),
	})
end

local function pile(o: Instance, ecart: number, horizontal: boolean?)
	creer("UIListLayout", o, {
		Padding = UDim.new(0, ecart),
		FillDirection = if horizontal then Enum.FillDirection.Horizontal else Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = if horizontal then Enum.VerticalAlignment.Center else Enum.VerticalAlignment.Top,
	})
end

local function texte(parent: Instance, t: string, taille: number, couleur: Color3?, p: { [string]: any }?): TextLabel
	local l = creer("TextLabel", parent, {
		BackgroundTransparency = 1,
		Text = t,
		TextSize = taille,
		FontFace = POLICE,
		TextColor3 = couleur or C.texte,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.new(1, 0, 0, taille + 4),
	})
	for k, v in (p or {}) :: { [string]: any } do
		(l :: any)[k] = v
	end
	return l
end

local function hauteurCible(): number
	return if tel then 50 else 34
end

local function bouton(parent: Instance, t: string, couleur: Color3?, clic: () -> (), p: { [string]: any }?): TextButton
	local b = creer("TextButton", parent, {
		Text = t,
		TextSize = if tel then 17 else 14,
		FontFace = POLICE_G,
		TextColor3 = if couleur then C.fond else C.texte,
		BackgroundColor3 = couleur or C.carte,
		AutoButtonColor = true,
		Size = UDim2.new(0, 0, 0, hauteurCible()),
		AutomaticSize = Enum.AutomaticSize.X,
	})
	coin(b, if tel then 12 else 8)
	marge(b, if tel then 16 else 12, 0)
	if not couleur then
		contour(b)
	end
	for k, v in (p or {}) :: { [string]: any } do
		(b :: any)[k] = v
	end
	b.Activated:Connect(clic)
	return b
end

local function vider(o: Instance)
	for _, c in o:GetChildren() do
		if not c:IsA("UIListLayout") and not c:IsA("UIPadding") and not c:IsA("UIGridLayout") then
			c:Destroy()
		end
	end
end

local function nomCommande(n: string): string
	local c = AdminRules.Commands[n]
	return if c then c.label else n
end

local function autorisee(n: string): boolean
	return role ~= nil and (AdminRules.visible(role, n, testPlace))
end

local function commandesDe(cat: string): { string }
	local list = {}
	for n, c in AdminRules.Commands do
		if c.category == cat and autorisee(n) then
			table.insert(list, n)
		end
	end
	table.sort(list, function(a, b)
		return nomCommande(a) < nomCommande(b)
	end)
	return list
end

local function envoyer(cmd: string, args: { [string]: any }, jeton: string?)
	Net.event("AdminRequest"):FireServer(cmd, args, jeton)
end

local function enregistrerPrefs()
	envoyer("prefs.enregistrer", { donnees = HttpService:JSONEncode(prefs) })
end

-- ===== Journal des réponses =====
local function ajouterSortie(t: string, ok: boolean)
	table.insert(journalLocal, 1, { texte = t, ok = ok })
	while #journalLocal > 60 do
		table.remove(journalLocal)
	end
	local s = sortie
	if not s then
		return
	end
	vider(s)
	for i, e in journalLocal do
		local l = texte(
			s,
			(if e.ok then "✓ " else "× ") .. e.texte,
			if tel then 15 else 13,
			if e.ok then C.texte else C.danger
		)
		l.LayoutOrder = i
	end
end

local function resume(data: any, prof: number?): string
	prof = prof or 0
	if typeof(data) ~= "table" then
		return tostring(data)
	end
	if (prof :: number) > 2 then
		return "…"
	end
	local morceaux = {}
	local n = 0
	for k, v in data do
		n += 1
		if n > 14 then
			table.insert(morceaux, "…")
			break
		end
		local val = if typeof(v) == "table" then "{" .. resume(v, (prof :: number) + 1) .. "}" else tostring(v)
		table.insert(morceaux, if typeof(k) == "number" then val else `{k} : {val}`)
	end
	return table.concat(morceaux, " · ")
end

-- ===== Sélecteurs (catalogue, joueurs, valeurs) =====
local function optionsDe(p: AdminRules.Param): { { id: any, label: string } }
	local out = {}
	local function add(id: any, label: string)
		table.insert(out, { id = id, label = label })
	end
	if p.oneOf then
		for _, v in p.oneOf do
			add(v, tostring(v))
		end
	elseif p.catalog == "dragon" then
		for _, d in Catalog.DragonList do
			add(d.id, `{d.name} · {d.rarity}`)
		end
	elseif p.catalog == "lizard" then
		for _, l in Catalog.LizardList do
			add(l.id, (l :: any).name or l.id)
		end
	elseif p.catalog == "egg" then
		for _, e in Catalog.EggList do
			add(e.id, (e :: any).name or e.id)
		end
	elseif p.catalog == "mutation" then
		for _, m in Catalog.MutationList do
			add(m.id, (m :: any).name or m.id)
		end
	elseif p.catalog == "size" then
		for _, s in Catalog.SizeList do
			add(s.id, (s :: any).name or s.id)
		end
	elseif p.catalog == "rarity" then
		for _, r in Catalog.RarityList do
			add(r.id, (r :: any).name or r.id)
		end
	elseif p.catalog == "item" then
		for _, it in Catalog.MutationItemList do
			add(it.id, (it :: any).name or it.id)
		end
	elseif p.catalog == "saddle" then
		for _, s in GameConfig.Saddles do
			add(s.id, s.name)
		end
	elseif p.catalog == "player" then
		for _, pl in Players:GetPlayers() do
			add(pl.UserId, if pl == player then `{pl.DisplayName} (moi)` else pl.DisplayName)
		end
	end
	return out
end

local function libelleValeur(p: AdminRules.Param, v: any): string
	if v == nil then
		return if p.optional then "—" else "Choisir…"
	end
	for _, o in optionsDe(p) do
		if o.id == v then
			return o.label
		end
	end
	return tostring(v)
end

local dessinerFormulaire: () -> ()

-- Liste déroulante plein panneau avec recherche (grande cible tactile sur téléphone)
local function ouvrirListe(p: AdminRules.Param)
	local g = gui
	if not g then
		return
	end
	local voile = creer("TextButton", g, {
		Text = "",
		AutoButtonColor = false,
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.45,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 50,
	})
	local boite = creer("Frame", voile, {
		BackgroundColor3 = C.panneau,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = if tel then UDim2.new(0.92, 0, 0.9, 0) else UDim2.new(0, 520, 0.8, 0),
		ZIndex = 51,
	})
	coin(boite, 14)
	contour(boite, C.accent2)
	marge(boite, 14, 12)
	texte(boite, p.label, if tel then 20 else 17, C.texte, { FontFace = POLICE_G, ZIndex = 52 })
	local recherche = creer("TextBox", boite, {
		PlaceholderText = "Rechercher…",
		Text = "",
		ClearTextOnFocus = false,
		TextSize = if tel then 18 else 15,
		FontFace = POLICE,
		TextColor3 = C.texte,
		PlaceholderColor3 = C.sous,
		BackgroundColor3 = C.carte,
		Position = UDim2.new(0, 0, 0, if tel then 34 else 28),
		Size = UDim2.new(1, 0, 0, hauteurCible()),
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 52,
	})
	coin(recherche, 10)
	marge(recherche, 12, 0)
	local top = (if tel then 34 else 28) + hauteurCible() + 10
	local liste = creer("ScrollingFrame", boite, {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 0, 0, top),
		Size = UDim2.new(1, 0, 1, -top),
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = if tel then 6 else 4,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ZIndex = 52,
	})
	pile(liste, 6)
	local function remplir()
		vider(liste)
		local q = AdminRules.normalize(recherche.Text)
		local n = 0
		for _, o in optionsDe(p) do
			if q == "" or string.find(AdminRules.normalize(o.label), q, 1, true) then
				n += 1
				local b = bouton(liste, o.label, if valeurs[p.name] == o.id then C.accent else nil, function()
					valeurs[p.name] = o.id
					voile:Destroy()
					dessinerFormulaire()
				end, {
					Size = UDim2.new(1, -8, 0, hauteurCible()),
					AutomaticSize = Enum.AutomaticSize.None,
					TextXAlignment = Enum.TextXAlignment.Left,
					LayoutOrder = n,
					ZIndex = 53,
				})
				b.TextTruncate = Enum.TextTruncate.AtEnd
			end
		end
	end
	recherche:GetPropertyChangedSignal("Text"):Connect(remplir)
	voile.Activated:Connect(function()
		voile:Destroy()
	end)
	remplir()
end

-- ===== Formulaire d'une commande =====
local function champ(parent: Instance, p: AdminRules.Param, ordre: number)
	local bloc = creer("Frame", parent, {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = ordre,
	})
	pile(bloc, 6)
	texte(bloc, p.label .. (if p.optional then " (facultatif)" else ""), if tel then 15 else 13, C.sous)
	local rangee = creer("Frame", bloc, {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, hauteurCible()),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 2,
	})
	if p.kind == "boolean" then
		pile(rangee, 8, true)
		for i, v in { true, false } do
			bouton(rangee, if v then "Oui" else "Non", if valeurs[p.name] == v then C.accent else nil, function()
				valeurs[p.name] = v
				dessinerFormulaire()
			end, { LayoutOrder = i })
		end
	elseif p.oneOf and #p.oneOf <= 8 then
		creer("UIGridLayout", rangee, {
			CellSize = UDim2.new(0, if tel then 150 else 120, 0, hauteurCible()),
			CellPadding = UDim2.new(0, 8, 0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder,
		})
		for i, v in p.oneOf do
			bouton(rangee, tostring(v), if valeurs[p.name] == v then C.accent else nil, function()
				valeurs[p.name] = v
				dessinerFormulaire()
			end, { LayoutOrder = i, AutomaticSize = Enum.AutomaticSize.None })
		end
	elseif p.catalog or p.oneOf then
		bouton(rangee, libelleValeur(p, valeurs[p.name]) .. "   ▾", nil, function()
			ouvrirListe(p)
		end, {
			Size = UDim2.new(1, 0, 0, hauteurCible()),
			AutomaticSize = Enum.AutomaticSize.None,
			TextXAlignment = Enum.TextXAlignment.Left,
		})
	elseif p.kind == "number" then
		pile(rangee, 8, true)
		local function regler(delta: number)
			local v = (valeurs[p.name] or p.min or 0) + delta
			v = math.clamp(v, p.min or -math.huge, p.max or math.huge)
			valeurs[p.name] = v
			dessinerFormulaire()
		end
		bouton(rangee, "−", nil, function()
			regler(-1)
		end, {
			LayoutOrder = 1,
			Size = UDim2.new(0, hauteurCible(), 0, hauteurCible()),
			AutomaticSize = Enum.AutomaticSize.None,
		})
		local boite = creer("TextBox", rangee, {
			Text = if valeurs[p.name] ~= nil then tostring(valeurs[p.name]) else "",
			PlaceholderText = if p.min and p.max then `{p.min} à {p.max}` else "",
			ClearTextOnFocus = false,
			TextSize = if tel then 18 else 15,
			FontFace = POLICE_G,
			TextColor3 = C.texte,
			PlaceholderColor3 = C.sous,
			BackgroundColor3 = C.carte,
			Size = UDim2.new(0, if tel then 170 else 150, 0, hauteurCible()),
			LayoutOrder = 2,
		})
		coin(boite, 8)
		boite.FocusLost:Connect(function()
			local n = tonumber(boite.Text)
			valeurs[p.name] = n
		end)
		bouton(rangee, "+", nil, function()
			regler(1)
		end, {
			LayoutOrder = 3,
			Size = UDim2.new(0, hauteurCible(), 0, hauteurCible()),
			AutomaticSize = Enum.AutomaticSize.None,
		})
	else
		local boite = creer("TextBox", rangee, {
			Text = valeurs[p.name] or "",
			PlaceholderText = p.label,
			ClearTextOnFocus = false,
			TextSize = if tel then 17 else 14,
			FontFace = POLICE,
			TextColor3 = C.texte,
			PlaceholderColor3 = C.sous,
			BackgroundColor3 = C.carte,
			Size = UDim2.new(1, 0, 0, hauteurCible()),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextWrapped = true,
		})
		coin(boite, 8)
		marge(boite, 10, 0)
		boite.FocusLost:Connect(function()
			valeurs[p.name] = if boite.Text ~= "" then boite.Text else nil
		end)
	end
end

local dessinerCorps: () -> ()

-- CQ gardiens V3 : sélecteur des 12 gardiens (portrait 3D, aperçu 3D tournant, statistiques) pour spawn.gardien.
-- Purement visuel : la commande envoyée reste { biome, animation }, revérifiée par le serveur.
local function vueGardien(parent: Instance, b: number, p: { [string]: any }): ViewportFrame
	local vf = creer("ViewportFrame", parent, p)
	vf.BackgroundColor3 = C.fond
	vf.Ambient = Color3.fromRGB(170, 170, 185)
	vf.LightColor = Color3.new(1, 1, 1)
	vf.LightDirection = Vector3.new(-0.4, -1, -0.6)
	coin(vf, 8)
	local assets = game.ReplicatedStorage:FindFirstChild("Assets")
	local folder = assets and assets:FindFirstChild("Gardiens")
	local info = Guardians[b]
	local src = folder and info.exclusive and folder:FindFirstChild(info.exclusive)
	if src and src:IsA("Model") then
		local m = src:Clone()
		m:PivotTo(CFrame.new())
		m.Parent = vf
		local cf, size = m:GetBoundingBox()
		local cam = Instance.new("Camera")
		local d = size.Magnitude * 0.85
		-- trois quarts avant (tête vers -Z)
		cam.CFrame = CFrame.lookAt(cf.Position + Vector3.new(d * 0.55, d * 0.3, -d * 0.75), cf.Position)
		cam.FieldOfView = 40
		cam.Parent = vf
		vf.CurrentCamera = cam
		vf:SetAttribute("Centre", cf.Position)
		vf:SetAttribute("Distance", d)
	else
		texte(vf, "modèle absent", 12, C.sous)
	end
	return vf
end

local function selecteurGardien(cible: Instance, ordre: number)
	local choisi = valeurs.biome or 1
	local bloc = creer("Frame", cible, {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = ordre,
	})
	pile(bloc, 8)
	texte(bloc, "Gardien", if tel then 15 else 13, C.sous)
	local grille_ = creer("Frame", bloc, {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 2,
	})
	creer("UIGridLayout", grille_, {
		CellSize = UDim2.new(0, if tel then 96 else 84, 0, if tel then 112 else 100),
		CellPadding = UDim2.new(0, 6, 0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
	})
	for b = 1, #Guardians do
		local info = Guardians[b]
		local tuile = creer("TextButton", grille_, {
			Text = "",
			AutoButtonColor = true,
			BackgroundColor3 = if b == choisi then info.accent:Lerp(C.carte, 0.55) else C.carte,
			LayoutOrder = b,
		})
		coin(tuile, 10)
		contour(tuile, if b == choisi then info.accent else nil, if b == choisi then 2 else nil)
		vueGardien(tuile, b, {
			Size = UDim2.new(1, -8, 1, -26),
			Position = UDim2.fromOffset(4, 4),
		})
		texte(tuile, `{b} · {info.name}`, if tel then 12 else 11, C.texte, {
			Position = UDim2.new(0, 4, 1, -21),
			Size = UDim2.new(1, -8, 0, 18),
			AutomaticSize = Enum.AutomaticSize.None,
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextXAlignment = Enum.TextXAlignment.Center,
		})
		tuile.Activated:Connect(function()
			valeurs.biome = b
			dessinerFormulaire()
		end)
	end
	-- fiche du gardien choisi : grand aperçu qui tourne + statistiques (valeurs de GameConfig, PROVISOIRES)
	local info = Guardians[choisi]
	local gc = GameConfig.Guardian
	local sx, sy, sz = GuardianHit.bodySize(choisi, gc.BodyLength, gc.BodyLengthPerBiome)
	local fiche = creer("Frame", bloc, {
		BackgroundColor3 = C.carte,
		Size = UDim2.new(1, 0, 0, if tel then 200 else 180),
		LayoutOrder = 3,
	})
	coin(fiche, 12)
	contour(fiche, info.accent)
	local grand = vueGardien(fiche, choisi, {
		Size = UDim2.new(0.45, -12, 1, -12),
		Position = UDim2.fromOffset(6, 6),
	})
	local stats = creer("Frame", fiche, {
		BackgroundTransparency = 1,
		Position = UDim2.new(0.45, 6, 0, 8),
		Size = UDim2.new(0.55, -14, 1, -16),
	})
	pile(stats, 3)
	local src = grand:FindFirstChildOfClass("Model")
	local ailes = src ~= nil and src:FindFirstChild("AileG") ~= nil
	local tetes = 0
	if src then
		for _, d in src:GetChildren() do
			if string.match(d.Name, "^Tete%d*$") then
				tetes += 1
			end
		end
	end
	texte(stats, info.name, if tel then 19 else 17, info.accent, { FontFace = POLICE_G, LayoutOrder = 1 })
	texte(stats, info.title, if tel then 14 else 12, C.sous, { LayoutOrder = 2 })
	local lignes = {
		`Biome {choisi} · élément {info.fx}`,
		`Vitesse {gc.BaseSpeed + (
			GameConfig.Balance.Profiles[GameConfig.Balance.Active] or GameConfig.Balance.Profiles.Ancien
		).GuardianSpeedPerBiome * (choisi - 1)} studs/s ({GameConfig.Balance.Active}, PROVISOIRE)`,
		string.format("Zone de capture %.0f × %.0f × %.0f + %d studs", sx, sy, sz, gc.CatchDistance),
		string.format(
			"Taille visuelle × %.2f (PROVISOIRE)",
			(gc.VisualScaleByBiome and gc.VisualScaleByBiome[choisi]) or gc.VisualScale
		),
		(if ailes then "Ailé : poursuit en vol rasant" else "Terrestre : poursuit au sol")
			.. (if tetes > 1 then ` · {tetes} têtes` else ""),
	}
	for i, l in lignes do
		texte(stats, l, if tel then 13 else 12, C.texte, { LayoutOrder = 2 + i })
	end
	-- rotation lente de l'aperçu, tant que la fiche est affichée
	local conn: RBXScriptConnection
	conn = RunService.RenderStepped:Connect(function()
		if not grand.Parent or not grand:IsDescendantOf(game) then
			conn:Disconnect()
			return
		end
		local cam = grand.CurrentCamera
		local c = grand:GetAttribute("Centre")
		local d = grand:GetAttribute("Distance")
		if cam and typeof(c) == "Vector3" and type(d) == "number" then
			local a = os.clock() * 0.5
			cam.CFrame = CFrame.lookAt(c + Vector3.new(math.sin(a) * d, d * 0.3, math.cos(a) * d), c)
		end
	end)
end

function dessinerFormulaire()
	local cible = corps
	local n = commande
	if not cible or not n then
		return
	end
	vider(cible)
	local cmd = AdminRules.Commands[n]
	local entete = creer("Frame", cible, {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, if tel then 40 else 32),
		LayoutOrder = 0,
	})
	pile(entete, 10, true)
	bouton(entete, "‹", nil, function()
		commande = nil
		dessinerCorps()
	end, {
		LayoutOrder = 1,
		Size = UDim2.new(0, hauteurCible(), 0, hauteurCible()),
		AutomaticSize = Enum.AutomaticSize.None,
	})
	texte(entete, cmd.label, if tel then 21 else 18, C.texte, {
		FontFace = POLICE_G,
		LayoutOrder = 2,
		Size = UDim2.new(1, -2 * hauteurCible() - 30, 0, if tel then 26 else 22),
		AutomaticSize = Enum.AutomaticSize.None,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	local fav = table.find(prefs.favoris, n) ~= nil
	bouton(entete, if fav then "★" else "☆", nil, function()
		local i = table.find(prefs.favoris, n)
		if i then
			table.remove(prefs.favoris, i)
		elseif #prefs.favoris < AdminRules.MaxFavorites then
			table.insert(prefs.favoris, n)
		end
		enregistrerPrefs()
		dessinerFormulaire()
	end, {
		LayoutOrder = 3,
		Size = UDim2.new(0, hauteurCible(), 0, hauteurCible()),
		AutomaticSize = Enum.AutomaticSize.None,
		TextColor3 = C.alerte,
	})
	if cmd.planned then
		texte(
			cible,
			`◆ Prévue : branchée au {cmd.planned}. Le serveur la refuse tant qu'elle n'est pas intégrée.`,
			if tel then 14 else 12,
			C.accent2,
			{ LayoutOrder = 1 }
		)
	end
	if cmd.testOnly then
		texte(
			cible,
			"▲ Commande de test : place privée uniquement · hors classements",
			if tel then 14 else 12,
			C.alerte,
			{
				LayoutOrder = 1,
			}
		)
	end
	if n == "spawn.gardien" then
		valeurs.biome = valeurs.biome or 1
		selecteurGardien(cible, 5)
	end
	for i, p in cmd.params do
		champ(cible, p, 10 + i)
	end
	local actions = creer("Frame", cible, {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, hauteurCible() + 6),
		LayoutOrder = 100,
	})
	pile(actions, 10, true)
	local libelle = if cmd.confirm == "none" then "Exécuter" else "Préparer"
	if cmd.planned then
		libelle = `Disponible au {cmd.planned}`
	end
	bouton(actions, libelle, if cmd.planned then C.ligne else C.accent, function()
		if cmd.planned then
			return -- identifiée, pas décorative : aucun envoi tant que le module n'est pas intégré
		end
		local args = {}
		for _, p in cmd.params do
			if valeurs[p.name] ~= nil then
				args[p.name] = valeurs[p.name]
			end
		end
		envoyer(n, args)
	end, { LayoutOrder = 1 })
	texte(
		actions,
		if cmd.confirm == "double"
			then "Action sensible : confirmation par appui long"
			elseif cmd.confirm == "simple" then "Une confirmation sera demandée"
			else "",
		if tel then 13 else 12,
		C.sous,
		{ LayoutOrder = 2, Size = UDim2.new(0, 260, 0, 20), AutomaticSize = Enum.AutomaticSize.None }
	)
end

local function tuileCommande(parent: Instance, n: string, ordre: number)
	local b = creer("TextButton", parent, {
		Text = "",
		AutoButtonColor = true,
		BackgroundColor3 = C.carte,
		LayoutOrder = ordre,
	})
	coin(b, if tel then 14 else 10)
	contour(b)
	marge(b, 12, 8)
	texte(b, nomCommande(n), if tel then 16 else 14, C.texte, { FontFace = POLICE_G })
	local prevue = AdminRules.Commands[n] and AdminRules.Commands[n].planned
	local l = texte(
		b,
		if prevue then `Prévue · {prevue}` else n,
		if tel then 12 else 11,
		if prevue then C.accent2 else C.sous
	)
	l.Position = UDim2.new(0, 0, 1, -16)
	l.AutomaticSize = Enum.AutomaticSize.None
	l.Size = UDim2.new(1, 0, 0, 14)
	b.Activated:Connect(function()
		commande = n
		valeurs = {}
		dessinerFormulaire()
	end)
	return b
end

local function grille(parent: Instance, ordre: number): Frame
	local g = creer("Frame", parent, {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = ordre,
	})
	creer("UIGridLayout", g, {
		CellSize = if tel then UDim2.new(0.5, -6, 0, 74) else UDim2.new(0.333, -8, 0, 62),
		CellPadding = UDim2.new(0, 10, 0, 10),
		SortOrder = Enum.SortOrder.LayoutOrder,
	})
	return g
end

-- ===== Écran « Raccourcis » =====
local function dessinerRaccourcis(cible: Frame)
	texte(
		cible,
		"Raccourcis clavier personnalisés",
		if tel then 20 else 17,
		C.texte,
		{ FontFace = POLICE_G, LayoutOrder = 1 }
	)
	texte(
		cible,
		"Choisis une commande puis appuie sur une touche (avec Ctrl, Maj ou Alt si tu veux). Un raccourci ne donne aucun droit : chaque commande reste vérifiée par le serveur.",
		if tel then 14 else 12,
		C.sous,
		{ LayoutOrder = 2 }
	)
	local ordre = 10
	local inverse: { [string]: string } = {}
	for k, c in prefs.raccourcis do
		inverse[c] = k
	end
	local liste = {}
	for n in AdminRules.Commands do
		if autorisee(n) and n ~= "prefs.enregistrer" then
			table.insert(liste, n)
		end
	end
	table.sort(liste, function(a, b)
		return nomCommande(a) < nomCommande(b)
	end)
	for _, n in liste do
		ordre += 1
		local rang = creer("Frame", cible, {
			BackgroundColor3 = C.carte,
			Size = UDim2.new(1, 0, 0, hauteurCible() + 8),
			LayoutOrder = ordre,
		})
		coin(rang, 8)
		marge(rang, 10, 4)
		pile(rang, 10, true)
		texte(rang, nomCommande(n), if tel then 15 else 13, C.texte, {
			LayoutOrder = 1,
			Size = UDim2.new(1, -230, 0, 20),
			AutomaticSize = Enum.AutomaticSize.None,
			TextTruncate = Enum.TextTruncate.AtEnd,
		})
		local enCapture = captureTouche == n
		bouton(
			rang,
			if enCapture then "Appuie sur une touche…" else (inverse[n] or "Assigner"),
			if enCapture then C.alerte else nil,
			function()
				captureTouche = n
				dessinerCorps()
			end,
			{ LayoutOrder = 2 }
		)
		if inverse[n] then
			bouton(rang, "×", nil, function()
				prefs.raccourcis[inverse[n]] = nil
				enregistrerPrefs()
				dessinerCorps()
			end, { LayoutOrder = 3 })
		end
	end
end

-- ===== Corps selon la catégorie =====
function dessinerCorps()
	local cible = corps
	if not cible then
		return
	end
	vider(cible)
	if commande then
		dessinerFormulaire()
		return
	end
	if categorie == "Raccourcis" then
		dessinerRaccourcis(cible)
		return
	end
	if categorie == "Accueil" then
		texte(cible, `Bienvenue · {AdminRules.RoleNames[role or ""] or ""}`, if tel then 21 else 18, C.texte, {
			FontFace = POLICE_G,
			LayoutOrder = 1,
		})
		texte(
			cible,
			(if testPlace then "PLACE DE TEST PRIVÉE · " else "SERVEUR PUBLIC · ")
				.. "toutes les actions sont vérifiées par le serveur et journalisées",
			if tel then 13 else 12,
			if testPlace then C.ok else C.alerte,
			{ LayoutOrder = 2 }
		)
		texte(cible, "Favoris", if tel then 16 else 14, C.sous, { LayoutOrder = 3 })
		local g = grille(cible, 4)
		if #prefs.favoris == 0 then
			texte(g, "Aucun favori : touche ☆ dans une commande pour l'ajouter.", 13, C.sous)
		end
		for i, n in prefs.favoris do
			if autorisee(n) then
				tuileCommande(g, n, i)
			end
		end
		texte(cible, "Commandes rapides", if tel then 16 else 14, C.sous, { LayoutOrder = 5 })
		local g2 = grille(cible, 6)
		local i = 0
		for _, n in { "spawn.dragon", "spawn.oeuf", "donner.argent", "monde.cycle", "joueurs.liste", "serveur.etat" } do
			if autorisee(n) then
				i += 1
				tuileCommande(g2, n, i)
			end
		end
		return
	end
	local list = commandesDe(categorie)
	local titre = categorie
	for _, c in CATEGORIES do
		if c.id == categorie then
			titre = c.label
		end
	end
	texte(cible, titre, if tel then 21 else 18, C.texte, { FontFace = POLICE_G, LayoutOrder = 1 })
	if #list == 0 then
		texte(
			cible,
			"Aucune commande disponible pour ton rôle ici.",
			if tel then 15 else 13,
			C.sous,
			{ LayoutOrder = 2 }
		)
	end
	local g = grille(cible, 3)
	for i, n in list do
		tuileCommande(g, n, i)
	end
end

-- ===== Recherche (palette) =====
local function rechercher(q: string)
	local cible = corps
	if not cible or not role then
		return
	end
	if q == "" then
		dessinerCorps()
		return
	end
	commande = nil
	vider(cible)
	texte(cible, `Résultats pour « {q} »`, if tel then 17 else 15, C.sous, { LayoutOrder = 1 })
	local g = grille(cible, 2)
	for i, n in AdminRules.search(q, role, testPlace) do
		if n ~= "prefs.enregistrer" then
			tuileCommande(g, n, i)
		end
	end
end

-- ===== Confirmation (feuille du bas, appui long pour les actions sensibles) =====
local function demanderConfirmation(r: { [string]: any })
	local g = gui
	if not g then
		return
	end
	if feuille then
		feuille:Destroy()
	end
	local voile = creer("Frame", g, {
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.4,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 60,
		Active = true,
	})
	feuille = voile
	local f = creer("Frame", voile, {
		BackgroundColor3 = C.panneau,
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -12),
		Size = if tel then UDim2.new(1, -24, 0, 0) else UDim2.new(0, 560, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		ZIndex = 61,
	})
	coin(f, 16)
	contour(f, if r.level == "double" then C.danger else C.accent, 2)
	marge(f, 18, 16)
	pile(f, 10)
	texte(
		f,
		(if r.level == "double" then "▲ Action sensible · " else "Confirmer · ") .. nomCommande(r.cmd),
		if tel then 20 else 17,
		C.texte,
		{
			FontFace = POLICE_G,
			ZIndex = 62,
			LayoutOrder = 1,
		}
	)
	local cmd = AdminRules.Commands[r.cmd]
	local lignes = {}
	if cmd then
		for _, p in cmd.params do
			local v = r.args and r.args[p.name]
			if v ~= nil then
				table.insert(lignes, `{p.label} : {libelleValeur(p, v)}`)
			end
		end
	end
	texte(f, table.concat(lignes, "\n"), if tel then 15 else 13, C.sous, { ZIndex = 62, LayoutOrder = 2 })
	texte(
		f,
		`Demande valable {AdminRules.Limits.ConfirmSeconds} s · journalisée · vérifiée par le serveur`,
		12,
		C.sous,
		{
			ZIndex = 62,
			LayoutOrder = 3,
		}
	)
	local rang = creer("Frame", f, {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, if tel then 58 else 42),
		LayoutOrder = 4,
		ZIndex = 62,
	})
	pile(rang, 10, true)
	bouton(rang, "Annuler", nil, function()
		voile:Destroy()
		feuille = nil
	end, { LayoutOrder = 1, ZIndex = 63 })
	if r.level == "double" then
		-- appui long de 2 s : la jauge se remplit, relâcher avant la fin annule
		local b = bouton(rang, "Maintiens 2 s pour confirmer", C.danger, function() end, {
			LayoutOrder = 2,
			ZIndex = 63,
			Size = UDim2.new(0, if tel then 300 else 280, 0, if tel then 56 else 40),
			AutomaticSize = Enum.AutomaticSize.None,
			ClipsDescendants = true,
		})
		local jauge = creer("Frame", b, {
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0.6,
			Size = UDim2.fromScale(0, 1),
			ZIndex = 64,
		})
		local appui = false
		b.InputBegan:Connect(function(io)
			if io.UserInputType == Enum.UserInputType.MouseButton1 or io.UserInputType == Enum.UserInputType.Touch then
				appui = true
				local t0 = os.clock()
				while appui and voile.Parent do
					local part = math.clamp((os.clock() - t0) / 2, 0, 1)
					jauge.Size = UDim2.fromScale(part, 1)
					if part >= 1 then
						envoyer(r.cmd, {}, r.token)
						voile:Destroy()
						feuille = nil
						break
					end
					RunService.RenderStepped:Wait()
				end
				jauge.Size = UDim2.fromScale(0, 1)
			end
		end)
		b.InputEnded:Connect(function(io)
			if io.UserInputType == Enum.UserInputType.MouseButton1 or io.UserInputType == Enum.UserInputType.Touch then
				appui = false
			end
		end)
	else
		bouton(rang, "Confirmer", C.accent, function()
			envoyer(r.cmd, {}, r.token)
			voile:Destroy()
			feuille = nil
		end, { LayoutOrder = 2, ZIndex = 63 })
	end
end

-- ===== Construction (PC ou téléphone) =====
local function construire()
	if gui then
		gui:Destroy()
	end
	local cam = Workspace.CurrentCamera
	local taille = if cam then cam.ViewportSize else Vector2.new(1280, 720)
	tel = Appareil.mobile() or taille.X < 900
	local g = creer("ScreenGui", player:WaitForChild("PlayerGui"), {
		Name = "AdminPanel",
		ResetOnSpawn = false,
		DisplayOrder = 50,
		IgnoreGuiInset = false,
		ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Enabled = ouvert,
	})
	gui = g
	local racine = creer("Frame", g, {
		BackgroundColor3 = C.fond,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = if tel then UDim2.fromScale(1, 1) else UDim2.new(0.9, 0, 0.88, 0),
	})
	-- Essai Studio (simulé, pas un vrai appareil) : surface d'un téléphone en paysage, Workspace.FormatEssai
	local dims = Workspace:GetAttribute("TailleEssai")
	if RunService:IsStudio() and Workspace:GetAttribute("FormatEssai") == "Phone" then
		racine.Size = if typeof(dims) == "Vector2" then UDim2.fromOffset(dims.X, dims.Y) else UDim2.fromOffset(844, 390)
		creer("UIStroke", racine, { Color = C.accent2, Thickness = 2 })
	end
	if not tel then
		coin(racine, 16)
		contour(racine, C.ligne, 1)
		creer("UISizeConstraint", racine, { MaxSize = Vector2.new(1500, 900) })
	end
	local railL = if tel then 88 else 230
	local rail = creer("ScrollingFrame", racine, {
		BackgroundColor3 = C.panneau,
		Size = UDim2.new(0, railL, 1, 0),
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 0,
	})
	marge(rail, if tel then 8 else 12, if tel then 6 else 12)
	pile(rail, if tel then 5 else 4)
	if not tel then
		texte(rail, "Ultimate Admin", 18, C.texte, { FontFace = POLICE_G, LayoutOrder = 0 })
		texte(rail, "ESCAPE WITH A DRAGON", 11, C.sous, { LayoutOrder = 0 })
	end
	local cats = {}
	for _, c in CATEGORIES do
		if not tel or table.find(RAIL_TEL, c.id) then
			table.insert(cats, c)
		end
	end
	for i, c in cats do
		local actif = categorie == c.id
		local b = creer("TextButton", rail, {
			Text = if tel then `{c.icone}\n{c.label:match("^%S+")}` else `  {c.icone}   {c.label}`,
			TextSize = if tel then 13 else 14,
			FontFace = if actif then POLICE_G else POLICE,
			TextColor3 = if actif then C.accent else C.texte,
			BackgroundColor3 = if actif then C.carte else C.panneau,
			TextXAlignment = if tel then Enum.TextXAlignment.Center else Enum.TextXAlignment.Left,
			Size = UDim2.new(1, 0, 0, if tel then 54 else 34),
			LayoutOrder = i,
			AutoButtonColor = true,
		})
		coin(b, 10)
		b.Activated:Connect(function()
			categorie = c.id
			commande = nil
			captureTouche = nil
			construire()
		end)
	end
	if tel then
		local plus = creer("TextButton", rail, {
			Text = "⋯\nModules",
			TextSize = 13,
			FontFace = POLICE,
			TextColor3 = C.texte,
			BackgroundColor3 = C.panneau,
			Size = UDim2.new(1, 0, 0, 54),
			LayoutOrder = 99,
		})
		coin(plus, 10)
		plus.Activated:Connect(function()
			-- les autres modules restent accessibles sur téléphone : liste complète
			local idx = 1
			for i, c in CATEGORIES do
				if c.id == categorie then
					idx = i
				end
			end
			repeat
				idx = idx % #CATEGORIES + 1
			until not table.find(RAIL_TEL, CATEGORIES[idx].id) or CATEGORIES[idx].id == "Accueil"
			categorie = CATEGORIES[idx].id
			commande = nil
			construire()
		end)
	end
	-- barre du haut : recherche, rôle, fermer
	local haut = creer("Frame", racine, {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, railL + 14, 0, 10),
		Size = UDim2.new(1, -railL - 28, 0, hauteurCible() + 4),
	})
	pile(haut, 10, true)
	local recherche = creer("TextBox", haut, {
		PlaceholderText = if tel then "Rechercher une commande…" else "Rechercher une commande…   (Ctrl+K)",
		Text = "",
		ClearTextOnFocus = false,
		TextSize = if tel then 17 else 14,
		FontFace = POLICE,
		TextColor3 = C.texte,
		PlaceholderColor3 = C.sous,
		BackgroundColor3 = C.carte,
		TextXAlignment = Enum.TextXAlignment.Left,
		Size = UDim2.new(1, -(if tel then 190 else 300), 0, hauteurCible()),
		LayoutOrder = 1,
		Name = "Recherche",
	})
	coin(recherche, 10)
	marge(recherche, 12, 0)
	recherche:GetPropertyChangedSignal("Text"):Connect(function()
		rechercher(recherche.Text)
	end)
	local etiquette = texte(
		haut,
		(if testPlace then "● TEST " else "● PUBLIC ") .. (AdminRules.RoleNames[role or ""] or ""),
		if tel then 12 else 12,
		if testPlace then C.ok else C.alerte,
		{
			LayoutOrder = 2,
			Size = UDim2.new(0, if tel then 110 else 220, 0, hauteurCible()),
			AutomaticSize = Enum.AutomaticSize.None,
			TextYAlignment = Enum.TextYAlignment.Center,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}
	)
	etiquette.TextWrapped = false
	bouton(haut, "×", nil, function()
		AdminPanel.basculer(false)
	end, {
		LayoutOrder = 3,
		Size = UDim2.new(0, hauteurCible(), 0, hauteurCible()),
		AutomaticSize = Enum.AutomaticSize.None,
	})
	-- corps et journal des réponses
	local journalL = if tel then 0 else 300
	local hautH = hauteurCible() + 24
	local c = creer("ScrollingFrame", racine, {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, railL + 14, 0, hautH),
		Size = UDim2.new(1, -railL - journalL - 28, 1, -hautH - (if tel then 70 else 10)),
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = if tel then 6 else 4,
		ScrollingDirection = Enum.ScrollingDirection.Y,
	})
	marge(c, 2, 4)
	pile(c, if tel then 12 else 10)
	corps = c
	local s = creer("ScrollingFrame", racine, {
		BackgroundColor3 = C.panneau,
		Position = if tel then UDim2.new(0, railL + 14, 1, -66) else UDim2.new(1, -journalL - 10, 0, hautH),
		Size = if tel then UDim2.new(1, -railL - 28, 0, 58) else UDim2.new(0, journalL, 1, -hautH - 10),
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 3,
	})
	coin(s, 12)
	marge(s, 10, 8)
	pile(s, 4)
	sortie = s
	ajouterSortie("Prêt", true)
	table.remove(journalLocal, 1)
	creer("TextLabel", racine, {
		BackgroundTransparency = 1,
		Text = "ULTIMATE ADMIN CONTROL · ÉQUIPE UNIQUEMENT",
		TextSize = 9,
		FontFace = POLICE,
		TextColor3 = C.sous,
		TextTransparency = 0.4,
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -12, 1, -4),
		Size = UDim2.new(0, 260, 0, 12),
		TextXAlignment = Enum.TextXAlignment.Right,
	})
	dessinerCorps()
end

-- Petit bouton flottant pour ouvrir le panneau au doigt (équipe seulement, jamais construit pour un joueur ordinaire)
local lanceur: ScreenGui? = nil
local function construireLanceur()
	if lanceur or not UserInputService.TouchEnabled then
		return
	end
	local g = creer("ScreenGui", player:WaitForChild("PlayerGui"), {
		Name = "AdminLanceur",
		ResetOnSpawn = false,
		DisplayOrder = 49,
		ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets,
	})
	lanceur = g
	local b = creer("TextButton", g, {
		Text = "★",
		TextSize = 22,
		FontFace = POLICE_G,
		TextColor3 = C.accent,
		BackgroundColor3 = C.fond,
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 8, 1, -200),
		Size = UDim2.fromOffset(46, 46),
	})
	coin(b, 23)
	contour(b, C.accent, 2)
	b.Activated:Connect(function()
		AdminPanel.basculer(not ouvert)
	end)
	-- audit F167 : au téléphone elle couvrait Rebirth et Arène ; partout, les premières cartes des fenêtres ; et les
	-- boutons de vol sur les plus petits écrans : là, il faut descendre du dragon pour la voir
	local hud: Instance? = nil
	local petit = false
	local function maj()
		g.Enabled = not (hud and hud:FindFirstChild("Fenetre"))
			and not (petit and player:GetAttribute("Monture") ~= nil)
			and player:GetAttribute("EnDuel") == nil
	end
	local function placer()
		petit = math.min(g.AbsoluteSize.X, g.AbsoluteSize.Y) <= 500
		if petit then
			b.AnchorPoint, b.Position = Vector2.new(1, 0), UDim2.new(1, -15, 0, 176) -- sous Réglages
		else
			b.AnchorPoint, b.Position = Vector2.new(0, 1), UDim2.new(0, 8, 1, -200)
		end
		maj()
	end
	placer()
	g:GetPropertyChangedSignal("AbsoluteSize"):Connect(placer)
	player:GetAttributeChangedSignal("Monture"):Connect(maj)
	player:GetAttributeChangedSignal("EnDuel"):Connect(maj)
	task.spawn(function()
		local h = player:WaitForChild("PlayerGui"):WaitForChild("HUD", 30)
		if h then
			hud = h
			h.ChildAdded:Connect(maj)
			h.ChildRemoved:Connect(maj)
			maj()
		end
	end)
end

function AdminPanel.basculer(etat: boolean)
	ouvert = etat
	if ouvert then
		construire()
	elseif gui then
		gui.Enabled = false
	end
end

-- ===== Réponses du serveur =====
local function surReponse(r: any)
	if typeof(r) ~= "table" then
		return
	end
	if r.kind == "hello" then
		role = r.role
		testPlace = r.testPlace == true
		if typeof(r.prefs) == "table" then
			prefs.favoris = r.prefs.favoris or {}
			prefs.raccourcis = r.prefs.raccourcis or {}
		end
		construireLanceur()
		if ouvert then
			construire()
		end
	elseif r.kind == "confirm" then
		demanderConfirmation(r)
	elseif r.kind == "result" then
		if r.cmd == "prefs.enregistrer" then
			return
		end
		local t = nomCommande(r.cmd) .. " : " .. (if r.ok then resume(r.data) else tostring(r.message))
		ajouterSortie(t, r.ok == true)
	end
end

-- ===== Clavier : F2 ouvre, Ctrl+K recherche, raccourcis personnalisés =====
local function nomTouche(io: InputObject): string
	local mods = {}
	if
		UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)
	then
		table.insert(mods, "Ctrl")
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) or UserInputService:IsKeyDown(Enum.KeyCode.RightShift) then
		table.insert(mods, "Maj")
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.LeftAlt) or UserInputService:IsKeyDown(Enum.KeyCode.RightAlt) then
		table.insert(mods, "Alt")
	end
	table.insert(mods, io.KeyCode.Name)
	return table.concat(mods, "+")
end

local MODIFICATEURS = {
	[Enum.KeyCode.LeftControl] = true,
	[Enum.KeyCode.RightControl] = true,
	[Enum.KeyCode.LeftShift] = true,
	[Enum.KeyCode.RightShift] = true,
	[Enum.KeyCode.LeftAlt] = true,
	[Enum.KeyCode.RightAlt] = true,
}

local function surTouche(io: InputObject, traite: boolean)
	if not role or io.UserInputType ~= Enum.UserInputType.Keyboard then
		return
	end
	if captureTouche and ouvert and not MODIFICATEURS[io.KeyCode] then
		local k = nomTouche(io)
		if io.KeyCode ~= Enum.KeyCode.Escape then
			for touche, c in prefs.raccourcis do
				if c == captureTouche or touche == k then
					prefs.raccourcis[touche] = nil -- un raccourci = une commande (conflit résolu)
				end
			end
			prefs.raccourcis[k] = captureTouche
			enregistrerPrefs()
		end
		captureTouche = nil
		dessinerCorps()
		return
	end
	if traite then
		return
	end
	if io.KeyCode == Enum.KeyCode.F2 then
		AdminPanel.basculer(not ouvert)
		return
	end
	local k = nomTouche(io)
	if k == "Ctrl+K" then
		AdminPanel.basculer(true)
		local g = gui
		local r = g and g:FindFirstChild("Recherche", true) :: TextBox?
		if r then
			r:CaptureFocus()
		end
		return
	end
	local cmd = prefs.raccourcis[k]
	if cmd and autorisee(cmd) then
		AdminPanel.basculer(true)
		categorie = AdminRules.Commands[cmd].category
		commande = cmd
		valeurs = {}
		dessinerFormulaire()
	end
end

function AdminPanel.start()
	Net.event("AdminReply").OnClientEvent:Connect(surReponse)
	UserInputService.InputBegan:Connect(surTouche)
	Workspace:GetAttributeChangedSignal("FormatEssai"):Connect(function()
		if ouvert then
			construire()
		end
	end)
	task.delay(2, function()
		Net.event("AdminHello"):FireServer()
	end)
end

return AdminPanel
