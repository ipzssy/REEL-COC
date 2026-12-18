--!strict
-- Panneaux physiques d'amélioration (PREPARATION/ECLOSIONS_PANNEAUX §2, intégrés le 2026-12-18, phase de finalisation).
-- Version finale sobre : un pupitre de pierre par amélioration EXISTANTE (aucune amélioration ni valeur nouvelle),
-- alignés devant l'ancien panneau (qui ouvre toujours « La forge »). Construits côté client, dans SA base seulement.
--  * « Améliorer » (maintien 0,35 s, touche E / bouton X) -> BuyUpgrade(id, 1) : même intention que le menu, le serveur
--    recalcule prix, maximum et argent (aucune nouvelle remote).
--  * « Détails » (touche F / bouton Y) -> ouvre la forge.
--  * Plaque : icône, nom, niveau actuel -> suivant, prix ; effet et son seulement quand le serveur confirme le niveau.
-- La Force n'a pas de pupitre : elle se gagne à la station d'entraînement (Upgrades.Strength.Entrainement).
local Workspace = game:GetService("Workspace")

local Shared = game.ReplicatedStorage.Shared
local Net = require(Shared.Net)
local Layout = require(Shared.Config.Layout)
local UI = script.Parent
local Kit = require(UI.Kit)
local Donnees = require(UI.Donnees)
local State = require(UI.Parent.Controllers.State)

local Pupitres = {}

