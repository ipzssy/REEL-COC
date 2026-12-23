--!strict
-- Phase 7 : montures et compagnons (visuel local). Le serveur publie seulement des attributs sur le joueur
-- (« Monture » = espèce|mutation|taille|selle ; « Compagnons » = uid|espèce|mutation|taille;…) et gère hauteur et vitesse.
-- Ce module dessine le dragon sous le cavalier, la selle sur son dos, le galop (os des pattes).
-- §0.4 (2026-12-16 nuit) : le vrai vol du joueur local est piloté par Controllers/VolFx ; ici, les ailes suivent
-- l'état de vol (Decollage, Vol avec cadence selon montée et élan, Plane, Atterrissage ; le Serpentin ondule) et la
-- monture s'incline (roulis et tangage). Pour les autres joueurs : attribut serveur « EnVol » et vitesse observée.
-- V253 suite (2026-12-18, ÉCRIT, NON TESTÉ EN JEU, valeurs PROVISOIRES : Config/Sensations) : son des battements
-- synchronisé sur la boucle d'ailes réellement jouée (CreatureAnim.phaseBoucle + CorpsVivant.battementPasse +
-- CreatureSons.evenement, mêmes fonctions que Visuals), sons de décollage et d'atterrissage, poussière au décollage,
-- traînées au bout des ailes en élan (jamais en « Réduire les animations » ni en profil Faible), relances de
-- battements en plané (Shared/Logic/SensationsVol), harnais d'apprenti dessiné avec la selle de cuir.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = game.ReplicatedStorage.Shared
local GameConfig = require(Shared.Config.GameConfig)
local Assises = require(Shared.Config.Assises)
local Catalog = require(Shared.Catalog)
local DragonRoles = require(Shared.Logic.DragonRoles)
local Inclinaison = require(Shared.Logic.Inclinaison)
local ModelFactory = require(Shared.Util.ModelFactory)
local CreatureAnim = require(script.Parent.CreatureAnim)
local CreatureSons = require(script.Parent.CreatureSons)
local State = require(script.Parent.State)
local CorpsVivant = require(Shared.Logic.CorpsVivant)
local SensationsVol = require(Shared.Logic.SensationsVol)
local Sensations = require(Shared.Config.Sensations)
local HabitatsVol = require(Shared.Config.HabitatsVol)
local GraphicsProfile = require(script.Parent.GraphicsProfile)
local Visuals = require(script.Parent.Visuals)
local VolFx = require(script.Parent.VolFx)
local VolSpectacle = require(script.Parent.VolSpectacle)
local Vol = require(Shared.Config.Vol)

local MountFx = {}
local lp = Players.LocalPlayer
local SV = Sensations.Vol
local CORPS = HabitatsVol.Corps

local function reduit(): boolean
	local s = State.Current
	local r = s and s.settings
	return type(r) == "table" and r.reduceMotion == true
end
local FAR = math.min(GraphicsProfile.get().creatureFar, 260)

-- Os qui porte la selle, et hauteur du dos au-dessus de cet os (modèle non agrandi, échelle de jeu).
type SeatDef = { bone: string, up: number, float: boolean }
local SEATS: { [string]: SeatDef } = {
	Dragon_Serpentin = { bone = "Corps7", up = 0.7, float = true },
}
local SERPENT_SIZE = 17 -- studs : serpent monté, avant d'être déroulé
local MAX_FLOATING = 22 -- plus grande dimension (studs) d'une monture flottante
local DEFAULT_SEAT: SeatDef = { bone = "Ventre", up = 0.75, float = false }

