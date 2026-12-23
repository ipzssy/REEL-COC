--!strict
-- Première expérience (V253, 2026-12-18, PROVISOIRE : GameConfig.PremiereExperience.Bienvenue). Client seulement.
--  * Accueil du dragon de départ, UNE fois par profil (drapeau serveur assistance.done.bienvenue) : la caméra cadre le
--    dragon (déjà posé dans l'habitat 1), il salue puis manifeste sa joie, et la caméra revient derrière le joueur,
--    tournée vers lui. ≤ 6 s, sautable (bouton « Passer », ou dès que le joueur bouge), jamais bloquant.
--    Réglage « Passer les cinématiques » : pas de mouvement de caméra, seulement le salut.
--  * Aura dorée discrète autour du dragon de départ pendant ses premières secondes (vue par ce joueur seul).
--  * Relais de la 1re caresse (invite locale « Caresser » de Visuals) : le serveur fait partir le 1er lot et valide
--    le conseil « Dis bonjour ! ». Aucune valeur n'est envoyée : seulement l'intention.
--  * Retour à la base (apparition, bouton Accueil, nuit) : la caméra se replace derrière le joueur, vers son dragon.
-- Aucun modèle, aucune animation ni aucun son n'est créé ici : gestes existants (CreatureAnim, sons de CreatureSons).

local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = game.ReplicatedStorage.Shared
local GameConfig = require(Shared.Config.GameConfig)
local Layout = require(Shared.Config.Layout)
local Catalog = require(Shared.Catalog)
local Net = require(Shared.Net)
local State = require(script.Parent.State)
local CreatureAnim = require(script.Parent.CreatureAnim)

local Bienvenue = {}
local CFG = GameConfig.PremiereExperience.Bienvenue
local lp = Players.LocalPlayer
local OR = Color3.fromRGB(255, 196, 90)

local function envoyer(action: string)
	Net.event("Bienvenue"):FireServer(action)
end

-- V324 : pendant l'introduction guidée (IntroFx), l'éclosion a déjà présenté le dragon : pas de deuxième scène.
local function introEnCours(s: { [string]: any }): boolean
	return type(s.intro) == "table" and s.intro.etape ~= "libre"
end

-- Même calcul que BaseService.homeCFrame (serveur) : point d'apparition tourné vers l'habitat 1.
local function maison(baseIndex: number): CFrame
	local de = Layout.Local.Spawn
	local vers = Layout.slotLocal(1)
	local cible = Vector3.new(vers.X, de.Y, vers.Z)
	return Layout.Bases[baseIndex] * CFrame.lookAt(de, cible)
end

-- Premier dragon posé du joueur (le plus petit numéro d'habitat) : position du lit en monde.
local function premierHabitat(s: { [string]: any }): (Vector3?, string?)
	local mieux, espece = nil :: number?, nil :: string?
	for _, d in s.dragons or {} do
		if d.slot and (not mieux or d.slot < mieux) then
			mieux, espece = d.slot, d.species
		end
	end
	if not mieux or not s.baseIndex then
		return nil, nil
	end
	return Layout.toWorld(s.baseIndex, Layout.slotLocal(mieux)), espece
end

-- Modèle local du dragon (Visuals : dossier VisuelsLocaux, invite « Caresser » sur les dragons du joueur seulement).
local function modeleDragon(pres: Vector3): Model?
	local dossier = Workspace:FindFirstChild("VisuelsLocaux")
	if not dossier then
		return nil
	end
	-- le plus proche du lit : de préférence avec l'invite « Caresser », sinon tout modèle de dragon (AnimSet Dragon_*)
	local mieux, dMin, invite = nil :: Model?, 16, false
	for _, m in dossier:GetChildren() do
		local racine = m:IsA("Model") and m.PrimaryPart
		local jeu = m:GetAttribute("AnimSet")
		if racine and type(jeu) == "string" and string.sub(jeu, 1, 7) == "Dragon_" then
			local p = racine:FindFirstChildOfClass("ProximityPrompt")
			local avecInvite = p ~= nil and p.ActionText == "Caresser"
			local d = (racine.Position - pres).Magnitude
			if d < 16 and ((avecInvite and not invite) or (avecInvite == invite and d < dMin)) then
				mieux, dMin, invite = m :: Model, d, avecInvite
			end
		end
	end
	return mieux
end

local function geste(model: Model, noms: { string })
	local dispo = CreatureAnim.dispo(model)
	for _, n in noms do
		if dispo[n] then
			CreatureAnim.oneShot(model, n)
			return
		end
	end
end

-- Aura discrète (lumière chaude + quelques étincelles), retirée en fondu.
local function aura(model: Model, effets: string?)
	local racine = model.PrimaryPart
	if not racine then
		return
	end
	local lumiere = Instance.new("PointLight")
	lumiere.Name = "AuraDepart"
	lumiere.Color = OR
	lumiere.Brightness = 1.4
	lumiere.Range = 11
	lumiere.Shadows = false
	lumiere.Parent = racine
	local etincelles: ParticleEmitter? = nil
	if effets ~= "aucun" then
		local p = Instance.new("ParticleEmitter")
		p.Name = "AuraDepart"
		p.Color = ColorSequence.new(OR, Color3.fromRGB(255, 120, 50))
		p.LightEmission = 0.7
		p.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0) })
		p.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1) })
		p.Lifetime = NumberRange.new(1, 1.8)
		p.Speed = NumberRange.new(0.6, 1.6)
		p.SpreadAngle = Vector2.new(180, 180)
		p.Rate = if effets == "legers" then 3 else 7
		p.Parent = racine
		etincelles = p
	end
	task.delay(CFG.AuraSecondes, function()
		if etincelles then
			etincelles.Enabled = false
		end
		local t = TweenService:Create(lumiere, TweenInfo.new(2), { Brightness = 0 })
		t:Play()
		t.Completed:Wait()
		lumiere:Destroy()
		if etincelles then
			task.wait(2)
			etincelles:Destroy()
		end
	end)