-- id, icône, nom court, couleur (mêmes icônes que l'écran Améliorations)
local LISTE = {
	{ "OrbSellValue", "orb", "Valeur des orbes", "29b6f6" },
	{ "LizardHarvestSpeed", "speedLizard", "Vitesse des lézards", "12a474" },
	{ "LizardSlots", "lizard", "Lézards actifs", "7fd35a" },
	{ "ProductionSlots", "production", "Dragons producteurs", "ff8d6b" },
	{ "Speed", "speedPlayer", "Vitesse du joueur", "ffd75c" },
	{ "RollLuck", "chance", "Chance de Roll", "58cfc0" },
	{ "RollSlots", "roll", "Stations de Roll", "ffc27a" },
}
-- PROVISOIRE : groupés autour de la forge (coin de l'ancien panneau), tournés vers le centre de la base. Emplacements
-- trouvés en jeu le 2026-12-18 par recherche automatique de zones libres (pupitre + place du lecteur) dans la base de
-- référence ; dans les bases 2 à 4, seul le sol est touché (le pupitre 1 est écarté du vieux panneau violet).
local PLACES = {
	Vector3.new(-36, 0, -39),
	Vector3.new(-26, 0, -47),
	Vector3.new(-36, 0, -34),
	Vector3.new(-29, 0, -32),
	Vector3.new(-20, 0, -48),
	Vector3.new(-42, 0, -42),
	Vector3.new(-33, 0, -28),
}
local REGARD = Vector3.new(0, 0, -10) -- centre de la cour (collecteur)

type Pupitre = { id: string, modele: Model, plateau: BasePart, niveau: TextLabel, prix: TextLabel, n: number? }
local pupitres: { Pupitre } = {}
local dossier: Folder? = nil
local baseFaite: number? = nil

local function part(
	parent: Instance,
	nom: string,
	taille: Vector3,
	cf: CFrame,
	couleur: Color3,
	mat: Enum.Material
): Part
	local p = Instance.new("Part")
	p.Name = nom
	p.Anchored = true
	p.Size = taille
	p.CFrame = cf
	p.Color = couleur
	p.Material = mat
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

local function texte(parent: Instance, t: string, y: number, h: number, taille: number, couleur: Color3): TextLabel
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Position = UDim2.fromScale(0.04, y)
	l.Size = UDim2.fromScale(0.92, h)
	l.Font = Enum.Font.FredokaOne
	l.Text = t
	l.TextColor3 = couleur
	l.TextScaled = true
	l.TextStrokeTransparency = 0.4
	l.Parent = parent
	local c = Instance.new("UITextSizeConstraint")
	c.MaxTextSize = taille
	c.Parent = l
	return l
end

local function construire(baseIndex: number)
	if dossier then
		dossier:Destroy()
	end
	table.clear(pupitres)
	local f = Instance.new("Folder")
	f.Name = "PupitresAmeliorations"
	dossier = f
	local origine = Layout.Bases[baseIndex]
	local pierre, bord = Color3.fromRGB(150, 140, 128), Color3.fromRGB(96, 78, 60)
	for i, x in LISTE do
		local id = x[1]
		-- face avant du pupitre (-Z du modèle) tournée vers le centre de la cour
		local pied = origine * CFrame.lookAt(PLACES[i], REGARD)
		local m = Instance.new("Model")
		m.Name = "Pupitre_" .. id
		part(m, "Socle", Vector3.new(3.4, 0.6, 2.6), pied * CFrame.new(0, 0.3, 0), bord, Enum.Material.Slate)
		part(m, "Colonne", Vector3.new(1.4, 2.6, 1.2), pied * CFrame.new(0, 1.9, 0), pierre, Enum.Material.Cobblestone)
		local plateau = part(
			m,
			"Plateau",
			Vector3.new(3.6, 2.5, 0.3),
			pied * CFrame.new(0, 4.35, 0) * CFrame.Angles(math.rad(15), 0, 0), -- penché en arrière
			Color3.fromRGB(120, 92, 62),
			Enum.Material.Wood
		)
		local couleur = Color3.fromHex(x[4])
		local gemme =
			part(m, "Gemme", Vector3.new(0.7, 0.7, 0.7), pied * CFrame.new(0, 6, 0.35), couleur, Enum.Material.Neon)
		gemme.Shape = Enum.PartType.Ball
		gemme.CanCollide = false
		local sg = Instance.new("SurfaceGui")
		sg.Face = Enum.NormalId.Front
		sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		sg.PixelsPerStud = 60
		sg.LightInfluence = 0
		sg.MaxDistance = 40
		sg.Parent = plateau
		local fond = Instance.new("Frame")
		fond.Size = UDim2.fromScale(1, 1)
		fond.BackgroundColor3 = Color3.fromRGB(40, 30, 22)
		fond.BackgroundTransparency = 0.15
		fond.Parent = sg
		local icone = Instance.new("ImageLabel")
		icone.BackgroundTransparency = 1
		icone.Image = Kit.iconeV3(x[2]) or ""
		icone.Size = UDim2.fromScale(0.26, 0.4)
		icone.Position = UDim2.fromScale(0.37, 0.02)
		icone.ScaleType = Enum.ScaleType.Fit
		icone.Parent = fond
		texte(fond, x[3], 0.42, 0.18, 40, Color3.fromRGB(255, 236, 190))
		local niveau = texte(fond, "", 0.6, 0.18, 36, couleur)
		local prix = texte(fond, "", 0.79, 0.18, 36, Color3.fromRGB(255, 215, 92))
		-- invites : acheter (maintien) et détails
		local achat = Instance.new("ProximityPrompt")
		achat.Name = "Ameliorer"
		achat.ActionText = "Améliorer"
		achat.ObjectText = x[3]
		achat.HoldDuration = 0.35
		achat.KeyboardKeyCode = Enum.KeyCode.E
		achat.GamepadKeyCode = Enum.KeyCode.ButtonX
		achat.MaxActivationDistance = 9
		achat.RequiresLineOfSight = false
		achat.UIOffset = Vector2.new(0, 30)
		achat.Parent = plateau
		achat.Triggered:Connect(function()
			Net.event("BuyUpgrade"):FireServer(id, 1)
		end)
		local details = Instance.new("ProximityPrompt")
		details.Name = "Details"
		details.ActionText = "Détails"
		details.ObjectText = ""
		details.KeyboardKeyCode = Enum.KeyCode.F
		details.GamepadKeyCode = Enum.KeyCode.ButtonY
		details.MaxActivationDistance = 9
		details.RequiresLineOfSight = false
		details.UIOffset = Vector2.new(0, -40)
		details.Parent = plateau
		details.Triggered:Connect(function()
			local Hud = require(UI.Hud) :: any
			Hud.open("Ameliorations")
		end)
		local brille = Instance.new("ParticleEmitter")
		brille.Enabled = false
		brille.Color = ColorSequence.new(couleur)
		brille.LightEmission = 1
		brille.Size = NumberSequence.new(0.5, 0)
		brille.Lifetime = NumberRange.new(0.5, 0.9)
		brille.Speed = NumberRange.new(6, 10)
		brille.SpreadAngle = Vector2.new(180, 180)
		brille.Parent = gemme
		m.PrimaryPart = plateau
		m.Parent = f
		table.insert(
			pupitres,
			{ id = id, modele = m, plateau = plateau, niveau = niveau, prix = prix, n = nil } :: Pupitre
		)
	end
	f.Parent = Workspace
	baseFaite = baseIndex
end

local function rafraichir(s: { [string]: any })
	for _, p in pupitres do
		local n, max = Donnees.amelioration(s, p.id)
		if n >= max then
			p.niveau.Text = "Niv. " .. n .. " · MAX"
			p.prix.Text = "Maximum"
		else
			local _, cout = Donnees.achats(s, p.id, 1)
			p.niveau.Text = "Niv. " .. n .. " → " .. (n + 1)
			p.prix.Text = Donnees.fmt(cout) .. " pièces" .. (if cout > (s.money or 0) then " (manque)" else "")
		end
		if p.n ~= nil and n > p.n then -- confirmé par le serveur : effet d'achat
			local e = p.modele:FindFirstChild("Gemme")
			local em = e and e:FindFirstChildWhichIsA("ParticleEmitter")
			if em then
				em:Emit(25)
			end
			Kit.son("enclume")
		end
		p.n = n
	end
end

function Pupitres.start()
	State.Changed.Event:Connect(function(s)
		if not s or not s.baseIndex or not Layout.Bases[s.baseIndex] then
			return
		end
		if baseFaite ~= s.baseIndex then
			construire(s.baseIndex)
		end
		rafraichir(s)
	end)
	if State.Current then
		State.Changed:Fire(State.Current)
	end
end

return Pupitres