type LegBone = { bone: Bone, phase: number, amount: number }
type Link = { bone: Bone, rest: CFrame }
type MountVis = {
	key: string,
	model: Model,
	saddle: Model,
	seatBone: Bone?,
	seat: SeatDef,
	offset: Vector3, -- du pivot du modèle au point d'assise (modèle agrandi)
	chain: { Link }?, -- corps d'un serpent, de la queue à la tête
	back: number, -- dos au-dessus de l'os de selle (modèle agrandi)
	lift: number, -- hauteur de flottement ajoutée sous un dragon sans pattes
	legs: { LegBone },
	gait: number,
	lastPos: Vector3?,
	speed: number,
	stage: string?,
	sit: AnimationTrack?,
	feet: Attachment, -- poussière au sol, sous la monture
	dust: ParticleEmitter,
	air: boolean,
	cap: number, -- lot 3 : inclinaison en vol
	roulis: number,
	cadence: number, -- §0.4 : vitesse de lecture de la boucle (battements)
	vol: boolean, -- §0.4 : en vol à l'image précédente
	volAt: number, -- début du vol (décollage)
	poseAt: number?, -- fin du vol (atterrissage)
	phaseAile: number?, -- V253 suite : avancement de la boucle d'ailes à l'image précédente (son des battements)
	trainees: { Trail }, -- V253 suite : traînées au bout des ailes (élan)
	traineesOn: boolean,
	corps: VolSpectacle.Corps, -- V324 : pattes repliées, tête et queue en vol
	element: string, -- V324 : élément du dragon (sillage de particules du joueur local)
}
type CompanionVis = {
	key: string,
	model: Model,
	pos: Vector3?,
	stage: string?,
	seed: number,
	long: number, -- plus grande dimension (studs)
	legs: boolean, -- se pose au sol quand le joueur s'arrête
	landing: number, -- 0 : en vol · 1 : posé
	ground: number?, -- hauteur du sol sous lui
	probe: number, -- prochaine recherche du sol
	speed: number,
}

local mounts: { [Player]: MountVis } = {}
local companions: { [Player]: { [string]: CompanionVis } } = {}

local function folder(): Folder
	local f = Workspace:FindFirstChild("VisuelsLocaux") :: Folder?
	if not f then
		local nf = Instance.new("Folder")
		nf.Name = "VisuelsLocaux"
		nf.Parent = Workspace
		return nf
	end
	return f
end

local SADDLE_SCALE = 1.3 -- selle modelée pour un cavalier de 5 studs, élargie pour les grandes montures

-- Selle 3D (Assets.Objets, blender/scripts/objets_phase7.py) : la selle garde ses proportions ; le harnais (tapis,
-- sangles, étriers) est étiré pour épouser le dos : demi-largeur rx, demi-hauteur rz.
local function buildSaddle(id: string, rx: number, rz: number): Model
	local m = Instance.new("Model")
	m.Name = "Selle" .. id
	if id == Sensations.Monture.Depart.Selle.id then
		id = Sensations.Monture.Depart.VisuelSelle -- harnais d'apprenti : modèle de la selle de cuir
	end
	local assets = game.ReplicatedStorage:FindFirstChild("Assets")
	local objets = assets and assets:FindFirstChild("Objets")
	local function poser(nom: string, k: Vector3): BasePart?
		local source = objets and objets:FindFirstChild(nom) :: BasePart?
		if not source then
			return nil
		end
		local part = source:Clone()
		part.Size = (source:GetAttribute("Taille") :: Vector3) * k
		part.CFrame = CFrame.new((source:GetAttribute("Centre") :: Vector3) * k)
		part.Parent = m
		return part
	end
	poser("Harnais_" .. id, Vector3.new(rx * 1.06, rz * 1.06, SADDLE_SCALE))
	poser("Selle_" .. id, Vector3.one * SADDLE_SCALE)
	m.WorldPivot = CFrame.identity
	return m
end

-- Poussière soulevée par les pattes (ou l'air brassé) : rend le poids de la monture.
local function dust(parent: Instance): ParticleEmitter
	local pe = Instance.new("ParticleEmitter")
	pe.Name = "Poussiere"
	pe.Texture = "rbxasset://textures/particles/smoke_main.dds"
	pe.Color = ColorSequence.new(Color3.fromRGB(226, 212, 186))
	pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.2), NumberSequenceKeypoint.new(1, 3.4) })
	pe.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.65), NumberSequenceKeypoint.new(1, 1) })
	pe.Lifetime = NumberRange.new(0.5, 0.9)
	pe.Speed = NumberRange.new(1, 3)
	pe.SpreadAngle = Vector2.new(70, 20)
	pe.Rate = 0
	pe.Parent = parent
	return pe
end

local function prepare(model: Model)
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			d.CanCollide, d.CanQuery, d.CanTouch = false, false, false
		end
	end
end

local LEGS: { [string]: { number } } = { -- {phase, amplitude}
	["Epaule.L"] = { 0, 0.55 },
	["Epaule.R"] = { 0.5, 0.55 },
	["Cuisse.L"] = { 0.5, 0.6 },
	["Cuisse.R"] = { 0, 0.6 },
	["AvantBras.L"] = { 0.2, 0.35 },
	["AvantBras.R"] = { 0.7, 0.35 },
	["Tibia.L"] = { 0.7, 0.4 },
	["Tibia.R"] = { 0.2, 0.4 },
}

local function stopSit(v: MountVis)
	if v.sit then
		v.sit:Stop(0.15)
		v.sit = nil
	end
