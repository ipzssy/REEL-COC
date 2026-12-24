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
-- - V324 (brief §15) : rattrapé = impact court (recul, étourdissement bref, protection), l'œuf TOMBE au sol à l'endroit
--   de l'impact (sol valide le plus proche, Logic/Capture), le joueur reste dans la zone sauvage et peut le reprendre ;
--   le gardien va le chercher et le rapporte à son nid s'il l'atteint avant. Plus aucun renvoi : on retente sur place.
-- - V324 (brief §16) : état de poursuite UNIQUE publié sur le joueur (attribut « Poursuite » = biome du gardien qui le
--   cible), recalculé à chaque image : le client ne dépend plus d'événements ponctuels qu'il pourrait rater.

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
local CaptureCfg = require(Shared.Config.Capture)
local Capture = require(Shared.Logic.Capture)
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
	-- V324 §15 : œuf tombé à récupérer (recup) puis emporté vers le nid (portant)
	recup: Dropped?,
	recupDes: number?, -- horloge à partir de laquelle il part chercher l'œuf
	portant: Dropped?,
}
-- V324 §15 : œuf tombé au sol après une capture. `oeuf.etat` : "sol" (reprenable) | "gardien" (emporté) | "fini".
type Dropped = {
	content: EggContent,
	nest: NestState,
	model: BasePart,
	pos: Vector3,
	oeuf: Capture.OeufSol,
}

local nests: { NestState } = {}
local guardians: { GuardianState } = {}
local dropped: { Dropped } = {} -- V324 §15 : œufs au sol (un seul état à la fois, jamais dupliqués)
local protegeJusqua: { [Player]: number } = {} -- V324 §15 : protection après un impact (os.clock)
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
		local lueur = Catalog.rarityTexte(content.rarity) -- audit F60 : « Secret » (presque noir) n'éclairait rien
		-- lot 24 : portée réduite (16 à 22 studs avant), elle teintait en rose la patte du gardien, à 9 studs de l'œuf
		Build.light(egg, lueur, 5 + rank * 0.8, 1 + rank * 0.2)
		local p = Instance.new("ParticleEmitter")
		p.Color = ColorSequence.new(lueur)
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

-- `rendu` (V324 §15) : œuf rapporté au nid par le gardien (même contenu, aucun nouveau tirage).
-- Audit C15 : au réveil des nids (chaque matin), plusieurs œufs rares naissent ensemble : une seule annonce
local ANNONCE_MIN = 20
local derniereAnnonce = -math.huge

local function spawnNest(n: NestState, rendu: EggContent?)
	if n.model then
		n.model:Destroy()
		n.model = nil
	end
	local biome = Catalog.Biomes[n.biome]
	local content = rendu or EggService.rollContent("Oeuf" .. biome.id)
	if not content then
		return
	end
	local perche = n.part:GetAttribute("Perche") == true
	if perche and not rendu then
		-- V324 §13 : nid perché, plusieurs tirages, la meilleure rareté gagne (GameConfig.NidPerche, PROVISOIRE)
		for _ = 2, GameConfig.NidPerche.TiragesRarete do
			local autre = EggService.rollContent("Oeuf" .. biome.id)
			if autre and Catalog.rarityRank(autre.rarity) > Catalog.rarityRank(content.rarity) then
				content = autre
			end
		end
	end
	n.content = content
	-- le nid est un cylindre couché : dessus = position + demi-épaisseur (axe X local)
	local top = n.part.Position + Vector3.new(0, n.part.Size.X / 2, 0)
	local model = eggVisual(content, CFrame.new(top), n.part.Parent :: Instance)
	n.model = model
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Voler l'œuf"
	prompt.ObjectText = (if perche then "Nid perché · " else "")
		.. Session.rarityName(content.rarity)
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
	if
		not rendu
		and Catalog.rarityRank(content.rarity) >= Catalog.rarityRank("Legendaire")
		and os.clock() - derniereAnnonce > ANNONCE_MIN
	then
		derniereAnnonce = os.clock()
		Session.notifyAll("RareEgg", `Œuf {Session.rarityName(content.rarity)} : {biome.name} !`)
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
	-- audit F87 : un premier œuf « Gros » doublait le retour du débutant (30 s de marche lente au lieu de 15). Le TOUT
	-- premier seulement : le compteur d'œufs rapportés n'augmente qu'au dépôt
	local etape = player:GetAttribute("IntroEtape")
	if (profile.stats.eggsStolen or 0) == 0 and (etape == "oeuf" or etape == "fuite" or etape == "couveuse") then
		return math.max(factor, GameConfig.PremiereExperience.PortageMin)
	end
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