end

-- Bandeau : « <nom> t'a choisi ! » + bouton Passer (grand, au doigt comme à la souris).
local function bandeau(nom: string, passer: () -> ()): ScreenGui
	local g = Instance.new("ScreenGui")
	g.Name = "Bienvenue"
	g.IgnoreGuiInset = true
	g.ResetOnSpawn = false
	g.DisplayOrder = 30
	local cadre = Instance.new("Frame")
	cadre.AnchorPoint = Vector2.new(0.5, 0)
	cadre.Position = UDim2.new(0.5, 0, 0.1, 0)
	cadre.Size = UDim2.new(0.5, 0, 0, 96)
	cadre.BackgroundColor3 = Color3.fromHex("f6e7c6")
	cadre.Parent = g
	local lim = Instance.new("UISizeConstraint")
	lim.MinSize = Vector2.new(300, 0)
	lim.MaxSize = Vector2.new(620, 200)
	lim.Parent = cadre
	local coin = Instance.new("UICorner")
	coin.CornerRadius = UDim.new(0, 18)
	coin.Parent = cadre
	local trait = Instance.new("UIStroke")
	trait.Color = Color3.fromHex("6b3f1d")
	trait.Thickness = 3
	trait.Parent = cadre
	local titre = Instance.new("TextLabel")
	titre.BackgroundTransparency = 1
	titre.Position = UDim2.new(0, 16, 0, 8)
	titre.Size = UDim2.new(1, -32, 0, 48)
	titre.Font = Enum.Font.FredokaOne
	titre.TextScaled = true
	titre.TextColor3 = Color3.fromHex("4a2a12")
	titre.Text = nom .. " t'a choisi !"
	titre.Parent = cadre
	local sous = Instance.new("TextLabel")
	sous.BackgroundTransparency = 1
	sous.Position = UDim2.new(0, 16, 0, 56)
	sous.Size = UDim2.new(1, -150, 0, 30)
	sous.Font = Enum.Font.BuilderSansBold
	sous.TextScaled = true
	sous.TextXAlignment = Enum.TextXAlignment.Left
	sous.TextColor3 = Color3.fromHex("6b4a2a")
	sous.Text = "Ton premier dragon. Va lui dire bonjour !"
	sous.Parent = cadre
	local b = Instance.new("TextButton")
	b.Name = "Passer"
	b.AnchorPoint = Vector2.new(1, 1)
	b.Position = UDim2.new(1, -10, 1, -8)
	b.Size = UDim2.fromOffset(120, 40)
	b.BackgroundColor3 = Color3.fromHex("ffffff")
	b.Font = Enum.Font.BuilderSansExtraBold
	b.TextSize = 20
	b.TextColor3 = Color3.fromHex("4a2a12")
	b.Text = "Passer"
	local cb = Instance.new("UICorner")
	cb.CornerRadius = UDim.new(0, 12)
	cb.Parent = b
	b.Parent = cadre
	b.Activated:Connect(passer)
	g.Parent = lp:WaitForChild("PlayerGui")
	return g