end

-- Recul de la caméra à dos de dragon (la monture remplit l'écran sinon) ; réglage du joueur rendu en descendant.
local normalZoom: number? = nil
local function setZoom(min: number?)
	if min and not normalZoom then
		normalZoom = lp.CameraMinZoomDistance
		lp.CameraMinZoomDistance = math.min(min, lp.CameraMaxZoomDistance)
	elseif not min and normalZoom then
		lp.CameraMinZoomDistance = normalZoom
		normalZoom = nil
	end
end

local function removeMount(p: Player)
	local v = mounts[p]
	if v then
		stopSit(v)
		v.model:Destroy()
		v.saddle:Destroy()
		v.feet:Destroy()
		mounts[p] = nil
		if p == lp then
			setZoom(nil)
			VolSpectacle.nettoyer() -- V324 : vent, lignes de vitesse, sillage
		end
	end
end

-- Maillons du serpent (Corps1..n puis Tete) : pour chacun, repère « vers l'avant / vers le dos » dans l'espace de l'os.
local function serpentChain(model: Model): { Link }
	local byName: { [string]: Bone } = {}
	for _, d in model:GetDescendants() do
		if d:IsA("Bone") then
			byName[d.Name] = d
		end
	end
	local list: { Bone } = {}
	while byName["Corps" .. #list + 1] do
		table.insert(list, byName["Corps" .. #list + 1])
	end
	if byName.Tete then
		table.insert(list, byName.Tete)
	end
	local links = {}
	for i, b in list do
		local here = b.WorldCFrame
		local nextPos = if list[i + 1] then list[i + 1].WorldPosition else nil
		local jaw = byName.Machoire
		if not nextPos and jaw then -- tête : elle regarde dans le prolongement horizontal du dernier maillon
			local back = list[i - 1].WorldPosition
			nextPos = here.Position + (here.Position - back) * Vector3.new(1, 0, 1)
		end
		local dir = if nextPos then nextPos - here.Position else here.LookVector
		links[i] = { bone = b, rest = here.Rotation:Inverse() * CFrame.lookAlong(Vector3.zero, dir, Vector3.yAxis) }
	end
	return links
end

-- Déroule le serpent sous le cavalier : corps allongé qui ondule, cou relevé, tête vers l'avant.
-- Renvoie la position de l'os de selle dans le repère de la racine du squelette.
local function poseSerpent(v: MountVis, links: { Link }, rootCf: CFrame): Vector3
	local n, seatAt = #links, Vector3.zero
	local seatI = 1
	for i, l in links do
		if l.bone == v.seatBone then
			seatI = i
		end
	end
	local turn = rootCf:Inverse() * v.model:GetPivot()
	local first = links[1].bone.Parent
	local parent = CFrame.identity
	if first and first:IsA("Bone") then
		first.Transform = CFrame.identity
		parent = first.CFrame
	end
	for i, l in links do
		local away = math.abs(i - seatI)
		local yaw = math.sin(v.gait * math.pi * 1.6 + i * 0.95) * math.min(0.55, 0.06 + away * 0.13)
		local pitch = 0
		if i == n then
			yaw *= 0.2
		elseif i > seatI + 1 then
			pitch = 0.5 -- cou relevé
		elseif i < seatI then
			pitch = 0.1 * math.sin(v.gait * math.pi * 1.2 + i * 0.6)
		end
		local want = turn.Rotation * CFrame.Angles(0, yaw, 0) * CFrame.Angles(pitch, 0, 0) * l.rest:Inverse()
		local free = parent * l.bone.CFrame
		l.bone.Transform = free.Rotation:Inverse() * want.Rotation
		parent = CFrame.new(free.Position) * want.Rotation
		if i == seatI then
			seatAt = free.Position
		end
	end
	return seatAt
end

-- V253 suite : traînées au bout des ailes. Os « Doigt… » le plus éloigné de l'axe, de chaque côté (aucun : rien).
local function wingTrails(model: Model): { Trail }
	local pivot = model:GetPivot()
	local tips: { [string]: Bone } = {}
	local far: { [string]: number } = {}
	for _, d in model:GetDescendants() do
		if d:IsA("Bone") and string.find(d.Name, "^Doigt") then
			local side = if string.find(d.Name, "%.L$") then "L" elseif string.find(d.Name, "%.R$") then "R" else nil
			if side then
				local x = math.abs(pivot:PointToObjectSpace(d.WorldPosition).X)
				if x > (far[side] or -1) then
					far[side], tips[side] = x, d
				end
			end
		end
	end
	local list = {}
	for _, bone in tips do
		local a0 = Instance.new("Attachment")
		a0.Name = "TraineeHaut"
		a0.Position = Vector3.new(0, 0.35, 0)
		a0.Parent = bone
		local a1 = Instance.new("Attachment")
		a1.Name = "TraineeBas"
		a1.Position = Vector3.new(0, -0.35, 0)
		a1.Parent = bone
		local t = Instance.new("Trail")
		t.Name = "TraineeAile"
		t.Attachment0, t.Attachment1 = a0, a1
		t.Lifetime = SV.TraineesDuree
		t.MinLength = 0.2
		t.FaceCamera = true
		t.LightEmission = 0.35
		t.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255))
		t.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.45), NumberSequenceKeypoint.new(1, 1) })
		t.WidthScale = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0.2) })
		t.Enabled = false
		t.Parent = bone
		table.insert(list, t)
	end
	return list