-- Lot 23 : hauteur du bas de l'œuf porté, depuis le centre de la tête. À 2,5 studs pour tous, il flottait détaché du
-- joueur et cachait la porte, le nid ou le gardien droit devant. Il se pose maintenant juste au-dessus de la tête, ou
-- de ce qui la coiffe (cheveux, chapeau), sans jamais monter plus haut qu'avant.
local function basOeuf(char: Model, head: BasePart): number
	local sommet = head.Size.Y / 2
	for _, a in char:GetChildren() do
		local piece = if a:IsA("Accessory") then a:FindFirstChild("Handle") else nil
		local soudure = piece and piece:FindFirstChild("AccessoryWeld")
		if piece and piece:IsA("BasePart") and soudure and soudure:IsA("Weld") and soudure.Part1 == head then
			local cf, t = head.CFrame:ToObjectSpace(piece.CFrame), piece.Size
			local haut = math.abs(cf.XVector.Y) * t.X + math.abs(cf.YVector.Y) * t.Y + math.abs(cf.ZVector.Y) * t.Z
			sommet = math.max(sommet, cf.Y + haut / 2)
		end
	end
	return math.clamp(sommet + 0.1, 1.2, 2.5)
end

-- Remise de l'œuf dans les mains du joueur (nid ou œuf tombé au sol). Appelée après toutes les vérifications.
-- `fromZ` : point de départ du contrôle de temps de retour (MoveCheck).
local function prendre(player: Player, content: EggContent, n: NestState, model: BasePart, fromZ: number)
	local v = Session.Volatile[player]
	local char = player.Character
	local head = char and char:FindFirstChild("Head") :: BasePart?
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not v or not char or not head or not hum then
		return
	end
	local prompt = model:FindFirstChildOfClass("ProximityPrompt")
	if prompt then
		prompt:Destroy()
	end
	model.Anchored = false
	model.Massless = true
	model.CanQuery = false
	model.CFrame = head.CFrame * CFrame.new(0, basOeuf(char, head) + model.Size.Y / 2, 0)
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = head
	weld.Part1 = model
	weld.Parent = model
	-- Lot 23 : réglée pour repérer un nid de loin, la lueur d'un œuf rare faisait au sol une tache de projecteur qui
	-- suivait le joueur. Rendu à son nid, l'œuf est refait par eggVisual, avec toute sa lumière
	local lueur = model:FindFirstChildOfClass("PointLight")
	if lueur then
		lueur.Brightness *= 0.4
		lueur.Range = math.min(lueur.Range, 11)
	end
	model.Parent = char
	carried[player] = {
		content = content,
		nest = n,
		model = model,
		secured = false,
		pickedAt = os.clock(), -- refonte V2 : contrôle serveur du temps de retour (MoveCheck)
		fromZ = fromZ,
	}
	v.carryingEgg = content :: any
	hum.WalkSpeed = carrySpeed(player, content)
	player:SetAttribute("CarryingEgg", true)
	EggService.refreshFlight(player) -- §0.5 : le vol avec l'œuf est permis, plus lent
	-- audit F311 : un seul but affiché (« Cours jusqu'au village » et « Rapporte l'œuf dans ta base » à la fois avant)
	Session.notify(player, "Fuite", "Rapporte l'œuf dans ta base ! Le gardien s'arrête au village.")
	Session.fact(player, "egg_stolen")
	Session.sync(player)
end

function EggService.pickUp(player: Player, n: NestState)
	local v = Session.Volatile[player]
	local char = player.Character
	local head = char and char:FindFirstChild("Head") :: BasePart?
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not v or not head or not hum or v.carryingEgg or not n.content or not n.model then
		return
	end
	if (head.Position - n.model.Position).Magnitude > 16 then
		return -- validation de distance côté serveur
	end
	if DayNightService.IsNight and not Session.introNuit(player) then
		-- audit F120 : refus muet : le joueur recommençait en croyant à une panne
		Session.notify(player, "Warning", "La nuit, les nids sont protégés : reviens au lever du jour.")
		return
	end
	if player:GetAttribute("EnDuel") then -- audit F75 : personnage réinitialisé pendant son duel
		Session.notify(player, "Error", "Termine d'abord ton duel")
		return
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
	prendre(player, content, n, model, n.part.Position.Z)
end

-- ===== V324 §15 : œuf tombé au sol (capture), repris par le joueur ou rapporté au nid par le gardien =====

-- L'œuf retourne dans SON nid avec le même contenu (aucun nouveau tirage, aucune duplication). La nuit, le nid se
-- remplira au jour suivant (nouveau tirage), comme un nid vidé.
local function rendreAuNid(n: NestState, content: EggContent)
	if n.model then
		return -- le nid a déjà un œuf (cas limite) : celui-ci disparaît, rien n'est dupliqué
	end
	if DayNightService.IsNight then
		n.content = nil
		n.respawnAt = 0
		return
	end
	n.respawnAt = math.huge
	spawnNest(n, content)
end

local function finirOeuf(d: Dropped)
	d.oeuf.etat = "fini"
	local i = table.find(dropped, d)
	if i then
		table.remove(dropped, i)
	end
	for _, g in guardians do
		if g.recup == d then
			g.recup = nil
		end
		if g.portant == d then
			g.portant = nil
		end
	end
	if d.model.Parent then
		d.model:Destroy()
	end
