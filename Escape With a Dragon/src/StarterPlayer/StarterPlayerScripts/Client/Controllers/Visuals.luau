--!strict
-- Animation locale des créatures à partir des minuteries serveur (aucune position répliquée) :
-- dragons producteurs (perchoir -> vortex -> entonnoir -> perchoir), lézards, vortex, œufs rares.
-- Niveaux de détail : au-delà de FAR_DISTANCE les modèles sont masqués ; au-delà de MID_DISTANCE, mise à jour à 10 Hz.

local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local CollectionService = game:GetService("CollectionService")

local Shared = game.ReplicatedStorage.Shared
local Layout = require(Shared.Config.Layout)
local Catalog = require(Shared.Catalog)
local Lezards = require(Shared.Config.Lezards)
local ModelFactory = require(Shared.Util.ModelFactory)
local VortexFx = require(script.Parent.VortexFx)
local GraphicsProfile = require(script.Parent.GraphicsProfile)
local Champ = require(script.Parent.Champ)
local CreatureAnim = require(script.Parent.CreatureAnim)
local GameConfig = require(Shared.Config.GameConfig)
local DayNight = require(Shared.Logic.DayNight)
local ComportementDragon = require(Shared.Logic.ComportementDragon)
local Inclinaison = require(Shared.Logic.Inclinaison)

local Visuals = {}
Visuals.Settings = { hideOthers = false, reducedEffects = false }

local FAR_DISTANCE = GraphicsProfile.get().creatureFar -- 260 (téléphone) … 420 (PC)
local MID_DISTANCE = 180
local ANIM_FAR = GraphicsProfile.get().animFar -- LOD : squelettes figés au-delà (CQ V4, mesure 4 bases)
local LIZARD_FAR = math.min(FAR_DISTANCE, 180) -- les lézards (petits) disparaissent plus tôt

type DragonVis = {
	model: Model,
	species: string,
	mutation: string,
	orb: BasePart?,
	lastUpdate: number,
	stage: string?,
	animated: boolean,
	-- phase 3 : vie au perchoir (gestes, sommeil la nuit)
	geste: number, -- horloge du prochain geste
	graine: number, -- tirage stable : ce dragon dort-il la nuit ?
	boucleRepos: string?, -- « Repos » ou « Sommeil » en cours
	-- lot 2 : relation avec le propriétaire
	salut: number, -- horloge du dernier salut
	proprioLoin: boolean, -- le propriétaire était hors du rayon au dernier contrôle
	caresse: ProximityPrompt?, -- invite locale « Caresser » (dragons du joueur seulement, purement visuelle)
	-- lot 3 : inclinaison dans les virages
	cap: number,
	roulis: number,
}
local dragonVis: { [Instance]: DragonVis } = {}
local lizardVis: { [Instance]: Model } = {}