end

local function makeMount(p: Player, key: string): MountVis?
	local f = string.split(key, "|")
	local sp = Catalog.Dragons[f[1]]
	if not sp then
		return nil
	end
	local model = ModelFactory.dragon(sp :: any, f[2], f[5] == "1")
	local def = SEATS[sp.model] or DEFAULT_SEAT
	local fit = Assises[sp.id]
	local body = model:FindFirstChild("Corps") :: BasePart?
	local size = if body then math.max(body.Size.X, body.Size.Y, body.Size.Z) else 9
	local up = if fit then fit.up * size else def.up
	local bone: Bone? = nil
	local legs: { LegBone } = {}
	for _, d in model:GetDescendants() do
		if d:IsA("Bone") then
			if d.Name == def.bone and not bone then
				bone = d
			end
			local leg = LEGS[d.Name]
			if leg then
				table.insert(legs, { bone = d, phase = leg[1], amount = leg[2] })
			end
		end
	end
	local pivot = model:GetPivot()
	local at: Vector3
	if bone then
		at = pivot:PointToObjectSpace((bone :: Bone).WorldPosition) + Vector3.new(0, up, 0)
	else
		local part = model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")
		at = if part
			then pivot:PointToObjectSpace(part.Position) + Vector3.new(0, part.Size.Y / 2, 0)
			else Vector3.new(0, 3, 0)
	end
	-- le dos arrive toujours à la hauteur d'assise fixée par le serveur
	local height = DragonRoles.mountSeat(sp.archetype, f[3], GameConfig.Mounts)
	local k = height / math.max(at.Y, 0.5)
	local lift = 0
	if #legs == 0 then -- dragon sans pattes (raie, spectre, serpent) : taille plafonnée, il flotte à hauteur de selle
		local factor = GameConfig.Mounts.SizeFactor[f[3]] or 1
		k = if def.float then SERPENT_SIZE * factor / size else math.min(k, MAX_FLOATING * factor / size)
		lift = height - at.Y * k
	end
	model:ScaleTo(model:GetScale() * k)
	prepare(model)
	model.Name = "Monture"
	model.Parent = folder()
	local rx = if fit then fit.large * size * k else 1
	local rz = if fit then fit.up * size * k else 1
	local saddle = buildSaddle(f[4], math.max(0.7, rx), math.max(0.6, rz))
	saddle.Parent = folder()
	local feet = Instance.new("Attachment")
	feet.Name = "PiedsMonture"
	feet.Parent = Workspace.Terrain
	local v: MountVis = {
		key = key,
		model = model,
		saddle = saddle,
		seatBone = bone,
		seat = def,
		offset = at * k,
		lift = lift,
		back = up * k,
		chain = if def.float then serpentChain(model) else nil,
		legs = legs,
		gait = 0,
		lastPos = nil,
		speed = 0,
		stage = nil,
		sit = nil,
		feet = feet,
		dust = dust(feet),
		air = false,
		cap = 0,
		roulis = 0,
		cadence = 1,
		vol = false,
		volAt = 0,
		poseAt = nil,
		phaseAile = nil,
		trainees = wingTrails(model),
		traineesOn = false,
		corps = VolSpectacle.preparerCorps(model),
		element = sp.element,
	}
	mounts[p] = v
	if p == lp then
		setZoom(GameConfig.Mounts.MinZoom)
	end
	task.delay(0.25, function()
		if mounts[p] == v then
			CreatureAnim.oneShot(model, "Rugissement") -- salue son cavalier
		end
	end)
	return v
end

