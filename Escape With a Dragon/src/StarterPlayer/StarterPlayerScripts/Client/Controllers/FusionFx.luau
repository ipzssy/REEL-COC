--!strict
-- Phase 7 (CQ) : station physique et cinématique de fusion (visuel uniquement ; la fusion est déjà actée par le serveur).
-- La scène se joue DANS le monde, sur la station de la base : les deux dragons se posent sur les autels, rugissent, leur
-- énergie remonte vers le cœur, ils s'y fondent, éclair, puis le dragon obtenu apparaît avec sa mutation.
-- Le propriétaire a la caméra, le titre et « Passer » ; les voisins proches voient la même scène sans caméra.
local CollectionService = game:GetService("CollectionService")
local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Catalog = require(Shared.Catalog)
local GameConfig = require(Shared.Config.GameConfig)
local Layout = require(Shared.Config.Layout)
local Fusion = require(Shared.Logic.Fusion)
local Net = require(Shared.Net)
local ModelFactory = require(Shared.Util.ModelFactory)
local CreatureAnim = require(script.Parent.CreatureAnim)
local GraphicsProfile = require(script.Parent.GraphicsProfile)
local Scene = require(script.Parent.Scene)
local State = require(script.Parent.State)
local UI = script.Parent.Parent.UI
local Donnees = require(UI.Donnees)
local Hud = require(UI.Hud)
local Resultat = require(UI.Resultat)

local FusionFx = {}
local lp = Players.LocalPlayer
-- Audit (F57) : la station est construite à FusionScale PUIS réduite avec toute la base (Layout.Echelle). La scène avait
-- gardé la taille d'avant la réduction : les dragons ne tombaient plus sur les autels. Tout suit maintenant l'autel réel.
local K = Layout.FusionScale * Layout.Echelle
local E = K / 0.85 -- échelle de la scène (dragons, caméra) par rapport à son réglage d'origine
local PAD = 8.6 * K -- distance des autels au cœur
local HEART = Vector3.new(0, 3.8 * K, 0)
local SONS = {
	charge = "rbxassetid://123037261274957",
	eclat = "rbxassetid://97446277468249",
	revelation = "rbxassetid://124694982710558",
}
-- déroulé (secondes)
local T_CHARGE, T_ABSORB, T_FLASH, T_FIN = 1.4, 3.1, 4.3, 8.6

local occupied: { [number]: boolean } = {} -- station en pleine cinématique : l'animation de repos s'arrête

local function mutationColor(id: string): Color3
	return if id == "Normal" then Color3.fromRGB(200, 190, 255) else Catalog.mutationColor(id)
end

local function son(parent: Instance, id: string, volume: number)
	local s = Instance.new("Sound")
	s.SoundId = id
	s.Volume = volume
	s.SoundGroup = game:GetService("SoundService"):FindFirstChild("Effets") :: SoundGroup? -- CQ V9 : volume « Effets sonores »
	s.RollOffMaxDistance = 120
	s.Parent = parent
	s:Play()
	s.Ended:Once(function()
		s:Destroy()
	end)
end

-- Dragon de la scène : échelle donnée en studs (plus grande dimension du corps)
local function acteur(sp: any, mutation: string, long: number, parent: Instance, depart: boolean?): (Model, number)
	local m = ModelFactory.dragon(sp, mutation, depart)
	local body = m:FindFirstChild("Corps") :: BasePart?
	local s = if body then body.Size else m:GetExtentsSize()
	local scale = m:GetScale() * long / math.max(s.X, s.Y, s.Z)
	m:ScaleTo(scale)
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.CanCollide, d.CanQuery, d.CanTouch = false, false, false
		end
	end
	m.Parent = parent
	return m, scale
end

local function particules(parent: Instance, color: Color3, props: { [string]: any }): ParticleEmitter
	local e = Instance.new("ParticleEmitter")
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	e.Color = ColorSequence.new(Color3.new(1, 1, 1), color)
	e.LightEmission = 1
	e.Rate = 0
	for k, v in props do
		(e :: any)[k] = v
	end
	e.Parent = parent
	return e
end

