--!strict
-- Gardiens des 12 biomes (CQ V4 -> V5) : chaque gardien est un VRAI dragon, bien plus imposant qu'un dragon de
-- production, avec sa propre identité (Config/Guardians : nom, modèle, peau, accent, effet élémentaire).
-- La boîte serveur (tag « Gardien ») reste la hitbox et porte toute la logique de poursuite (EggService) ;
-- CQ V5 : le modèle est calé sur la LONGUEUR de cette boîte (hitbox = corps visible, sans les ailes).
-- Ce module, purement local :
--   * au nid : Repos ; voleur détecté (attribut Chasing) : Rugissement puis Vol rasant ; retour : Plane ;
--   * effet élémentaire permanent (aura) + yeux lumineux + lumière d'accent ;
--   * présentation : à la première approche (70 studs), rugissement et titre à l'écran.
-- Si le modèle n'existe pas (assets non installés), la boîte redevient visible : rien ne casse.
-- Phase 9, lot 3 : modèles EXCLUSIFS (Assets.Gardiens, un par biome) animés de façon procédurale
-- (Logic/GuardianPose : sommeil, éveil, rugissement, poursuite, capture, abandon, retour ; ailes articulées
-- autour de leur attachement « Charniere »). Les anciens modèles partagés restent le repli.
-- §0.5 (2026-12-16 nuit) : poursuites aériennes. Attribut serveur « EnVol » sur la hitbox (decollage | vol |
-- atterrissage) : ailes déployées et battements amples, pattes repliées, tangage selon la montée ; les gardiens
-- terrestres (sans ailes) lévitent portés par leur élément. ÉCRIT, NON TESTÉ EN JEU.
-- V324 §12 : les gardiens SANS AILES (Gardien1 Prairie, Gardien2 Forêt, Gardien4 Marais : modèles sculptés sans
-- AileG/AileD) décollaient avec un simple flottement : on voyait « un dragon qui vole sans ailes ». Ils ont désormais
-- un VOL MAGIQUE lisible (colonne de particules de leur élément sous le corps, halo lumineux, ondulation) dès qu'ils
-- quittent le sol. Détection robuste : attribut « Terrestre » OU aucune aile articulée trouvée dans le modèle.
-- V324 §16 : l'alerte de poursuite ne suit plus que l'état serveur unique (attribut joueur « Poursuite ») et
-- s'éteint dans tous les cas (plus de « Il te talonne ! » resté affiché). Recul à l'impact (attribut ReculCapture).

local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local Guardians = require(ReplicatedStorage.Shared.Config.Guardians)
local GameConfig = require(ReplicatedStorage.Shared.Config.GameConfig)
local CreatureAnim = require(script.Parent.CreatureAnim)
local GraphicsProfile = require(script.Parent.GraphicsProfile)
local Neon = require(ReplicatedStorage.Shared.Util.Neon)
local GuardianPose = require(ReplicatedStorage.Shared.Logic.GuardianPose)
local GuardianHit = require(ReplicatedStorage.Shared.Logic.GuardianHit)
local Sensations = require(ReplicatedStorage.Shared.Logic.Sensations)
local SensationsJeu = require(ReplicatedStorage.Shared.Config.SensationsJeu)
local Hud = require(script.Parent.Parent.UI.Hud)
local Kit = require(script.Parent.Parent.UI.Kit)
local Capture = require(ReplicatedStorage.Shared.Logic.Capture)
local CaptureCfg = require(ReplicatedStorage.Shared.Config.Capture)
local Scene = require(script.Parent.Scene)
local SensationsFx = require(script.Parent.SensationsFx)

local GuardianFx = {}

-- Effets élémentaires : couleur(s), accélération, vitesse, taille, émission lumineuse, densité relative
type Fx = {
	colors: { Color3 },
	accel: Vector3,
	speed: number,
	size: number,
	light: number,
	rate: number,
	drag: number?,
}
local C = Color3.fromRGB
local FX: { [string]: Fx } = {
	Petales = {
		colors = { C(255, 170, 215), C(255, 230, 240) },
		accel = Vector3.new(0, -2, 0),
		speed = 3,
		size = 0.5,
		light = 0.1,
		rate = 10,
	},
	Feuilles = {
		colors = { C(110, 200, 90), C(200, 230, 90) },
		accel = Vector3.new(0, -2.5, 0),
		speed = 3,
		size = 0.55,
		light = 0,
		rate = 10,
	},
	Sable = {
		colors = { C(230, 200, 140), C(200, 160, 100) },
		accel = Vector3.new(2, 0.5, 0),
		speed = 5,
		size = 1.4,
		light = 0,
		rate = 12,
		drag = 1,
	},
	Poison = {
		colors = { C(150, 255, 90), C(90, 160, 60) },
		accel = Vector3.new(0, 2, 0),
		speed = 1.5,
		size = 1.1,
		light = 0.3,
		rate = 10,
	},
	Givre = {
		colors = { C(220, 245, 255), C(150, 210, 255) },
		accel = Vector3.new(0, -3, 0),
		speed = 2,
		size = 0.4,
		light = 0.5,
		rate = 14,
	},
	Braises = {
		colors = { C(255, 170, 60), C(255, 70, 20) },
		accel = Vector3.new(0, 6, 0),
		speed = 3,
		size = 0.45,
		light = 1,
		rate = 16,
	},
	Etincelles = {
		colors = { C(255, 250, 160), C(255, 220, 60) },
		accel = Vector3.zero,
		speed = 9,
		size = 0.3,
		light = 1,
		rate = 14,
		drag = 4,
	},
	Cristaux = {
		colors = { C(240, 190, 255), C(170, 110, 255) },
		accel = Vector3.new(0, 1, 0),
		speed = 1.5,
		size = 0.5,
		light = 0.9,
		rate = 10,
	},
	Lumiere = {
		colors = { C(255, 240, 180), C(255, 210, 120) },
		accel = Vector3.new(0, 3, 0),
		speed = 1.2,
		size = 0.5,
		light = 1,
		rate = 12,
	},
	Ombre = {
		colors = { C(120, 40, 170), C(30, 10, 40) },
		accel = Vector3.new(0, 2.5, 0),
		speed = 1.2,
		size = 1.6,
		light = 0.1,
		rate = 10,
	},
	Neant = {
		colors = { C(140, 110, 255), C(20, 10, 50) },
		accel = Vector3.new(0, 1, 0),
		speed = 0.8,
		size = 1.3,
		light = 0.4,
		rate = 10,
	},
	Etoiles = {
		colors = { C(255, 255, 255), C(200, 190, 255) },
		accel = Vector3.zero,
		speed = 1,
		size = 0.35,
		light = 1,
		rate = 14,
	},
}
GuardianFx.FX = FX

