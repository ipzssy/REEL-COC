--!strict
-- Cinématique de Renaissance (PREPARATION/REBIRTH_VORTEX §3, intégrée le 2026-12-18, phase de finalisation).
-- Purement locale : le serveur a déjà appliqué la Renaissance (RebirthService) ; on la détecte quand le nombre de
-- Renaissances de l'état public augmente. La passer ou la rater ne change rien au jeu.
--  * Version longue 9,3 s la première fois pour un stade, courte 3 s ensuite (mémoire de la session, PROVISOIRE).
--  * « Passer » dès 0,8 s (bouton, Échap, bouton B). Différée tant que le joueur vole ou porte un œuf.
--  * Les autres joueurs ne sont jamais touchés (leur vortex se met à jour comme avant).
-- Réutilise : VortexStages (couleurs et nom du stade), Kit (sons et boutons), CreatureAnim (rugissement des dragons).
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = game.ReplicatedStorage.Shared
local Layout = require(Shared.Config.Layout)
local VortexStages = require(Shared.Config.VortexStages)
local GameConfig = require(Shared.Config.GameConfig)
local State = require(script.Parent.State)
local CreatureAnim = require(script.Parent.CreatureAnim)
local Scene = require(script.Parent.Scene)
local Hud = require(script.Parent.Parent.UI.Hud)
local Kit = require(script.Parent.Parent.UI.Kit)
local Resultat = require(script.Parent.Parent.UI.Resultat)

local RenaissanceFx = {}

-- Durées : longue ≈ 9,3 s (P1-P7), courte ≈ 3 s (P3, P5, P7) ; PROVISOIRE, à juger en jeu
local PASSABLE = 0.8
local vus: { [number]: boolean } = {}
local enCours = false

local joueur = Players.LocalPlayer

local function occupe(): boolean
	return joueur:GetAttribute("Monture") ~= nil or joueur:GetAttribute("CarryingEgg") == true
end

local function tw(o: Instance, t: number, props: { [string]: any }, style: Enum.EasingStyle?)
	local x =
		TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), props)
	x:Play()
	return x
end