-- Le personnage du joueur, sa monture et ses compagnons ne passent pas devant la caméra pendant la scène.
local function masquer(): (() -> (), () -> ())
	local corps: { any } = {}
	local effets: { any } = {}
	local function ajouter(m: Instance)
		for _, d in m:GetDescendants() do
			if d:IsA("BasePart") or d:IsA("Decal") then
				table.insert(corps, d)
			elseif
				(d:IsA("BillboardGui") or d:IsA("ParticleEmitter") or d:IsA("Light") or d:IsA("Trail")) and d.Enabled
			then
				table.insert(effets, d)
			end
		end
	end
	for _, p in Players:GetPlayers() do
		if p.Character then
			ajouter(p.Character)
		end
	end
	local locaux = Workspace:FindFirstChild("VisuelsLocaux")
	for _, m in if locaux then locaux:GetChildren() else {} do
		if m.Name == "Compagnon" or m.Name == "Monture" or string.sub(m.Name, 1, 5) == "Selle" then
			ajouter(m)
		end
	end
	for _, x in effets do
		x.Enabled = false
	end
	return function() -- à chaque image : le script de caméra de Roblox remet la transparence à zéro
		for _, x in corps do
			x.LocalTransparencyModifier = 1
		end
	end, function()
		for _, x in corps do
			x.LocalTransparencyModifier = 0
		end
		for _, x in effets do
			x.Enabled = true
		end
	end
end

type Ui = { gui: ScreenGui, title: TextLabel, sub: TextLabel, flash: Frame }
local function buildGui(): Ui
	local gui = Instance.new("ScreenGui")
	gui.Name = "FusionFx"
	gui.IgnoreGuiInset = true
	gui.ClipToDeviceSafeArea = false -- audit F164 : les rayons étaient coupés net au bord d'un téléphone à encoche
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 50
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling -- audit F305 : le relief des boutons passait sous les rayons
	for i = 0, 1 do -- bandes de cinéma, prolongées hors de l'écran (celle du bas s'arrêtait à la zone sûre du téléphone)
		local b = Instance.new("Frame")
		b.Size = UDim2.new(1, 400, 0.09, 200)
		b.Position = UDim2.new(0, -200, if i == 0 then 0 else 0.91, if i == 0 then -200 else 0)
		b.BackgroundColor3 = Color3.fromRGB(10, 6, 24)
		b.BorderSizePixel = 0
		b.Parent = gui
	end
	local function texte(y: number, h: number): TextLabel
		local l = Instance.new("TextLabel")
		l.Size = UDim2.fromScale(0.9, h)
		l.Position = UDim2.fromScale(0.05, y)
		l.BackgroundTransparency = 1
		l.Font = Enum.Font.FredokaOne
		l.TextScaled = true
		l.TextColor3 = Color3.new(1, 1, 1)
		l.Text = ""
		l.ZIndex = 4
		local st = Instance.new("UIStroke")
		st.Thickness = 3
		st.Color = Color3.fromRGB(24, 12, 50)
		st.Parent = l
		l.Parent = gui
		return l
	end
	local flash = Instance.new("Frame")
	flash.Size = UDim2.fromScale(1, 1)
	flash.BackgroundColor3 = Color3.new(1, 1, 1)
	flash.BackgroundTransparency = 1
	flash.BorderSizePixel = 0
	flash.ZIndex = 3
	flash.Parent = gui
	gui.Parent = lp:WaitForChild("PlayerGui")
	return { gui = gui, title = texte(0.72, 0.1), sub = texte(0.825, 0.06), flash = flash }
end

local function station(base: number): Model?
	for _, s in CollectionService:GetTagged("StationFusion") do
		if s:GetAttribute("Base") == base and s:IsDescendantOf(Workspace) then
			return s :: Model
		end
	end
	return nil
end

-- carte spectaculaire : le dragon obtenu, ses statistiques qui montent depuis le meilleur des deux sacrifiés
local function resultat(gui: ScreenGui, sp: any, data: { [string]: any })
	local s = State.Current
	if not s then
		return
	end
	local a, b, r = data.dragons[1], data.dragons[2], data.dragons[3]
	local va, vb, vr = Donnees.vue(s, a), Donnees.vue(s, b), Donnees.vue(s, r)
	local m, z = Catalog.Mutations[data.mutation], Catalog.Sizes[data.size]
	Resultat.montrer(gui, {
		titre = "Fusion réussie !",
		sous = string.format(
			"Mutation %s · Taille : %s",
			if m then m.name else data.mutation,
			if z then z.name else data.size
		),
		couleur = mutationColor(data.mutation),
		sp = sp,
		mutation = data.mutation,
		niveau = r.level or 1,
		taille = data.size,
		depart = r.depart, -- la carte montrait l'autre animal (audit F378)
		stats = {
			{ "coin", "Production", vr.parMin, math.max(va.parMin, vb.parMin), "/min" },
			{ "orb", "Valeur d'un orbe", vr.orbe, math.max(va.orbe, vb.orbe) },
			{ "strength", "Puissance", vr.puissance, math.max(va.puissance, vb.puissance) },
		},
		boutons = { { "Super !", "vert", "sparkle" } },
		duree = 20,
	})
