--!strict
-- Œufs sauvages, gardiens et incubation.
-- - Le CONTENU d'un œuf (rareté, taille, espèce, mutation) est tiré par le serveur à l'apparition et ne change plus.
--   Conséquence : une éclosion accélérée payante n'achète que du TEMPS, jamais un résultat aléatoire.
-- - Un gardien repère un porteur d'œuf dans SON biome, puis le poursuit jusqu'à l'ENTRÉE DU VILLAGE (phase 7,
--   correction validée) à travers les biomes précédents. Hors de son biome, sa vitesse est plafonnée
--   (GameConfig.Guardian.OutsideBiomeSpeedFactor × vitesse du joueur sans œuf).
-- - Au village, l'œuf est « en sécurité » mais reste DANS LES MAINS du joueur : il doit rejoindre SA base et le
--   poser volontairement dans un incubateur libre (invite de proximité, distance vérifiée serveur). Aucune incubation
--   automatique. Déconnexion ou mort avec un œuf en sécurité : l'œuf va dans l'inventaire (jamais perdu).
-- - Rattrapé : l'œuf tombe, revient au nid après DropReturnSeconds, le joueur est étourdi brièvement.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local PathfindingService = game:GetService("PathfindingService")
local CollectionService = game:GetService("CollectionService")

local Shared = game.ReplicatedStorage.Shared
local GameConfig = require(Shared.Config.GameConfig)
local Layout = require(Shared.Config.Layout)
local Catalog = require(Shared.Catalog)
local WeightedRoll = require(Shared.Logic.WeightedRoll)
local Economy = require(Shared.Logic.Economy)
local Incubation = require(Shared.Logic.Incubation)
local Assistance = require(Shared.Logic.Assistance)
local EggFamilies = require(Shared.Logic.EggFamilies)
local GuardianHit = require(Shared.Logic.GuardianHit)
local GuardianChase = require(Shared.Logic.GuardianChase)
local Guardians = require(Shared.Config.Guardians)
local DayNight = require(Shared.Logic.DayNight)
local Build = require(Shared.Util.Build)
local Net = require(Shared.Net)
local Session = require(script.Parent.Session)
local Guard = require(script.Parent.Guard)
local MoveWatchService = require(script.Parent.MoveWatchService)
local MoveCheck = require(Shared.Logic.MoveCheck)
local Vol = require(Shared.Config.Vol)
local Espace = require(Shared.Config.Espace)
local VolMonture = require(Shared.Logic.VolMonture)
local BaseService = require(script.Parent.BaseService)
local DataService = require(script.Parent.DataService)
local DayNightService = require(script.Parent.DayNightService)
local WorldBuilder = require(script.Parent.Parent.World.WorldBuilder)

local EggService = {}
EggService.Caught = Instance.new("BindableEvent") -- (player) rattrapé par un gardien
local rng = Random.new()

export type EggContent = { eggId: string, rarity: string, size: string, species: string, mutation: string }
type NestState = {
	biome: number,
	nest: number,
	part: BasePart,
	content: EggContent?,
	model: BasePart?,
	respawnAt: number,
}
type GuardianState = {
	biome: number,
	part: BasePart,
	home: Vector3,
	target: Player?,
	extra: boolean, -- renfort : deuxième voleur (ou plus) dans le même biome, retiré une fois revenu au nid
	path: { Vector3 },
	pathAt: number,
	speed: number,
	wakeUntil: number, -- CQ V5 : rugissement de réveil, immobile et inoffensif (avance laissée au voleur)
	outsideSince: number?, -- refonte V2 : début de la poursuite hors de son biome (variante « endurance »)
	-- §0.5 : gardien volant
	air: string?, -- "sol" | "decollage" | "vol" | "atterrissage" (nil = sol)
	airT: number?, -- secondes dans l'état aérien
	hauteDepuis: number?, -- horloge depuis laquelle la cible est hors de portée au sol
	basseDepuis: number?, -- horloge depuis laquelle la cible est posée ou basse
	hauteurCible: number?,
	sondeAt: number?,
	evitement: Vector3?, -- direction d'évitement retenue (rayons)
	evitementAt: number?,
}

local nests: { NestState } = {}
local guardians: { GuardianState } = {}
local carried: {
	[Player]: {
		content: EggContent,
		nest: NestState,
		model: BasePart,
		secured: boolean,
		pickedAt: number?,
		fromZ: number?,
		checked: boolean?,
	},
} =
	{}

-- Tirage complet du contenu d'un œuf de biome.
function EggService.rollContent(eggId: string): EggContent?
	local egg = Catalog.Eggs[eggId]
	if not egg then
		return nil
	end
	local rarities = {}
	for r, w in egg.rarityWeights do
		table.insert(rarities, { id = r, weight = w })
	end
	table.sort(rarities, function(a, b)
		return Catalog.rarityRank(a.id) < Catalog.rarityRank(b.id)
	end)
	local rarity = WeightedRoll.pick(rarities, rng:NextNumber()) :: string
	local sizes = {}
	for _, s in Catalog.SizeList do
		table.insert(sizes, { id = s.id, weight = s.spawnPercent })
	end
	local size = WeightedRoll.pick(sizes, rng:NextNumber()) :: string
	-- Espèce : priorité aux dragons natifs du biome, sinon toute espèce de cette rareté
	local pool, fallback = {}, {}
	for _, d in Catalog.DragonList do
		if d.rarity == rarity then
			table.insert(fallback, { id = d.id, weight = 1 })
			if d.homeBiome == egg.biome then
				table.insert(pool, { id = d.id, weight = 1 })
			end
		end
	end
	local species = WeightedRoll.pick(if #pool > 0 then pool else fallback, rng:NextNumber()) :: string
	local mutation = "Normal"
	local u = rng:NextNumber() * 100
	local acc = 0
	for i = #Catalog.MutationList, 2, -1 do -- de la plus rare à la plus commune
		local m = Catalog.MutationList[i]
		acc += m.naturalChancePercent or 0
		if u < acc then
			mutation = m.id
			break
		end
	end
	return { eggId = eggId, rarity = rarity, size = size, species = species, mutation = mutation }
end

-- CQ V5 : effet ambiant discret propre à chaque famille (une seule émission légère par œuf)
-- couleur, vitesse, accélération (gravité/flottement), taille, émission lumineuse
local FAMILY_FX: { [string]: { color: Color3, speed: number, accel: Vector3, size: number, light: number } } = {
	Feu = { color = Color3.fromRGB(255, 140, 40), speed = 1.5, accel = Vector3.new(0, 3, 0), size = 0.22, light = 1 },
	Glace = {
		color = Color3.fromRGB(200, 235, 255),
		speed = 0.6,
		accel = Vector3.new(0, -1.2, 0),
		size = 0.2,
		light = 0.4,
	},
	Nature = {
		color = Color3.fromRGB(140, 220, 90),
		speed = 0.8,
		accel = Vector3.new(0, -0.8, 0),
		size = 0.25,
		light = 0,
	},
	Electricite = { color = Color3.fromRGB(255, 235, 90), speed = 4, accel = Vector3.zero, size = 0.14, light = 1 },
	Cristal = {
		color = Color3.fromRGB(240, 170, 255),
		speed = 0.4,
		accel = Vector3.new(0, 0.6, 0),
		size = 0.2,
		light = 0.8,
	},
	Lumiere = {
		color = Color3.fromRGB(255, 230, 150),
		speed = 0.6,
		accel = Vector3.new(0, 1.2, 0),
		size = 0.22,
		light = 1,
	},
	Tenebres = {
		color = Color3.fromRGB(150, 70, 210),
		speed = 0.5,
		accel = Vector3.new(0, 0.8, 0),
		size = 0.35,
		light = 0.2,
	},
	Cosmique = { color = Color3.fromRGB(190, 170, 255), speed = 0.3, accel = Vector3.zero, size = 0.16, light = 1 },
}

local function familyFx(egg: BasePart, family: string)
	local fx = FAMILY_FX[family]
	if not fx then
		return
	end
	local p = Instance.new("ParticleEmitter")
	p.Name = "EffetFamille"
	p.Shape = Enum.ParticleEmitterShape.Sphere
	p.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface
	p.Color = ColorSequence.new(fx.color)
	p.LightEmission = fx.light
	p.Rate = 3
	p.Lifetime = NumberRange.new(1.2, 2)
	p.Speed = NumberRange.new(fx.speed * 0.5, fx.speed)
	p.Acceleration = fx.accel
	p.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.2, fx.size),
		NumberSequenceKeypoint.new(1, 0),
	})
	p.Transparency = NumberSequence.new(0.2, 1)
	p.Rotation = NumberRange.new(0, 360)
	p.RotSpeed = NumberRange.new(-60, 60)
	p.Parent = egg