-- V5 : effet SIGNATURE propre à chaque élément (en plus de l'aura) : texture, point d'émission et comportement
-- différents, pas une simple variation de couleur. « trace » : débit proportionnel à la vitesse (poussière,
-- traînée) ; « arcs » : arcs électriques (Beam) entre pièces du corps. Tout est réduit par Réglages > Effets.
type Signature = {
	texture: string,
	colors: { Color3 },
	at: string, -- "sol" | "corps" | "tete"
	size: number,
	rate: number,
	speed: number,
	accel: Vector3,
	life: number,
	light: number,
	alpha: number, -- transparence de départ (lisibilité du chemin)
	trace: boolean?,
	arcs: boolean?,
}
-- Bruitages ORIGINAUX (tools/synth_guardian_sounds.py, aucun échantillon externe) ; spatialisés sur le gardien,
-- hauteur plus grave pour les gardiens des derniers biomes.
local SONS = {
	rugissement = "rbxassetid://77754742721854",
	respiration = "rbxassetid://70787734735563",
	battement = "rbxassetid://121157025402918",
	claquement = "rbxassetid://133892718764747",
	pas = "rbxassetid://111758387104647",
}

local function son(parent: Instance, key: string, volume: number, pitch: number, portee: number): Sound
	local snd = Instance.new("Sound")
	snd.SoundId = (SONS :: any)[key]
	snd.Volume = volume
	snd.SoundGroup = game:GetService("SoundService"):FindFirstChild("Effets") :: SoundGroup? -- CQ V9 : volume « Effets sonores »
	snd.PlaybackSpeed = pitch * (0.95 + math.random() * 0.1)
	snd.RollOffMode = Enum.RollOffMode.InverseTapered
	snd.RollOffMinDistance = 12
	snd.RollOffMaxDistance = portee
	snd.Parent = parent
	snd:Play()
	snd.Ended:Once(function()
		snd:Destroy()
	end)
	return snd
end

local SPARK = "rbxasset://textures/particles/sparkles_main.dds"
local SMOKE = "rbxasset://textures/particles/smoke_main.dds"
local _FIRE = "rbxasset://textures/particles/fire_main.dds"
local SIGNATURE: { [string]: Signature } = {
	Petales = {
		texture = SPARK,
		colors = { C(255, 236, 150), C(255, 190, 230) },
		at = "tete",
		size = 0.35,
		rate = 6,
		speed = 1,
		accel = Vector3.new(0, 0.6, 0),
		life = 2.5,
		light = 0.8,
		alpha = 0.2,
	},
	Feuilles = {
		texture = SMOKE,
		colors = { C(120, 190, 90), C(70, 110, 50) },
		at = "sol",
		size = 4,
		rate = 3,
		speed = 1.5,
		accel = Vector3.new(0, 0.3, 0),
		life = 3,
		light = 0,
		alpha = 0.75,
		trace = true,
	},
	Sable = {
		texture = SMOKE,
		colors = { C(225, 190, 130), C(190, 150, 100) },
		at = "sol",
		size = 5,
		rate = 8,
		speed = 4,
		accel = Vector3.new(0, 1, 0),
		life = 2,
		light = 0,
		alpha = 0.6,
		trace = true,
	},
	Poison = {
		texture = SMOKE,
		colors = { C(120, 200, 80), C(60, 90, 40) },
		at = "sol",
		size = 6,
		rate = 3,
		speed = 0.6,
		accel = Vector3.new(0, 0.2, 0),
		life = 4,
		light = 0.2,
		alpha = 0.7,
	},
	Givre = {
		texture = SMOKE,
		colors = { C(230, 245, 255), C(180, 220, 255) },
		at = "sol",
		size = 5,
		rate = 4,
		speed = 1.2,
		accel = Vector3.new(0, -0.3, 0),
		life = 3,
		light = 0.3,
		alpha = 0.65,
	},
	Braises = {
		texture = SMOKE,
		colors = { C(70, 60, 60), C(30, 25, 25) },
		at = "corps",
		size = 5,
		rate = 4,
		speed = 2,
		accel = Vector3.new(0, 4, 0),
		life = 3.5,
		light = 0,
		alpha = 0.6,
	},
	Etincelles = {
		texture = SPARK,
		colors = { C(200, 240, 255), C(120, 200, 255) },
		at = "corps",
		size = 0.5,
		rate = 10,
		speed = 6,
		accel = Vector3.zero,
		life = 0.4,
		light = 1,
		alpha = 0,
		arcs = true,
	},
	Cristaux = {
		texture = SPARK,
		colors = { C(255, 200, 255), C(140, 230, 255) },
		at = "corps",
		size = 0.8,
		rate = 6,
		speed = 0.4,
		accel = Vector3.zero,
		life = 1.2,
		light = 1,
		alpha = 0,
	},
	Lumiere = {
		texture = SPARK,
		colors = { C(255, 245, 200), C(255, 215, 110) },
		at = "tete",
		size = 0.9,
		rate = 6,
		speed = 0.8,
		accel = Vector3.new(0, 1.5, 0),
		life = 2,
		light = 1,
		alpha = 0.1,
	},
	Ombre = {
		texture = SMOKE,
		colors = { C(90, 30, 120), C(20, 5, 30) },
		at = "corps",
		size = 4,
		rate = 4,
		speed = 1,
		accel = Vector3.new(0, 1.5, 0),
		life = 3,
		light = 0,
		alpha = 0.55,
	},
	Neant = {
		texture = SPARK,
		colors = { C(170, 140, 255), C(60, 30, 140) },
		at = "corps",
		size = 0.6,
		rate = 8,
		speed = -3,
		accel = Vector3.zero,
		life = 1.6,
		light = 1,
		alpha = 0.1,
	},
	Etoiles = {
		texture = SPARK,
		colors = { C(255, 255, 255), C(255, 225, 150) },
		at = "tete",
		size = 0.7,
		rate = 8,
		speed = 0.6,
		accel = Vector3.new(0, 0.8, 0),
		life = 2.2,
		light = 1,
		alpha = 0,
	},
}
GuardianFx.SIGNATURE = SIGNATURE

local function signature(parent: Instance, sig: Signature, mult: number): ParticleEmitter
	local e = Instance.new("ParticleEmitter")
	e.Name = "Signature"
	e.Texture = sig.texture
	e.Color = ColorSequence.new(sig.colors[1], sig.colors[2] or sig.colors[1])
	e.LightEmission = sig.light
	e.LightInfluence = if sig.light > 0.5 then 0 else 0.8
	e.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, sig.size * 0.4),
		NumberSequenceKeypoint.new(0.3, sig.size),
		NumberSequenceKeypoint.new(1, sig.size * 0.6),
	})
	e.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.2, sig.alpha),
		NumberSequenceKeypoint.new(1, 1),
	})
	e.Lifetime = NumberRange.new(sig.life * 0.6, sig.life)
	local v0, v1 = sig.speed * 0.5, sig.speed -- vitesse négative (Néant) : particules aspirées vers le corps
	e.Speed = NumberRange.new(math.min(v0, v1), math.max(v0, v1))
	e.SpreadAngle = Vector2.new(180, 180)
	e.Acceleration = sig.accel
	e.Rotation = NumberRange.new(0, 360)
	e.RotSpeed = NumberRange.new(-40, 40)
	e.Rate = sig.rate * mult
	e.Parent = parent
	return e
end

-- pièce articulée d'un gardien exclusif : aile (AileG/AileD), Tete ou Machoire (suit la tête) ; « suiveurs » =
-- lueurs Neon attachées à la pièce (LueurTete, LueurAileG...), déplacées avec elle
-- V5 : aussi Tete2/Tete3 (hydre), Machoire2/3, pattes (PatteAVG...), queue en 2 segments, Anneaux.
type Wing = {
	part: BasePart,
	rest: CFrame,
	hinge: Vector3,
	side: number,
	kind: string, -- "tete" | "machoire" | "aile" | "patte" | "queue1" | "queue2" | "anneau"
	key: string, -- suffixe de la tête (hydre) : "", "2", "3"
	phase: number, -- décalage du pas (trot en diagonale)
	followers: { { part: BasePart, rest: CFrame } },
}