end

local function play(data: { [string]: any })
	local sp = Catalog.Dragons[data.species]
	local base = data.base
	if not sp or typeof(base) ~= "number" or not Layout.Bases[base] or occupied[base] then
		return
	end
	local mine = data.userId == lp.UserId
	local cam = Workspace.CurrentCamera
	local origin = Layout.fusionCFrame(base)
	if not mine and (cam.CFrame.Position - origin.Position).Magnitude > 160 then
		return
	end
	occupied[base] = true
	local profile = GraphicsProfile.get()
	local amount, speed = profile.particles, profile.cutsceneSpeed
	local scene = Instance.new("Model")
	scene.Name = "SceneFusion"
	-- audit F67 : le premier dragon garde son apparence exclusive pendant la scène
	local fiches = if type(data.dragons) == "table" then data.dragons else {}
	local function depart(i: number): boolean
		return type(fiches[i]) == "table" and fiches[i].depart == true
	end
	local left, leftScale = acteur(sp, data.inputs[1], 8.5 * E, scene, depart(1))
	local right, rightScale = acteur(sp, data.inputs[2], 8.5 * E, scene, depart(2))
	local result, resultScale = acteur(sp, data.mutation, 15 * E, scene, depart(3))
	result.Parent = nil
	local top = 1.04 * K
	local function pose(m: Model, side: number, lift: number, pull: number, spin: number)
		local p = Vector3.new(side * PAD * (1 - pull), top + lift, 0)
		m:PivotTo(origin * CFrame.new(p) * CFrame.Angles(0, side * math.pi / 2 + spin, 0))
	end
	pose(left, -1, 0, 0, 0)
	pose(right, 1, 0, 0, 0)

	-- cœur d'énergie, faisceaux et lumière
	local core = Instance.new("Part")
	core.Name = "Noyau"
	core.Shape = Enum.PartType.Ball
	core.Material = Enum.Material.Neon
	core.Color = mutationColor(data.mutation)
	core.Size = Vector3.one * 0.2
	core.Anchored, core.CanCollide, core.CanQuery, core.CanTouch, core.CastShadow = true, false, false, false, false
	core.CFrame = origin * CFrame.new(HEART)
	core.Parent = scene
	local heart = Instance.new("Attachment")
	heart.Parent = core
	local light = Instance.new("PointLight")
	light.Color = core.Color
	light.Range = 26
	light.Brightness = 0
	light.Enabled = profile.lights
	light.Parent = core
	local burst = particules(heart, core.Color, {
		Speed = NumberRange.new(14, 30),
		Drag = 4,
		SpreadAngle = Vector2.new(180, 180),
		Lifetime = NumberRange.new(0.7, 1.5),
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.5), NumberSequenceKeypoint.new(1, 0) }),
	})
	local ring = particules(heart, core.Color, {
		Speed = NumberRange.new(26, 30),
		Drag = 3,
		SpreadAngle = Vector2.new(180, 0),
		Lifetime = NumberRange.new(0.5, 0.8),
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 2.2), NumberSequenceKeypoint.new(1, 0) }),
	})
	local rays: { { beam: Beam, at: Attachment, src: Model } } = {}
	for i, m in { left, right } do
		local at = Instance.new("Attachment")
		at.Parent = core
		local color = mutationColor(data.inputs[i])
		local b = Instance.new("Beam")
		b.Attachment0, b.Attachment1 = at, heart
		b.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		b.TextureMode = Enum.TextureMode.Wrap
		b.TextureLength = 2.5
		b.TextureSpeed = 3
		b.Color = ColorSequence.new(color, core.Color)
		b.LightEmission = 1
		b.FaceCamera = true
		b.Width0, b.Width1 = 2.4, 1
		b.CurveSize0, b.CurveSize1 = 4, -3
		b.Transparency = NumberSequence.new(1)
		b.Parent = core
		particules(at, color, {
			Speed = NumberRange.new(2, 5),
			SpreadAngle = Vector2.new(180, 180),
			Lifetime = NumberRange.new(0.5, 1),
			Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.9), NumberSequenceKeypoint.new(1, 0) }),
		})
		rays[i] = { beam = b, at = at, src = m }
	end
	scene.Parent = Workspace
	local st = station(base)
	local ringPart = st and st:FindFirstChild("Station_Anneau") :: BasePart?
	local label = st and st:FindFirstChildWhichIsA("BillboardGui", true)
	if label and mine then
		label.Enabled = false
	end
	local ringRest = origin * CFrame.new(Vector3.new(0, 4, 0) * K)

	-- caméra et interface du propriétaire
	local ui: Ui? = nil
	local oldType, oldCF, oldFov = cam.CameraType, cam.CFrame, cam.FieldOfView
	local skipped = mine and GraphicsProfile.passerCinematiques
	local passer: GuiButton? = nil
	local carte = 0 -- 0 : pas encore, 1 : affichée, 2 : refermée par le joueur
	local cacher, montrer = function() end, function() end
	if mine then
		cacher, montrer = masquer()
		Scene.cacher("FusionFx")
		local u = buildGui()
		ui = u
		u.title.Text = "FUSION…"
		passer = Resultat.passer(u.gui, function()
			skipped = true
		end)
		cam.CameraType = Enum.CameraType.Scriptable
	end
	-- les maillages et textures de la scène arrivent avant le premier plan (2,5 s au plus)
	local ready = false
	task.spawn(function()
		pcall(function()
			ContentProvider:PreloadAsync({ left, right, result })
		end)
		ready = true
	end)
	if ui then
		ui.sub.Text = "Chargement des dragons…"
	end
	local function camera(t: number, shake: number)
		if not mine then
			return
		end
		cacher()
		local after = math.clamp((t - T_FLASH) / (T_FIN - T_FLASH), 0, 1)
		local ang = math.rad(-12 + 18 * math.min(t / T_FLASH, 1) - 16 * after) -- entre la lanterne et le panneau
		local lift = 1 - (1 - math.clamp((t - T_FLASH) / 1.2, 0, 1)) ^ 3
		local dist = if t < T_FLASH then 25 - 7 * math.clamp(t / T_FLASH, 0, 1) else 18 + 5 * lift
		local eye = Vector3.new(math.sin(ang) * dist, 7.5 - 2 * math.min(t / T_FLASH, 1) + lift, math.cos(ang) * dist)
		local n = os.clock() * 22
		local jitter = Vector3.new(math.noise(n, 1), math.noise(n, 2), math.noise(n, 3)) * shake
		local look = Vector3.new(0, 3.4 + 5.4 * lift, 0)
		local vue = CFrame.lookAt(origin:PointToWorldSpace((eye + jitter) * E), origin:PointToWorldSpace(look * E))
		cam.CFrame = if ui and lift > 0 then Resultat.cadrer(ui.gui, vue, 58, lift) else vue -- place pour la carte
		cam.FieldOfView = 58
	end
	local wait0 = os.clock()
	while not ready and os.clock() - wait0 < 2.5 do
		camera(0, 0)
		RunService.RenderStepped:Wait()
	end
	if ui then
		ui.sub.Text = string.format("%s + %s", sp.name, sp.name)
	end
	for _, m in { left, right } do
		CreatureAnim.loop(m, "Repos")
		CreatureAnim.oneShot(m, "Rugissement")
	end

	local t0 = os.clock()
	local charged, revealed = false, false
	local last = t0
	while true do
		local now = os.clock()
		if skipped and (now - t0) * speed < T_FLASH then
			t0 = now - T_FLASH / speed -- « Passer » mène au résultat, jamais à une fin sans carte
		end
		local t = (now - t0) * speed
		local dt = now - last
		last = now
		if mine and carte == 0 and t >= T_FLASH + 0.5 and data.dragons then
			carte = 1
			if passer then
				passer:Destroy()
			end
			if ui then
				ui.title.Visible, ui.sub.Visible = false, false
				task.spawn(function()
					local ok, err = pcall(function()
						resultat((ui :: Ui).gui, sp, data)
					end)
					if not ok then
						warn("[Fusion] carte de résultat :", err)
					end
					carte = 2
				end)
			end
		end
		if carte == 2 or (carte == 0 and t >= T_FIN) or (mine and lp:GetAttribute("EnDuel") == true) then
			break -- audit F118 : un duel commence : la scène s'arrête, l'arène reprend la caméra
		end
		local charge = math.clamp((t - T_CHARGE) / (T_FLASH - T_CHARGE), 0, 1)
		local absorb = math.clamp((t - T_ABSORB) / (T_FLASH - T_ABSORB), 0, 1)
		if t >= T_CHARGE and not charged then
			charged = true
			son(core, SONS.charge, 0.6)
			for _, r in rays do
				CreatureAnim.loop(r.src, "Vol", 1.4, 0.3)
				local pe = r.at:FindFirstChildOfClass("ParticleEmitter")
				if pe then
					pe.Rate = 45 * amount
				end
			end
		end
		if t < T_FLASH then
			for i, m in { left, right } do
				local side = if i == 1 then -1 else 1
				local lift = (2.2 * charge + absorb * 1.2) * E
				pose(m, side, lift, absorb * absorb, side * absorb * absorb * 5)
				if absorb > 0 then
					m:ScaleTo((if i == 1 then leftScale else rightScale) * math.max(0.08, 1 - absorb * absorb))
				end
				local at = rays[i].at
				at.WorldPosition = m:GetPivot().Position + Vector3.new(0, 2 * E * (1 - absorb), 0)
				rays[i].beam.Transparency = NumberSequence.new(1 - 0.85 * charge)
			end
			core.Size = Vector3.one * (0.3 + 3.2 * charge * charge + 0.25 * math.sin(t * 18) * charge) * E
			light.Brightness = 2.2 * charge
		elseif not revealed then
			revealed = true
			left:Destroy()
			right:Destroy()
			for _, r in rays do
				r.beam:Destroy()
				r.at:Destroy()
			end
			son(core, SONS.eclat, 0.7)
			son(core, SONS.revelation, 0.7)
			burst:Emit(math.floor(130 * amount))
			ring:Emit(math.floor(90 * amount))
			TweenService:Create(core, TweenInfo.new(0.5), { Size = Vector3.one * 9 * E, Transparency = 1 }):Play()
			TweenService:Create(light, TweenInfo.new(2.5), { Brightness = 1.2 }):Play()
			result:ScaleTo(resultScale * 0.1)
			result:PivotTo(origin * CFrame.new(0, 1.7 * K, 0))
			result.Parent = scene
			CreatureAnim.loop(result, "Vol", 0.8)
			CreatureAnim.oneShot(result, "Rugissement")
			if ui then
				ui.flash.BackgroundTransparency = 0.6 -- adouci (contrôle qualité phase 8)
				TweenService:Create(ui.flash, TweenInfo.new(0.8), { BackgroundTransparency = 1 }):Play()
				local m = Catalog.Mutations[data.mutation]
				ui.title.Text = string.format("%s %s", sp.name, if m then m.name else data.mutation)
				ui.title.TextColor3 = mutationColor(data.mutation)
				local z = Catalog.Sizes[data.size]
				ui.sub.Text = string.format("Fusion réussie · Taille : %s", if z then z.name else data.size)
			end
		end
		if revealed then
			local k = math.clamp((t - T_FLASH) / 0.7, 0, 1)
			local pop = 1 + 2.7 * (k - 1) ^ 3 + 1.7 * (k - 1) ^ 2 -- arrivée avec léger dépassement
			if k < 1 then
				result:ScaleTo(resultScale * math.max(0.1, pop))
			end
			-- il jaillit du cœur et plane au-dessus des griffes
			local rise = 1 - (1 - math.clamp((t - T_FLASH) / 1.1, 0, 1)) ^ 3
			local y = (2 + 6.3 * rise + math.sin(t * 1.6) * 0.25) * E
			result:PivotTo(origin * CFrame.new(0, y, 0) * CFrame.Angles(0, math.pi + 0.5 + (t - T_FLASH) * 0.22, 0))
		end
		if ringPart and ringPart.Parent then
			local spin = (t * 1.2 + charge * charge * t * 2.4) * (if revealed then 0.4 else 1)
			ringPart.CFrame = ringRest * CFrame.new(0, charge * 1.2, 0) * CFrame.Angles(0.25 * charge, spin, 0)
		end
		camera(
			t,
			if not GraphicsProfile.secousses
				then 0
				elseif t < T_FLASH then 0.25 * charge
				elseif t < T_FLASH + 0.6 then 0.9 * (1 - (t - T_FLASH) / 0.6)
				else 0
		)
		RunService.RenderStepped:Wait()
		if dt > 5 then
			break -- fenêtre suspendue : on ne rejoue pas la scène au ralenti
		end
	end

	scene:Destroy()
	result:Destroy()
	occupied[base] = nil
	if ui then
		montrer()
		ui.gui:Destroy()
		cam.CameraType = if oldType == Enum.CameraType.Scriptable then Enum.CameraType.Custom else oldType
		cam.CFrame = oldCF
		cam.FieldOfView = oldFov
		if label then
			label.Enabled = true
		end
		Scene.rendre()
	end