end

-- cf : point au sol sous l'œuf (le bas de la coquille y repose), orientation monde
local function eggVisual(content: EggContent, cf: CFrame, parent: Instance, hauteur: number?): BasePart
	local size = Catalog.Sizes[content.size]
	-- CQ V5 : modèle de la famille du biome (8 familles, Assets.Oeufs), à l'échelle de la taille (5 tailles)
	local family = EggFamilies.ofBiome(string.sub(content.eggId, 5))
	local height = hauteur or EggFamilies.height(size.incubationT)
	local assets = game.ReplicatedStorage:FindFirstChild("Assets")
	local folder = assets and assets:FindFirstChild("Oeufs")
	local src = folder and folder:FindFirstChild(family)
	local mesh = src and src:FindFirstChildWhichIsA("MeshPart", true)
	local egg: BasePart
	if mesh then
		local m = (mesh :: MeshPart):Clone()
		m.Size = m.Size * (height / m.Size.Y)
		m.Anchored = true
		m.CFrame = cf * CFrame.new(0, height / 2, 0) * CFrame.Angles(0, rng:NextNumber(0, 2 * math.pi), 0)
		m.Name = "Oeuf"
		m.Parent = parent
		egg = m
	else
		local scale = height / 1.3
		egg = Build.shape(
			parent,
			"Oeuf",
			Enum.PartType.Ball,
			Vector3.new(scale, height, scale),
			cf * CFrame.new(0, height / 2, 0),
			Catalog.rarityColor(content.rarity),
			Enum.Material.SmoothPlastic
		)
	end
	egg.CanCollide = false
	egg.CanTouch = false
	egg:SetAttribute("Family", family)
	familyFx(egg, family)
	egg:SetAttribute("Rarity", content.rarity)
	egg:SetAttribute("Size", content.size)
	local rank = Catalog.rarityRank(content.rarity)
	if rank >= 3 then -- Épique+ : lumière, particules, vibration (animée côté client)
		Build.light(egg, Catalog.rarityColor(content.rarity), 10 + rank * 2, 1 + rank * 0.2)
		local p = Instance.new("ParticleEmitter")
		p.Color = ColorSequence.new(Catalog.rarityColor(content.rarity))
		p.LightEmission = 1
		p.Rate = 4 + rank * 2
		p.Lifetime = NumberRange.new(0.6, 1.2)
		p.Speed = NumberRange.new(1, 3)
		p.Size = NumberSequence.new(0.4, 0)
		p.Parent = egg
		egg:SetAttribute("Shake", rank)
		CollectionService:AddTag(egg, "OeufRare")
	end
	-- Phase 7 : mutation visible en exploration (nid et œuf porté) — halo et étincelles de la couleur de la mutation
	if content.mutation and content.mutation ~= "Normal" then
		local mc = Catalog.mutationColor(content.mutation)
		egg:SetAttribute("Mutation", content.mutation)
		local aura = Instance.new("ParticleEmitter")
		aura.Name = "AuraMutation"
		aura.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		aura.Color = ColorSequence.new(mc)
		aura.LightEmission = 1
		aura.Rate = 8
		aura.Lifetime = NumberRange.new(0.8, 1.4)
		aura.Speed = NumberRange.new(0.6, 1.4)
		aura.SpreadAngle = Vector2.new(180, 180)
		aura.Size = NumberSequence.new(0.45, 0)
		aura.Parent = egg
		local hl = Instance.new("Highlight")
		hl.Name = "HaloMutation"
		hl.FillTransparency = 1
		hl.OutlineColor = mc
		hl.OutlineTransparency = 0.2
		hl.DepthMode = Enum.HighlightDepthMode.Occluded
		hl.Parent = egg
	end
	return egg
end

local function spawnNest(n: NestState)
	if n.model then
		n.model:Destroy()
		n.model = nil
	end
	local biome = Catalog.Biomes[n.biome]
	local content = EggService.rollContent("Oeuf" .. biome.id)
	if not content then
		return
	end
	n.content = content
	-- le nid est un cylindre couché : dessus = position + demi-épaisseur (axe X local)
	local top = n.part.Position + Vector3.new(0, n.part.Size.X / 2, 0)
	local model = eggVisual(content, CFrame.new(top), n.part.Parent :: Instance)
	n.model = model
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Voler l'œuf"
	prompt.ObjectText = Session.rarityName(content.rarity)
		.. " · "
		.. Catalog.Sizes[content.size].name
		.. (if content.mutation ~= "Normal" then " · ✦ " .. Catalog.Mutations[content.mutation].name else "")
	prompt.HoldDuration = 0.6
	prompt.MaxActivationDistance = 12
	prompt.RequiresLineOfSight = false
	-- CQ final phase 1 : de quoi calculer, CÔTÉ JOUEUR, l'indicateur Accessible / Risqué / Très difficile
	prompt:SetAttribute("OeufBiome", n.biome)
	prompt:SetAttribute("OeufNid", n.nest)
	prompt:SetAttribute("OeufTaille", content.size)
	prompt:SetAttribute("OeufTexte", prompt.ObjectText)
	prompt.Parent = model
	prompt.Triggered:Connect(function(player)
		EggService.pickUp(player, n)
	end)
	if Catalog.rarityRank(content.rarity) >= Catalog.rarityRank("Legendaire") then
		Session.notifyAll("RareEgg", `Œuf {Session.rarityName(content.rarity)} apparu : {biome.name} !`)
	end
end

-- Facteur de portage (Force comprise) : sert à la vitesse au sol ET à la vitesse de vol avec l'œuf (§0.5).
local function carryFactor(player: Player, content: EggContent): number
	local profile = Session.profile(player)
	if not profile then
		return 1
	end
	local v = Session.Volatile[player]
	local size = Catalog.Sizes[content.size]
	local e = GameConfig.Eggs
	local bal = GameConfig.Balance.Profiles[GameConfig.Balance.Active] or GameConfig.Balance.Profiles.Ancien
	local factor = Economy.carrySpeedFactorF(
		size.weightKg,
		Session.strength(profile) * (1 + (if v and v.mount then v.mount.strength else 0)),
		e.CarrySpeedPenaltyPerKg,
		e.MinCarrySpeedFactor,
		bal.CarryFloor[content.size] or 0, -- CQ V5 (F4) : ralentissement minimal selon la taille
		Session.upgradeLevel(profile, "Strength"),
		GameConfig.Upgrades.Strength.Max,
		bal.FloorStrengthRelief
	)
	return factor