local function jouer(n: number, baseIndex: number)
	enCours = true
	local courte = vus[n] == true
	vus[n] = true
	local st = VortexStages.forRebirths(n)
	local origine = Layout.Bases[baseIndex]
	local sol = origine.Position
	local cam = Workspace.CurrentCamera
	local ancienType, ancienCF, ancienFov = cam.CameraType, cam.CFrame, cam.FieldOfView
	local gui = joueur:WaitForChild("PlayerGui")
	local fini = false

	-- calque : bandes cinéma, éclat, bannière, bouton Passer
	local ecran = Instance.new("ScreenGui")
	ecran.Name = "Renaissance"
	ecran.IgnoreGuiInset = true
	ecran.ClipToDeviceSafeArea = false -- audit F164
	ecran.DisplayOrder = 50
	ecran.ResetOnSpawn = false
	ecran.ZIndexBehavior = Enum.ZIndexBehavior.Sibling -- audit F305 : le relief des boutons passait sous les rayons
	local function bande(y: number): Frame
		local f = Instance.new("Frame")
		f.BackgroundColor3 = Color3.new(0, 0, 0)
		f.BorderSizePixel = 0
		f.AnchorPoint = Vector2.new(0, y)
		f.Position = UDim2.new(0, -200, y, 400 * y - 200) -- prolongée hors de l'écran, au-delà de la zone sûre
		f.Size = UDim2.new(1, 400, 0, 200)
		f.Parent = ecran
		tw(f, 0.5, { Size = UDim2.new(1, 400, if Kit.format == "Phone" then 0.07 else 0.11, 200) })
		return f
	end
	bande(0)
	bande(1)
	local eclat = Instance.new("Frame")
	eclat.BackgroundColor3 = Color3.new(1, 1, 1)
	eclat.BackgroundTransparency = 1
	eclat.BorderSizePixel = 0
	-- lot 25 : au-delà de la zone sûre, comme les bandes ; le noir du retour doit couvrir tout l'écran d'un téléphone
	eclat.Position, eclat.Size = UDim2.fromOffset(-200, -200), UDim2.new(1, 400, 1, 400)
	eclat.Parent = ecran
	ecran.Parent = gui

	local tweenCam: Tween? = nil
	-- doux (fin normale, déjà au noir) : la vue du joueur revient en fondu
	local function terminer(doux: boolean?)
		if fini then
			return
		end
		fini = true
		if tweenCam then
			tweenCam:Cancel() -- audit F128 : le plan en cours tirait encore la caméra rendue au joueur
		end
		-- jamais rendre une caméra figée (vu en jeu le 2026-12-18 : cinématique lancée pendant la bienvenue)
		cam.CameraType = if ancienType == Enum.CameraType.Scriptable then Enum.CameraType.Custom else ancienType
		cam.CFrame = ancienCF
		cam.FieldOfView = ancienFov
		Scene.rendre()
		enCours = false
		if not doux then
			ecran:Destroy()
			return
		end
		ecran.Name = "RenaissanceFondu" -- la scène est finie : la suivante n'attend pas le fondu
		for _, x in ecran:GetChildren() do
			if x ~= eclat then
				x:Destroy()
			end
		end
		tw(eclat, 0.25, { BackgroundTransparency = 1 })
		task.delay(0.3, function()
			ecran:Destroy()
		end)
	end
	local duel = joueur:GetAttributeChangedSignal("EnDuel"):Connect(function()
		if joueur:GetAttribute("EnDuel") == true then
			terminer() -- audit F118 : l'arène reprend la caméra
		end
	end)
	task.delay(PASSABLE, function()
		if not fini then
			Resultat.passer(ecran, function()
				terminer()
			end)
		end
	end)

	Scene.cacher("Renaissance")
	cam.CameraType = Enum.CameraType.Scriptable
	local function plan(de: CFrame, a: CFrame, t: number)
		if fini then
			return
		end
		cam.CFrame = de
		tweenCam = tw(cam, t, { CFrame = a })
		task.wait(t)
	end
	-- Lot 24 (F437) : tous les plans partent de la base elle-même. `devant` = vers l'allée, `cote` = vers le milieu du
	-- village : le même film dans les quatre bases. Avant, en axes du monde, seule la base 1 avait les plans prévus.
	local devant, cote = origine.LookVector, origine.RightVector
	if (Layout.PlazaCenter - sol):Dot(cote) < 0 then
		cote = -cote
	end
	local function ici(x: number, y: number, z: number): Vector3
		return origine:PointToWorldSpace(Vector3.new(x, y, z))
	end
	local function orbite(angle: number, r: number, h: number, vise: number?): CFrame
		local p = sol + devant * (math.cos(angle) * r) + cote * (math.sin(angle) * r) + Vector3.new(0, h, 0)
		return CFrame.lookAt(p, sol + Vector3.new(0, vise or 18, 0))
	end
	-- Le titre reste au tiers haut, sans jamais couvrir le joueur. Avant : 2 % de la hauteur, bleu sur le ciel, posé sur le
	-- visage du personnage, et visible une seconde.
	local function annoncer()
		if fini then
			return
		end
		Kit.son("equipe")
		Hud.avec(function()
			local h = if Kit.tel() then 4.4 else 6
			local zone = Kit.zone(ecran, {
				Name = "Titre",
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.fromScale(0.5, 0.14),
				Size = Kit.dim(0.92, 0, 0, h * 1.6),
				ZIndex = 4,
			})
			local titre = Kit.titre(zone, "Rebirth " .. n .. " · " .. st.name, h * 0.82, {
				Size = Kit.dim(1, 0, 0, h),
				TextColor3 = st.core:Lerp(Color3.new(1, 1, 1), 0.45),
			}, { contour = 0.34, ajuste = true, x = Enum.TextXAlignment.Center })
			local e = Kit.creer("UIScale", titre, { Scale = if Kit.reduit then 1 else 0.4 })
			Kit.anime(e, 0.5, { Scale = 1 }, Enum.EasingStyle.Back)
			local mult = 1 + GameConfig.Rebirth.MultiplierPerRebirth * n
			Kit.texte(
				zone,
				"Production ×" .. mult .. " · Pièces remises à 0",
				{ t = h * 0.34, police = "gras", contour = 0.18, ajuste = true, x = Enum.TextXAlignment.Center },
				{ Position = Kit.dim(0, 0, 0, h), Size = Kit.dim(1, 0, 0, h * 0.5) }
			)
		end)
	end

	local tornade = ici(0, 36, 52)
	local approche = CFrame.lookAt(ici(-5, 14, -14), tornade) -- devant les cornes du crâne, vérifié sur sa forme réelle
	if not courte then
		-- P1-P2 : la cour vue de la porte, puis la tornade qui se dresse derrière le rempart. Avant : 2,2 s de ciel vide, les
		-- pancartes des lézards en gros plan.
		Kit.son("ouverture")
		plan(CFrame.lookAt(ici(-11, 7.5, -13), ici(2, 8, 20)), approche, 2.2)
	end
	-- P3 effondrement : la caméra fonce sur la tornade. L'éclat ne dure que le temps du changement de plan (1 s d'écran blanc
	-- avant).
	if not fini then
		Kit.son("enclume")
		task.delay(0.5, function()
			if not fini then
				tw(eclat, 0.25, { BackgroundTransparency = 0.1 })
			end
		end)
		plan(approche, CFrame.lookAt(ici(-3, 24, 3), tornade), 0.8)
		tw(eclat, 0.6, { BackgroundTransparency = 1 })
	end
	if not courte and not fini then -- P4 la rune du stade (gros plan coloré du stade)
		eclat.BackgroundColor3 = st.core
		tw(eclat, 0.3, { BackgroundTransparency = 0.75 })
		plan(CFrame.lookAt(ici(14, 10, 0), ici(0, 6, 0)), CFrame.lookAt(ici(11, 8, 0), ici(0, 6, 0)), 1)
		tw(eclat, 0.4, { BackgroundTransparency = 1 })
	end
	-- P5 renaissance : orbite large autour de la base
	if not fini then
		Kit.son("ouverture")
		if courte then
			annoncer()
		end
		local t5 = if courte then 1.4 else 2.2
		local t0 = os.clock()
		while not fini and os.clock() - t0 < t5 do
			local k = (os.clock() - t0) / t5
			cam.CFrame = orbite(k * 1.6, 95, 45 - k * 10)
			task.wait()
		end
	end
	local large = orbite(2.8, 50, 22, 8) -- par-dessus le rempart et les cerisiers du fond
	if not courte and not fini then -- P6 le salut des dragons de la base, et le titre
		annoncer()
		local dossier = Workspace:FindFirstChild("VisuelsLocaux")
		if dossier then
			for _, m in dossier:GetChildren() do
				if m:IsA("Model") and (m:GetPivot().Position - sol).Magnitude < 110 then
					pcall(CreatureAnim.oneShot, m, "Rugissement")
				end
			end
		end
		plan(orbite(2.2, 56, 27, 8), large, 1.4)
	end
	-- P7 retour au joueur
	if not fini then
		local tete = joueur.Character and joueur.Character:FindFirstChild("Head") :: BasePart?
		-- vu à l'image (2026-12-18) : la caméra finissait dans un arbre ; on prend le 1er angle dégagé autour du joueur
		-- Lot 25 : dans le repère de la base, d'abord côté cour, et jamais dans le crâne de la porte. En axes du monde, elle
		-- finissait à côté de lui, une corne devant la moitié de l'image.
		local fin = ancienCF
		if tete then
			local rp = RaycastParams.new()
			rp.FilterType = Enum.RaycastFilterType.Exclude
			rp.FilterDescendantsInstances = { joueur.Character :: Instance }
			if (tete.Position - sol).Magnitude < 60 then
				fin = CFrame.lookAt(ici(0, 12, -8), tete.Position) -- aucun angle dégagé : d'au-dessus du bassin
			end
			local chez = origine:PointToObjectSpace(tete.Position)
			for _, d in
				{
					Vector3.new(0, 6, 14),
					Vector3.new(8, 6, 13),
					Vector3.new(-8, 6, 13),
					Vector3.new(14, 6, 0),
					Vector3.new(-14, 6, 0),
					Vector3.new(0, 6, -14),
					Vector3.new(0, 12, 6),
				}
			do
				local p = chez + d
				local crane = math.abs(p.X) < 24 and p.Z > -56 and p.Z < -14
				if not crane and not Workspace:Raycast(tete.Position, origine:VectorToWorldSpace(d) * 1.15, rp) then
					fin = CFrame.lookAt(ici(p.X, p.Y, p.Z), tete.Position + Vector3.new(0, 1.5, 0))
					break
				end
			end
		end
		local t7 = if courte then 0.8 else 1.7
		task.delay(t7 - 0.2, function()
			if not fini then -- lot 25 : la vue du joueur est ailleurs, souvent dehors : un noir bref au lieu d'un saut
				eclat.BackgroundColor3, eclat.ZIndex = Color3.new(0, 0, 0), 9
				tw(eclat, 0.2, { BackgroundTransparency = 0 })
			end
		end)
		plan(large, fin, t7)
	end
	duel:Disconnect()
	terminer(true)