end

-- Au repos : le cœur flotte, l'anneau tourne (stations proches seulement).
local function idle()
	local cam = Workspace.CurrentCamera
	if not cam then
		return
	end
	local t = os.clock()
	for _, s in CollectionService:GetTagged("StationFusion") do
		local base = s:GetAttribute("Base") :: number?
		if not base or occupied[base] or not s:IsDescendantOf(Workspace) then
			continue
		end
		local origin = Layout.fusionCFrame(base)
		if (origin.Position - cam.CFrame.Position).Magnitude > 130 then
			continue
		end
		local ringPart = s:FindFirstChild("Station_Anneau") :: BasePart?
		local heartPart = s:FindFirstChild("Station_Coeur") :: BasePart?
		if ringPart then
			ringPart.CFrame = origin
				* CFrame.new(0, (4 + math.sin(t * 1.3) * 0.2) * K, 0)
				* CFrame.Angles(0, t * 0.6, 0)
		end
		if heartPart then
			heartPart.CFrame = origin
				* CFrame.new(0, (3.8 + math.sin(t * 1.7) * 0.15) * K, 0)
				* CFrame.Angles(0, -t * 0.4, 0)
		end
	end
end

-- F320 : l'autel et le 3e incubateur répondent à la même touche. « Fusionner » s'efface quand le joueur est devant
-- l'incubateur, ou porte un œuf (règle et marges : Shared/Logic/Fusion.inviteVisible).
local autel: ProximityPrompt? = nil
local nids: { BasePart } = {}
local prochaine = 0
local function majInvite()
	local now = os.clock()
	if now < prochaine then
		return
	end
	prochaine = now + 0.15
	local base = State.Current and State.Current.baseIndex
	local racine = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not base or not racine or (Layout.fusionCFrame(base).Position - racine.Position).Magnitude > 50 then
		return
	end
	if
		not autel
		or not autel:IsDescendantOf(Workspace)
		or autel:GetAttribute("Base") ~= base
		or #nids < GameConfig.Eggs.MaxIncubators -- les pièces de la base peuvent arriver après l'autel (F335)
	then
		local monde = Workspace:FindFirstChild("Monde")
		local b = monde and monde:FindFirstChild("Base" .. base)
		autel = b and b:FindFirstChild("PromptFusion", true) :: ProximityPrompt?
		table.clear(nids)
		for i = 1, GameConfig.Eggs.MaxIncubators do
			local p = b and b:FindFirstChild("Incubateur" .. i, true)
			if p and p:IsA("BasePart") then
				table.insert(nids, p)
			end
		end
	end
	local support = autel and autel.Parent
	if not autel or not support then
		return
	end
	local centre = if support:IsA("Attachment") then support.WorldPosition else (support :: BasePart).Position
	local d = math.huge
	for _, p in nids do
		d = math.min(d, (p.Position - racine.Position).Magnitude)
	end
	autel.Enabled =
		Fusion.inviteVisible((centre - racine.Position).Magnitude, d, lp:GetAttribute("CarryingEgg") == true)
end

function FusionFx.start()
	Net.event("FusionReveal").OnClientEvent:Connect(function(data)
		local ok, err = pcall(function()
			play(data)
		end)
		if not ok then
			warn("[Fusion] cinématique interrompue :", err)
			if data.base then
				occupied[data.base] = nil
			end
			local scene = Workspace:FindFirstChild("SceneFusion")
			if scene then
				scene:Destroy()
			end
			local gui = lp.PlayerGui:FindFirstChild("FusionFx")
			if gui then -- c'était la nôtre : caméra et interface rendues au joueur
				gui:Destroy()
				Workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
				Scene.rendre()
			end
		end
	end)
	ProximityPromptService.PromptTriggered:Connect(function(prompt, who)
		if prompt.Name ~= "PromptFusion" or (who and who ~= lp) then
			return
		end
		local s = State.Current
		if s and s.baseIndex == prompt:GetAttribute("Base") then
			Hud.open("Fusion")
		else
			Hud.notify("Error", "Cet autel appartient à une autre base : utilise le tien")
		end
	end)
	RunService.RenderStepped:Connect(idle)
	RunService.Heartbeat:Connect(majInvite)
end

return FusionFx