end

local function carrySpeed(player: Player, content: EggContent): number
	if not Session.profile(player) then
		return GameConfig.Player.BaseWalkSpeed
	end
	return Session.freeSpeed(player) * carryFactor(player, content) -- monture comprise (bonus réduit avec un œuf)
end

-- §0.4 / §0.5 : vitesses de vol publiées sur le joueur (attributs lus par le client et le contrôle des déplacements).
-- Le serveur seul les calcule : selle (Config/Vol.Selles), vitesse montée, poids de l'œuf atténué par la Force.
local VOL_ATTRIBUTS = { "VolPermis", "VolCroisiere", "VolElan", "VolMontee", "VolVirage", "VolAcceleration" }
function EggService.refreshFlight(player: Player)
	local v = Session.Volatile[player]
	local profile = Session.profile(player)
	if not v or not profile or not v.mount then
		for _, a in VOL_ATTRIBUTS do
			player:SetAttribute(a, nil)
		end
		player:SetAttribute("EnVol", nil)
		return
	end
	local c = carried[player]
	local selle = Vol.Selles[profile.saddle] or Vol.Selles[Vol.SelleParDefaut]
	if v.mount.bapteme then
		-- V253 : baptême de l'air, statistiques de la selle la plus lente quelle que soit la selle équipée
		selle = Vol.Selles[GameConfig.PremiereExperience.Bapteme.Selle] or Vol.Selles[Vol.SelleParDefaut]
	end
	if v.mount.selleVol then
		-- V256 : harnais d'apprenti du dragon de départ, statistiques de vol de la selle de cuir quelle que soit la selle possédée
		selle = Vol.Selles[v.mount.selleVol] or selle
	end
	if c and not Vol.Oeuf.Permis then
		player:SetAttribute("VolPermis", false)
		player:SetAttribute("EnVol", nil)
		return
	end
	local vit = VolMonture.vitesses(
		selle,
		Session.freeSpeed(player),
		if c then carryFactor(player, c.content) else nil,
		Vol.Oeuf,
		Vol.VitesseMax
	)
	player:SetAttribute("VolPermis", true)
	player:SetAttribute("VolCroisiere", math.floor(vit.croisiere * 10 + 0.5) / 10)
	player:SetAttribute("VolElan", math.floor(vit.elan * 10 + 0.5) / 10)
	player:SetAttribute("VolMontee", math.floor(vit.montee * 10 + 0.5) / 10)
	player:SetAttribute("VolVirage", selle.virage)
	player:SetAttribute("VolAcceleration", selle.acceleration)
end

-- Monter ou descendre avec un œuf en main change la vitesse de portage.
function EggService.refreshCarrySpeed(player: Player)
	local v = Session.Volatile[player]
	local c = carried[player]
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if v and c and hum and os.clock() >= v.stunnedUntil then
		hum.WalkSpeed = carrySpeed(player, c.content)
	end
	EggService.refreshFlight(player)
end

function EggService.pickUp(player: Player, n: NestState)
	local v = Session.Volatile[player]
	local char = player.Character
	local head = char and char:FindFirstChild("Head") :: BasePart?
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not v or not head or not hum or v.carryingEgg or not n.content or not n.model or DayNightService.IsNight then
		return
	end
	if (head.Position - n.model.Position).Magnitude > 16 then
		return -- validation de distance côté serveur
	end
	if v.mount and v.mount.bapteme then
		-- V253 : le baptême de l'air ne sert jamais à voler un œuf (zone limitée au village de toute façon)
		Session.notify(player, "Error", "Pas pendant ton baptême de l'air : atterris d'abord.")
		return
	end
	local content = n.content :: EggContent
	local model = n.model :: BasePart
	n.content, n.model = nil, nil
	n.respawnAt = math.huge
	local prompt = model:FindFirstChildOfClass("ProximityPrompt")
	if prompt then
		prompt:Destroy()
	end
	model.Anchored = false
	model.Massless = true
	model.CanQuery = false
	model.CFrame = head.CFrame * CFrame.new(0, 2.5 + model.Size.Y / 2, 0)
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = head
	weld.Part1 = model
	weld.Parent = model
	model.Parent = char
	carried[player] = {
		content = content,
		nest = n,
		model = model,
		secured = false,
		pickedAt = os.clock(), -- refonte V2 : contrôle serveur du temps de retour (MoveCheck)
		fromZ = n.part.Position.Z,
	}
	v.carryingEgg = content :: any
	hum.WalkSpeed = carrySpeed(player, content)
	player:SetAttribute("CarryingEgg", true)
	EggService.refreshFlight(player) -- §0.5 : le vol avec l'œuf est permis, plus lent
	Session.notify(player, "Warning", "Cours jusqu'au village ! Les gardiens te poursuivent.")
	Session.fact(player, "egg_stolen")
	Session.sync(player)
end

local function release(player: Player, delivered: boolean)
	local c = carried[player]
	if not c then
		return
	end
	carried[player] = nil
	if not delivered then
		Session.fact(player, "egg_lost")
	end
	local v = Session.Volatile[player]
	if v then
		v.carryingEgg = nil
		v.chasedBy = nil
	end
	player:SetAttribute("CarryingEgg", nil)
	local profile = Session.profile(player)
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if hum and profile then
		hum.WalkSpeed = Session.freeSpeed(player)
	end
	EggService.refreshFlight(player)
	if delivered then
		c.model:Destroy()
		c.nest.respawnAt = os.clock() + 20
	else
		-- l'œuf tombe puis revient au nid
		local dropCF = c.model.CFrame
		c.model:Destroy()
		local dropped =
			eggVisual(c.content, CFrame.new(dropCF.Position.X, 0.3, dropCF.Position.Z), c.nest.part.Parent :: Instance)
		task.delay(GameConfig.Eggs.DropReturnSeconds, function()
			dropped:Destroy()
			if not c.nest.model then
				c.nest.content = nil
				c.nest.respawnAt = 0 -- le nid se remplit au prochain tick (nouveau tirage)
			end
		end)
	end
end

-- Crée l'œuf dans le profil (inventaire). Appelé au dépôt dans un incubateur, ou en secours (déconnexion/mort
-- avec un œuf déjà en sécurité au village).
local function storeCarried(player: Player): string?
	local c = carried[player]
	local profile = Session.profile(player)
	if not c or not profile then
		return nil
	end
	local uid = DataService.newUid(profile)
	profile.eggs[uid] = {
		eggId = c.content.eggId,
		rarity = c.content.rarity,
		size = c.content.size,
		species = c.content.species, -- caché au client jusqu'à l'éclosion
		mutation = c.content.mutation,
		rarityHint = c.content.rarity,
		state = "inventory",
	}
	Session.discover(profile, "eggs", c.content.eggId)
	profile.stats.eggsStolen += 1
	release(player, true)
	return uid
end