-- informations V5 supplémentaires d'un modèle exclusif
type Extra = {
	zoff: number, -- décalage avant/arrière (le museau arrive au bord de la zone de capture)
	rear: number, -- extension du modèle derrière son pivot (queue), pour dégager les parois au repos
	ground: boolean, -- terrestre : court au lieu de voler
	stepLen: number, -- longueur d'un cycle de foulée (studs)
	trace: { ParticleEmitter }, -- effets dont le débit suit la vitesse
	arcs: { Beam },
}

type Vis = {
	model: Model,
	foot: number, -- hauteur du pivot au-dessus du bas du modèle (pieds posés au sol)
	groundDy: number?, -- écart entre le bas de la hitbox serveur et le vrai sol (la hitbox repose sur le nid)
	groundAt: number?,
	shift: number?, -- recul évité au repos : avance vers le chemin si la queue toucherait une paroi
	shiftGoal: number?,
	hover: number,
	lastPos: Vector3,
	speed: number, -- vitesse lissée (studs/s)
	chasing: boolean,
	state: string?,
	biome: number,
	presented: boolean,
	fx: { ParticleEmitter },
	-- modèle exclusif : pose procédurale
	wings: { Wing }?,
	pose: GuardianPose.Pose?,
	roarAt: number?,
	catchAt: number?,
	giveUpAt: number?,
	capture: number?,
	introAt: number?,
	gait: number,
	extra: Extra?,
	arcAt: number,
	souffle: Sound?, -- respiration du sommeil (boucle)
	lastWing: number,
	lastStep: number,
	lastStepIndex: number,
	vy: number?, -- §0.5 : vitesse verticale lissée de la hitbox
	volEtat: string?, -- §0.5 : dernier état aérien vu
	lev: Levitation?, -- V324 §12 : vol magique des gardiens sans ailes
}

local vis: { [BasePart]: Vis | false } = {}

-- ===== V324 §12 : vol magique des gardiens SANS AILES =====
-- Cause du bug « des gardiens décollent sans ailes visibles » : 3 des 12 gardiens exclusifs (Gardien1 Prairie,
-- Gardien2 Forêt, Gardien4 Marais) sont sculptés sans ailes (gardiens5.py : pas de wing_kind -> attribut
-- « Terrestre »), mais le serveur les fait décoller comme les autres (Vol.Gardien) ; le client ne leur donnait
-- qu'un flottement de 1 à 1,5 stud et des « ailes » à -0,2 rad… inexistantes. Résultat : un corps qui monte dans
-- les airs sans rien pour le porter. Le modèle de repli Dragon_Serpentin (biomes 4, 8, 11) n'a pas d'ailes non
-- plus. Désormais : colonne de particules de leur élément sous le corps, tourbillon d'étincelles, halo lumineux,
-- allumés seulement en vol (décollage, vol, atterrissage).
type Levitation = { emitters: { ParticleEmitter }, light: PointLight?, on: boolean }

local function levitation(root: BasePart, colors: { Color3 }, accent: Color3, mult: number): Levitation
	local at = Instance.new("Attachment")
	at.Name = "Levitation"
	at.Position = root.CFrame:PointToObjectSpace(root.Position - Vector3.new(0, root.Size.Y / 2, 0))
	at.Parent = root
	local list: { ParticleEmitter } = {}
	-- colonne : l'élément jaillit sous le corps et le porte
	local col = Instance.new("ParticleEmitter")
	col.Name = "ColonneVol"
	col.Color = ColorSequence.new(colors[1], colors[2] or colors[1])
	col.LightEmission = 0.7
	col.LightInfluence = 0.2
	col.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, root.Size.X * 0.12),
		NumberSequenceKeypoint.new(1, 0),
	})
	col.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.2),
		NumberSequenceKeypoint.new(1, 1),
	})
	col.Lifetime = NumberRange.new(0.5, 0.9)
	col.Speed = NumberRange.new(8, 14)
	col.EmissionDirection = Enum.NormalId.Bottom
	col.SpreadAngle = Vector2.new(25, 25)
	col.Acceleration = Vector3.new(0, 12, 0)
	col.Rate = 40 * mult
	col.Enabled = false
	col.Parent = at
	table.insert(list, col)
	-- tourbillon d'étincelles autour du corps (magie lisible même de loin)
	local tour = Instance.new("ParticleEmitter")
	tour.Name = "TourbillonVol"
	tour.Texture = SPARK
	tour.Color = ColorSequence.new(accent)
	tour.LightEmission = 1
	tour.LightInfluence = 0
	tour.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.8),
		NumberSequenceKeypoint.new(1, 0),
	})
	tour.Lifetime = NumberRange.new(0.8, 1.4)
	tour.Speed = NumberRange.new(2, 5)
	tour.SpreadAngle = Vector2.new(180, 180)
	tour.RotSpeed = NumberRange.new(-180, 180)
	tour.Rate = 25 * mult
	tour.Enabled = false
	tour.Parent = root
	table.insert(list, tour)
	local light: PointLight? = nil
	if GraphicsProfile.get().lights then
		local l = Instance.new("PointLight")
		l.Name = "HaloVol"
		l.Color = accent
		l.Range = math.max(12, root.Size.Z)
		l.Brightness = 1.6
		l.Shadows = false
		l.Enabled = false
		l.Parent = at
		light = l
	end
	return { emitters = list, light = light, on = false }
end

local function levitationActive(lev: Levitation?, on: boolean)
	if not lev or lev.on == on then
		return
	end
	lev.on = on
	for _, e in lev.emitters do
		e.Enabled = on
		if on then
			e:Emit(20) -- bouffée au décollage
		end
	end
	if lev.light then
		lev.light.Enabled = on
	end
end

-- Le modèle a-t-il de vraies ailes ? (pièces nommées Aile… ou Wing…, quelle que soit leur profondeur)
local function aDesAiles(m: Model): boolean
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			local n = string.lower(d.Name)
			if string.find(n, "^aile") or string.find(n, "wing") then
				return true
			end
		end
	end
	return false
end

local function footOffset(m: Model): number
	local cf, size = m:GetBoundingBox()
	return m:GetPivot().Position.Y - (cf.Position.Y - size.Y / 2)
end

-- Audit (F61) : le nom du gardien flotte juste au-dessus de sa hauteur RÉELLE (cornes et ailes comprises) ; réglé sur la
-- hitbox, il se perdait dans les ailes des grands gardiens. Les pieds du modèle sont posés au bas de la hitbox.
local function placerNom(part: BasePart, m: Model)
	local bb = part:FindFirstChildOfClass("BillboardGui")
	if bb then
		local _, taille = m:GetBoundingBox()
		-- le relief et les grands arbres le coupaient encore dans neuf biomes sur douze : dessiné par-dessus, de près
		bb.AlwaysOnTop, bb.MaxDistance = true, 120
		bb.StudsOffset = Vector3.zero
		-- lot 25 : 15 % de plus que la hauteur au repos ; debout pour rugir, la tête passait devant son propre nom
		bb.StudsOffsetWorldSpace = Vector3.new(0, taille.Y * 1.15 - part.Size.Y / 2 + 3, 0)
	end
end

-- longueur « corps » d'un modèle : extension avant-arrière (Z), indépendante de l'envergure des ailes
local function bodyLength(m: Model): number
	local lo, hi = math.huge, -math.huge
	local pv = m:GetPivot()
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			local p = pv:PointToObjectSpace(d.Position)
			lo = math.min(lo, p.Z - d.Size.Z / 2)
			hi = math.max(hi, p.Z + d.Size.Z / 2)
		end
	end
	return hi - lo
end