end

-- Caméra derrière le personnage, tournée vers `vers` (le Custom de Roblox repart de cette orientation).
local function derriere(racine: BasePart, vers: Vector3): CFrame
	local d = Vector3.new(vers.X - racine.Position.X, 0, vers.Z - racine.Position.Z)
	local dir = if d.Magnitude > 0.1 then d.Unit else racine.CFrame.LookVector
	local oeil = racine.Position - dir * 12 + Vector3.new(0, 5, 0)
	return CFrame.lookAt(oeil, vers + Vector3.new(0, 1, 0))
end

-- Oriente la caméra de jeu. Audit F185 : au doigt, celle de Roblox recalcule son cap d'après ses déplacements et
-- ignorait l'orientation posée ici (après « Sauvage », la vue restait de travers) ; une image en mode Scriptable la fait
-- repartir de la nôtre.
local function orienter(cam: Camera, cf: CFrame)
	cam.CameraType = Enum.CameraType.Scriptable
	cam.CFrame = cf
	RunService.RenderStepped:Wait()
	cam.CameraType = Enum.CameraType.Custom
end

local enCours = false -- scène d'accueil en cours (la caméra lui appartient)
local traite = false -- accueil déjà décidé pour cette session (joué, ou profil déjà accueilli)
local function jouer(s: { [string]: any })
	enCours = true
	local fini = false
	local function terminer()
		if fini then
			return
		end
		fini = true
		enCours = false
		envoyer("vue")
	end
	-- attend le personnage, puis le modèle du dragon (dessiné par Visuals quand le serveur publie l'habitat)
	local char = lp.Character or lp.CharacterAdded:Wait()
	local racine = char:WaitForChild("HumanoidRootPart", 10) :: BasePart?
	local hum = char:FindFirstChildOfClass("Humanoid")
	local lit, espece = premierHabitat(s)
	local model: Model? = nil
	local limite = os.clock() + 10
	while lit and not model and os.clock() < limite do
		model = modeleDragon(lit)
		if not model then
			task.wait(0.25)
		end
	end
	if not racine or not hum or not model or not model.PrimaryPart then
		terminer()
		return
	end
	local dragon = model :: Model
	local corps = dragon.PrimaryPart :: BasePart
	local reglages = s.settings or {}
	aura(dragon, reglages.effects)
	task.wait(0.4) -- le serveur vient de replacer le personnage dans la cour
	local fiche: any = Catalog.Dragons[espece or ""]
	local nom: string = if fiche and fiche.name then fiche.name else "Ton dragon"
	if reglages.skipCutscenes or reglages.reduceMotion then
		geste(dragon, { "Accueil", "Salut", "Content" }) -- Accueil : piste du dragon de départ v2
		terminer()
		return
	end
	local cam = Workspace.CurrentCamera
	local typeAvant = cam.CameraType
	local tween: Tween? = nil
	local function camVers(cf: CFrame, duree: number)
		if tween then
			tween:Cancel()
		end
		local t = TweenService:Create(
			cam,
			TweenInfo.new(duree, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
			{ CFrame = cf }
		)
		tween = t
		t:Play()
	end
	local gui: ScreenGui? = nil
	local function retour(rapide: boolean)
		if fini then
			return
		end
		local cf = derriere(racine, corps.Position)
		camVers(cf, if rapide then 0.35 else 1.3)
		task.delay(if rapide then 0.4 else 1.35, function()
			cam.CameraType = if typeAvant == Enum.CameraType.Scriptable then Enum.CameraType.Custom else typeAvant
			cam.CFrame = cf
		end)
		if gui then
			gui:Destroy()
			gui = nil
		end
		terminer()
	end
	gui = bandeau(nom, function()
		retour(true)
	end)
	cam.CameraType = Enum.CameraType.Scriptable
	-- plan de trois quarts : la caméra entre le joueur et le dragon, un peu de côté et en hauteur
	local versJoueur = Vector3.new(racine.Position.X - corps.Position.X, 0, racine.Position.Z - corps.Position.Z)
	local dir = if versJoueur.Magnitude > 0.1 then versJoueur.Unit else Vector3.new(0, 0, -1)
	local cote = dir:Cross(Vector3.yAxis)
	local oeil = corps.Position + dir * CFG.RecuCamera + cote * 3 + Vector3.new(0, 4, 0)
	camVers(CFrame.lookAt(oeil, corps.Position + Vector3.new(0, 1.5, 0)), 1.4)
	-- étapes (horloge locale) ; le joueur qui bouge reprend la main aussitôt
	local t0 = os.clock()
	local salue, joie = false, false
	while not fini and os.clock() - t0 < CFG.Duree do
		local t = os.clock() - t0
		if not salue and t >= 0.6 then
			salue = true
			geste(dragon, { "Accueil", "Salut", "Content" })
		elseif not joie and t >= 2.8 then
			joie = true
			geste(dragon, { "Rugissement", "Content", "Secoue" })
		end
		if t >= CFG.Duree - 1.4 then
			retour(false)
			break
		end
		if t > 0.5 and hum.MoveDirection.Magnitude > 0.1 then
			retour(true)
			break
		end
		task.wait()
	end
	retour(false)
end

-- La 1re caresse : relayée une fois (conseil pas encore validé).
local caresseEnvoyee = false
local function surInvite(prompt: ProximityPrompt)
	if caresseEnvoyee or prompt.ActionText ~= "Caresser" then
		return
	end
	local s = State.Current
	local a = s and s.assist
	if a and a.done and a.done.caresser_dragon then
		return
	end
	caresseEnvoyee = true
	envoyer("caresse")
end

-- Retour à la base : après un saut de position qui finit au point d'apparition, caméra derrière le joueur.
local function surveillerRetours()
	local avant: Vector3? = nil
	while true do
		task.wait(0.2)
		local s = State.Current
		local char = lp.Character
		local racine = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
		if not s or not s.baseIndex or not racine then
			avant = nil
			continue
		end
		local p = racine.Position
		local home = maison(s.baseIndex)
		if avant and (p - avant).Magnitude > 30 and (p - home.Position).Magnitude < 6 and not enCours then
			local cam = Workspace.CurrentCamera
			if cam.CameraType == Enum.CameraType.Custom then
				local lit = premierHabitat(s)
				if type(s.intro) == "table" and s.intro.etape == "oeuf" then
					lit = p + Layout.Bases[s.baseIndex].LookVector * 20 -- audit F1 : vers la sortie, là où est l'œuf
				end
				orienter(cam, derriere(racine, lit or (home.Position + home.LookVector * 20)))
			end
		elseif avant and (p - avant).Magnitude > 30 and (p - Layout.WildSpawn.Position).Magnitude < 8 then
			-- audit F69 : bouton « Sauvage », la caméra regarde l'arche (avant : le village, dos à la zone sauvage)
			local cam = Workspace.CurrentCamera
			if cam.CameraType == Enum.CameraType.Custom then
				orienter(cam, derriere(racine, p + Layout.WildSpawn.LookVector * 20))
			end
		end
		avant = p
	end
end

function Bienvenue.start()
	ProximityPromptService.PromptTriggered:Connect(surInvite)
	task.spawn(surveillerRetours)
	local function verifier(s: { [string]: any })
		if traite or not s.assist or not s.assist.done then
			return
		end
		if s.assist.done.bienvenue == true then
			traite = true -- profil déjà accueilli : plus rien à faire dans cette session
			return
		end
		if introEnCours(s) then
			traite = true
			envoyer("vue")
			return
		end
		if premierHabitat(s) then
			traite = true
			task.spawn(jouer, s)
		end
	end
	State.Changed.Event:Connect(verifier)
	if State.Current then
		verifier(State.Current)
	end
end

return Bienvenue