-- Entrée / sortie de la zone sécurisée du village avec un œuf dans les mains.
local function setSecured(player: Player, secured: boolean)
	local c = carried[player]
	if not c or c.secured == secured then
		return
	end
	if secured and not c.checked then
		-- Refonte V2 (phase 1) : un œuf rapporté plus vite que la vitesse maximale ne le permet (téléportation,
		-- vitesse modifiée) n'est pas accordé. Il retourne au nid ; aucune autre conséquence pour le joueur.
		c.checked = true
		local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if c.pickedAt and c.fromZ and root then
			local maxSpeed = math.max(carrySpeed(player, c.content), if hum then hum.WalkSpeed else 0)
			-- §0.5 : un retour en volant est permis ; le temps minimal suit la vitesse de vol avec l'œuf
			local volElan = player:GetAttribute("VolElan")
			if player:GetAttribute("VolPermis") == true and type(volElan) == "number" then
				maxSpeed = math.max(maxSpeed, volElan)
			end
			local distance = math.abs(root.Position.Z - c.fromZ)
			local elapsed = os.clock() - c.pickedAt
			if not MoveCheck.eggPlausible(distance, elapsed, maxSpeed) then
				MoveWatchService.report(
					player,
					"œuf rapporté trop vite",
					string.format(
						"%.0f studs en %.1f s (minimum %.1f s à %.1f studs/s)",
						distance,
						elapsed,
						MoveCheck.minEggSeconds(distance, maxSpeed),
						maxSpeed
					)
				)
				Session.notify(player, "Warning", "L'œuf n'a pas pu être mis en sécurité : il retourne à son nid.")
				release(player, false)
				return
			end
		end
	end
	c.secured = secured
	player:SetAttribute("EggSecured", secured or nil)
	if secured then
		local p = Session.profile(player)
		if p then
			p.stats.eggsSecured = (p.stats.eggsSecured or 0) + 1
		end
		Session.fact(player, "egg_secured")
		Session.notify(
			player,
			"Reward",
			`Œuf {Session.rarityName(c.content.rarity)} en sécurité ! Rapporte-le à ta base et pose-le dans un incubateur.`
		)
	else
		Session.notify(player, "Warning", "Tu ressors du village avec l'œuf : le gardien peut te poursuivre !")
	end
end

-- Abandon de l'œuf porté : s'il était en sécurité au village il va dans l'inventaire, sinon il retourne au nid.
local function dropOrKeep(player: Player)
	local c = carried[player]
	if c and c.secured then
		storeCarried(player)
		if player.Parent then
			Session.sync(player)
		end
	else
		release(player, false)
	end
end

-- ===== Incubation =====
local function effective(a: number, b: number): number
	local dn = GameConfig.DayNight
	return DayNight.effectiveSeconds(a, b, dn.CycleSeconds, dn.DaySeconds, dn.NightIncubationMult)
end

local function usedIncubators(profile: any): { [number]: boolean }
	local used = {}
	for _, other in profile.eggs do
		if other.state == "incubating" then
			used[other.incubator] = true
		end
	end
	return used
end

local function startIncubation(player: Player, e: any, i: number)
	local times = Catalog.Incubation[e.rarity]
	local required = Incubation.duration(times.small, times.big, Catalog.Sizes[e.size].incubationT)
	-- bonus d'Index « vitesse d'incubation »
	local profile = Session.profile(player) :: any
	required = math.max(1, math.floor(required / (1 + Session.indexBonus(profile).incubation)))
	-- premier œuf du profil : il n'attend jamais plus que la durée prévue (PROVISOIRE, GameConfig). Refonte V2 : ne
	-- dépend plus d'une étape du tutoriel (valable aussi pour un joueur qui ignore l'aide).
	if Assistance.firstEggFast(profile.stats.eggsHatched or 0) then
		required = math.min(required, GameConfig.Eggs.TutorialIncubationSeconds)
	end
	local now = os.time()
	e.state = "incubating"
	e.incubator = i
	e.startedAt = now
	e.required = required
	e.readyAt = Incubation.readyAt(now, required, effective)
	EggService.refreshIncubators(player)
	Session.fact(player, "egg_incubated")
	Session.sync(player)
end

-- Incubateur libre de SA base le plus proche du joueur, à portée (vérification serveur).
local function nearbyFreeIncubator(player: Player, profile: any): number?
	local base = BaseService.baseOf(player)
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not base or not root then
		return nil
	end
	local used = usedIncubators(profile)
	local best, bestD = nil :: number?, GameConfig.Eggs.IncubatorReach
	for i, part in base.incubators do
		local d = (part.Position - root.Position).Magnitude
		if not used[i] and d <= bestD then
			best, bestD = i, d
		end
	end
	return best
end

-- Dépôt VOLONTAIRE d'un œuf de l'inventaire (bouton « Incuber ») : il faut être près d'un incubateur libre de sa base.
function EggService.placeEgg(player: Player, uid: string)
	local profile = Session.profile(player)
	local e = profile and profile.eggs[uid]
	if not profile or not e or e.state ~= "inventory" then
		return
	end
	local i = nearbyFreeIncubator(player, profile)
	if not i then
		Session.notify(player, "Info", "Approche-toi d'un incubateur libre de ta base pour y poser l'œuf.")
		return
	end
	startIncubation(player, e, i)
end

-- Invite « Poser l'œuf » d'un incubateur : l'œuf porté en sécurité, sinon le premier œuf de l'inventaire.
function EggService.useIncubator(player: Player, ownerBase: number, i: number)
	local v = Session.Volatile[player]
	local profile = Session.profile(player)
	if not v or not profile then
		return
	end
	if v.baseIndex ~= ownerBase then
		Session.notify(player, "Error", "Ce n'est pas ta base : pose l'œuf dans un incubateur de TA base.")
		return
	end
	-- incubateur occupé par un de ses œufs : éclosion s'il est prêt, sinon temps restant
	for _, e in profile.eggs do
		if e.state == "incubating" and e.incubator == i then
			if EggService.hatchReady(player) == 0 then
				local left = math.max(0, (e.readyAt or 0) - os.time())
				Session.notify(player, "Info", `Incubation en cours : encore {left // 60} min {left % 60} s.`)
			end
			return
		end
	end
	if nearbyFreeIncubator(player, profile) ~= i then
		Session.notify(player, "Info", "Approche-toi de cet incubateur.")
		return
	end
	local c = carried[player]
	local uid: string?
	if c then
		if not c.secured then
			return
		end
		uid = storeCarried(player)
	else
		for id, e in profile.eggs do
			if e.state == "inventory" then
				uid = id
				break
			end
		end
	end
	local e = uid and profile.eggs[uid]
	if not e then
		Session.notify(player, "Info", "Tu n'as aucun œuf à incuber.")
		return
	end
	startIncubation(player, e, i)
	Session.notify(player, "Reward", "Œuf posé : l'incubation commence !")
end

-- Œuf visible sous la cloche de l'incubateur (CQ phase 7 : il disparaissait une fois posé). Même modèle que dans la
-- nature, réduit pour tenir sous la cloche en gardant l'écart entre les 5 tailles. Recréé seulement si l'œuf change.
local function showIncubating(part: BasePart, uid: string?, e: any)
	if part:GetAttribute("OeufUid") == uid then
		return
	end
	part:SetAttribute("OeufUid", uid)
	local old = part:FindFirstChild("Oeuf")
	if old then
		old:Destroy()
	end
	if uid then
		local h = EggFamilies.incubatorHeight(Catalog.Sizes[e.size].incubationT)
		eggVisual(e, CFrame.new(part.Position + Vector3.new(0, 0.3, 0)), part, h)
	end
end

function EggService.refreshIncubators(player: Player)
	local base, profile = BaseService.baseOf(player), Session.profile(player)
	if not base or not profile then
		return
	end
	for i, part in base.incubators do
		part:SetAttribute("ReadyAt", nil)
		part:SetAttribute("EggRarity", nil)
		local prompt = part:FindFirstChild("PoserOeuf") :: ProximityPrompt?
		local action = "Poser l'œuf"
		local shown: string?, egg: any = nil, nil
		for uid, e in profile.eggs do
			if e.state == "incubating" and e.incubator == i then
				shown, egg = uid, e
				part:SetAttribute("ReadyAt", e.readyAt)
				part:SetAttribute("EggRarity", e.rarity)
				action = "Éclore / voir l'incubation"
			end
		end
		showIncubating(part, shown, egg)
		if prompt then
			prompt.ActionText = action
		end
	end