local function emitter(parent: Instance, fx: Fx, rateMult: number): ParticleEmitter
	local e = Instance.new("ParticleEmitter")
	e.Color = ColorSequence.new(fx.colors[1], fx.colors[2] or fx.colors[1])
	e.LightEmission = fx.light
	e.LightInfluence = if fx.light > 0.5 then 0 else 0.6
	e.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.2, fx.size),
		NumberSequenceKeypoint.new(1, 0),
	})
	e.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.3),
		NumberSequenceKeypoint.new(1, 1),
	})
	e.Lifetime = NumberRange.new(1.2, 2.4)
	e.Speed = NumberRange.new(fx.speed * 0.4, fx.speed)
	e.Drag = fx.drag or 0
	e.SpreadAngle = Vector2.new(180, 180)
	e.Acceleration = fx.accel
	e.Rotation = NumberRange.new(0, 360)
	e.RotSpeed = NumberRange.new(-90, 90)
	e.Rate = fx.rate * rateMult
	e.Parent = parent
	return e
end

-- échelle VISUELLE uniforme du biome (la zone de capture du serveur ne change pas) ; Workspace « EchelleGardiens »
-- = multiplicateur d'essai (Studio), qui reconstruit les gardiens à chaque changement
local function visualScale(biome: number): number
	local g = GameConfig.Guardian
	local base = (g.VisualScaleByBiome and g.VisualScaleByBiome[biome]) or g.VisualScale
	local w = Workspace:GetAttribute("EchelleGardiens")
	return base * (if type(w) == "number" then w else 1)
end