-- Phase 3, lot 2 : le dragon posé du joueur le salue quand il approche et se laisse caresser (invite locale,
-- aucun effet de jeu : rien n'est envoyé au serveur).
local function relation(v: DragonVis, root: BasePart, dispo: { [string]: any }, dort: boolean, frameClock: number)
	local perso = game.Players.LocalPlayer.Character
	local hrp = perso and perso:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not hrp then
		return
	end
	local d = (hrp.Position - root.Position).Magnitude
	if dispo.Salut and ComportementDragon.salue(d, v.proprioLoin, v.salut, frameClock, dort) then
		CreatureAnim.oneShot(v.model, "Salut")
		v.salut = frameClock
		v.geste = frameClock + ComportementDragon.delai(math.random())
	end
	v.proprioLoin = d > ComportementDragon.RAYON_SALUT
	if dispo.Caresse and not v.caresse then
		local p = Instance.new("ProximityPrompt")
		p.ActionText = "Caresser"
		p.ObjectText = (Catalog.Dragons[v.species] :: any).name or v.species
		p.KeyboardKeyCode = Enum.KeyCode.F -- E reste réservé aux œufs et aux bassins
		p.HoldDuration = 0
		p.MaxActivationDistance = 9
		p.RequiresLineOfSight = false
		p.Style = Enum.ProximityPromptStyle.Default
		p.Triggered:Connect(function()
			CreatureAnim.oneShot(v.model, "Caresse")
			v.geste = os.clock() + ComportementDragon.delai(math.random()) -- frameClock = os.clock() de l'image
		end)
		p.Parent = root
		v.caresse = p
	end
	if v.caresse then
		v.caresse.Enabled = not dort
	end
end
type LizardState = {
	phase: string?,
	orb: BasePart?,
	back: number, -- hauteur de pose de l'orbe (studs)
	temper: any,
	lastPos: Vector3?,
	lastT: number,
	speed: number,
	seed: number,
	yaw: number?,
	life: any,
}
local lizardState: { [Instance]: LizardState } = {}

-- Orbe « verre + cœur lumineux » (CQ V4 : une sphère Neon pleine éblouissait sous le bloom)
local function glassOrb(color: Color3, size: number): Part
	local orb = Instance.new("Part")
	orb.Name = "Orbe"
	orb.Shape = Enum.PartType.Ball
	orb.Size = Vector3.one * size
	orb.Material = Enum.Material.Glass
	orb.Transparency = 0.3
	orb.Reflectance = 0.15
	orb.Color = color
	orb.Anchored = true
	orb.CanCollide = false
	orb.CanQuery = false
	orb.CanTouch = false
	orb.CastShadow = false
	local core = orb:Clone()
	core.Name = "Coeur"
	core.Size = Vector3.one * size * 0.42
	core.Material = Enum.Material.Neon
	core.Transparency = 0
	core.Reflectance = 0
	core.Color = color:Lerp(Color3.new(1, 1, 1), 0.08) -- couleur d'élément lisible, pas de blanc saturé
	core.Anchored = false
	core.Massless = true
	local w = Instance.new("WeldConstraint")
	w.Part0, w.Part1 = orb, core
	w.Parent = core
	core.Parent = orb
	return orb
end

-- Étape d'animation d'un aller-retour (fraction f du trajet, voir tripPose).
-- Découpage d'un aller-retour (CQ V4) : décollage, vol vers le vortex, orbite, plané vers l'entonnoir,
-- atterrissage en arc, puis REPOS visible sur le perchoir (aucune téléportation : chaque étape part du point
-- où la précédente s'arrête, et le trajet suivant repart du perchoir).
local T_TAKEOFF, T_CLIMB, T_ORBIT, T_GLIDE, T_LAND = 0.08, 0.4, 0.5, 0.76, 0.88

local function tripStage(f: number, waiting: boolean): string
	if waiting or f <= 0.001 or f >= T_LAND then
		return "Repos"
	elseif f < T_TAKEOFF then
		return "Decollage"
	elseif f < T_ORBIT then
		return "Vol"
	elseif f < T_GLIDE then
		return "Plane"
	end
	return "Atterrissage"
end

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

local function bezier(a: Vector3, b: Vector3, c: Vector3, t: number): Vector3
	return a:Lerp(b, t):Lerp(b:Lerp(c, t), t)
end

-- Position du dragon pour une fraction f du trajet.
local function tripPose(baseIndex: number, perch: Vector3, f: number): (Vector3, Vector3, boolean)
	local vortex = Layout.toWorld(baseIndex, Layout.Local.Vortex)
	local funnel = Layout.toWorld(baseIndex, Layout.Local.Funnel + Vector3.new(0, 6, 0))
	local up = perch + Vector3.new(0, 14, 0)
	local swirl = vortex + Vector3.new(0, -6, 0)
	if f < T_TAKEOFF then
		local t = f / T_TAKEOFF
		return perch:Lerp(up, t * t), vortex, false
	elseif f < T_CLIMB then
		local t = (f - T_TAKEOFF) / (T_CLIMB - T_TAKEOFF)
		return bezier(up, (up + vortex) / 2 + Vector3.new(0, 20, 0), swirl, t), vortex, false
	elseif f < T_ORBIT then
		local a = (f - T_CLIMB) / (T_ORBIT - T_CLIMB) * math.pi * 2
		return swirl + Vector3.new(math.cos(a) * 8, 0, math.sin(a) * 8) - Vector3.new(8, 0, 0),
			swirl + Vector3.new(math.cos(a + 0.4) * 8, 0, math.sin(a + 0.4) * 8) - Vector3.new(8, 0, 0),
			true
	elseif f < T_GLIDE then
		local t = (f - T_ORBIT) / (T_GLIDE - T_ORBIT)
		return bezier(swirl, (swirl + funnel) / 2 + Vector3.new(10, 0, 0), funnel, t), funnel, true
	elseif f < T_LAND then
		-- atterrissage en arc (remontée puis descente douce sur le perchoir)
		local t = (f - T_GLIDE) / (T_LAND - T_GLIDE)
		local e = 1 - (1 - t) * (1 - t)
		return bezier(funnel, (funnel + perch) / 2 + Vector3.new(0, 8, 0), perch, e), perch + (perch - funnel), false
	end
	return perch, perch + (perch - funnel), false
end

-- Emplacements occupables de chaque base, relevés deux fois par seconde : parcourir tous les objets des bases à chaque
-- image coûtait plus cher que les dragons eux-mêmes.
type BaseVue = { base: Instance, index: number, slots: { BasePart } }
local bases: { BaseVue } = {}
local basesClock = -1
local function releverBases(clock: number)
	if clock - basesClock < 0.5 then
		return
	end
	basesClock = clock
	table.clear(bases)
	for _, base in (Workspace:WaitForChild("Monde")):GetChildren() do
		local index = tonumber(string.match(base.Name, "^Base(%d+)$"))
		if index then
			local slots: { BasePart } = {}
			for _, s in base:GetChildren() do
				if s:IsA("BasePart") and s:GetAttribute("DragonSpecies") then
					table.insert(slots, s)
				end
			end
			table.insert(bases, { base = base, index = index, slots = slots })
		end
	end
end

local function updateDragons(now: number, camPos: Vector3, frameClock: number)
	local dn = GameConfig.DayNight
	local nuit = DayNight.forced(
		DayNight.state(now, dn.CycleSeconds, dn.DaySeconds),
		game.ReplicatedStorage:GetAttribute("AdminCycle")
	).isNight
	for slot, vis in dragonVis do
		local species = slot:GetAttribute("DragonSpecies")
		if not slot.Parent or species ~= vis.species or slot:GetAttribute("Mutation") ~= vis.mutation then
			vis.model:Destroy()
			dragonVis[slot] = nil
		end
	end
	for _, vue in bases do
		local base, baseIndex = vue.base, vue.index
		local mine = base:GetAttribute("OwnerUserId") == game.Players.LocalPlayer.UserId
		for _, slot in vue.slots do
			local species = slot:GetAttribute("DragonSpecies") :: string?
			if not species then
				continue
			end
			local vis = dragonVis[slot]
			if not vis then
				local data = Catalog.Dragons[species]
				if not data then
					continue
				end
				local model = ModelFactory.dragon(data :: any, slot:GetAttribute("Mutation") :: string?)
				model.Parent = folder()
				vis = {
					model = model,
					species = species,
					mutation = slot:GetAttribute("Mutation") :: string,
					orb = nil,
					lastUpdate = 0,
					stage = nil,
					animated = CreatureAnim.has(model),
					geste = frameClock + ComportementDragon.delai(math.random()),
					graine = math.random(),
					boucleRepos = nil,
					salut = -math.huge,
					proprioLoin = true,
					caresse = nil,
					cap = 0,
					roulis = 0,
				}
				dragonVis[slot] = vis
			end
			local v = vis :: DragonVis
			local perch = slot.Position + Vector3.new(0, slot.Size.X / 2 + 1, 0)
			local dist = (perch - camPos).Magnitude
			local hidden = dist > FAR_DISTANCE or (Visuals.Settings.hideOthers and not mine)
			if hidden then
				if v.model.Parent then
					v.model.Parent = nil
				end
				continue
			elseif not v.model.Parent then
				v.model.Parent = folder()
			end
			local root = v.model.PrimaryPart :: BasePart
			local visible = Champ.visible(root.Position)
			local fige = false -- phase 3 : squelette en pause, aucune animation ne peut démarrer
			if v.animated then
				local far = not visible
					or dist > ANIM_FAR
					or not Champ.animee(v.model, (root.Position - camPos).Magnitude, v.stage == "Repos")
				CreatureAnim.setPaused(v.model, far)
				fige = far
				if far then
					v.stage = nil -- l'animation d'étape reprendra en se rapprochant
					v.boucleRepos = nil
				end
			end
			local ecoule = frameClock - v.lastUpdate
			if (dist > MID_DISTANCE and ecoule < 0.1) or (not visible and ecoule < Champ.HORS_CHAMP) then
				continue
			end
			v.lastUpdate = frameClock
			local start = slot:GetAttribute("TripStart") :: number? or now
			local dur = slot:GetAttribute("TripDuration") :: number? or 8
			local f = math.clamp((now - start) / dur, 0, 0.999)
			if slot:GetAttribute("Waiting") then
				f = 0
			end
			local pos, look, carrying = tripPose(baseIndex, perch, f)
			-- animation Blender adaptée à l'étape du trajet (gestes de transition en surimpression)
			local stage = tripStage(f, slot:GetAttribute("Waiting") == true)
			-- (pendant la pause, une boucle demandée serait ignorée puis jamais relancée : on attend le retour)
			if v.animated and not fige and stage ~= v.stage then
				v.boucleRepos = nil
				if stage == "Decollage" then
					CreatureAnim.oneShot(v.model, "Decollage")
					CreatureAnim.loop(v.model, "Vol")
				elseif stage == "Atterrissage" then
					CreatureAnim.oneShot(v.model, "Atterrissage")
					CreatureAnim.loop(v.model, "Repos", nil, 0.6)
					v.boucleRepos = "Repos"
					v.geste = frameClock + ComportementDragon.delai(math.random()) -- pas de geste juste après le dépôt
				elseif stage ~= "Repos" then
					CreatureAnim.loop(v.model, stage)
				end
				v.stage = stage
			end
			-- phase 3 : posé, le dragon vit (sommeil la nuit pour une partie d'entre eux, gestes calmes sinon)
			if v.animated and not fige and stage == "Repos" then
				local dispo = CreatureAnim.dispo(v.model)
				local voulu = ComportementDragon.boucle(dispo, nuit, v.graine)
				if voulu ~= v.boucleRepos then
					CreatureAnim.loop(v.model, voulu, nil, 0.8)
					v.boucleRepos = voulu
				end
				if mine then
					relation(v, root, dispo, voulu == "Sommeil", frameClock)
				end
				if voulu == "Repos" and frameClock >= v.geste then
					local g = ComportementDragon.geste(dispo, math.random(), CreatureAnim.gestes(v.model))
					if g then
						CreatureAnim.oneShot(v.model, g)
					end
					v.geste = frameClock + ComportementDragon.delai(math.random())
				end
			end
			local dir = look - pos
			local cf = if dir.Magnitude > 0.1
				then CFrame.lookAt(pos, pos + Vector3.new(dir.X, dir.Y * 0.3, dir.Z))
				else CFrame.new(pos)
			-- léger roulis vertical en vol (les ailes battent via l'animation ; plus marqué sans animation)
			if f > 0.02 and f < 0.98 and (not v.animated or stage == "Vol") then
				cf += Vector3.new(0, math.sin(now * 8) * (if v.animated then 0.15 else 0.4), 0)
			end
			-- lot 3 : s'incline dans les virages (tour du vortex surtout), revient à plat posé
			local _, cap = cf:ToOrientation()
			v.roulis = Inclinaison.suivante(v.roulis, v.cap, cap, ecoule, f > 0.02 and f < 0.98)
			v.cap = cap
			if math.abs(v.roulis) > 0.002 then
				cf *= CFrame.Angles(0, 0, v.roulis)
			end
			v.model:PivotTo(cf)
			if carrying and not v.orb then
				local orb = glassOrb(
					ModelFactory.ElementColors[(Catalog.Dragons[species] :: any).element] or Color3.new(1, 1, 1),
					1.4
				)
				orb.Parent = v.model
				v.orb = orb
				if v.animated then
					CreatureAnim.oneShot(v.model, "Collecte", 1.2, 0.65) -- phase 3 : saisit l'orbe au vortex
				end
			elseif not carrying and v.orb then
				if v.animated then
					CreatureAnim.oneShot(v.model, "Depot", 1.2, 0.65) -- phase 3 : lâche l'orbe dans l'entonnoir
				end
				(v.orb :: BasePart):Destroy()
				v.orb = nil
			end
			if v.orb then
				(v.orb :: BasePart).CFrame = cf * CFrame.new(0, -1.2, -2.2)
			end
		end
	end
end

-- longueur de foulée relative (les animations sont faites pour un lézard non agrandi)
local STRIDE = ModelFactory.LizardScale
local ORB_BACK = 0.6 -- hauteur du dos / hauteur de la boîte englobante (crêtes comprises)

-- CQ V5 — circulation des lézards (repère local de la base, la vente est vers -Z) :
-- chaque lézard a SON couloir rectiligne : sa place d'attente sur la « ligne de départ » devant le réceptacle
-- et SA case sur le comptoir de vente, à la même abscisse. Couloirs espacés de 4,4 studs (lézard ~3 x 7) :
-- aucun couloir ne croise un autre, personne d'autre n'emprunte le sien.
local LANE_STEP = 4.4
local function laneX(i: number): number
	local side = if i % 2 == 0 then -1 else 1
	local k = ((i - 1) // 2) % 5
	return side * (LANE_STEP / 2 + k * LANE_STEP)
end
local function parkSlot(i: number): Vector3
	local row = (i - 1) // 10 -- au-delà de 10 lézards : rangée suivante, décalée d'un demi-couloir
	return Vector3.new(laneX(i) + row * LANE_STEP / 2, 0, Layout.Local.Collector.Z - 6 + row * 7.5)
end
local function sellPoint(i: number): Vector3
	local row = (i - 1) // 10
	return Vector3.new(laneX(i) + row * LANE_STEP / 2, 0, Layout.Local.SellZone.Z + 7)
end

-- CQ V5 — personnalité des lézards, superposée aux animations (on modifie la pose de REPOS des os,
-- l'Animator ajoute ses pistes par-dessus) : respiration, tête curieuse, queue qui ondule, clignements.
-- Axes mesurés sur le squelette v4 : X = hausser/baisser, Y = tourner, Z = incliner ; paupière : Z.
type Life = { bones: { [string]: Bone }, rest: { [string]: CFrame }, blinkAt: number, blinkEnd: number }
local LIFE_BONES = { "Torse", "Cou", "Tete", "Queue1", "Queue2", "Queue3", "Paupiere.L", "Paupiere.R" }

local function lifeOf(m: Model): Life?
	local bones, rest = {}, {}
	for _, d in m:GetDescendants() do
		if d:IsA("Bone") and table.find(LIFE_BONES, d.Name) then
			bones[d.Name] = d
			rest[d.Name] = d.CFrame
		end
	end
	if not bones.Tete then
		return nil
	end
	return { bones = bones, rest = rest, blinkAt = Workspace:GetServerTimeNow() + math.random() * 3, blinkEnd = 0 }
end

local function setBone(l: Life, name: string, rot: CFrame)
	local b = l.bones[name]
	if b then
		b.CFrame = l.rest[name] * rot
	end
end

-- tempérament par morphologie (PROVISOIRE) : regard (amplitude, vitesse), hochement, queue (amplitude, vitesse),
-- roulis du corps en marche. Le caméléon est lent et chaloupé, l'anolis hoche la tête, la salamandre ondule.
type Temper = { look: number, lookV: number, nod: number, tail: number, tailV: number, roll: number }
local CALM: Temper = { look = 1, lookV = 1, nod = 1, tail = 1, tailV = 1, roll = 0 }
local TEMPER: { [string]: Temper } = {
	Gecko = { look = 1.2, lookV = 1.3, nod = 1, tail = 1.2, tailV = 1.2, roll = 0.02 },
	Varan = { look = 0.9, lookV = 0.7, nod = 0.7, tail = 1.3, tailV = 0.8, roll = 0.05 },
	Cameleon = { look = 1.3, lookV = 0.45, nod = 0.6, tail = 0.25, tailV = 0.5, roll = 0.12 },
	Iguane = { look = 0.6, lookV = 0.6, nod = 1.8, tail = 1, tailV = 0.7, roll = 0.03 },
	Moloch = { look = 0.6, lookV = 0.8, nod = 0.6, tail = 0.5, tailV = 0.8, roll = 0.08 },
	Scinque = { look = 1, lookV = 1.5, nod = 0.6, tail = 1.7, tailV = 1.3, roll = 0 },
	Heloderme = { look = 0.7, lookV = 0.5, nod = 0.6, tail = 0.6, tailV = 0.6, roll = 0.1 },
	Uromastyx = { look = 0.8, lookV = 0.8, nod = 0.8, tail = 0.5, tailV = 0.9, roll = 0.06 },
	Anolis = { look = 1.3, lookV = 1.6, nod = 2.6, tail = 1.1, tailV = 1.4, roll = 0 },
	Salamandre = { look = 0.8, lookV = 0.7, nod = 0.7, tail = 1.8, tailV = 0.8, roll = 0.04 },
	Basilic = { look = 1.1, lookV = 1.2, nod = 1.2, tail = 1.1, tailV = 1.2, roll = 0 },
	Collerette = { look = 1.1, lookV = 1, nod = 1.4, tail = 1, tailV = 1, roll = 0.02 },
}

local function lizardLife(l: Life, now: number, seed: number, moving: boolean, temper: Temper)
	local busy = if moving then 1 else 0
	-- respiration (plus rapide en marche)
	local br = math.sin(now * (2.2 + busy * 1.6) + seed)
	setBone(l, "Torse", CFrame.Angles(br * 0.035, 0, busy * math.sin(now * 5 + seed) * temper.roll))
	-- tête : à l'arrêt elle regarde autour (deux fréquences = mouvement peu répétitif), en marche elle suit le pas
	local look = if moving
		then math.sin(now * 3 + seed) * 0.08
		else (
			math.sin(now * 0.55 * temper.lookV + seed) * 0.45
			+ math.sin(now * 1.7 * temper.lookV + seed * 2.1) * 0.12
		) * temper.look
	local nod = if moving then math.sin(now * 6 + seed) * 0.05 else math.sin(now * 0.9 + seed * 1.3) * 0.12 - br * 0.02
	nod *= temper.nod
	local tilt = if moving then 0 else math.sin(now * 0.33 + seed * 0.7) * 0.18
	setBone(l, "Cou", CFrame.Angles(nod * 0.6, look * 0.6, tilt * 0.4))
	setBone(l, "Tete", CFrame.Angles(nod * 0.4, look * 0.4, tilt * 0.6))
	-- queue : onde qui se propage de la base à la pointe
	local amp = (if moving then 0.28 else 0.16) * temper.tail
	local w = (if moving then 5 else 1.5) * temper.tailV
	for k = 1, 3 do
		setBone(l, "Queue" .. k, CFrame.Angles(0, math.sin(now * w - k * 0.8 + seed) * amp, 0))
	end
	-- clignements (parfois double)
	if now >= l.blinkAt then
		l.blinkEnd = now + 0.16
		l.blinkAt = now + (if math.random() < 0.15 then 0.3 else 2 + math.random() * 4)
	end
	local close = 0
	if now < l.blinkEnd then
		close = math.sin(math.pi * (1 - (l.blinkEnd - now) / 0.16))
	end
	setBone(l, "Paupiere.L", CFrame.Angles(0, 0, close * 1.8))
	setBone(l, "Paupiere.R", CFrame.Angles(0, 0, close * 1.8))
end

local function bezier3(p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, t: number): Vector3
	local u = 1 - t
	return p0 * (u * u * u) + p1 * (3 * u * u * t) + p2 * (3 * u * t * t) + p3 * (t * t * t)
end

local function updateLizards(now: number, camPos: Vector3)
	for obj, model in lizardVis do
		if not obj.Parent then
			model:Destroy()
			lizardVis[obj] = nil
			lizardState[obj] = nil
		end
	end
	for _, vue in bases do
		local base, baseIndex = vue.base, vue.index
		local workers = base:FindFirstChild("Travailleurs")
		if not workers then
			continue
		end
		-- CQ V5 : circulation sans chevauchement (purement visuelle, durées serveur inchangées).
		-- Chaque lézard a SA place d'attente devant le réceptacle et devant l'estrade (2 arcs de 5),
		-- l'aller vers la vente emprunte la voie droite, le retour la voie gauche (2 sous-voies chacune).
		local list = workers:GetChildren()
		table.sort(list, function(x, y)
			return x.Name < y.Name
		end)
		local o = Layout.Bases[baseIndex]
		local recs = {}
		for i, obj in list do
			local model = lizardVis[obj]
			if not model then
				local sp = Catalog.Lizards[obj:GetAttribute("Species") :: string]
				if not sp then
					continue
				end
				local m = ModelFactory.lizard(sp :: any, Catalog.rarityColor(sp.rarity))
				m.Parent = folder()
				lizardVis[obj] = m
				model = m
			end
			local m = model :: Model
			local ldist = (o.Position - camPos).Magnitude
			if ldist > LIZARD_FAR then
				m.Parent = nil
				continue
			elseif not m.Parent then
				m.Parent = folder()
			end
			local phase = obj:GetAttribute("Phase") :: string?
			local start = obj:GetAttribute("PhaseStart") :: number? or now
			local dur = math.max(0.1, obj:GetAttribute("PhaseDuration") :: number? or 1)
			local t = math.clamp((now - start) / dur, 0, 1)
			local st = lizardState[obj]
			if not st then
				local id = obj:GetAttribute("Species") :: string
				local dims, spec = Lezards[id], Catalog.Lizards[id]
				st = {
					phase = nil,
					orb = nil,
					back = if dims and m:FindFirstChild("Corps")
						then dims.dos * ModelFactory.LizardScale + 0.5
						else m:GetExtentsSize().Y * ORB_BACK + 0.3,
					temper = TEMPER[if spec then spec.archetype else ""] or CALM,
					lastPos = nil,
					lastT = now,
					speed = 0,
					seed = i * 1.7,
				}
				lizardState[obj] = st
			end
			local s = st :: LizardState
			local visible = not s.lastPos or Champ.visible(s.lastPos)
			local pause = not visible
				or ldist > ANIM_FAR
				or not Champ.animee(m, ((s.lastPos or o.Position) - camPos).Magnitude, s.speed < 0.6)
			CreatureAnim.setPaused(m, pause)
			if not visible and now - s.lastT < Champ.HORS_CHAMP then
				continue
			end
			local park = parkSlot(i)
			local localPos: Vector3, localLook: Vector3
			if phase == "Waiting" or phase == nil then
				localPos = park
				localLook = park + Vector3.new(0, 0, 4) -- attend tourné vers le réceptacle
			else
				local toSell = phase == "ToSell"
				local sp = sellPoint(i)
				local p0, p3 = if toSell then park else sp, if toSell then sp else park
				local p1, p2 = p0:Lerp(p3, 1 / 3), p0:Lerp(p3, 2 / 3)
				-- départ échelonné (les lézards lancés ensemble ne roulent pas en convoi superposé)
				local delay = 0
				local tt = math.clamp((t - delay) / (1 - delay), 0, 1)
				local e = tt * tt * (3 - 2 * tt) * 0.35 + tt * 0.65 -- départ et arrivée en douceur
				localPos = bezier3(p0, p1, p2, p3, e)
				localLook = bezier3(p0, p1, p2, p3, math.min(1, e + 0.03))
				if (localLook - localPos).Magnitude < 0.05 then
					localLook = if toSell then Vector3.new(localPos.X, 0, localPos.Z - 1) else Vector3.new(0, 0, park.Z)
				end
			end
			table.insert(
				recs,
				{ m = m, s = s, pos = localPos, look = localLook, phase = phase, i = i, vif = not pause }
			)
		end
		for _, r in recs do
			local m, s, phase = r.m :: Model, r.s :: LizardState, r.phase
			local dtc = math.max(1 / 240, now - s.lastT)
			local localPos = r.pos
			local localLook = r.look
			-- vitesse réelle mesurée (cadence des pattes = déplacement : pas de glissement)
			local dtl = dtc
			local world = o:PointToWorldSpace(Vector3.new(localPos.X, 0, localPos.Z)) + Vector3.new(0, 0.6, 0)
			local inst = if s.lastPos then (world - (s.lastPos :: Vector3)).Magnitude / dtl else 0
			s.speed = s.speed + (math.min(inst, 40) - s.speed) * math.min(1, dtl * 6)
			s.lastPos, s.lastT = world, now
			local animated = CreatureAnim.has(m)
			if phase ~= s.phase then
				if phase == "ToSell" then
					CreatureAnim.oneShot(m, "Recolte")
				elseif s.phase == "ToSell" then
					CreatureAnim.oneShot(m, "Vente")
				end
				s.phase = phase
			end
			local personal = 0.85 + (s.seed % 0.3) -- chaque lézard respire à son rythme
			if s.speed < 0.6 then
				CreatureAnim.loop(m, "Repos", personal)
			elseif phase == "ToSell" then
				CreatureAnim.loop(m, "Transport", math.clamp(s.speed / (5 * STRIDE), 0.5, 2))
			elseif s.speed > 9 then
				CreatureAnim.loop(m, "Course", math.clamp(s.speed / (12 * STRIDE), 0.6, 2))
			else
				CreatureAnim.loop(m, "Marche", math.clamp(s.speed / (5 * STRIDE), 0.5, 2))
			end
			-- orbe porté sur le dos pendant le trajet vers la vente
			if phase == "ToSell" and not s.orb then
				local orb = glassOrb(Color3.fromRGB(255, 205, 90), 1.1)
				orb.Parent = m
				s.orb = orb
			elseif phase ~= "ToSell" and s.orb then
				(s.orb :: BasePart):Destroy()
				s.orb = nil
			end
			local hop = if animated then 0 else math.abs(math.sin(now * 10)) * 0.15
			local lookW = o:PointToWorldSpace(Vector3.new(localLook.X, 0, localLook.Z)) + Vector3.new(0, 0.6, 0)
			-- orientation lissée (max ~300°/s) : les demi-tours se font en pivotant, jamais d'un coup
			local want = lookW - world
			local wantYaw = if want.Magnitude > 0.01 then math.atan2(-want.X, -want.Z) else (s.yaw or 0)
			local yaw = s.yaw or wantYaw
			local dyaw = (wantYaw - yaw + math.pi) % (2 * math.pi) - math.pi
			local maxStep = math.rad(300) * dtl
			yaw += math.clamp(dyaw, -maxStep, maxStep)
			s.yaw = yaw
			local cf = CFrame.new(world + Vector3.new(0, hop, 0)) * CFrame.Angles(0, yaw, 0)
			if s.speed < 0.6 then
				-- à l'arrêt : léger balancement du corps (la tête fait l'essentiel, voir lizardLife)
				cf *= CFrame.Angles(0, math.sin(now * 0.7 + s.seed) * 0.08, 0)
			end
			m:PivotTo(cf)
			if r.vif and (world - camPos).Magnitude < 70 then -- détails (regard, paupières) invisibles de plus loin
				if s.life == nil then
					s.life = lifeOf(m) or false
				end
				if s.life then
					lizardLife(s.life :: Life, now, s.seed, s.speed >= 0.6, s.temper)
				end
			end
			if s.orb then
				-- CQ V4 : posée sur le dos (la boîte englobante inclut crêtes et épines)
				(s.orb :: BasePart).CFrame = cf * CFrame.new(0, s.back, 0.35)
			end
		end
	end
end

local function updateBases(dt: number, now: number, camPos: Vector3)
	-- Tornade magique : évolue à chaque Rebirth (VortexFx + Shared/Config/VortexStages)
	VortexFx.update(dt, now, camPos, Visuals.Settings.reducedEffects)
	-- vibration des œufs rares (sauvages ou portés)
	if not Visuals.Settings.reducedEffects then
		for _, d in CollectionService:GetTagged("OeufRare") do
			if d:IsA("BasePart") and d.Anchored then
				local k = (d:GetAttribute("Shake") :: number) * 0.01
				d.CFrame = d.CFrame * CFrame.Angles(math.sin(now * 30) * k, 0, math.cos(now * 27) * k)
			end
		end
	end
end

function Visuals.start()
	local acc = 0
	RunService.RenderStepped:Connect(function(dt)
		local cam = Workspace.CurrentCamera
		if not cam or not Workspace:FindFirstChild("Monde") then
			return
		end
		local now = Workspace:GetServerTimeNow()
		local clock = os.clock()
		Champ.image(clock)
		releverBases(clock)
		updateDragons(now, cam.CFrame.Position, clock)
		updateLizards(now, cam.CFrame.Position)
		acc += dt
		if acc > 0.05 then
			updateBases(acc, now, cam.CFrame.Position)
			acc = 0
		end
	end)
end

return Visuals
