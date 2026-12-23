--!strict
-- Cinématique de Renaissance (PREPARATION/REBIRTH_VORTEX §3, intégrée le 2026-12-18, phase de finalisation).
-- Purement locale : le serveur a déjà appliqué la Renaissance (RebirthService) ; on la détecte quand le nombre de
-- Renaissances de l'état public augmente. La passer ou la rater ne change rien au jeu.
--  * Version longue 9,5 s la première fois pour un stade, courte 3 s ensuite (mémoire de la session, PROVISOIRE).
--  * « Passer » dès 0,8 s (bouton, Échap, bouton B). Différée tant que le joueur vole ou porte un œuf.
--  * Les autres joueurs ne sont jamais touchés (leur vortex se met à jour comme avant).
-- Réutilise : VortexStages (couleurs et nom du stade), Kit (sons et boutons), CreatureAnim (rugissement des dragons).
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = game.ReplicatedStorage.Shared
local Layout = require(Shared.Config.Layout)
local VortexStages = require(Shared.Config.VortexStages)
local GameConfig = require(Shared.Config.GameConfig)
local State = require(script.Parent.State)
local CreatureAnim = require(script.Parent.CreatureAnim)
local Scene = require(script.Parent.Scene)
local Kit = require(script.Parent.Parent.UI.Kit)

local RenaissanceFx = {}

-- Durées : longue ≈ 9,5 s (P1-P7), courte ≈ 3 s (P3, P5, P7) ; PROVISOIRE, à juger en jeu
local PASSABLE = 0.8
local vus: { [number]: boolean } = {}
local enCours = false

local joueur = Players.LocalPlayer