end

function EggService.hatchReady(player: Player): number
	local profile = Session.profile(player)
	if not profile then
		return 0
	end
	local now = os.time()
	local hatched = 0
	for uid, e in profile.eggs do
		if e.state == "incubating" then
			local _, done = Incubation.progress(e.startedAt, now, e.required, effective)
			if done then
				local nouveau = not profile.index.dragons[e.species]
				local dragonUid = BaseService.createDragon(profile, e.species, e.size, e.mutation)
				if dragonUid then
					profile.eggs[uid] = nil
					hatched += 1
					-- Cinématique d'éclosion côté client : uniquement de l'affichage, le dragon est déjà créé ici.
					local rec = profile.dragons[dragonUid]
					profile.stats.eggsHatched = (profile.stats.eggsHatched or 0) + 1
					Session.fact(player, "egg_hatched")
					local ProductionService = require(script.Parent.ProductionService) :: any
					Net.event("HatchReveal"):FireClient(player, {
						species = e.species,
						size = e.size,
						mutation = e.mutation,
						power = rec.power,
						orbValue = ProductionService.orbValue(rec),
						index = hatched,
						uid = dragonUid,
						slot = rec.slot,
						nouveau = nouveau,
						-- 2026-12-18 : même œuf que dans le nid et l'incubateur (famille du biome), affichage seulement
						famille = EggFamilies.ofBiome(string.sub(e.eggId or "", 5)),
					})
					local d = Catalog.Dragons[e.species]
					Session.notify(
						player,
						"Reward",
						`Éclosion : {d.name} ({Session.rarityName(d.rarity)}{if e.mutation ~= "Normal"
							then " · " .. e.mutation
							else ""}) !`
					)
				end
			end
		end
	end
	if hatched > 0 then
		-- (phase 7) plus de dépôt automatique : le joueur pose lui-même les œufs de l'inventaire
		EggService.refreshIncubators(player)
		BaseService.refreshSlots(player)
		Session.sync(player)
	end
	return hatched
end

-- ===== Gardiens =====
local function buildGuardian(biome: number): BasePart
	local theme = WorldBuilder.Themes[biome]
	local nest = WorldBuilder.Biomes[biome].nests[2]
	-- CQ V5 : hitbox = corps du gardien (le client cale le modèle sur cette longueur)
	local gc = GameConfig.Guardian
	local sx, sy, sz = GuardianHit.bodySize(biome, gc.BodyLength, gc.BodyLengthPerBiome)
	-- posé À CÔTÉ du nid, côté profond du biome (le voleur garde la route du village), tourné vers le chemin :
	-- il garde l'œuf sans le recouvrir et reste loin des crêtes. La boîte tournée a sa largeur (sx) le long de Z.
	local top = nest.Position + Vector3.new(0, nest.Size.X / 2, 0)
	local at = Vector3.new(top.X, top.Y + sy / 2, top.Z - (sx / 2 + nest.Size.Z / 2 + 5))
	local body = Build.part(
		WorldBuilder.Biomes[biome].model,
		"Gardien",
		Vector3.new(sx, sy, sz),
		CFrame.lookAt(at, Vector3.new(0, at.Y, at.Z)),
		theme.accent,
		Enum.Material.SmoothPlastic,
		{
			CanCollide = false,
			CanQuery = false,
		}
	)
	body:SetAttribute("Guardian", biome)
	-- CQ V4 : la boîte reste la hitbox serveur (poursuite inchangée) ; le client y attache un vrai dragon
	-- gardien animé (Controllers/GuardianFx). Elle n'est réaffichée que si le modèle manque.
	body.Transparency = 1
	CollectionService:AddTag(body, "Gardien")
	local info = Guardians[biome]
	Build.billboard(
		body,
		if info then `{info.name} · {info.title}` else "Gardien · " .. Catalog.Biomes[biome].name,
		theme.accent,
		UDim2.fromOffset(320, 40),
		Vector3.new(0, sy * 0.9 + 4, 0)
	)
	return body
end

local function biomeBounds(biome: number): (number, number)
	local c = Layout.biomeCenter(biome)
	return c.Z + Layout.BiomeLength / 2, c.Z - Layout.BiomeLength / 2
end

local function newGuardian(biome: number, part: BasePart, extra: boolean): GuardianState
	return {
		biome = biome,
		part = part,
		home = part.Position,
		target = nil,
		extra = extra,
		path = {},
		pathAt = 0,
		wakeUntil = 0,
		speed = Economy.guardianSpeed(
			GameConfig.Guardian.BaseSpeed,
			(GameConfig.Balance.Profiles[GameConfig.Balance.Active] or GameConfig.Balance.Profiles.Ancien).GuardianSpeedPerBiome,
			biome
		),
	}
end

local function setTarget(g: GuardianState, player: Player?)
	local old = g.target
	if old == player then
		return
	end
	g.outsideSince = nil
	if old then
		local v = Session.Volatile[old]
		if v and v.chasedBy == g.biome then
			v.chasedBy = nil
		end
	end
	if player then
		g.wakeUntil = os.clock() + GameConfig.Guardian.WakeSeconds
		g.path, g.pathAt = {}, 0
	end
	g.target = player
	g.part:SetAttribute("Chasing", player ~= nil) -- le client joue le rugissement puis le vol
	-- V253 « game feel » : le voleur poursuivi reconnaît SON gardien (tension, vignette, « Échappé ! ») ; affichage seul
	g.part:SetAttribute("CibleId", if player then player.UserId else nil)
end