end

function RenaissanceFx.start()
	local dernier: number? = nil
	State.Changed.Event:Connect(function(s)
		local n = s and s.rebirths
		if type(n) ~= "number" then
			return
		end
		if dernier ~= nil and n > dernier and s.baseIndex and Layout.Bases[s.baseIndex] and not enCours then
			local base = s.baseIndex
			task.spawn(function()
				local limite = os.clock() + 120
				repeat
					while occupe() and os.clock() < limite do -- différée : vol, monture ou œuf porté
						task.wait(0.5)
					end
					Scene.attendre() -- Lot 23 : puis son tour, après l'éclosion, la fusion ou le duel en cours
				until not occupe() or os.clock() >= limite
				if occupe() then
					return -- audit F132 : toujours en vol au bout de deux minutes : jamais de caméra prise en plein vol
				end
				local ok, err = pcall(function()
					jouer(n, base)
				end)
				if not ok then -- jamais d'écran vide ni de caméra figée
					warn("[Rebirth] cinématique interrompue :", err)
					local ecran = joueur.PlayerGui:FindFirstChild("Renaissance")
					if ecran then
						ecran:Destroy()
					end
					Workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
					Scene.rendre()
					enCours = false
				end
			end)
		end
		dernier = n
	end)
end

-- outil de test (Studio) : rejouer la cinématique d'un stade sans faire de Renaissance
function RenaissanceFx.essai(n: number, longue: boolean?, baseIndex: number?)
	local s = State.Current
	local base = baseIndex or (s and s.baseIndex)
	if base and Layout.Bases[base] and not enCours then
		if longue then
			vus[n] = nil
		end
		task.spawn(jouer, n, base)
	end
end

return RenaissanceFx