-- Pose assise : animation « assis » officielle du personnage (celle de son script Animate, R6 ou R15).
local function playSit(v: MountVis, char: Model, hum: Humanoid)
	if v.sit and v.sit.IsPlaying then
		return
	end
	local animate = char:FindFirstChild("Animate")
	local folderSit = animate and animate:FindFirstChild("sit")
	local anim = folderSit and folderSit:FindFirstChildWhichIsA("Animation")
	local animator = hum:FindFirstChildOfClass("Animator")
	if anim and animator then
		local t = animator:LoadAnimation(anim)
		t.Priority = Enum.AnimationPriority.Action4
		t.Looped = true
		t:Play(0.15)
		v.sit = t
	end
end

local function setStage(v: { model: Model, stage: string? }, stage: string, speed: number?)
	if v.stage ~= stage then
		CreatureAnim.loop(v.model, stage, speed, 0.3)
		v.stage = stage
	end
end

-- §0.4 : boucle de la monture avec cadence variable (battements synchronisés sur la montée et l'élan).
local function setFlight(v: MountVis, stage: string, cadence: number)
	if v.stage ~= stage or math.abs(v.cadence - cadence) > 0.05 then
		CreatureAnim.loop(
			v.model,
			stage,
			cadence,
			if stage == "Decollage" or stage == "Atterrissage" then 0.15 else 0.3
		)
		v.stage = stage
		v.cadence = cadence
	end
end

local function hiddenFor(p: Player, root: BasePart, camPos: Vector3): boolean
	return (root.Position - camPos).Magnitude > FAR or (p ~= lp and Visuals.Settings.hideOthers)
end

local function updateMount(p: Player, dt: number, camPos: Vector3)
	local key = p:GetAttribute("Monture") :: string?
	local v = mounts[p]
	local char = p.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	if v and (v.key ~= key or not char or not root) then
		removeMount(p)
		v = nil :: any
	end
	if not key or not char or not hum or not root then
		return
	end
	if not v then
		local nv = makeMount(p, key)
		if not nv then
			return
		end
		v = nv
	end
	if hiddenFor(p, root, camPos) then
		v.model.Parent, v.saddle.Parent = nil, nil
		v.dust.Rate = 0
		v.stage = nil
		return
	elseif not v.model.Parent then
		v.model.Parent, v.saddle.Parent = folder(), folder()
	end
	if p == lp then
		playSit(v, char, hum)
	end
	local pos = root.Position
	local moved = if v.lastPos then pos - v.lastPos else Vector3.zero
	v.lastPos = pos
	local flat = Vector3.new(moved.X, 0, moved.Z).Magnitude / math.max(dt, 1 / 240)
	v.speed += (math.min(flat, 90) - v.speed) * math.min(1, dt * 10)
	local airborne = hum.FloorMaterial == Enum.Material.Air
	-- §0.4 : état de vol (local : VolFx ; autres joueurs : attribut serveur EnVol + vitesse observée)
	local now = os.clock()
	local animLocal, cadLocal = nil, nil
	if p == lp then
		animLocal, cadLocal = VolFx.animation()
	end
	local enVol = if p == lp then animLocal ~= nil else p:GetAttribute("EnVol") ~= nil
	if enVol and not v.vol then
		v.volAt = now
		-- V253 suite : décollage : son et poussière soulevée par les ailes (si le sol est proche)
		CreatureSons.evenement(v.model, "Decollage")
		v.dust:Emit(math.floor(SV.PoussiereDecollage * GraphicsProfile.get().particles))
	elseif not enVol and v.vol then
		v.poseAt = now
		CreatureSons.evenement(v.model, "Atterrissage", 1)
	end
	v.vol = enVol
	local stage, cadence = "Repos", 1
	if animLocal then
		stage, cadence = animLocal, cadLocal or 1
	elseif enVol then
		local vy = moved.Y / math.max(dt, 1 / 240)
		if now - v.volAt < Vol.DureeDecollage then
			stage, cadence = "Decollage", 1.2
		elseif vy < -2 and v.speed > 15 then
			stage = "Plane"
		else
			stage, cadence = "Vol", math.clamp(1 + vy / 25, 0.8, 1.6)
		end
		-- V253 suite : autres joueurs, mêmes relances de battements en plané que la monture locale
		stage, cadence = SensationsVol.ailes(stage, cadence, now, vy, v.speed, false, 14, SV :: any)
	elseif v.poseAt and now - v.poseAt < 0.5 then
		stage = "Atterrissage"
	elseif airborne then
		stage = "Vol"
	end
	if v.seat.float and (airborne or v.speed > 2 or enVol) then
		-- le Serpentin ondule au lieu de battre des ailes ; plus vite en vol rapide
		stage, cadence = "Nage", if enVol then math.clamp(0.8 + v.speed / 50, 0.8, 1.8) else 1
	end
	setFlight(v, stage, cadence)
	-- V253 suite : son du battement à l'instant de l'abaissement des ailes réellement dessinées
	local phase: number? = nil
	if enVol and (stage == "Vol" or stage == "Decollage") then
		phase = CreatureAnim.phaseBoucle(v.model, stage)
		if not phase and not CreatureAnim.has(v.model) then
			phase = (now * 1.3 * cadence) % 1 -- modèle sans pistes : rythme régulier
		end
	end
	if phase and CorpsVivant.battementPasse(v.phaseAile, phase, CORPS) then
		CreatureSons.evenement(v.model, "Battement", SensationsVol.forceBattement(stage, cadence, SV :: any))
	end
	v.phaseAile = phase
	-- V253 suite : traînées au bout des ailes en élan / à grande vitesse
	if #v.trainees > 0 then
		local vitesse, elan, tenu = v.speed, 40, false
		if p == lp then
			vitesse, elan, tenu = VolFx.effort()
		else
			local e = p:GetAttribute("VolElan")
			elan = if type(e) == "number" then e else 40
		end
		local on = enVol
			and SensationsVol.trainees(vitesse, elan, tenu, reduit(), GraphicsProfile.get().particles, SV :: any)
		if on ~= v.traineesOn then
			v.traineesOn = on
			for _, t in v.trainees do
				t.Enabled = on
			end
		end
	end
	local _, yaw = root.CFrame:ToOrientation()
	local ground = pos.Y - DragonRoles.rootHeight(hum.HipHeight, root.Size.Y, hum.RigType == Enum.HumanoidRigType.R6)
	ground += v.lift
	local base = CFrame.new(pos.X, ground, pos.Z) * CFrame.Angles(0, yaw, 0)
	-- galop : pattes en diagonale, léger roulis du corps
	local amp = if airborne then 0 else math.clamp(v.speed / 22, 0, 1)
	v.gait += dt * (1.2 + v.speed * 0.07)
	local bob = math.abs(math.sin(v.gait * math.pi * 2)) * 0.18 * amp
	if v.chain then
		v.gait += dt * 0.25 -- ondule aussi à l'arrêt
		local rootPart = v.model:FindFirstChild("RootPart") :: BasePart?
		local rootCf = if rootPart then rootPart.CFrame else v.model:GetPivot()
		local seatAt = v.model:GetPivot():PointToObjectSpace(rootCf * poseSerpent(v, v.chain, rootCf))
		base *= CFrame.new(0, v.offset.Y - v.back, 0) * CFrame.new(-seatAt)
	else
		base *= CFrame.new(-v.offset.X, bob, -v.offset.Z) * CFrame.Angles(
			math.sin(v.gait * math.pi * 2) * 0.035 * amp,
			0,
			0
		)
	end
	-- lot 3 : en vol, la monture s'incline dans les virages autour du point d'assise (le cavalier reste droit)
	v.roulis = Inclinaison.suivante(
		v.roulis,
		v.cap,
		yaw,
		dt,
		airborne,
		if enVol then Vol.RoulisMax else Inclinaison.MAX_MONTURE
	)
	v.cap = yaw
	local tangage = 0
	if animLocal then
		v.roulis, tangage = VolFx.inclinaison() -- vol local : roulis et tangage du modèle de vol
	end
	local seatY = ground + v.offset.Y + bob
	local assise = CFrame.new(pos.X, seatY, pos.Z) * CFrame.Angles(0, yaw, 0)
	local incline = if math.abs(v.roulis) > 0.002 or math.abs(tangage) > 0.002
		then CFrame.Angles(tangage, 0, v.roulis)
		else CFrame.identity
	if incline ~= CFrame.identity then
		base = assise * incline * assise:Inverse() * base
	end
	v.model:PivotTo(base)
	v.feet.WorldCFrame = CFrame.new(pos.X, ground - v.lift + 0.3, pos.Z)
	v.dust.Rate = if airborne then 0 else 26 * amp * GraphicsProfile.get().particles
	if v.air and not airborne then
		v.dust:Emit(math.floor(22 * GraphicsProfile.get().particles)) -- atterrissage lourd
	end
	v.air = airborne
	for _, leg in v.legs do
		if amp > 0.02 then
			local a = math.sin((v.gait + leg.phase) * math.pi * 2) * leg.amount * amp
			leg.bone.Transform *= CFrame.Angles(a, 0, 0)
		end
	end
	v.saddle:PivotTo(assise * incline)
	-- V324 (point 14) : pattes repliées, tête vers l'intérieur du virage, queue selon l'effort ; vent, lignes de vitesse
	-- et sillage élémentaire pour le joueur local (Controllers/VolSpectacle ; réglages Effets visuels / Réduire)
	local vitesseFx, elanFx = v.speed, 40
	if p == lp then
		vitesseFx, elanFx = VolFx.effort()
	else
		local e = p:GetAttribute("VolElan")
		elanFx = if type(e) == "number" then e else 40
	end
	if not v.chain then
		VolSpectacle.animerCorps(
			v.corps,
			v.legs :: any,
			if enVol then stage else nil,
			v.roulis,
			tangage,
			math.clamp(vitesseFx / math.max(1, elanFx), 0, 1),
			dt,
			now
		)
	end
	if p == lp then
		VolSpectacle.majLocal(enVol, vitesseFx, elanFx, root, v.model.PrimaryPart, v.element)
	end
end

local STAT_LOOK: { [string]: { text: string, color: Color3 } } = {
	strength = { text = "Force", color = Color3.fromRGB(255, 110, 70) },
	speed = { text = "Vitesse", color = Color3.fromRGB(80, 200, 255) },
	luck = { text = "Chance", color = Color3.fromRGB(120, 255, 120) },
}
local COMPANION_LONG: { [string]: number } = { Petit = 6, Moyen = 6.6, DemiGrand = 7.2, Grand = 7.9, Gros = 8.8 }
local UP = Vector3.yAxis
local sol = RaycastParams.new()
sol.FilterType = Enum.RaycastFilterType.Exclude
sol.RespectCanCollide = true

-- Bonus visible : étiquette au-dessus du compagnon, lumière et étincelles de la couleur de la statistique donnée.
local function companionMarks(model: Model, sp: any, mutation: string, long: number)
	local look = STAT_LOOK[GameConfig.Companions.Stat[sp.archetype] or "luck"] or STAT_LOOK.luck
	local value =
		DragonRoles.companionValue(Catalog.rarityRank(sp.rarity), Catalog.mutationRank(mutation), GameConfig.Companions)
	local root = model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")
	if not root then
		return
	end
	local gui = Instance.new("BillboardGui")
	gui.Name = "BonusCompagnon"
	gui.Size = UDim2.fromOffset(130, 26) -- taille fixe : énorme de près en studs
	gui.StudsOffsetWorldSpace = Vector3.new(0, long * 0.55, 0)
	gui.MaxDistance = 60
	gui.LightInfluence = 0
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.TextColor3 = look.color
	local pct = string.gsub(string.format("%.1f", value * 100), "%.0$", "")
	label.Text = string.format("%s +%s %%", look.text, (string.gsub(pct, "%.", ","))) -- « 7,5 % », comme dans les menus
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 2.5
	stroke.Color = Color3.fromRGB(25, 20, 45)
	stroke.Parent = label
	label.Parent = gui
	gui.Parent = root
	local profile = GraphicsProfile.get()
	if profile.lights then
		local light = Instance.new("PointLight")
		light.Color = look.color
		light.Range = 9
		light.Brightness = 0.7
		light.Parent = root
	end
	local att = Instance.new("Attachment")
	att.Parent = root
	local pe = Instance.new("ParticleEmitter")
	pe.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	pe.Color = ColorSequence.new(look.color)
	pe.LightEmission = 0.8
	pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.45), NumberSequenceKeypoint.new(1, 0) })
	pe.Lifetime = NumberRange.new(0.8, 1.4)
	pe.Speed = NumberRange.new(0.6, 1.6)
	pe.SpreadAngle = Vector2.new(180, 180)
	pe.Rate = 7 * profile.particles
	pe.Parent = att