-- Renfort : même corps, même vitesse, même réveil que le gardien du biome, de l'autre côté du chemin.
local function spawnExtra(main: GuardianState, rank: number): GuardianState
	local body = main.part:Clone()
	body.Name = "GardienRenfort"
	body:SetAttribute("Chasing", nil)
	body:SetAttribute("CibleId", nil)
	local side = if rank % 2 == 1 then -1 else 1
	local at = Vector3.new(main.home.X * side, main.home.Y, main.home.Z - (rank // 2) * main.part.Size.Z)
	body.CFrame = CFrame.lookAt(at, Vector3.new(0, at.Y, at.Z))
	body.Parent = main.part.Parent
	return newGuardian(main.biome, body, true)
end

-- Un gardien par voleur (règle pure : GuardianChase.assign) ; les renforts revenus au nid disparaissent.
local function assignGuardians()
	for biome = 1, Layout.BiomeCount do
		local thieves = {}
		for player, c in carried do
			local r = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
			if r and GuardianChase.canAcquire(biome, c.nest.biome, Layout.biomeAt(r.Position)) then
				table.insert(thieves, player)
			end
		end
		local group, targets = {}, {}
		for _, g in guardians do
			if g.biome == biome then
				table.insert(group, g)
				table.insert(targets, g.target or false)
			end
		end
		if not GameConfig.Guardian.Reinforcements then
			-- un seul corps : le gardien principal du biome (les renforts éventuels rentrent au nid)
			local main: GuardianState? = nil
			for _, g in group do
				if not g.extra then
					main = g
				else
					setTarget(g, nil)
				end
			end
			if main then
				local dist = {}
				for i, player in thieves do
					local r = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
					dist[i] = if r then (r.Position - main.part.Position).Magnitude else math.huge
				end
				setTarget(main, GuardianChase.pickSingle(main.target, thieves, dist))
			end
			continue
		end
		local assigned, waiting = GuardianChase.assign(targets, thieves)
		for i, g in group do
			setTarget(g, assigned[i] or nil)
		end
		for k, player in waiting do
			local g = spawnExtra(group[1], #group + k - 1)
			table.insert(guardians, g)
			setTarget(g, player)
		end
	end
	for i = #guardians, 1, -1 do
		local g = guardians[i]
		if g.extra and not g.target and (g.part.Position - g.home).Magnitude < 1 then
			g.part:Destroy()
			table.remove(guardians, i)
		end
	end
end

-- ===== §0.5 : gardien volant (règle R5, Config/Vol.Gardien ; logique pure dans GuardianChase) =====
local VG = Vol.Gardien
local rayons = RaycastParams.new()
rayons.FilterType = Enum.RaycastFilterType.Exclude
rayons.RespectCanCollide = true

local function ignorer(): { Instance }
	local list: { Instance } = {}
	for _, pl in Players:GetPlayers() do
		if pl.Character then
			table.insert(list, pl.Character)
		end
	end
	local loc = workspace:FindFirstChild("VisuelsLocaux")
	if loc then
		table.insert(list, loc)
	end
	return list
end

-- Hauteur de la cible au-dessus du sol (studs, pieds du personnage) ; grande valeur au-dessus du vide.
local function hauteurAuSol(r: BasePart, hum: Humanoid?): number
	local list = ignorer()
	-- le personnage de la cible elle-même (joueur ou personnage de test) ne doit jamais servir de « sol »
	local modele = r:FindFirstAncestorOfClass("Model")
	if modele then
		table.insert(list, modele)
	end
	rayons.FilterDescendantsInstances = list
	local hit = workspace:Raycast(r.Position, Vector3.new(0, -400, 0), rayons)
	local pieds = r.Size.Y / 2 + (if hum then hum.HipHeight else 2)
	if not hit then
		return 400
	end
	return math.max(0, r.Position.Y - hit.Position.Y - pieds)
end

local function setAir(g: GuardianState, etat: string)
	if g.air ~= etat then
		g.air = etat
		g.airT = 0
		g.evitement = nil
		g.part:SetAttribute("EnVol", if etat == "sol" then nil else etat) -- le client déploie les ailes
	end
end

-- Limites d'un point en vol : couloir du biome (Config/Espace), fond de son biome, entrée du village, plafond.
local function borner(g: GuardianState, p: Vector3, minZ: number): Vector3
	local h = g.part.Size / 2
	local halfW = math.max(4, Espace.demiLargeur(p) - g.part.Size.X)
	local plafond = Espace.plafond(p) - VG.MargePlafond - h.Y
	return Vector3.new(
		math.clamp(p.X, -halfW, halfW),
		math.clamp(p.Y, g.home.Y, math.max(g.home.Y, plafond)),
		math.clamp(p.Z, minZ + 4, Layout.WildEntranceZ - 4)
	)
end

-- Déplacement 3D direct, avec évitement par lancers de rayons (pas de Pathfinding en l'air).
local function voler(g: GuardianState, goal: Vector3, speed: number, dt: number, minZ: number)
	local pos = g.part.Position
	local d = goal - pos
	if d.Magnitude < 0.3 then
		return
	end
	local dir = d.Unit
	local now = os.clock()
	if not g.evitementAt or now >= g.evitementAt then
		g.evitementAt = now + 0.15
		rayons.FilterDescendantsInstances = ignorer()
		local flat = Vector3.new(dir.X, 0, dir.Z)
		local side = if flat.Magnitude > 0.05 then flat.Unit:Cross(Vector3.yAxis) else Vector3.xAxis
		local cands: { Vector3 } = {
			dir,
			(dir + Vector3.yAxis).Unit,
			(dir - side * 0.9).Unit,
			(dir + side * 0.9).Unit,
			(dir + Vector3.yAxis * 2).Unit,
		}
		local list: { GuardianChase.Candidat } = {}
		local origine = pos + Vector3.new(0, g.part.Size.Y * 0.25, 0)
		for _, c in cands do
			local hit = workspace:Raycast(origine, c * VG.PorteeRayons, rayons)
			table.insert(list, { x = c.X, y = c.Y, z = c.Z, libre = if hit then hit.Distance else VG.PorteeRayons })
		end
		g.evitement = cands[GuardianChase.choisirDirection(list, dir.X, dir.Y, dir.Z, VG.PorteeRayons)]
	end
	local move = g.evitement or dir
	-- montée et descente limitées
	local step = move * math.min(d.Magnitude, speed * dt)
	local vy = math.clamp(step.Y, -VG.Montee * dt, VG.Montee * dt)
	local nextPos = borner(g, pos + Vector3.new(step.X, vy, step.Z), minZ)
	local look = Vector3.new(move.X, 0, move.Z)
	if look.Magnitude < 0.05 then
		look = g.part.CFrame.LookVector * Vector3.new(1, 0, 1)
	end
	g.part.CFrame = CFrame.lookAt(nextPos, nextPos + look.Unit)
end

local function stepGuardian(g: GuardianState, dt: number)
	local _, minZ = biomeBounds(g.biome)
	local best = g.target
	local goal: Vector3
	local now = os.clock()
	g.airT = (g.airT or 0) + dt
	if best then
		local r = best.Character and best.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if not r then
			return -- personnage retiré : la cible est libérée à la prochaine attribution
		end
		goal = r.Position
		local v = Session.Volatile[best]
		if v then
			v.chasedBy = g.biome
		end
		if now < g.wakeUntil then
			-- réveil : se tourne vers le voleur en rugissant, sans bouger ni attraper
			local pos = g.part.Position
			g.part.CFrame = CFrame.lookAt(pos, Vector3.new(goal.X, pos.Y, goal.Z))
			return
		end
		local lp = g.part.CFrame:PointToObjectSpace(r.Position)
		local h = g.part.Size / 2
		if
			GuardianHit.distanceToBox(lp.X, lp.Y, lp.Z, h.X, h.Y, h.Z) <= GameConfig.Guardian.CatchDistance
			and best:GetAttribute("AdminImmunite") ~= true -- Admin, places de test uniquement (test.immunite)
		then
			-- Rattrapé (au sol ou en vol : la capture est en 3D, boîte du corps)
			local hum0 = (best.Character :: Model):FindFirstChildOfClass("Humanoid")
			local enLAir = best:GetAttribute("EnVol") ~= nil or hauteurAuSol(r, hum0) > VG.HauteurDecollage
			release(best, false)
			EggService.Caught:Fire(best) -- renversé : le joueur tombe de sa monture
			if enLAir then
				-- §0.5 : chute contrôlée jusqu'au sol (client : Controllers/VolFx), jamais dans le vide
				best:SetAttribute("ChuteControlee", workspace:GetServerTimeNow())
			end
			g.part:SetAttribute("Capture", workspace:GetServerTimeNow()) -- le client joue la fente de capture
			if v then
				v.stunnedUntil = os.clock() + GameConfig.Eggs.CatchStunSeconds
			end
			-- CQ final phase 1 : fin de l'étourdissement connue du joueur (filet de sécurité de mobilité côté client)
			best:SetAttribute("EtourdiFin", workspace:GetServerTimeNow() + GameConfig.Eggs.CatchStunSeconds)
			local hum = (best.Character :: Model):FindFirstChildOfClass("Humanoid")
			if hum then
				hum.WalkSpeed = 0
				task.delay(GameConfig.Eggs.CatchStunSeconds, function()
					local profile = Session.profile(best)
					if hum.Parent and profile then
						-- s'il porte de nouveau un œuf (impossible en principe), vitesse de portage ; sinon vitesse libre
						hum.WalkSpeed = Session.freeSpeed(best)
						EggService.refreshCarrySpeed(best)
					end
				end)
			end
			Session.notify(best, "Error", "Rattrapé ! L'œuf retourne au nid.")
			setTarget(g, nil)
			return
		end
		-- §0.5 : décollage / atterrissage selon la hauteur de la cible (mesurée par le serveur)
		if VG.Actif then
			if not g.sondeAt or now >= g.sondeAt then
				g.sondeAt = now + 0.1
				local hum = (best.Character :: Model):FindFirstChildOfClass("Humanoid")
				g.hauteurCible = hauteurAuSol(r, hum)
			end
			local haut = (g.hauteurCible or 0) > VG.HauteurDecollage
			if haut then
				g.hauteDepuis = g.hauteDepuis or now
				g.basseDepuis = nil
			else
				g.basseDepuis = g.basseDepuis or now
				g.hauteDepuis = nil
			end
			local air = g.air or "sol"
			if
				air == "sol"
				and GuardianChase.doitDecoller(
					if g.hauteDepuis then now - g.hauteDepuis else nil,
					g.hauteurCible or 0,
					VG :: any
				)
			then
				setAir(g, "decollage")
			elseif
				(air == "vol" or air == "decollage")
				and GuardianChase.doitAtterrir(if g.basseDepuis then now - g.basseDepuis else nil, VG :: any)
			then
				setAir(g, "atterrissage")
			elseif air == "atterrissage" and haut and g.hauteDepuis and now - g.hauteDepuis >= VG.DelaiDecollage then
				setAir(g, "vol") -- la cible repart : il remonte sans se poser
			end
		end
		local air = g.air or "sol"
		if air ~= "sol" then
			local here = Layout.biomeAt(g.part.Position)
			local volCible = best:GetAttribute("VolCroisiere")
			local carrierAir = if type(volCible) == "number" then volCible else Session.freeSpeed(best)
			local ga = GuardianChase.airSpeed(g.speed, g.biome, here, carrierAir, VG :: any)
			local pos = g.part.Position
			local hb = g.part.Size.Y / 2
			if air == "decollage" then
				-- bond presque sur place, ailes déployées
				local flat = Vector3.new(goal.X - pos.X, 0, goal.Z - pos.Z)
				local horiz = if flat.Magnitude > 0.5 then flat.Unit * ga * 0.3 * dt else Vector3.zero
				local nextPos = borner(g, pos + horiz + Vector3.new(0, VG.Montee * dt, 0), minZ)
				g.part.CFrame = CFrame.lookAt(
					nextPos,
					nextPos + (if flat.Magnitude > 0.5 then flat.Unit else g.part.CFrame.LookVector)
				)
				if (g.airT or 0) >= VG.DureeDecollage then
					setAir(g, "vol")
				end
			elseif air == "vol" then
				local sol = g.home.Y - hb
				local y = GuardianChase.altitudeVisee(goal.Y, sol, Espace.plafond(goal), VG.MargePlafond, hb)
				voler(g, Vector3.new(goal.X, y, goal.Z), ga, dt, minZ)
			else -- atterrissage : descend vers le sol en continuant d'avancer
				local flat = Vector3.new(goal.X - pos.X, 0, goal.Z - pos.Z)
				local horiz = if flat.Magnitude > 0.5
					then flat.Unit * math.min(flat.Magnitude, ga * 0.5 * dt)
					else Vector3.zero
				local y = math.max(g.home.Y, pos.Y - VG.Montee * dt)
				local nextPos = borner(g, Vector3.new(pos.X + horiz.X, y, pos.Z + horiz.Z), minZ)
				g.part.CFrame = CFrame.lookAt(
					nextPos,
					nextPos + (if flat.Magnitude > 0.5 then flat.Unit else g.part.CFrame.LookVector)
				)
				if nextPos.Y <= g.home.Y + 0.05 and (g.airT or 0) >= VG.DureeAtterrissage then
					setAir(g, "sol")
					g.pathAt = 0 -- chemin au sol recalculé tout de suite
				end
			end
			if here ~= g.biome and not g.outsideSince then
				g.outsideSince = now
			end
			return
		end
		-- Recalcul de chemin périodique (contourne le décor)
		if os.clock() - g.pathAt > GameConfig.Guardian.PathRecomputeSeconds then
			g.pathAt = os.clock()
			local path = PathfindingService:CreatePath({ AgentRadius = 4, AgentHeight = 6, AgentCanJump = false })
			local ok = pcall(function()
				path:ComputeAsync(g.part.Position, goal)
			end)
			g.path = {}
			if ok and path.Status == Enum.PathStatus.Success then
				for i, wp in path:GetWaypoints() do
					if i > 1 then
						table.insert(g.path, wp.Position)
					end
				end
			end
		end
		if #g.path > 0 then
			goal = g.path[1]
			if
				(Vector3.new(goal.X, 0, goal.Z) - Vector3.new(g.part.Position.X, 0, g.part.Position.Z)).Magnitude < 2
			then
				table.remove(g.path, 1)
			end
		end
	else
		goal = g.home
		g.path = {}
		g.hauteDepuis, g.basseDepuis = nil, nil
		-- §0.5 : resté en l'air (cible perdue ou capturée en vol) : rentre en volant puis se pose au nid
		if g.part.Position.Y > g.home.Y + 0.05 then
			if g.air == nil or g.air == "sol" or g.air == "decollage" then
				setAir(g, "vol")
			end
			local pos = g.part.Position
			local flat = Vector3.new(g.home.X - pos.X, 0, g.home.Z - pos.Z)
			if flat.Magnitude < 3 then
				setAir(g, "atterrissage")
				local y = math.max(g.home.Y, pos.Y - VG.Montee * dt)
				g.part.CFrame = CFrame.lookAt(Vector3.new(pos.X, y, pos.Z), Vector3.new(0, y, pos.Z))
			else
				-- vole au-dessus du nid à son altitude actuelle (au plus), puis descend
				voler(
					g,
					Vector3.new(g.home.X, math.max(g.home.Y, pos.Y - 2), g.home.Z),
					g.speed * 0.6 * VG.FacteurAir,
					dt,
					minZ
				)
			end
			return
		elseif g.air and g.air ~= "sol" then
			setAir(g, "sol")
		end
	end
	local pos = g.part.Position
	local flat = Vector3.new(goal.X - pos.X, 0, goal.Z - pos.Z)
	if flat.Magnitude < 0.5 then
		if not best then
			-- revenu au nid : se retourne face au chemin
			g.part.CFrame = CFrame.lookAt(pos, Vector3.new(0, pos.Y, pos.Z))
		end
		return
	end
	local speed = if best then g.speed else g.speed * 0.6
	if best then
		-- hors de son biome : règle GameConfig.Guardian.OutsideRule (PROVISOIRE ; « actuelle » par défaut). Refonte V2 :
		-- les variantes ne s'essaient que dans Studio (attribut workspace « RegleGardien »), jamais appliquées seules.
		local GG = GameConfig.Guardian
		local here = Layout.biomeAt(pos)
		local rule = GG.OutsideRule
		local essai = workspace:GetAttribute("RegleGardien")
		if RunService:IsStudio() and type(essai) == "string" then
			rule = essai
		end
		if here == g.biome then
			g.outsideSince = nil
		elseif not g.outsideSince then
			g.outsideSince = os.clock()
		end
		local char = (best :: any).Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local bal = GameConfig.Balance.Profiles[GameConfig.Balance.Active] or GameConfig.Balance.Profiles.Ancien
		speed = GuardianChase.outsideSpeed(speed, g.biome, here, {
			rule = rule,
			freeSpeed = Session.freeSpeed(best),
			carrySpeed = if hum then hum.WalkSpeed else Session.freeSpeed(best),
			outsideFactor = GG.OutsideBiomeSpeedFactor,
			carryFactor = GG.OutsideCarryFactor,
			enduranceSeconds = GG.OutsideEnduranceSeconds,
			secondsOutside = if g.outsideSince then os.clock() - g.outsideSince else 0,
			speedOfBiome = function(k: number): number
				return Economy.guardianSpeed(GG.BaseSpeed, bal.GuardianSpeedPerBiome, k)
			end,
		})
	end
	local step = flat.Unit * math.min(flat.Magnitude, speed * dt)
	local nextPos = pos + step
	-- couloir : jamais à travers les falaises ; jamais dans le village ; jamais plus loin que le fond de son biome
	local halfW = Layout.BiomeWidth / 2 - g.part.Size.X
	nextPos = Vector3.new(
		math.clamp(nextPos.X, -halfW, halfW),
		pos.Y,
		math.clamp(nextPos.Z, minZ + 4, Layout.WildEntranceZ - 4)
	)
	g.part.CFrame = CFrame.lookAt(nextPos, nextPos + flat.Unit)
end

-- Nid (biome, numéro 1 à 3), pour les essais en Studio (StudioTestHook).
function EggService.nestAt(biome: number, index: number): NestState?
	for _, n in nests do
		if n.biome == biome and n.nest == index then
			return n
		end
	end
	return nil
end

-- Bilan d'un biome pour les essais (StudioTestHook « oeufs ») : état de chaque nid et porteurs. Invariant : un nid
-- est soit plein, soit porté par UN seul voleur, soit vide (œuf tombé qui revient, ou recharge) ; jamais deux à la fois.
function EggService.audit(biome: number): string
	local out = {}
	for _, n in nests do
		if n.biome == biome then
			local holders = 0
			for _, c in carried do
				if c.nest == n then
					holders += 1
				end
			end
			local state = if n.model then "plein" elseif holders > 0 then "porté" else "vide"
			table.insert(out, `nid{n.nest}={state}{if holders > 1 then "!DOUBLE" else ""}`)
			if n.model and holders > 0 then
				table.insert(out, "!DUPLIQUE")
			end
		end
	end
	local g = {}
	for _, gs in guardians do
		if gs.biome == biome then
			table.insert(g, `{gs.part.Name}->{if gs.target then gs.target.Name else "repos"}`)
		end
	end
	return table.concat(out, " ") .. " | gardiens " .. #g .. " : " .. table.concat(g, ", ")
end

-- Essais Studio (refonte V2, CQ phase 1) : remet le gardien du biome à son repaire, sans cible, et fait recharger tout
-- de suite les nids vides du biome. Appelé uniquement par StudioTestHook (jamais en jeu publié).
function EggService.testReset(biome: number)
	for _, g in guardians do
		if g.biome == biome then
			setTarget(g, nil)
			g.part.CFrame = CFrame.lookAt(g.home, Vector3.new(0, g.home.Y, g.home.Z))
		end
	end
	for _, n in nests do
		if n.biome == biome and not n.model then
			local held = false
			for _, c in carried do
				held = held or c.nest == n
			end
			if not held then
				n.content = nil
				n.respawnAt = 0
			end
		end
	end
end

-- Corps du gardien principal d'un biome (essais Studio : distance au voleur).
function EggService.testGuardianPart(biome: number): BasePart?
	for _, g in guardians do
		if g.biome == biome and not g.extra then
			return g.part
		end
	end
	return nil
end

-- Déconnexion simulée d'un voleur de test (même chemin que Players.PlayerRemoving).
function EggService.simulateLeave(player: any)
	dropOrKeep(player)
end

-- Fin d'un voleur de test (sans profil ni incubateur) : œuf sécurisé au village = livré (le nid se recharge),
-- sinon il tombe et revient au nid. Évite qu'un faux voleur garde un nid « porté » pour toujours.
function EggService.finishTestThief(player: any)
	local c = carried[player]
	if c then
		release(player, c.secured)
	end
end

-- ===== Démarrage =====
function EggService.start()
	for b, biome in WorldBuilder.Biomes do
		for n, nest in biome.nests do
			table.insert(nests, { biome = b, nest = n, part = nest, content = nil, model = nil, respawnAt = 0 })
		end
		local part = buildGuardian(b)
		table.insert(guardians, newGuardian(b, part, false))
	end

	-- Apparition des œufs (jour uniquement)
	task.spawn(function()
		while true do
			task.wait(1)
			if not DayNightService.IsNight then
				for _, n in nests do
					if not n.model and os.clock() >= n.respawnAt then
						n.respawnAt = math.huge
						spawnNest(n)
					end
				end
			end
		end
	end)

	-- Gardiens : seuls ceux qui ont une cible ou rentrent au nid bougent
	RunService.Heartbeat:Connect(function(dt)
		local active = next(carried) ~= nil
		for _, g in guardians do
			active = active or g.target ~= nil or g.extra
		end
		if active then
			assignGuardians()
		end
		for _, g in table.clone(guardians) do
			if g.target or (g.part.Position - g.home).Magnitude > 0.3 then
				stepGuardian(g, dt)
			end
		end
	end)

	-- Zone sécurisée : le porteur qui entre au village garde l'œuf en main (plus de poursuite) ; il le pose lui-même
	-- dans un incubateur de sa base. Ressortir vers la zone sauvage le rend de nouveau poursuivable.
	task.spawn(function()
		while true do
			task.wait(0.2)
			for player in carried do
				local r = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
				if not r or not player.Parent then
					dropOrKeep(player)
				else
					setSecured(player, r.Position.Z > Layout.WildEntranceZ)
				end
			end
		end
	end)

	-- Invites « Poser l'œuf » sur les incubateurs de chaque base (le serveur vérifie base, distance, place libre)
	for baseIndex, base in WorldBuilder.Bases do
		for i, part in base.incubators do
			local prompt = Instance.new("ProximityPrompt")
			prompt.Name = "PoserOeuf"
			prompt.ActionText = "Poser l'œuf"
			prompt.ObjectText = "Incubateur " .. i
			prompt.HoldDuration = 0.3
			prompt.MaxActivationDistance = GameConfig.Eggs.IncubatorReach
			prompt.RequiresLineOfSight = false
			prompt.Parent = part
			prompt.Triggered:Connect(function(player)
				EggService.useIncubator(player, baseIndex, i)
			end)
		end
	end

	-- AVANT la sauvegarde finale (DataService.Releasing) : un œuf déjà en sécurité au village est rangé dans
	-- l'inventaire. Avec PlayerRemoving, l'ordre n'était pas garanti et l'œuf pouvait manquer à la sauvegarde.
	DataService.Releasing.Event:Connect(dropOrKeep)
	Players.PlayerRemoving:Connect(dropOrKeep)
	DataService.Loaded.Event:Connect(function(player: Player)
		task.wait(1.5)
		EggService.refreshIncubators(player)
		player.CharacterRemoving:Connect(function()
			dropOrKeep(player)
		end)
	end)

	Guard.on("PlaceEgg", { { kind = "string", maxLen = 12 } }, function(player, uid: string)
		EggService.placeEgg(player, uid)
	end)
	Guard.on("HatchReady", {}, function(player)
		if EggService.hatchReady(player) == 0 then
			Session.notify(player, "Info", "Aucun œuf prêt")
		end
	end)
	-- (phase 7) une seule invite par incubateur (« Poser l'œuf » / « Éclore ») : voir EggService.useIncubator
end

return EggService