end

-- Hauteur du sol sous (x, z), personnages et visuels locaux ignorés ; nil au-dessus du vide.
local solParams = RaycastParams.new()
solParams.FilterType = Enum.RaycastFilterType.Exclude
solParams.RespectCanCollide = true
local function solSous(x: number, z: number, depuis: number): number?
	local ignore: { Instance } = {}
	for _, pl in Players:GetPlayers() do
		if pl.Character then
			table.insert(ignore, pl.Character)
		end
	end
	local loc = workspace:FindFirstChild("VisuelsLocaux")
	if loc then
		table.insert(ignore, loc)
	end
	solParams.FilterDescendantsInstances = ignore
	local hit =
		workspace:Raycast(Vector3.new(x, depuis, z), Vector3.new(0, -(depuis - Espace.SeuilChute + 10), 0), solParams)
	return if hit then hit.Position.Y else nil
end

local function pickUpDropped(player: Player, d: Dropped)
	local v = Session.Volatile[player]
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not v or not root then
		return
	end
	if v.mount and v.mount.bapteme then
		return
	end
	if player:GetAttribute("EnDuel") then
		Session.notify(player, "Error", "Termine d'abord ton duel")
		return
	end
	local ok, raison = Capture.peutReprendre(
		os.clock(),
		d.oeuf,
		player.UserId,
		v.carryingEgg ~= nil or carried[player] ~= nil,
		v.stunnedUntil,
		(root.Position - d.model.Position).Magnitude,
		CaptureCfg.PorteeReprise + 4, -- marge de latence (invite à 12 studs)
		CaptureCfg.PrioriteVoleurSecondes
	)
	if not ok then
		if raison == "priorite" then
			Session.notify(player, "Info", "Cet œuf vient d'échapper à un autre joueur : attends un instant.")
		end
		return
	end
	-- prise atomique (aucune attente entre la vérification et le changement d'état) : un seul propriétaire
	d.oeuf.etat = "fini"
	local i = table.find(dropped, d)
	if i then
		table.remove(dropped, i)
	end
	for _, g in guardians do
		if g.recup == d then
			g.recup = nil
		end
	end
	prendre(player, d.content, d.nest, d.model, d.model.Position.Z)
	if carried[player] == nil and d.model.Parent then
		-- remise impossible (personnage disparu entre-temps) : l'œuf rentre au nid
		d.model:Destroy()
		rendreAuNid(d.nest, d.content)
	else
		Session.notify(player, "Warning", "Œuf repris ! Fonce vers le village !")
	end
end

-- Pose l'œuf au sol au plus près de l'impact (sol valide, dans le couloir, hors village). nil : aucun sol valide.
local function poserAuSol(content: EggContent, n: NestState, impact: Vector3, voleur: Player?): Dropped?
	local lim: Capture.Limites = {
		demiLargeur = Espace.demiLargeur(impact),
		zEntree = Layout.WildEntranceZ,
		zFin = Espace.ZFin,
		margeMurs = CaptureCfg.MargeMurs,
		margeVillage = CaptureCfg.MargeVillage,
		margeFond = CaptureCfg.MargeFond,
	}
	local cands = Capture.candidats(impact.X, impact.Z, lim)
	local depuis = math.clamp(impact.Y + 4, 8, CaptureCfg.HauteurSolMax + 30)
	local sols: { number? } = {}
	for i, p in cands do
		sols[i] = solSous(p.x, p.z, depuis)
	end
	local ref = solSous(0, cands[1].z, depuis)
	local k = Capture.choisir(sols, #cands, Espace.SeuilChute, CaptureCfg.HauteurSolMax, ref, CaptureCfg.EcartSolMax)
	if not k then
		return nil
	end
	local p = cands[k]
	local y = (sols[k] :: number) + CaptureCfg.HauteurOeufAuSol
	local model = eggVisual(content, CFrame.new(p.x, y, p.z), n.part.Parent :: Instance)
	model.CanQuery = false
	local d: Dropped = {
		content = content,
		nest = n,
		model = model,
		pos = Vector3.new(p.x, y, p.z),
		oeuf = { etat = "sol", voleurId = if voleur then voleur.UserId else 0, tombeA = os.clock() },
	}
	model:SetAttribute("OeufTombe", true) -- le client peut le signaler (halo, flèche)
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "ReprendreOeuf"
	prompt.ActionText = "Reprendre l'œuf"
	prompt.ObjectText = Session.rarityName(content.rarity) .. " · " .. Catalog.Sizes[content.size].name
	prompt.HoldDuration = CaptureCfg.MaintienReprise
	prompt.MaxActivationDistance = CaptureCfg.PorteeReprise
	prompt.RequiresLineOfSight = false
	-- mêmes attributs qu'une invite de nid : le client affiche le risque et joue la prise (RisqueOeuf)
	prompt:SetAttribute("OeufBiome", n.biome)
	prompt:SetAttribute("OeufNid", n.nest)
	prompt:SetAttribute("OeufTaille", content.size)
	prompt:SetAttribute("OeufTexte", prompt.ObjectText)
	prompt.Parent = model
	prompt.Triggered:Connect(function(player)
		pickUpDropped(player, d)
	end)
	table.insert(dropped, d)
	return d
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

local function incubateursPleins(profile: any): boolean
	local n = 0
	for _ in usedIncubators(profile) do
		n += 1
	end
	return n >= GameConfig.Eggs.MaxIncubators
end

-- temps d'incubation écoulé entre deux instants : la nuit compte davantage
local function effective(a: number, b: number): number
	local dn = GameConfig.DayNight
	return DayNight.effectiveSeconds(a, b, dn.CycleSeconds, dn.DaySeconds, dn.NightIncubationMult)
end

-- Lot 23 : un œuf prêt éclot avant tout le reste (useIncubator), et sa place se libère pour l'œuf porté. L'invite et le
-- message promettaient pourtant de ranger l'œuf en réserve
local function oeufPret(profile: any): boolean
	local now = os.time()
	for _, e in profile.eggs do
		if e.state == "incubating" then
			local _, done = Incubation.progress(e.startedAt, now, e.required, effective)
			if done then
				return true
			end
		end
	end
	return false
end

-- Texte de l'invite de chaque incubateur du joueur. Tous occupés et un œuf en sécurité dans les mains : l'œuf se range
-- en réserve (audit F160 : il restait dans les mains, sans aucune façon de le poser).
local function majInvites(player: Player)
	local base, profile = BaseService.baseOf(player), Session.profile(player)
	if not base or not profile then
		return
	end
	local c, used = carried[player], usedIncubators(profile)
	local ranger = c ~= nil and c.secured and incubateursPleins(profile) and not oeufPret(profile)
	for i, part in base.incubators do
		local prompt = part:FindFirstChild("PoserOeuf") :: ProximityPrompt?
		if prompt then
			prompt.ActionText = if ranger
				then "Ranger l'œuf en réserve"
				elseif used[i] then "Éclore / voir l'incubation"
				else "Poser l'œuf"
		end
	end
end

-- Fin du transport. delivered : livré (incubateur, inventaire). Sinon, avec `impact` : l'œuf tombe au sol à cet
-- endroit (capture, déconnexion, mort) ; sans `impact` (contrôle de vitesse, essais) : il retourne à son nid.
-- Renvoie l'œuf tombé, s'il y en a un.
local function release(player: Player, delivered: boolean, impact: Vector3?): Dropped?
	local c = carried[player]
	if not c then
		return nil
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
	player:SetAttribute("EggSecured", nil) -- V324 §16 : jamais d'état « en sécurité » résiduel
	player:SetAttribute("Poursuite", nil)
	local profile = Session.profile(player)
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if hum and profile then
		hum.WalkSpeed = Session.freeSpeed(player)
	end
	EggService.refreshFlight(player)
	majInvites(player)
	c.model:Destroy()
	if delivered then
		c.nest.respawnAt = os.clock() + 20
		return nil
	end
	local d = if impact then poserAuSol(c.content, c.nest, impact, player) else nil
	if not d then
		rendreAuNid(c.nest, c.content)
	end
	return d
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
	majInvites(player)
	if secured then
		local p = Session.profile(player)
		if p then
			p.stats.eggsSecured = (p.stats.eggsSecured or 0) + 1
		end
		Session.fact(player, "egg_secured")
		Session.notify(
			player,
			"Reward",
			`Œuf {Session.rarityName(c.content.rarity)} en sécurité ! `
				.. (
					if p and incubateursPleins(p)
						then if oeufPret(p)
							then "Fais éclore ton œuf prêt pour lui faire une place."
							else "Tes incubateurs sont occupés : range-le en réserve devant l'un d'eux."
						else "Rapporte-le à ta base et pose-le dans un incubateur."
				)
		)
	else
		-- Lot 23 : genre « Fuite » (même titre, même couleur) : cette carte et « en sécurité » se remplacent (Notifs)
		Session.notify(player, "Fuite", "Tu ressors du village avec l'œuf : le gardien peut te poursuivre !")
	end
end

-- Abandon de l'œuf porté : s'il était en sécurité au village il va dans l'inventaire ; sinon (V324 §15) il tombe au
-- sol à l'endroit où était le joueur (le gardien va le rechercher), ou retourne au nid si aucun sol n'est valide.
local function dropOrKeep(player: Player)
	local c = carried[player]
	if c and c.secured then
		storeCarried(player)
		if player.Parent then
			Session.sync(player)
		end
	elseif c then
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
		local impact = if root then root.Position elseif c.model.Parent then c.model.Position else nil
		if impact and Layout.biomeAt(impact) == 0 then
			impact = nil -- (ne devrait pas arriver : au village l'œuf est en sécurité)
		end
		release(player, false, impact)
	end
	player:SetAttribute("Poursuite", nil)
end

-- ===== Incubation =====
-- « 5 h 07 », « 3 min 20 s », « 15 s »
local function duree(secondes: number): string
	local t = math.max(0, math.floor(secondes))
	if t >= 3600 then
		return string.format("%d h %02d", t // 3600, t % 3600 // 60)
	elseif t >= 60 then
		return string.format("%d min %02d s", t // 60, t % 60)
	end
	return t .. " s"
end

-- premier œuf : il éclot tout seul dès qu'il est prêt
local function eclosionSeule(player: Player, e: any, delai: number)
	task.delay(delai, function()
		if player.Parent and e.state == "incubating" then
			EggService.hatchReady(player)
		end
	end)
end

local function startIncubation(player: Player, e: any, i: number)
	local times = Catalog.Incubation[e.rarity]
	local required = Incubation.duration(times.small, times.big, Catalog.Sizes[e.size].incubationT)
	-- bonus d'Index « vitesse d'incubation »
	local profile = Session.profile(player) :: any
	required = math.max(1, math.floor(required / (1 + Session.indexBonus(profile).incubation)))
	-- premier œuf du profil : il n'attend jamais plus que la durée prévue (PROVISOIRE, GameConfig). Refonte V2 : ne
	-- dépend plus d'une étape du tutoriel (valable aussi pour un joueur qui ignore l'aide).
	local premier = Assistance.firstEggFast(profile.stats.eggsHatched or 0)
	if premier then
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
	-- V324 corrections (« introduction dynamique, sans attente inutile ») : le PREMIER œuf éclot tout seul dès qu'il
	-- est prêt (le joueur n'a pas à revenir appuyer sur E) ; la couveuse joue son animation pendant l'attente (IntroFx)
	if premier then
		eclosionSeule(player, e, e.readyAt - now + 0.3)
	end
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
		Session.notify(
			player,
			"Info",
			if incubateursPleins(profile)
				then "Tes incubateurs sont tous occupés : attends une éclosion."
				else "Approche-toi d'un incubateur libre de ta base pour y poser l'œuf."
		)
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
				local c = carried[player]
				if c and c.secured and incubateursPleins(profile) then
					-- aucun incubateur libre : l'œuf porté va en réserve, le joueur peut repartir en voler un autre
					storeCarried(player)
					Session.sync(player)
					local libre = math.huge -- la première place qui se libère, pas forcément celle d'en face
					for _, autre in profile.eggs do
						if autre.state == "incubating" then
							libre = math.min(libre, autre.readyAt or math.huge)
						end
					end
					Session.notify(
						player,
						"Info",
						`Ton œuf attend en réserve (menu Œufs). Un incubateur se libère dans {duree(
							math.max(0, libre - os.time())
						)}.`
					)
				else
					Session.notify(
						player,
						"Info",
						"Incubation en cours : encore " .. duree((e.readyAt or 0) - os.time()) .. "."
					)
				end
			end
			return
		end
	end
	-- audit F9 : l'invite affichée EST l'incubateur choisi. Avant, seul l'incubateur libre le plus proche était accepté :
	-- entre deux incubateurs, le dépôt était refusé alors que l'invite restait à l'écran.
	local base = BaseService.baseOf(player)
	local vise = base and base.incubators[i]
	local racine = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not vise or not racine or (vise.Position - racine.Position).Magnitude > GameConfig.Eggs.IncubatorReach + 4 then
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
		for id, e in profile.eggs do -- le plus ancien (l'ordre d'une table est quelconque)
			if e.state == "inventory" and (not uid or (tonumber(id) or 0) < (tonumber(uid) or 0)) then
				uid = id
			end
		end
	end
	local e = uid and profile.eggs[uid]
	if not e then
		Session.notify(player, "Info", "Tu n'as aucun œuf à incuber.")
		return
	end
	startIncubation(player, e, i)
	-- un œuf posé ne se reprend pas : dire lequel, et pour combien de temps
	Session.notify(
		player,
		"Reward",
		`Œuf {Session.rarityName(e.rarity)} posé : éclosion dans {duree((e.readyAt or 0) - os.time())}.`
	)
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
		local shown: string?, egg: any = nil, nil
		for uid, e in profile.eggs do
			if e.state == "incubating" and e.incubator == i then
				shown, egg = uid, e
				part:SetAttribute("ReadyAt", e.readyAt)
				part:SetAttribute("EggRarity", e.rarity)
			end
		end
		showIncubating(part, shown, egg)
	end
	majInvites(player)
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
				-- V324 (brief §1-2) : le premier œuf éclos pendant l'introduction donne le dragon de départ RARE garanti
				-- (aucun tirage). IntroService pose le drapeau dragonDonne : jamais deux fois par profil.
				local IntroService = require(script.Parent.IntroService) :: any
				local depart = IntroService.especeEclosion(player)
				if depart then
					e.species, e.size, e.mutation = depart, "Moyen", "Normal"
				end
				local nouveau = not profile.index.dragons[e.species]
				local reserve = BaseService.perchoirReserve(player)
				local dragonUid = BaseService.createDragon(profile, e.species, e.size, e.mutation, reserve)
				if dragonUid and depart then
					profile.dragons[dragonUid].depart = true
				end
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
						depart = depart ~= nil, -- V324 : éclosion du dragon de départ (mise en scène complète)
						-- 2026-12-18 : même œuf que dans le nid et l'incubateur (famille du biome), affichage seulement
						famille = EggFamilies.ofBiome(string.sub(e.eggId or "", 5)),
					})
					local d = Catalog.Dragons[e.species]
					Session.notify(
						player,
						"Reward",
						`Éclosion : {d.name} ({Session.rarityName(d.rarity)}{if e.mutation ~= "Normal"
							then " · " .. (Catalog.Mutations[e.mutation] :: any).name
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
		Vector3.new(0, sy * 0.9 + 7, 0) -- audit (F61) : au-dessus des ailes et du décor bas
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
		-- V324 §15 : un nouveau voleur pendant qu'il rapporte un œuf : l'œuf rejoint son nid tout de suite
		local d = g.portant
		if d then
			finirOeuf(d)
			rendreAuNid(d.nest, d.content)
		end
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
	local GG = GameConfig.Guardian
	for biome = 1, Layout.BiomeCount do
		local group, targets = {}, {}
		local corps = 0 -- longueur du corps du gardien de ce biome
		for _, g in guardians do
			if g.biome == biome then
				table.insert(group, g)
				table.insert(targets, g.target or false)
				corps = g.part.Size.Z
			end
		end
		local abandon = GuardianChase.abandonFond(corps, GG.CatchDistance, GG.AbandonFond)
		local thieves = {}
		local _, fond = biomeBounds(biome)
		for player, c in carried do
			local r = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
			local v = Session.Volatile[player]
			if
				r
				and GuardianChase.canAcquire(biome, c.nest.biome, Layout.biomeAt(r.Position))
				and GuardianChase.aPortee(r.Position.Z, fond, v ~= nil and v.chasedBy == biome, abandon)
			then
				table.insert(thieves, player)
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

-- V324 §16 : état de poursuite UNIQUE de chaque joueur (attribut « Poursuite » = biome du gardien qui le cible),
-- recalculé à chaque image à partir de l'état réel des gardiens et du transport. Le client (GuardianFx) ne suit que
-- cet état : alerte, jauge, musique et effets s'éteignent dans tous les cas (œuf sécurisé, perdu, repris par le
-- gardien, zone sûre, abandon, déconnexion, mort, changement de personnage).
local function publierPoursuites()
	local cibles = {}
	for _, g in guardians do
		if g.target then
			table.insert(cibles, { joueur = g.target, biome = g.biome })
		end
	end
	for _, p in Players:GetPlayers() do
		local c = carried[p]
		local etat = Capture.etatPoursuite(p, cibles, c ~= nil, c ~= nil and c.secured)
		if p:GetAttribute("Poursuite") ~= etat then
			p:SetAttribute("Poursuite", etat)
		end
		if etat == nil then
			local v = Session.Volatile[p]
			if v and v.chasedBy ~= nil and not c then
				v.chasedBy = nil
			end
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
		math.clamp(p.Z, minZ + GuardianChase.ARRET_FOND, Layout.WildEntranceZ - 4)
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
	local ecart = 0 -- studs entre son corps et le voleur (audit F3 : pression de la poursuite)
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
		ecart = GuardianHit.distanceToBox(lp.X, lp.Y, lp.Z, h.X, h.Y, h.Z)
		if
			ecart <= GameConfig.Guardian.CatchDistance
			and best:GetAttribute("AdminImmunite") ~= true -- Admin, places de test uniquement (test.immunite)
			and Capture.capturable(now, protegeJusqua[best]) -- V324 §15 : jamais d'impacts répétés
		then
			-- Rattrapé (au sol ou en vol : la capture est en 3D, boîte du corps). V324 §15 : aucun renvoi à la base ;
			-- impact court, l'œuf tombe au sol à l'endroit de l'impact, le gardien ira le rechercher.
			local hum0 = (best.Character :: Model):FindFirstChildOfClass("Humanoid")
			local enLAir = best:GetAttribute("EnVol") ~= nil or hauteurAuSol(r, hum0) > VG.HauteurDecollage
			local d = release(best, false, r.Position)
			EggService.Caught:Fire(best) -- renversé : le joueur tombe de sa monture
			if enLAir then
				-- §0.5 : chute contrôlée jusqu'au sol (client : Controllers/VolFx), jamais dans le vide
				best:SetAttribute("ChuteControlee", workspace:GetServerTimeNow())
			end
			g.part:SetAttribute("Capture", workspace:GetServerTimeNow()) -- le client joue la fente de capture
			local stun = CaptureCfg.EtourdissementSecondes
			if v then
				v.stunnedUntil = os.clock() + stun
			end
			protegeJusqua[best] = now + CaptureCfg.ProtectionSecondes
			best:SetAttribute("ProtegeFin", workspace:GetServerTimeNow() + CaptureCfg.ProtectionSecondes)
			-- recul : direction horizontale du gardien vers le joueur (appliqué par le client à son personnage)
			local dx, dz = Capture.directionRecul(g.part.Position.X, g.part.Position.Z, r.Position.X, r.Position.Z)
			best:SetAttribute("ReculCapture", Vector3.new(dx, if enLAir then 0 else 1, dz))
			-- CQ final phase 1 : fin de l'étourdissement connue du joueur (filet de sécurité de mobilité côté client)
			best:SetAttribute("EtourdiFin", workspace:GetServerTimeNow() + stun)
			local hum = (best.Character :: Model):FindFirstChildOfClass("Humanoid")
			if hum then
				hum.WalkSpeed = 0
				task.delay(stun, function()
					local profile = Session.profile(best)
					if hum.Parent and profile then
						-- s'il porte de nouveau un œuf, vitesse de portage ; sinon vitesse libre
						hum.WalkSpeed = Session.freeSpeed(best)
						EggService.refreshCarrySpeed(best)
					end
				end)
			end
			if d then
				Session.notify(best, "Capture", "L'œuf est tombé : reprends-le avant le gardien !")
				g.recup = d
				g.recupDes = now + CaptureCfg.DelaiGardien
			else
				Session.notify(best, "Capture", "L'œuf est retourné à son nid.")
			end
			setTarget(g, nil)
			return
		end
		-- §0.5 : décollage / atterrissage selon la hauteur de la cible (mesurée par le serveur)
		if VG.Actif then
			if not g.sondeAt or now >= g.sondeAt then
				g.sondeAt = now + 0.1
				local hum = (best.Character :: Model):FindFirstChildOfClass("Humanoid")
				-- audit F114 : posé sur la plateforme d'un nid perché, il est hors de portée d'un gardien au sol. On compte
				-- donc aussi sa hauteur au-dessus du sol du gardien : celui-ci s'envole au lieu d'attendre en bas
				local pieds = r.Size.Y / 2 + (if hum then hum.HipHeight else 2)
				local solGardien = g.home.Y - g.part.Size.Y / 2
				g.hauteurCible = math.max(hauteurAuSol(r, hum), r.Position.Y - pieds - solGardien)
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
			ga = GuardianChase.pression(ga, ecart, carrierAir, GameConfig.Guardian.Pression)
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
		-- V324 §15 : sans voleur, il va d'abord chercher l'œuf tombé (s'il est encore au sol), sinon il rentre au nid
		local d = g.recup
		if d and d.oeuf.etat ~= "sol" then
			g.recup, d = nil, nil
		end
		if d and now < (g.recupDes or 0) then
			-- se retourne vers l'œuf avant de partir le chercher
			local p0 = g.part.Position
			local vers = Vector3.new(d.pos.X, p0.Y, d.pos.Z)
			if (vers - p0).Magnitude > 0.5 then
				g.part.CFrame = CFrame.lookAt(p0, vers)
			end
			return
		end
		local dest = if d then Vector3.new(d.pos.X, g.home.Y, d.pos.Z) else g.home
		local descendre = false
		if d then
			local p0 = g.part.Position
			local horiz = Vector3.new(d.pos.X - p0.X, 0, d.pos.Z - p0.Z).Magnitude
			local portee = Capture.gardienAtteint(d.oeuf, horiz, g.part.Size.Z / 2, CaptureCfg.PorteeGardien)
			-- audit F113 : il se pose AVANT de ramasser. Après une capture en vol, l'œuf sautait du sol jusqu'à lui, à
			-- 80 studs de haut, avant même que le joueur ait fini de tomber
			descendre = portee and p0.Y > g.home.Y + 0.5
			if portee and not descendre then
				-- il ramasse l'œuf : plus reprenable, il le rapporte au nid
				d.oeuf.etat = "gardien"
				local prompt = d.model:FindFirstChildOfClass("ProximityPrompt")
				if prompt then
					prompt:Destroy()
				end
				g.recup, g.portant = nil, d
				dest = g.home
			end
		end
		goal = dest
		g.path = {}
		g.hauteDepuis, g.basseDepuis = nil, nil
		-- §0.5 : resté en l'air (cible perdue ou capturée en vol) : rentre en volant puis se pose (au nid ou près de
		-- l'œuf tombé)
		if g.part.Position.Y > g.home.Y + 0.05 then
			if g.air == nil or g.air == "sol" or g.air == "decollage" then
				setAir(g, "vol")
			end
			local pos = g.part.Position
			local flat = Vector3.new(dest.X - pos.X, 0, dest.Z - pos.Z)
			if flat.Magnitude < 3 or descendre then
				setAir(g, "atterrissage")
				local y = math.max(g.home.Y, pos.Y - VG.Montee * dt)
				g.part.CFrame = CFrame.lookAt(Vector3.new(pos.X, y, pos.Z), Vector3.new(0, y, pos.Z))
			else
				-- vole au-dessus du nid (ou de l'œuf) à son altitude actuelle (au plus), puis descend
				voler(
					g,
					Vector3.new(dest.X, math.max(g.home.Y, pos.Y - 2), dest.Z),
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
			-- revenu au nid : se retourne face au chemin ; V324 §15 : dépose l'œuf rapporté dans son nid
			g.part.CFrame = CFrame.lookAt(pos, Vector3.new(0, pos.Y, pos.Z))
			local d = g.portant
			if d and not g.recup then
				finirOeuf(d)
				rendreAuNid(d.nest, d.content)
			end
		end
		return
	end
	local speed = if best then g.speed elseif g.recup then g.speed * CaptureCfg.FacteurVitesseGardien else g.speed * 0.6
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
		local porteur = if hum then hum.WalkSpeed else Session.freeSpeed(best)
		speed = GuardianChase.outsideSpeed(speed, g.biome, here, {
			rule = rule,
			freeSpeed = Session.freeSpeed(best),
			carrySpeed = porteur,
			outsideFactor = GG.OutsideBiomeSpeedFactor,
			carryFactor = GG.OutsideCarryFactor,
			enduranceSeconds = GG.OutsideEnduranceSeconds,
			secondsOutside = if g.outsideSince then os.clock() - g.outsideSince else 0,
			speedOfBiome = function(k: number): number
				return Economy.guardianSpeed(GG.BaseSpeed, bal.GuardianSpeedPerBiome, k)
			end,
		})
		if not Session.introNuit(best) then -- le tout premier vol reste guidé, sans sprint
			speed = GuardianChase.pression(speed, ecart, porteur, GG.Pression)
		end
	end
	local step = flat.Unit * math.min(flat.Magnitude, speed * dt)
	local nextPos = pos + step
	-- couloir : jamais à travers les falaises ; jamais dans le village ; jamais plus loin que le fond de son biome
	local halfW = Layout.BiomeWidth / 2 - g.part.Size.X
	nextPos = Vector3.new(
		math.clamp(nextPos.X, -halfW, halfW),
		pos.Y,
		math.clamp(nextPos.Z, minZ + GuardianChase.ARRET_FOND, Layout.WildEntranceZ - 4)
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
	-- V324 §15 : œufs tombés du biome retirés (leurs nids se remplissent ci-dessous, nouveau tirage)
	for _, d in table.clone(dropped) do
		if d.nest.biome == biome then
			finirOeuf(d)
		end
	end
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

-- V324 §15 (essais Studio) : œufs tombés au sol, état de chacun.
function EggService.testDropped(): { { biome: number, etat: string, pos: Vector3 } }
	local out = {}
	for _, d in dropped do
		table.insert(out, { biome = d.nest.biome, etat = d.oeuf.etat :: string, pos = d.pos })
	end
	return out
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
			-- V324 : la nuit, le biome 1 garde des œufs pour un joueur qui commence l'introduction
			local introNuit = false
			if DayNightService.IsNight then
				for _, p in Players:GetPlayers() do
					introNuit = introNuit or Session.introNuit(p)
				end
			end
			if not DayNightService.IsNight or introNuit then
				for _, n in nests do
					if
						not n.model
						and os.clock() >= n.respawnAt
						and (not DayNightService.IsNight or (n.biome == 1 and n.part:GetAttribute("Perche") ~= true))
					then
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
			if g.target or g.recup or g.portant or (g.part.Position - g.home).Magnitude > 0.3 then
				stepGuardian(g, dt)
			end
			-- V324 §15 : l'œuf rapporté suit le gardien (au-dessus de sa tête, côté museau)
			local d = g.portant
			if d and d.model.Parent then
				local s = g.part.Size
				d.model.CFrame = g.part.CFrame * CFrame.new(0, s.Y / 2 + d.model.Size.Y / 2 + 0.5, -s.Z * 0.3)
			end
		end
		publierPoursuites()
	end)

	-- V324 §15 : un œuf resté trop longtemps au sol (gardien occupé, bloqué) retourne seul à son nid
	task.spawn(function()
		while true do
			task.wait(1)
			local now = os.clock()
			for _, d in table.clone(dropped) do
				if Capture.expire(now, d.oeuf, CaptureCfg.DureeMaxSol) then
					finirOeuf(d)
					rendreAuNid(d.nest, d.content)
				end
			end
			for p, t in protegeJusqua do
				if now >= t or not p.Parent then
					protegeJusqua[p] = nil
				end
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
					majInvites(player) -- un œuf peut arriver à terme pendant le transport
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
		-- parti pendant l'incubation de son tout premier œuf : l'éclosion automatique est reprogrammée au retour
		local profile = Session.profile(player)
		if profile and Assistance.firstEggFast(profile.stats.eggsHatched or 0) then
			for _, e in profile.eggs do
				if e.state == "incubating" then
					eclosionSeule(player, e, math.max(2, (e.readyAt or 0) - os.time() + 0.3))
				end
			end
		end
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