local function buildModel(part: BasePart, biome: number): (Model?, { ParticleEmitter }, { Wing }?, Extra?, Levitation?)
	local info = Guardians[biome] or Guardians[1]
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local folder = assets and assets:FindFirstChild("Gardiens")
	local src = info.exclusive and folder and folder:FindFirstChild(info.exclusive)
	local exclusive = src ~= nil and src:IsA("Model")
	if not exclusive then
		src = assets and assets:FindFirstChild(info.model)
	end
	if not src or not src:IsA("Model") then
		return nil, {}, nil, nil, nil
	end
	local m = src:Clone()
	m.Name = "Gardien_" .. info.name
	if not exclusive then
		m:SetAttribute("AnimSet", info.model)
	end
	-- CQ V5 : longueur du corps = longueur de la hitbox serveur (ce qu'on voit = ce qui attrape)
	-- V5 : modèle exclusif agrandi (VisualScale, PROVISOIRE) ; le surplus part vers l'arrière (queue)
	local scale = if exclusive then visualScale(biome) else 1
	m:ScaleTo(m:GetScale() * part.Size.Z * scale / bodyLength(m))
	local root: BasePart? = if exclusive then m.PrimaryPart else nil
	for _, d in m:GetDescendants() do
		if d:IsA("SurfaceAppearance") then
			-- CQ V5 : la texture du dragon de production (rouge, verte…) masquait la teinte du biome ;
			-- le gardien prend la couleur de son biome sur une matière écailleuse.
			local host = d.Parent
			if host and host:IsA("BasePart") then
				host.Color = info.skin
				host.Material = Enum.Material.Slate
			end
			d:Destroy()
		elseif d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = false
			d.CanQuery = false
			d.CanTouch = false
			if d.Name == "Neon" then
				d.Color = Neon.pour(info.accent, Neon.DOUX)
			elseif d.Name == "Oeil" or d.Name == "Pupille" then
				d.Material = Enum.Material.Neon
				d.Color = Neon.pour(info.accent, Neon.DOUX)
			end
			if not exclusive and (not root or d.Size.Magnitude > root.Size.Magnitude) then
				root = d
			end
		end
	end
	local emitters = {}
	if root then
		local p = GraphicsProfile.get()
		local fx = FX[info.fx] or FX.Braises
		-- aura le long du corps (volume de la pièce principale) + nappe au sol sous le gardien
		table.insert(emitters, emitter(root, fx, p.particles))
		local feet = Instance.new("Attachment")
		feet.Name = "Sol"
		feet.Position = root.CFrame:PointToObjectSpace(root.Position - Vector3.new(0, root.Size.Y / 2, 0))
		feet.Parent = root
		local ground = emitter(feet, fx, p.particles * 0.6)
		ground.SpreadAngle = Vector2.new(80, 80)
		ground.Speed = NumberRange.new(fx.speed * 0.6, fx.speed * 1.4)
		table.insert(emitters, ground)
		if p.lights then
			local light = Instance.new("PointLight")
			light.Color = info.accent
			light.Range = part.Size.Z
			light.Brightness = 0.7
			light.Shadows = false
			light.Parent = root
		end
	end
	local wings: { Wing }? = nil
	local extra: Extra? = nil
	if exclusive then
		local pv = m:GetPivot()
		local p = GraphicsProfile.get()
		-- museau au bord avant de la zone de capture (hitbox + CatchDistance/2) : la gueule « touche » quand on est pris
		local front, rear = math.huge, -math.huge
		for _, d in m:GetDescendants() do
			if d:IsA("BasePart") then
				local z = pv:PointToObjectSpace(d.Position).Z
				front = math.min(front, z - d.Size.Z / 2)
				rear = math.max(rear, z + d.Size.Z / 2)
			end
		end
		local ex: Extra = {
			zoff = (-part.Size.Z / 2 - GameConfig.Guardian.CatchDistance / 2) - front,
			rear = rear,
			ground = m:GetAttribute("Terrestre") == true,
			stepLen = part.Size.Z * scale * 0.45,
			trace = {},
			arcs = {},
		}
		local sig = SIGNATURE[info.fx]
		local mult = p.particles * (if GraphicsProfile.reducedEffects then 0.5 else 1)
		if sig and root and mult > 0 then
			local host: BasePart = root
			local head = m:FindFirstChild("Tete")
			if sig.at == "tete" and head and head:IsA("BasePart") then
				host = head
			end
			local at = Instance.new("Attachment")
			at.Name = "Signature"
			if sig.at == "sol" then
				at.Position = host.CFrame:PointToObjectSpace(host.Position - Vector3.new(0, host.Size.Y / 2, 0))
			end
			at.Parent = host
			local e = signature(at, sig, mult)
			if sig.at == "corps" then
				e.Parent = host -- émission dans tout le volume du corps
				at:Destroy()
			end
			table.insert(emitters, e)
			if sig.trace then
				table.insert(ex.trace, e)
			end
			-- foudre : arcs entre la tête, les ailes et la queue (faisceaux qui changent de forme)
			if sig.arcs and p.beams and not GraphicsProfile.reducedEffects then
				local anchors = {}
				for _, n in { "Tete", "AileG", "AileD", "Queue1", "Queue2", "Corps" } do
					local q = m:FindFirstChild(n)
					if q and q:IsA("BasePart") then
						local a = Instance.new("Attachment")
						a.Name = "Arc"
						a.Parent = q
						table.insert(anchors, a)
					end
				end
				for k = 1, math.min(3, #anchors - 1) do
					local b = Instance.new("Beam")
					b.Attachment0 = anchors[k]
					b.Attachment1 = anchors[#anchors]
					b.Texture = SPARK
					b.TextureSpeed = 4
					b.LightEmission = 1
					b.LightInfluence = 0
					b.Color = ColorSequence.new(sig.colors[1], sig.colors[2])
					b.Width0, b.Width1 = 0.6, 0.25
					b.Segments = 12
					b.FaceCamera = true
					b.Transparency = NumberSequence.new(1)
					b.Parent = anchors[k]
					table.insert(ex.arcs, b)
				end
			end
		end
		extra = ex
		local list: { Wing } = {}
		local byName: { [string]: Wing } = {}
		for _, w in m:GetChildren() do
			local hinge = w:FindFirstChild("Charniere")
			if w:IsA("BasePart") and hinge and hinge:IsA("Attachment") then
				local rest = pv:ToObjectSpace(w.CFrame)
				local n = w.Name
				local kind = if string.match(n, "^Tete")
					then "tete"
					elseif string.match(n, "^Machoire") then "machoire"
					elseif string.match(n, "^Patte") then "patte"
					elseif n == "Queue1" then "queue1"
					elseif n == "Queue2" then "queue2"
					elseif n == "Anneaux" then "anneau"
					else "aile"
				-- trot en diagonale : avant gauche + arrière droit ensemble, puis l'autre diagonale
				local phase = if n == "PatteAVG" or n == "PatteARD" then 0 else math.pi
				local j: Wing = {
					part = w,
					rest = rest,
					hinge = pv:PointToObjectSpace(hinge.WorldPosition),
					side = if rest.Position.X >= 0 then 1 else -1,
					kind = kind,
					key = string.match(n, "(%d)$") or "",
					phase = phase,
					followers = {},
				}
				byName[w.Name] = j
				table.insert(list, j)
			end
		end
		for _, d in m:GetChildren() do
			-- un néon très clair sature en tache blanche à l'écran. Lot 24 (F463) : sa vraie teinte, un peu ravivée quand elle
			-- est pâle (l'or d'Auréon et des couronnes sortait en jaune citron)
			if d:IsA("BasePart") and d.Material == Enum.Material.Neon and string.match(d.Name, "^Lueur") then
				local h, sat, val = d.Color:ToHSV()
				local vue = Color3.fromHSV(h, if sat > 0.05 then math.max(sat, 0.45) else sat, val)
				d.Color = Neon.pour(vue, Neon.DOUX)
			end
			local owner = d:IsA("BasePart") and string.match(d.Name, "^Lueur(%w+)$")
			local j = owner and byName[owner]
			if j then
				table.insert(j.followers, { part = d :: BasePart, rest = pv:ToObjectSpace((d :: BasePart).CFrame) })
			end
		end
		-- les têtes et la base de la queue d'abord (mâchoires et bout de queue en dépendent)
		local function rank(j: Wing): number
			return if j.kind == "tete" or j.kind == "queue1" then 0 else 1
		end
		table.sort(list, function(a, b)
			return rank(a) < rank(b)
		end)
		wings = list
		-- V324 §12 : sans aile articulée (attribut « Terrestre » absent d'un ancien modèle, ailes sans charnière),
		-- le gardien est traité comme terrestre : pose de lévitation et vol magique, jamais « des ailes invisibles »
		local ailes = false
		for _, j in list do
			ailes = ailes or j.kind == "aile"
		end
		ex.ground = ex.ground or not ailes
	end
	local lev: Levitation? = nil
	if root and ((extra ~= nil and extra.ground) or (extra == nil and not aDesAiles(m))) then
		local p = GraphicsProfile.get()
		local fx = FX[info.fx] or FX.Braises
		lev =
			levitation(root, fx.colors, info.accent, p.particles * (if GraphicsProfile.reducedEffects then 0.5 else 1))
	end
	m.Parent = Workspace:FindFirstChild("VisuelsLocaux") or Workspace
	-- Phase 3 (grande livraison) : silhouette lisible dans le décor de son biome (contour à la couleur du gardien,
	-- masqué derrière le décor). Au plus 12 gardiens : bien sous la limite de 31 Highlight simultanés.
	local contour = Instance.new("Highlight")
	contour.Name = "Contour"
	contour.FillTransparency = 1
	contour.OutlineColor = info.accent
	contour.OutlineTransparency = 0.35
	contour.DepthMode = Enum.HighlightDepthMode.Occluded
	contour.Parent = m
	return m, emitters, wings, extra, lev
end

-- secousse de caméra du rugissement (désactivable : Réglages > Secousses)
local shakeUntil, shakePower = 0, 0
local function shake(power: number, seconds: number)
	if not GraphicsProfile.secousses or GraphicsProfile.reducedEffects then
		return
	end
	shakeUntil = os.clock() + seconds
	shakePower = power
end
RunService:BindToRenderStep("SecousseGardien", Enum.RenderPriority.Camera.Value + 1, function()
	local left = shakeUntil - os.clock()
	local cam = Workspace.CurrentCamera
	if left > 0 and cam then
		local a = shakePower * math.min(1, left * 2)
		local t = os.clock() * 31
		cam.CFrame *= CFrame.Angles(math.sin(t) * a, math.sin(t * 1.3) * a, 0)
	end
end)

-- Présentation à la première rencontre : bandeau-titre au-dessus de la barre de menus. Audit F311 : en haut de l'écran, il
-- cachait la tête du gardien qu'il présente, et son nom flottait juste à côté.
local function presentation(info: Guardians.Guardian, part: BasePart)
	local pg = Players.LocalPlayer:FindFirstChild("PlayerGui")
	if not pg then
		return
	end
	-- CQ V10 final : le bandeau passait par-dessus une fenêtre ouverte. On attend qu'elle soit fermée (20 s au plus) ; si
	-- elle reste ouverte, la présentation est simplement sautée. Audit F372 : la fenêtre est cherchée à chaque tour. Gardée
	-- en mémoire, elle semblait encore ouverte une fois jetée, ou fermée après un changement d'onglet.
	local t0 = os.clock()
	while Scene.occupe() do
		if os.clock() - t0 > 20 then
			return
		end
		task.wait(0.25)
	end
	local gui = Instance.new("ScreenGui")
	gui.Name = "PresentationGardien"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 20
	local frame = Instance.new("Frame")
	local haut = if Kit.tel() then 58 else 92
	frame.AnchorPoint = Vector2.new(0.5, 1)
	frame.Position = UDim2.new(0.5, 0, 1, -Kit.px(if Kit.manette then 13.4 elseif Kit.tel() then 7 else 10))
	frame.BackgroundColor3 = Kit.NOIR
	frame.BackgroundTransparency = 1
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, Kit.px(0.8))
	corner.Parent = frame
	local title = Instance.new("TextLabel")
	title.BackgroundTransparency = 1
	title.Size = UDim2.new(1, 0, 0.42, 0)
	title.Position = UDim2.fromScale(0, 0.06)
	title.Font = Enum.Font.BuilderSansExtraBold
	title.TextScaled = true
	title.TextColor3 = info.accent
	title.TextTransparency = 1
	title.Text = string.gsub(string.gsub(string.upper(info.title), "é", "É"), "ê", "Ê")
	title.Parent = frame
	local name = title:Clone()
	name.Size = UDim2.new(1, 0, 0.5, 0)
	name.Position = UDim2.fromScale(0, 0.46)
	name.Font = Enum.Font.FredokaOne
	name.TextColor3 = Color3.new(1, 1, 1)
	name.Text = info.name
	local ns = Instance.new("UIStroke")
	ns.Color = Kit.NOIR
	ns.Thickness = 2
	ns.Transparency = 1
	ns.Parent = name
	name.Parent = frame
	local sc = Instance.new("UISizeConstraint")
	sc.MaxSize = Vector2.new(520, haut)
	sc.Parent = frame
	-- au téléphone, 60 % de l'écran mordaient sur la carte « Objectif »
	frame.Size = if Kit.tel() then UDim2.fromOffset(Kit.px(34), haut) else UDim2.new(0.6, 0, 0, haut)
	frame.Parent = gui
	gui.Parent = pg
	Hud.titre(3.5)
	local nom = part:FindFirstChildOfClass("BillboardGui")
	if nom then
		nom.Enabled = false
	end
	local function fade(to: number, t: number)
		local info_ = TweenInfo.new(t, Enum.EasingStyle.Quad)
		TweenService:Create(frame, info_, { BackgroundTransparency = 0.35 + 0.65 * to }):Play()
		TweenService:Create(title, info_, { TextTransparency = to }):Play()
		TweenService:Create(name, info_, { TextTransparency = to }):Play()
		TweenService:Create(ns, info_, { Transparency = to }):Play()
	end
	fade(0, 0.4)
	task.delay(2.8, function()
		fade(1, 0.6)
		task.wait(0.7)
		gui:Destroy()
		if nom then
			nom.Enabled = true
		end
	end)
end

-- Modèle exclusif : pose procédurale (Logic/GuardianPose) + ailes articulées
local function animateExclusive(v: Vis, part: BasePart, dt: number, chasing: boolean, speed: number, hrp: BasePart?)
	local now = os.clock()
	if chasing and not v.chasing then
		v.roarAt = now
		for _, e in v.fx do
			e:Emit(25) -- éruption d'élément au départ de la poursuite
		end
		if hrp and (hrp.Position - part.Position).Magnitude < 70 then
			shake(0.006, 0.9)
		end
	elseif v.chasing and not chasing then
		v.giveUpAt = now
	end
	v.chasing = chasing
	local pitch = 1.12 - 0.03 * (v.biome - 1) -- les gardiens des derniers biomes grondent plus grave
	local root = v.model.PrimaryPart
	if root and v.roarAt == now then
		son(root, "rugissement", 0.9, pitch, 260)
	end
	local cap = part:GetAttribute("Capture") :: number?
	if cap and cap ~= v.capture then
		if v.capture ~= nil or Workspace:GetServerTimeNow() - cap < 2 then
			v.catchAt = now
			if root then
				son(root, "claquement", 0.9, pitch, 120)
			end
		end
		v.capture = cap
	end
	local demo = part:GetAttribute("Demo") :: string?
	local ex = v.extra :: Extra
	-- direction du joueur dans le repère du gardien (tête vers -Z ; positif = à gauche)
	local look: number? = nil
	if hrp then
		local rel = part.CFrame:PointToObjectSpace(hrp.Position)
		if rel.Magnitude < 90 then
			look = math.atan2(-rel.X, -rel.Z)
		end
	end
	local target = GuardianPose.compute(if demo
		then GuardianPose.demo(demo, now, ex.ground)
		else {
			ground = ex.ground,
			look = look,
			t = now,
			chasing = chasing,
			moving = speed > 1,
			near = hrp ~= nil and (hrp.Position - part.Position).Magnitude < 80,
			sinceRoar = v.roarAt and now - v.roarAt,
			sinceCatch = v.catchAt and now - v.catchAt,
			sinceGiveUp = v.giveUpAt and now - v.giveUpAt,
			sinceIntro = v.introAt and now - v.introAt,
		})
	-- §0.5 : vol aérien (décollage, poursuite en l'air, atterrissage) : pose imposée par-dessus le mode
	local volG = part:GetAttribute("EnVol") :: string?
	if volG ~= v.volEtat then
		if volG == "decollage" then
			for _, e in v.fx do
				e:Emit(30) -- bourrasque d'élément au décollage
			end
			if root then
				son(root, "rugissement", 0.7, pitch * 1.05, 220)
			end
		end
		v.volEtat = volG
	end
	if volG and not demo and target.mode ~= "Capture" then
		local f = if volG == "decollage" then 9 elseif volG == "atterrissage" then 7.5 else 6.5
		target.hover = 1 + 0.5 * math.sin(now * f)
		target.wing = if volG == "atterrissage"
			then 0.45 + 0.35 * math.sin(now * f)
			else 0.25 + 0.75 * math.sin(now * f)
		target.legFold = if volG == "atterrissage" then 0.1 else 0.85
		target.stride = 0
		target.breath = 0
		target.pitch = math.clamp((v.vy or 0) / 45, -0.35, 0.35) - 0.05
		target.tail = 0.25 * math.sin(now * 3)
		if ex.ground then
			-- terrestre sans ailes : lévitation élémentaire (V324 §12 : portée visible par son élément), corps qui
			-- ondule, pattes repliées sous lui comme un nageur ; aucune « aile » à animer
			target.wing = 0
			target.hover = 2 + 0.6 * math.sin(now * 2.4)
			target.breath = 0.25 * math.sin(now * 2.2)
			target.tail = 0.35 * math.sin(now * 2.5)
			target.legFold = 0.6 + 0.25 * math.sin(now * 2.4)
		end
	end
	levitationActive(v.lev, volG ~= nil and not demo)
	local cur = GuardianPose.blend(v.pose or target, target, dt)
	v.pose = cur
	v.state = cur.mode
	-- foulées calées sur la distance réellement parcourue (aucun glissement) ; en démonstration, sur place
	local pace = if demo then 22 else speed
	v.gait = (v.gait + pace * dt / ex.stepLen * 2 * math.pi) % (2 * math.pi)
	local stride = cur.stride * math.min(1, pace / 6)
	for _, e in ex.trace do
		e.Enabled = pace > 4
	end
	if #ex.arcs > 0 and now > v.arcAt then
		-- arcs : visibles par éclats brefs, plus fréquents en poursuite (jamais de flash plein écran)
		v.arcAt = now + (if cur.mode == "Poursuite" or cur.mode == "Rugissement" then 0.12 else 0.5)
		for _, b in ex.arcs do
			local on = math.random() < (if cur.mode == "Sommeil" then 0.15 else 0.5)
			b.Transparency = NumberSequence.new(if on then 0.1 else 1)
			b.CurveSize0 = (math.random() - 0.5) * 12
			b.CurveSize1 = (math.random() - 0.5) * 12
		end
	end
	if root then
		-- respiration audible seulement pendant le sommeil (boucle douce)
		if cur.mode == "Sommeil" and not v.souffle then
			local s = son(root, "respiration", 0.35, pitch, 70)
			s.Looped = true
			v.souffle = s
		elseif cur.mode ~= "Sommeil" and v.souffle then
			v.souffle:Destroy()
			v.souffle = nil
		end
		-- battement : quand les ailes repartent vers le bas en vol
		if cur.hover > 0.8 and v.lastWing > cur.wing and v.lastWing - cur.wing > 0.004 and cur.wing > 0.55 then
			if now - (v.lastStep :: number) > 0.25 then
				son(root, "battement", 0.55, pitch, 140)
				v.lastStep = now
			end
		end
		-- pas lourds des terrestres : à chaque appui (demi-cycle de foulée)
		if ex.ground and stride > 0.1 then
			local step = math.floor(v.gait / math.pi)
			if step ~= v.lastStepIndex then
				v.lastStepIndex = step
				son(root, "pas", 0.6, pitch, 120)
			end
		end
	end
	v.lastWing = cur.wing
	-- sol réel et dégagement arrière (rayons 4 fois par seconde ; visuel seulement, la hitbox ne bouge pas)
	if now > (v.groundAt or 0) then
		v.groundAt = now + 0.25
		local rp = RaycastParams.new()
		rp.FilterType = Enum.RaycastFilterType.Exclude
		local ignore: { Instance } = { v.model }
		local loc = Workspace:FindFirstChild("VisuelsLocaux")
		if loc then
			table.insert(ignore, loc)
		end
		for _, pl in Players:GetPlayers() do
			if pl.Character then
				table.insert(ignore, pl.Character)
			end
		end
		rp.FilterDescendantsInstances = ignore
		local bottom = part.Position.Y - part.Size.Y / 2
		local hit = Workspace:Raycast(part.Position, Vector3.new(0, -(part.Size.Y / 2 + 12), 0), rp)
		v.groundDy = if hit and not volG then math.clamp(hit.Position.Y - bottom, -8, 1) else 0
		local reach = ex.zoff + ex.rear + 2
		local back = Workspace:Raycast(part.Position, part.CFrame.LookVector * -reach, rp)
		v.shiftGoal = if back then reach - back.Distance else 0
	end
	local resting = not chasing and speed < 1 and not demo
	v.shift = (v.shift or 0) + ((if resting then v.shiftGoal or 0 else 0) - (v.shift or 0)) * math.min(1, dt * 2)
	local cf = part.CFrame
		* CFrame.new(
			0,
			-part.Size.Y / 2 + (v.groundDy or 0) + v.foot + cur.hover + cur.breath * 0.5,
			-cur.forward + ex.zoff - (v.shift :: number)
		)
		* CFrame.Angles(cur.pitch, cur.yaw, 0)
	v.model:PivotTo(cf)
	local heads: { [string]: CFrame } = {}
	local tailCf = cf
	for _, w in v.wings :: { Wing } do
		local base: CFrame
		local function rot(parent: CFrame, r: CFrame): CFrame
			return parent * CFrame.new(w.hinge) * r * CFrame.new(-w.hinge)
		end
		if w.kind == "tete" then
			-- hydre : chaque tête ondule un peu à son rythme
			local sway = if w.key == "" then 0 else 0.12 * math.sin(now * 1.1 + tonumber(w.key) :: number)
			base = rot(cf, CFrame.Angles(0, cur.headYaw + sway, 0) * CFrame.Angles(cur.head + sway * 0.5, 0, 0))
			heads[w.key] = base
		elseif w.kind == "machoire" then
			base = rot(heads[w.key] or cf, CFrame.Angles(-cur.jaw, 0, 0))
		elseif w.kind == "patte" then
			local a = if stride > 0.01 then stride * math.sin(v.gait + w.phase) else -cur.legFold
			base = rot(cf, CFrame.Angles(a, 0, 0))
		elseif w.kind == "queue1" then
			base = rot(cf, CFrame.Angles(0, cur.tail, 0))
			tailCf = base
		elseif w.kind == "queue2" then
			base = rot(tailCf, CFrame.Angles(0, cur.tail * 1.4, 0))
		elseif w.kind == "anneau" then
			base = rot(cf, CFrame.Angles(0, 0, now * 0.5))
		else
			base = rot(cf, CFrame.Angles(0, 0, w.side * cur.wing))
		end
		w.part.CFrame = base * w.rest
		for _, f in w.followers do
			f.part.CFrame = base * f.rest
		end
	end
end

-- ===== V253 « game feel » : ressenti de la poursuite du joueur LOCAL (aucune règle changée) =====
-- Le serveur publie « CibleId » (UserId du voleur poursuivi) sur la boîte du gardien. Tension 0..1 selon la distance
-- au corps (Logic/Sensations) : vignette rouge, battements de cœur qui accélèrent, boucle de tension, indicateur
-- « Il te talonne ! / Il se rapproche / Tu le distances » avec une jauge sans chiffre. Secousse discrète quand on
-- est rattrapé ; « Échappé ! » (son + éclat) quand le gardien abandonne alors qu'on tient toujours l'œuf.
local PS = SensationsJeu.Poursuite
local suivi: Sensations.Suivi = {}
local prochainCoeur = 0
local rattrapeA = 0

local function estMaCible(part: BasePart): boolean
	if part:GetAttribute("Chasing") ~= true then
		return false
	end
	-- V324 §16 : l'état serveur unique du joueur fait foi (biome du gardien qui le poursuit)
	local mien = Players.LocalPlayer:GetAttribute("Poursuite")
	if mien ~= nil and part:GetAttribute("Guardian") ~= mien then
		return false
	end
	local cible = part:GetAttribute("CibleId")
	if cible ~= nil then
		return cible == Players.LocalPlayer.UserId
	end
	-- serveur plus ancien (sans CibleId) : tout gardien en chasse compte si je porte un œuf
	return Players.LocalPlayer:GetAttribute("CarryingEgg") == true
end

local function distanceAuCorps(part: BasePart, pos: Vector3): number
	local lp_ = part.CFrame:PointToObjectSpace(pos)
	local h = part.Size / 2
	return GuardianHit.distanceToBox(lp_.X, lp_.Y, lp_.Z, h.X, h.Y, h.Z)
end

local affiche = false -- V324 §16 : alerte, jauge, vignette ou boucle de tension actuellement montrées

local function poursuiteLocale(distance: number?)
	local now = os.clock()
	local joueur = Players.LocalPlayer
	local porte = joueur:GetAttribute("CarryingEgg") == true
	local surete = joueur:GetAttribute("EggSecured") == true
	-- V324 §16 : un seul état serveur (attribut « Poursuite »). Sans lui, sans œuf ou en zone sûre : aucune poursuite,
	-- quoi que disent les attributs du gardien (réplication décalée, gardien hors de portée de diffusion…)
	if not Capture.poursuiteActive(joueur:GetAttribute("Poursuite"), porte, surete) then
		distance = nil
	end
	local rattrape = now - rattrapeA < 0.5
	local etat, ev = Sensations.suiviPoursuite(suivi, distance ~= nil, porte, surete, rattrape, now, PS)
	suivi = etat
	if ev == "debut" then
		SensationsFx.flash(Color3.fromRGB(200, 20, 30), 0.82, 0.5)
		SensationsFx.pouls(1)
		prochainCoeur = now + 0.4
	elseif ev == "rattrape" then
		rattrapeA = 0 -- l'impact lui-même est joué à la réception de « EtourdiFin » (voir start)
	elseif ev == "echappe" then
		SensationsFx.son("Echappe", 0.9)
		SensationsFx.flash(Color3.fromRGB(255, 225, 120), 0.8, 0.6)
		SensationsFx.bandeau("Échappé !", Color3.fromRGB(255, 220, 90), "Le gardien abandonne", 1.5)
		local char = joueur.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
		if hrp then
			SensationsFx.eclat(hrp.Position + Vector3.new(0, 2, 0), 40, Color3.fromRGB(255, 220, 90), 16)
		end
	end
	if distance == nil then
		-- V324 §16 (bug « Il te talonne ! » resté affiché) : l'ancienne remise à zéro n'avait lieu que sur un
		-- ÉVÉNEMENT (fin, échappé, rattrapé). Quand l'impact arrivait avant la fin de la chasse (attributs répliqués
		-- dans un autre ordre), l'événement était consommé alors que l'alerte était encore montrée, puis plus aucun
		-- événement ne venait : alerte, jauge, vignette et boucle restaient pour toujours. Désormais : remise à zéro
		-- dès que la poursuite n'est plus active, une fois, sans dépendre d'aucun événement.
		if affiche or ev ~= nil then
			affiche = false
			SensationsFx.vignette(0)
			SensationsFx.indicateur(nil, 0)
			SensationsFx.tension(0)
		end
		return
	end
	affiche = true
	local t = Sensations.tension(distance, PS)
	SensationsFx.vignette(Sensations.vignette(t, PS))
	-- audit F311 : pendant l'introduction, la jauge tient sous la consigne, donc sur l'œuf porté : seulement s'il approche
	local loin = joueur:GetAttribute("IntroEtape") == "fuite" and distance > PS.Indicateur[2].jusqua
	SensationsFx.indicateur(if loin then nil else Sensations.libelleDistance(distance, PS), t)
	SensationsFx.tension(PS.VolumeTension * t)
	local iv = Sensations.intervalleBattement(t, PS)
	if iv and now >= prochainCoeur then
		prochainCoeur = now + iv
		SensationsFx.pouls(t)
		SensationsFx.son("Coeur", 0.5 + 0.5 * t)
	end
end

local function update(dt: number)
	local cam = Workspace.CurrentCamera
	if not cam then
		return
	end
	local camPos = cam.CFrame.Position
	local char = Players.LocalPlayer.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	local distMoi: number? = nil -- V253 : distance au gardien qui me poursuit (le plus proche)
	for _, part in CollectionService:GetTagged("Gardien") do
		if not part:IsA("BasePart") then
			continue
		end
		if hrp and estMaCible(part) then
			local d = distanceAuCorps(part, hrp.Position)
			if distMoi == nil or d < distMoi then
				distMoi = d
			end
		end
		local entry = vis[part]
		if entry == nil then
			local biome = part:GetAttribute("Guardian") :: number? or 1
			local ok, m, emitters, wings, extra, lev = pcall(buildModel, part, biome)
			if not ok then
				warn("GuardianFx : modèle du biome", biome, "non construit :", m)
				m = nil
			end
			if not m then
				part.Transparency = 0 -- repli : la boîte provisoire reste visible
				vis[part] = false
				continue
			end
			local created: Vis = {
				model = m,
				foot = footOffset(m),
				hover = 0,
				lastPos = part.Position,
				speed = 0,
				chasing = false,
				state = nil,
				biome = biome,
				presented = part.Name == "GardienRenfort", -- un renfort n'est pas présenté une 2e fois
				fx = emitters,
				wings = wings,
				extra = extra,
				lev = lev,
				gait = 0,
				arcAt = 0,
				lastWing = 0,
				lastStep = 0,
				lastStepIndex = 0,
			}
			vis[part] = created
			entry = created
			placerNom(part, m)
		end
		if entry == false then
			continue
		end
		local v = entry :: Vis
		-- LOD : rien à animer au-delà de la distance du niveau graphique (220 à 380 studs ; les biomes sont longs)
		local far = (part.Position - camPos).Magnitude > GraphicsProfile.get().guardianFar
		if far then
			if v.model.Parent then
				v.model.Parent = nil
			end
			continue
		elseif not v.model.Parent then
			v.model.Parent = Workspace:FindFirstChild("VisuelsLocaux") or Workspace
		end
		-- présentation à la première approche
		if not v.presented and hrp and (hrp.Position - part.Position).Magnitude < 70 then
			v.presented = true
			v.introAt = os.clock()
			CreatureAnim.oneShot(v.model, "Rugissement")
			if v.extra and v.model.PrimaryPart then
				son(v.model.PrimaryPart, "rugissement", 0.8, 1.12 - 0.03 * (v.biome - 1), 260)
			end
			task.spawn(presentation, Guardians[v.biome] or Guardians[1], part) -- peut attendre la fermeture d'une fenêtre
		end
		local chasing = part:GetAttribute("Chasing") == true
		-- CQ V6 : vitesse lissée. Les positions répliquées arrivent moins souvent que les images : la vitesse brute
		-- alternait 0 / double, le mode basculait Retour/Sommeil à chaque image (respiration recréée ~28 fois/s).
		local raw = (part.Position - v.lastPos).Magnitude / math.max(dt, 1 / 240)
		local vyRaw = (part.Position.Y - v.lastPos.Y) / math.max(dt, 1 / 240) -- §0.5 : montée / descente
		v.vy = (v.vy or 0) + (vyRaw - (v.vy or 0)) * math.min(1, dt * 6)
		v.lastPos = part.Position
		v.speed += (raw - v.speed) * math.min(1, dt * 6)
		local speed = v.speed
		if v.wings then
			animateExclusive(v, part, dt, chasing, speed, hrp)
			continue
		end
		local state = if chasing then "Vol" elseif speed > 1 then "Plane" else "Repos"
		local volG = part:GetAttribute("EnVol") :: string?
		levitationActive(v.lev, volG ~= nil) -- V324 §12 : repli sans ailes (Dragon_Serpentin) porté par la magie
		if volG ~= v.volEtat then
			if volG == "decollage" then
				CreatureAnim.oneShot(v.model, "Decollage") -- §0.5 : décollage du gardien
			elseif volG == "atterrissage" then
				CreatureAnim.oneShot(v.model, "Atterrissage")
			end
			v.volEtat = volG
		end
		if chasing and not v.chasing then
			CreatureAnim.oneShot(v.model, "Rugissement")
			for _, e in v.fx do
				e:Emit(25) -- éruption d'élément au départ de la poursuite
			end
		end
		v.chasing = chasing
		if state ~= v.state then
			CreatureAnim.loop(v.model, state, nil, 0.45)
			v.state = state
		end
		-- vol rasant pendant la poursuite, posé au nid ; transition douce (pas de saut)
		local targetHover = if state == "Repos" then 0 else 2.5
		v.hover += (targetHover - v.hover) * math.min(1, dt * 3)
		local bob = if state == "Repos" then 0 else math.sin(os.clock() * 4) * 0.35
		v.model:PivotTo(part.CFrame * CFrame.new(0, -part.Size.Y / 2 + v.foot + v.hover + bob, 0))
	end
	poursuiteLocale(distMoi)
	for part, entry in vis do
		if not part.Parent then
			if entry ~= false then
				(entry :: Vis).model:Destroy()
			end
			vis[part] = nil
		end
	end
end

function GuardianFx.start()
	RunService.RenderStepped:Connect(update)
	-- V253 : rattrapé (le serveur publie la fin de l'étourdissement à chaque capture)
	Players.LocalPlayer:GetAttributeChangedSignal("EtourdiFin"):Connect(function()
		if Players.LocalPlayer:GetAttribute("EtourdiFin") ~= nil then
			rattrapeA = os.clock()
			SensationsFx.flash(Color3.fromRGB(255, 40, 40), 0.55, 0.6)
			SensationsFx.son("Impact", 0.8)
			shake(PS.SecousseImpact, PS.DureeImpact)
			-- V324 §15 : recul court (non graphique) appliqué à MON personnage (le client en est propriétaire) ;
			-- en vol, la chute contrôlée (VolFx) s'en charge : seulement une poussée horizontale légère
			local recul = Players.LocalPlayer:GetAttribute("ReculCapture")
			local char = Players.LocalPlayer.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
			if typeof(recul) == "Vector3" and hrp then
				local auSol = recul.Y > 0.5
				local h = Vector3.new(recul.X, 0, recul.Z) * CaptureCfg.ReculVitesse * (if auSol then 1 else 0.4)
				hrp.AssemblyLinearVelocity = h + Vector3.new(0, if auSol then CaptureCfg.ReculHaut else 0, 0)
			end
		end
	end)
	-- essais de taille : un changement d'échelle reconstruit tous les gardiens (sinon le modèle en cache resterait)
	Workspace:GetAttributeChangedSignal("EchelleGardiens"):Connect(function()
		for part, entry in vis do
			if entry ~= false then
				(entry :: Vis).model:Destroy()
			end
			vis[part] = nil
		end
	end)
end

-- Pour les tests : nombre de gardiens matérialisés
function GuardianFx.count(): number
	local n = 0
	for _, e in vis do
		if e then
			n += 1
		end
	end
	return n
end

return GuardianFx