end

-- Compagnons : volent derrière le joueur quand il avance, se posent à ses côtés quand il s'arrête.
local function updateCompanions(p: Player, dt: number, now: number, camPos: Vector3)
	local text = (p:GetAttribute("Compagnons") :: string?) or ""
	local char = p.Character
	local root = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local mine = companions[p]
	if not mine then
		mine = {}
		companions[p] = mine
	end
	local seen: { [string]: boolean } = {}
	if root and hum and text ~= "" and not hiddenFor(p, root, camPos) then
		local list = string.split(text, ";")
		local mounted = p:GetAttribute("Monture") ~= nil
		local feetY = root.Position.Y
			- DragonRoles.rootHeight(hum.HipHeight, root.Size.Y, hum.RigType == Enum.HumanoidRigType.R6)
		local still = (root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude < 1.5
			and hum.FloorMaterial ~= Enum.Material.Air
		local _, yaw = root.CFrame:ToOrientation()
		local face = CFrame.new(root.Position.X, 0, root.Position.Z) * CFrame.Angles(0, yaw, 0)
		for i, item in list do
			local f = string.split(item, "|")
			local sp = Catalog.Dragons[f[2]]
			if not sp then
				continue
			end
			seen[item] = true
			local c = mine[item]
			if not c then
				local model = ModelFactory.dragon(sp :: any, f[3], f[5] == "1")
				local body = model:FindFirstChild("Corps") :: BasePart?
				local s = if body then body.Size else model:GetExtentsSize()
				local long = COMPANION_LONG[f[4]] or 6.6
				model:ScaleTo(model:GetScale() * long / math.max(s.X, s.Y, s.Z))
				prepare(model)
				companionMarks(model, sp, f[3], long)
				model.Name = "Compagnon"
				model.Parent = folder()
				c = {
					key = item,
					model = model,
					pos = nil,
					stage = nil,
					seed = i * 1.7,
					long = long,
					legs = model:FindFirstChild("Cuisse.L", true) ~= nil,
					landing = 0,
					ground = nil,
					probe = 0,
					speed = 0,
				}
				mine[item] = c
			end
			-- place : à gauche, à droite, puis derrière ; plus écartés autour d'une grande monture
			local side = if i == 1 then -1 elseif i == 2 then 1 else 0
			local back = if i == 3 then (if mounted then 19 else 9) else (if mounted then 6 else 3.5)
			local spot = face * Vector3.new(side * (if mounted then 14 else 6.5), 0, back)
			local from = c.pos or (spot + UP * (feetY + 3))
			local onSpot = (Vector3.new(from.X, 0, from.Z) - spot).Magnitude < 2.5
			local land = still and onSpot and c.legs
			if land and now > c.probe then
				c.probe = now + 0.5
				sol.FilterDescendantsInstances = { folder(), char :: any }
				local hit = Workspace:Raycast(Vector3.new(from.X, feetY + 7, from.Z), Vector3.new(0, -16, 0), sol)
				c.ground = if hit then hit.Position.Y else nil
			end
			local down = if land and c.ground then 1 else 0
			c.landing += (down - c.landing) * (1 - math.exp(-dt * (if down == 1 then 3 else 6)))
			local hover = feetY + (if mounted then 4.5 else 2.6) + math.sin(now * 1.8 + c.seed) * 0.5
			local y = hover + ((c.ground or hover) - hover) * c.landing
			if (from - root.Position).Magnitude > 60 then
				from = spot + UP * hover -- téléportation du joueur : le compagnon le rejoint
			end
			local flat = Vector3.new(from.X, 0, from.Z):Lerp(spot, 1 - math.exp(-dt * 4.5))
			local moved = flat - Vector3.new(from.X, 0, from.Z)
			c.speed += (moved.Magnitude / math.max(dt, 1 / 240) - c.speed) * math.min(1, dt * 8)
			local nextPos = flat + UP * (from.Y + (y - from.Y) * (1 - math.exp(-dt * 6)))
			c.pos = nextPos
			local look = if c.speed > 3 and moved.Magnitude > 0.005 then moved.Unit else face.LookVector
			local want = CFrame.lookAlong(Vector3.zero, look)
			local rot = c.model:GetPivot().Rotation:Lerp(want, 1 - math.exp(-dt * 6))
			c.model:PivotTo(CFrame.new(nextPos) * rot)
			setStage(c, if c.landing > 0.6 then "Repos" else "Vol", 1)
		end
	end
	for item, c in mine do
		if not seen[item] then
			c.model:Destroy()
			mine[item] = nil
		end
	end
end

function MountFx.start()
	Players.PlayerRemoving:Connect(function(p)
		removeMount(p)
		local mine = companions[p]
		if mine then
			for _, c in mine do
				c.model:Destroy()
			end
		end
		companions[p] = nil
	end)
	-- PreSimulation : après l'Animator, pour ajouter le galop aux os des pattes.
	RunService.PreSimulation:Connect(function(dt)
		local cam = Workspace.CurrentCamera
		if not cam then
			return
		end
		local now = os.clock()
		for _, p in Players:GetPlayers() do
			updateMount(p, dt, cam.CFrame.Position)
			updateCompanions(p, dt, now, cam.CFrame.Position)
		end
	end)
end

return MountFx