local function occupe(): boolean
	return joueur:GetAttribute("Monture") ~= nil
		or joueur:GetAttribute("CarryingEgg") == true
		or joueur:GetAttribute("EnDuel") == true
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
	local vortex = origine:PointToWorldSpace(Layout.Local.Vortex)
	local sol = origine.Position
	local cam = Workspace.CurrentCamera
	local ancienType, ancienCF, ancienFov = cam.CameraType, cam.CFrame, cam.FieldOfView
	local gui = joueur:WaitForChild("PlayerGui")
	local fini = false
	local debut = os.clock()

	-- calque : bandes cinéma, éclat, bannière, bouton Passer
	local ecran = Instance.new("ScreenGui")
	ecran.Name = "Renaissance"
	ecran.IgnoreGuiInset = true
	ecran.ClipToDeviceSafeArea = false -- audit F164
	ecran.DisplayOrder = 50
	ecran.ResetOnSpawn = false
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
	eclat.Size = UDim2.fromScale(1, 1)
	eclat.Parent = ecran
	local titre = Kit.titre(ecran, "Rebirth " .. n .. " · " .. st.name, 2.2, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.42),
		Size = UDim2.fromScale(0.9, 0.12),
		TextTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Center,
	})
	titre.TextColor3 = st.core
	titre.TextStrokeColor3 = Color3.new(0, 0, 0)
	titre.TextStrokeTransparency = 0 -- lisible sur n'importe quel décor (vu en jeu le 2026-12-18)
	local mult = 1 + GameConfig.Rebirth.MultiplierPerRebirth * n
	local sous = Kit.texte(ecran, "Production ×" .. mult .. " · Pièces remises à 0", { t = 1.3 }, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.53),
		Size = UDim2.fromScale(0.8, 0.06),
		TextTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Center,
	})
	sous.TextColor3 = Color3.new(1, 1, 1)
	sous.TextStrokeTransparency = 0.2
	ecran.Parent = gui

	local tweenCam: Tween? = nil
	local function terminer()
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
		ecran:Destroy()
		enCours = false
	end
	local passer = Kit.bouton(ecran, "Passer", { c = "gris", t = 1 }, {
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -Kit.px(1), 1, -Kit.px(1)),
		Visible = false,
	}, terminer)
	local entree = UserInputService.InputBegan:Connect(function(i)
		if
			os.clock() - debut >= PASSABLE and (i.KeyCode == Enum.KeyCode.Escape or i.KeyCode == Enum.KeyCode.ButtonB)
		then
			terminer()
		end
	end)
	local duel = joueur:GetAttributeChangedSignal("EnDuel"):Connect(function()
		if joueur:GetAttribute("EnDuel") == true then
			terminer() -- audit F118 : l'arène reprend la caméra
		end
	end)
	task.delay(PASSABLE, function()
		if not fini then
			passer.o.Visible = true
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
	local haut = vortex + Vector3.new(0, 25, 0)
	local function orbite(angle: number, r: number, h: number): CFrame
		local p = sol + Vector3.new(math.cos(angle) * r, h, math.sin(angle) * r)
		return CFrame.lookAt(p, sol + Vector3.new(0, 18, 0))
	end

	if not courte then
		-- P1 le serment, P2 l'ancien vortex s'emballe
		local tete = joueur.Character and joueur.Character:FindFirstChild("Head") :: BasePart?
		local depart = if tete then CFrame.lookAt(tete.Position + Vector3.new(4, 3, 8), haut) else ancienCF
		Kit.son("ouverture")
		plan(depart, depart * CFrame.new(0, 2, 6), 0.8)
		plan(CFrame.lookAt(sol + Vector3.new(30, 6, 30), haut), CFrame.lookAt(sol + Vector3.new(22, 4, 22), haut), 1.4)
	end
	-- P3 effondrement : éclat blanc
	if not fini then
		Kit.son("enclume")
		tw(eclat, 0.15, { BackgroundTransparency = 0 })
		plan(
			CFrame.lookAt(vortex + Vector3.new(0, 40, 25), vortex),
			CFrame.lookAt(vortex + Vector3.new(0, 20, 12), vortex),
			if courte then 0.8 else 1
		)
		tw(eclat, 0.6, { BackgroundTransparency = 1 })
	end
	if not courte and not fini then -- P4 la rune du stade (gros plan coloré du stade)
		eclat.BackgroundColor3 = st.core
		tw(eclat, 0.3, { BackgroundTransparency = 0.75 })
		plan(
			CFrame.lookAt(sol + Vector3.new(0, 10, 14), sol + Vector3.new(0, 6, 0)),
			CFrame.lookAt(sol + Vector3.new(0, 8, 11), sol + Vector3.new(0, 6, 0)),
			1
		)
		tw(eclat, 0.4, { BackgroundTransparency = 1 })
	end
	-- P5 renaissance : orbite large autour de la base
	if not fini then
		Kit.son("ouverture")
		local t5 = if courte then 1.4 else 2.2
		local a0 = 0
		local t0 = os.clock()
		while not fini and os.clock() - t0 < t5 do
			local k = (os.clock() - t0) / t5
			cam.CFrame = orbite(a0 + k * 1.6, 95, 45 - k * 10)
			task.wait()
		end
	end
	if not courte and not fini then -- P6 le salut des dragons de la base
		local dossier = Workspace:FindFirstChild("VisuelsLocaux")
		if dossier then
			for _, m in dossier:GetChildren() do
				if m:IsA("Model") and (m:GetPivot().Position - sol).Magnitude < 110 then
					pcall(CreatureAnim.oneShot, m, "Rugissement")
				end
			end
		end
		plan(orbite(2.2, 60, 18), orbite(2.8, 55, 14), 1.4)
	end
	-- P7 le titre
	if not fini then
		Kit.son("equipe")
		tw(titre, 0.4, { TextTransparency = 0 })
		tw(sous, 0.4, { TextTransparency = 0 })
		local tete = joueur.Character and joueur.Character:FindFirstChild("Head") :: BasePart?
		-- vu à l'image (2026-12-18) : la caméra finissait dans un arbre ; on prend le 1er angle dégagé autour du joueur
		local fin = ancienCF
		if tete then
			local rp = RaycastParams.new()
			rp.FilterType = Enum.RaycastFilterType.Exclude
			rp.FilterDescendantsInstances = { joueur.Character :: Instance }
			for _, d in
				{
					Vector3.new(0, 6, 14),
					Vector3.new(14, 6, 0),
					Vector3.new(0, 6, -14),
					Vector3.new(-14, 6, 0),
					Vector3.new(0, 12, 6),
				}
			do
				if not Workspace:Raycast(tete.Position, d * 1.15, rp) then
					fin = CFrame.lookAt(tete.Position + d, tete.Position)
					break
				end
			end
		end
		plan(orbite(2.8, 55, 14), fin, if courte then 0.8 else 1.7)
	end
	entree:Disconnect()
	duel:Disconnect()
	terminer()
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
				while occupe() and os.clock() < limite do -- différée : vol, monture ou œuf porté
					task.wait(0.5)
				end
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
