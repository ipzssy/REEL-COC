--!strict
-- Cinématique d'éclosion (client, purement visuelle : le serveur a déjà créé le dragon et envoie HatchReveal).
-- Séquence (REFERENCES/DIRECTION_ARTISTIQUE_V2.md) :
--  1 l'œuf apparaît sur un socle magique · 2 la caméra se place · 3 l'œuf tourne et vacille · 4 les runes s'allument ·
--  5 l'énergie se concentre · 6 fissures lumineuses · 7 la coquille s'ouvre · 8 explosion de particules ·
--  9 le dragon apparaît · 10 présentation · 11 fiche nom / rareté / taille / mutation / stats.
-- Paliers de rareté (ordre du catalogue) : 1-2 sobre ; 3-4 + liens d'énergie ; 5-7 + rayons, secousse, flash doré ;
-- 8+ + ciel étoilé, double onde de choc, teinte d'écran. Bouton « Passer » ; profil allégé sur téléphone.
-- Effets : ParticleEmitter, Beam, Neon, PointLight — textures de particules par défaut de Roblox tant que les
-- textures originales (REFERENCES) ne sont pas importées (ids à renseigner dans TEXTURES).
-- Finalisation (2026-12-18) : bandes cinéma, Échap/B pour passer, version express groupée, bannière de rareté, contre-jour.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local ContentProvider = game:GetService("ContentProvider")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")

local Shared = game.ReplicatedStorage.Shared
local Catalog = require(Shared.Catalog)
local Net = require(Shared.Net)
local ModelFactory = require(Shared.Util.ModelFactory)
local Neon = require(Shared.Util.Neon)
local EggFamilies = require(game.ReplicatedStorage.Shared.Logic.EggFamilies)
local GraphicsProfile = require(script.Parent.GraphicsProfile)
local CreatureAnim = require(script.Parent.CreatureAnim)
local Scene = require(script.Parent.Scene)
local SensationsFx = require(script.Parent.SensationsFx)
local Sensations = require(Shared.Logic.Sensations)
local SensationsJeu = require(Shared.Config.SensationsJeu)
local State = require(script.Parent.State)
local Donnees = require(script.Parent.Parent.UI.Donnees)
local Resultat = require(script.Parent.Parent.UI.Resultat)

local player = Players.LocalPlayer
local HatchReveal = {}

-- Textures originales à importer (Asset Manager) ; vide = texture par défaut de ParticleEmitter.
local TEXTURES = { spark = "", shard = "", glow = "", rune = "" }
local ORIGIN = Vector3.new(0, 2400, 0) -- scène isolée, hors du monde

-- CQ V5 : sons originaux synthétisés (tools/synth_hatch_sounds.py, assets Audio du compte créateur)
local SOUNDS = {
	charge = "rbxassetid://123037261274957",
	fissure = "rbxassetid://139364148020472",
	eclat = "rbxassetid://97446277468249",
	revelation = "rbxassetid://124694982710558",
}

-- CQ V5 : couleurs de chaque famille d'œuf (coquille = éclats, lueur = fissures, runes, énergie)
local FAMILY_COLORS: { [string]: { shell: Color3, glow: Color3 } } = {
	Feu = { shell = Color3.fromRGB(125, 35, 22), glow = Color3.fromRGB(255, 150, 50) },
	Glace = { shell = Color3.fromRGB(150, 205, 255), glow = Color3.fromRGB(200, 240, 255) },
	Nature = { shell = Color3.fromRGB(95, 170, 75), glow = Color3.fromRGB(175, 245, 115) },
	Electricite = { shell = Color3.fromRGB(45, 55, 150), glow = Color3.fromRGB(255, 230, 90) },
	Cristal = { shell = Color3.fromRGB(185, 125, 235), glow = Color3.fromRGB(255, 175, 250) },
	Lumiere = { shell = Color3.fromRGB(250, 238, 200), glow = Color3.fromRGB(255, 210, 120) },
	Tenebres = { shell = Color3.fromRGB(45, 28, 65), glow = Color3.fromRGB(175, 95, 245) },
	Cosmique = { shell = Color3.fromRGB(35, 35, 95), glow = Color3.fromRGB(185, 165, 255) },
}

local function sfx(parent: Instance, key: string, volume: number, pitch: number?)
	local id = (SOUNDS :: any)[key] :: string
	if string.find(id, "__") then
		return -- son non importé
	end
	local snd = Instance.new("Sound")
	snd.SoundId = id
	snd.Volume = volume
	snd.SoundGroup = game:GetService("SoundService"):FindFirstChild("Effets") :: SoundGroup? -- CQ V9 : volume « Effets sonores »
	snd.PlaybackSpeed = pitch or 1
	snd.Parent = parent
	snd:Play()
	snd.Ended:Once(function()
		snd:Destroy()
	end)
end

export type Reveal = {
	species: string,
	size: string,
	mutation: string,
	power: number,
	orbValue: number,
	index: number?,
	uid: string?,
	slot: number?,
	famille: string?, -- famille de l'œuf (biome), envoyée par le serveur depuis le 2026-12-18
	nouveau: boolean?,
	depart: boolean?, -- V324 : éclosion du dragon de départ (apparence exclusive Fulguraile)
}

local queue: { Reveal } = {}
local playing = false
local skipRequested = false
-- Lot 23 : remet la caméra, la lumière et l'interface, à la fin de la scène comme après une erreur. Avant, l'erreur laissait
-- son écran en place : les autres scènes l'auraient attendu pour rien
local ranger: (() -> ())? = nil

-- ---------- utilitaires ----------
local function tween(
	inst: Instance,
	t: number,
	props: { [string]: any },
	style: Enum.EasingStyle?,
	dir: Enum.EasingDirection?
)
	local tw = TweenService:Create(
		inst,
		TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out),
		props
	)
	tw:Play()
	return tw
end

local function part(parent: Instance, props: { [string]: any }): BasePart
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	for k, v in props do
		(p :: any)[k] = v
	end
	p.Parent = parent
	return p
end

local function emitter(parent: Instance, color: Color3, props: { [string]: any }): ParticleEmitter
	local e = Instance.new("ParticleEmitter")
	e.Color = ColorSequence.new(Color3.new(1, 1, 1), color)
	e.LightEmission = 1
	e.LightInfluence = 0
	e.Enabled = false
	e.Texture = if TEXTURES.spark ~= "" then TEXTURES.spark else e.Texture
	for k, v in props do
		(e :: any)[k] = v
	end
	e.Parent = parent
	return e
end

-- Attente interruptible par « Passer »
local function wait_(t: number, speed: number): boolean
	local deadline = os.clock() + t / speed
	while os.clock() < deadline do
		if skipRequested then
			return false
		end
		RunService.Heartbeat:Wait()
	end
	return not skipRequested
end

local function tierOf(rarity: string): number
	local r = Catalog.Rarities[rarity]
	local order = if r then r.order else 1
	if order >= 8 then
		return 4
	elseif order >= 5 then
		return 3
	elseif order >= 3 then
		return 2
	end
	return 1
end

-- ---------- interface : bouton Passer, flash, fiche ----------
local function buildGui(): (ScreenGui, GuiButton, Frame)
	local gui = Instance.new("ScreenGui")
	gui.Name = "Eclosion"
	gui.IgnoreGuiInset = true
	gui.ClipToDeviceSafeArea = false -- audit F164 : les rayons étaient coupés net au bord d'un téléphone à encoche
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 50
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling -- audit F305 : le relief des boutons passait sous les rayons
	local flash = Instance.new("Frame")
	flash.Name = "Flash"
	flash.Size = UDim2.fromScale(1, 1)
	flash.BackgroundColor3 = Color3.new(1, 1, 1)
	flash.BackgroundTransparency = 1
	flash.BorderSizePixel = 0
	flash.Parent = gui
	-- finalisation (2026-12-18) : bandes cinéma fines, masquées sur téléphone
	if Workspace.CurrentCamera.ViewportSize.X > 900 then
		for _, y in { 0, 1 } do
			local b = Instance.new("Frame")
			b.Name = "Bande"
			b.BackgroundColor3 = Color3.new(0, 0, 0)
			b.BorderSizePixel = 0
			b.AnchorPoint = Vector2.new(0, y)
			b.Position = UDim2.new(0, -200, y, 400 * y - 200) -- prolongées hors de l'écran, au-delà de la zone sûre
			b.Size = UDim2.new(1, 400, 0, 200)
			b.Parent = gui
			TweenService:Create(b, TweenInfo.new(0.4), { Size = UDim2.new(1, 400, 0.05, 200) }):Play()
		end
	end
	gui.Parent = player:WaitForChild("PlayerGui")
	local skip = Resultat.passer(gui, function()
		skipRequested = true
	end)
	return gui, skip, flash
end

-- fiche à droite : le dragon révélé reste entièrement visible à côté
local function showCard(gui: ScreenGui, r: Reveal, species: any, rarityColor: Color3)
	local s = State.Current
	local libre = if s and not r.slot then Donnees.placeLibre(s) else nil
	-- mêmes nombres que la fiche du dragon : mutation et multiplicateurs de vente compris (au Rebirth 10, la carte
	-- annonçait une orbe onze fois trop petite)
	local v = if s
		then Donnees.vue(
			s,
			{ species = r.species, size = r.size, mutation = r.mutation, power = r.power, level = 1 } :: any
		)
		else nil
	local function poser()
		local place = if libre and State.Current then Donnees.placeLibre(State.Current) else nil
		if place and r.uid then -- place relue : elle a pu être prise pendant la lecture de la fiche
			Net.event("AssignDragon"):FireServer(r.uid, place)
		end
	end
	local choisi = Resultat.montrer(gui, {
		titre = if r.nouveau then "Nouveau dragon !" else "Œuf éclos !",
		sous = if r.nouveau then "Il rejoint ton Index" else "Tu connais déjà cette espèce",
		couleur = rarityColor,
		sp = species,
		mutation = r.mutation,
		niveau = 1,
		taille = r.size,
		depart = r.depart,
		stats = {
			{ "strength", "Puissance", if v then v.puissance else r.power },
			{ "orb", "Valeur d'un orbe", if v then v.orbe else r.orbValue },
			{ "speed", "Vitesse de vol", if v then v.vitesse else species.baseStats.speed },
		},
		boutons = {
			if libre then { "Poser dans un habitat", "vert", "home", poser } else { "Continuer", "vert", "ok" },
		},
		duree = if libre and not Scene.attendue() then 25 else 12, -- Lot 23 : une fusion attend, on lui laisse la place
	})
	if not choisi then
		poser() -- sans réponse, il va quand même travailler
	end
end

-- ---------- construction de la scène ----------
local function octagonRing(
	parent: Instance,
	center: Vector3,
	radius: number,
	thick: number,
	color: Color3,
	neon: boolean
): { BasePart }
	local out = {}
	local side = 2 * radius * math.tan(math.pi / 8)
	for i = 0, 7 do
		local a = i * math.pi / 4
		local cf = CFrame.new(center) * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, -radius)
		table.insert(
			out,
			part(parent, {
				Name = "Bord",
				Size = Vector3.new(side + 0.05, thick, 0.45),
				CFrame = cf,
				Color = if neon then Neon.pour(color) else color,
				Material = if neon then Enum.Material.Neon else Enum.Material.Slate,
			})
		)
	end
	return out
end

local function buildPedestal(scene: Model, color: Color3)
	-- éclairage propre à la scène (indépendant de l'heure du monde) : clé chaude de face + contre-jour de rareté
	local key = part(scene, {
		Name = "Cle",
		Size = Vector3.new(0.2, 0.2, 0.2),
		Transparency = 1,
		CFrame = CFrame.new(ORIGIN + Vector3.new(-6, 12, -12)),
	})
	local kl = Instance.new("PointLight")
	kl.Color = Color3.fromRGB(255, 240, 220)
	kl.Brightness = 3
	kl.Range = 34
	kl.Shadows = false
	kl.Parent = key
	local rim = part(scene, {
		Name = "Contre",
		Size = Vector3.new(0.2, 0.2, 0.2),
		Transparency = 1,
		CFrame = CFrame.new(ORIGIN + Vector3.new(4, 8, 10)),
	})
	local rl = Instance.new("PointLight")
	rl.Color = color
	rl.Brightness = 2.5
	rl.Range = 26
	rl.Parent = rim
	part(scene, {
		Name = "Socle",
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(1.6, 15, 15),
		CFrame = CFrame.new(ORIGIN + Vector3.new(0, -0.8, 0)) * CFrame.Angles(0, 0, math.rad(90)),
		Color = Color3.fromRGB(20, 18, 30),
		Material = Enum.Material.Slate,
	})
	part(scene, {
		Name = "SocleBas",
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(1.0, 17.5, 17.5),
		CFrame = CFrame.new(ORIGIN + Vector3.new(0, -1.9, 0)) * CFrame.Angles(0, 0, math.rad(90)),
		Color = Color3.fromRGB(12, 10, 20),
		Material = Enum.Material.Slate,
	})
	-- Lot 23 : rayon 7,75 ; à 8,05 les angles de la bordure sortaient de la marche ronde (8,75) et pendaient dans le vide
	for _, b in
		octagonRing(scene, ORIGIN + Vector3.new(0, -1.45, 0), 7.75, 0.25, color:Lerp(Color3.new(0, 0, 0), 0.55), false)
	do
		b.Material = Enum.Material.Marble
	end
	-- plateau de marbre gravé et cercle de runes intérieur
	part(scene, {
		Name = "Plateau",
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(0.2, 11.5, 11.5),
		CFrame = CFrame.new(ORIGIN + Vector3.new(0, 0.02, 0)) * CFrame.Angles(0, 0, math.rad(90)),
		Color = Color3.fromRGB(58, 52, 78),
		Material = Enum.Material.Marble,
	})
	-- Lot 23 : posé sur le plateau (dessus à 0,12) ; à 0,08 il était dedans et ne se voyait jamais
	for _, b in octagonRing(scene, ORIGIN + Vector3.new(0, 0.14, 0), 4.6, 0.04, color, true) do
		b.Size = Vector3.new(b.Size.X, b.Size.Y, 0.12)
		b.Transparency = 0.45
	end
	-- brume basse autour du socle et poussière lumineuse en suspension
	local mist = emitter(scene:FindFirstChild("Socle") :: BasePart, Color3.fromRGB(120, 110, 160), {
		Shape = Enum.ParticleEmitterShape.Cylinder,
		Speed = NumberRange.new(0.3, 0.8),
		Lifetime = NumberRange.new(3, 5),
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 2), NumberSequenceKeypoint.new(1, 5) }),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.4, 0.82),
			NumberSequenceKeypoint.new(1, 1),
		}),
		LightEmission = 0.15,
		Rate = 6,
		Enabled = true,
	})
	mist.Color = ColorSequence.new(Color3.fromRGB(120, 110, 160))
	emitter(scene:FindFirstChild("Socle") :: BasePart, color, {
		Shape = Enum.ParticleEmitterShape.Box,
		Speed = NumberRange.new(0.2, 0.6),
		Lifetime = NumberRange.new(3, 4),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.5, 0.12),
			NumberSequenceKeypoint.new(1, 0),
		}),
		Acceleration = Vector3.new(0, 0.6, 0),
		Rate = 10,
		Enabled = true,
	})
	-- fond sombre : enceinte de murs (les faces internes d'une sphère ne sont pas rendues par Roblox)
	local dark = Color3.fromRGB(10, 8, 18)
	for i = 0, 7 do
		part(scene, {
			Name = "Fond",
			Size = Vector3.new(44, 80, 2),
			CFrame = CFrame.new(ORIGIN) * CFrame.Angles(0, i * math.pi / 4, 0) * CFrame.new(0, 10, -52),
			Color = dark,
			Material = Enum.Material.SmoothPlastic,
		})
	end
	part(scene, {
		Name = "Fond",
		Size = Vector3.new(120, 2, 120),
		CFrame = CFrame.new(ORIGIN + Vector3.new(0, -3.4, 0)),
		Color = dark,
	})
	part(scene, {
		Name = "Fond",
		Size = Vector3.new(120, 2, 120),
		CFrame = CFrame.new(ORIGIN + Vector3.new(0, 48, 0)),
		Color = dark,
	})
end

local function buildEgg(scene: Model, color: Color3, family: string): BasePart
	-- CQ V5 : œuf de la famille de l'élément du dragon (Assets.Oeufs.<Famille>), hauteur fixe de présentation
	local assets = game.ReplicatedStorage:FindFirstChild("Assets")
	local folder = assets and assets:FindFirstChild("Oeufs")
	local src = folder and folder:FindFirstChild(family)
	local custom = src and src:FindFirstChildWhichIsA("MeshPart", true)
	local egg: BasePart
	if custom then
		egg = (custom :: MeshPart):Clone()
		egg.Size = egg.Size * (4.2 / egg.Size.Y)
		egg.Name = "Oeuf"
		egg.Anchored = true
		egg.CanCollide = false
		egg.Parent = scene
	else
		egg = part(scene, {
			Name = "Oeuf",
			Shape = Enum.PartType.Ball,
			Size = Vector3.new(3.2, 3.2, 3.2),
			Color = color,
			Material = Enum.Material.SmoothPlastic,
		})
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Scale = Vector3.new(1, 1.3, 1)
		mesh.Parent = egg
	end
	egg.CFrame = CFrame.new(ORIGIN + Vector3.new(0, -3, 0))
	return egg
end

-- fissure : ligne brisée de segments Neon collés à la surface de l'ellipsoïde de l'œuf
local function crack(scene: Model, egg: BasePart, color: Color3, rnd: Random): { BasePart }
	local segs = {}
	local a = rnd:NextNumber(0, 2 * math.pi)
	local y = rnd:NextNumber(-0.6, 0.6)
	local function surf(ang: number, yy: number): Vector3
		local r = math.sqrt(math.max(0.05, 1 - yy * yy))
		return Vector3.new(math.cos(ang) * r * 1.62, yy * 2.1, math.sin(ang) * r * 1.62)
	end
	local prev = surf(a, y)
	for _ = 1, 4 do
		a += rnd:NextNumber(-0.45, 0.45)
		y = math.clamp(y + rnd:NextNumber(-0.35, 0.35), -0.92, 0.92)
		local nxt = surf(a, y)
		local len = (nxt - prev).Magnitude
		local mid = (prev + nxt) / 2
		local seg = part(scene, {
			Name = "Fissure",
			Size = Vector3.new(0.09, 0.09, len),
			CFrame = egg.CFrame * CFrame.lookAt(mid * 1.02, nxt * 1.02),
			Color = Neon.pour(color),
			Material = Enum.Material.Neon,
			Transparency = 1,
		})
		table.insert(segs, seg)
		prev = nxt
	end
	return segs
end

-- onde de choc naturelle : anneau de poussière lumineuse émis à l'horizontale (plus de disque Neon)
local function shockwave(scene: Model, color: Color3, speed: number, amount: number)
	local socle = scene:FindFirstChild("Socle") :: BasePart
	local at = Instance.new("Attachment")
	at.Parent = socle
	at.WorldPosition = ORIGIN + Vector3.new(0, 0.3, 0)
	local e = emitter(at, color, {
		Speed = NumberRange.new(16 * speed, 22 * speed),
		Drag = 4,
		Lifetime = NumberRange.new(0.5, 0.9),
		SpreadAngle = Vector2.new(4, 4),
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.2), NumberSequenceKeypoint.new(1, 0) }),
		Transparency = NumberSequence.new(0.35, 1),
		LightEmission = 0.6,
	})
	local n = math.max(12, math.floor(36 * amount))
	for k = 1, n do
		at.WorldCFrame = CFrame.new(at.WorldPosition)
			* CFrame.Angles(0, k / n * 2 * math.pi, 0)
			* CFrame.Angles(math.rad(-90), 0, 0)
		e:Emit(2)
	end
end

-- éclats de coquille : coins (WedgePart) à la couleur de la famille, trajectoire balistique, rebond sur le socle
local function shellShards(scene: Model, center: Vector3, color: Color3, count: number, speed: number, rnd: Random)
	local shards = {}
	for i = 1, count do
		local a = i / count * 2 * math.pi + rnd:NextNumber(-0.2, 0.2)
		local w = Instance.new("WedgePart")
		w.Name = "Coquille"
		w.Anchored = true
		w.CanCollide, w.CanQuery, w.CanTouch, w.CastShadow = false, false, false, true
		w.Size = Vector3.new(rnd:NextNumber(0.12, 0.2), rnd:NextNumber(0.6, 1.3), rnd:NextNumber(0.5, 1.1))
		w.Color = color:Lerp(Color3.new(1, 1, 1), rnd:NextNumber(0, 0.15))
		w.Material = Enum.Material.SmoothPlastic
		local start = center + Vector3.new(math.cos(a) * 1.2, rnd:NextNumber(-1, 1.6), math.sin(a) * 1.2)
		w.CFrame = CFrame.new(start) * CFrame.Angles(rnd:NextNumber(0, 6), rnd:NextNumber(0, 6), 0)
		w.Parent = scene
		table.insert(shards, {
			part = w,
			pos = start,
			vel = Vector3.new(math.cos(a), 0, math.sin(a)) * rnd:NextNumber(5, 10)
				+ Vector3.new(0, rnd:NextNumber(6, 11), 0),
			spin = Vector3.new(rnd:NextNumber(-8, 8), rnd:NextNumber(-8, 8), rnd:NextNumber(-8, 8)),
			rot = w.CFrame.Rotation,
		})
	end
	task.spawn(function()
		local t0 = os.clock()
		local last = t0
		local floor = ORIGIN.Y + 0.1
		while os.clock() - t0 < 2.4 / speed do
			local now = os.clock()
			local dt = math.min(0.05, now - last) * speed
			last = now
			local fade = math.clamp((now - t0) * speed - 1.6, 0, 1)
			for _, sh in shards do
				sh.vel += Vector3.new(0, -30, 0) * dt
				sh.pos += sh.vel * dt
				if sh.pos.Y < floor and math.abs(sh.pos.X - ORIGIN.X) < 7.5 and math.abs(sh.pos.Z - ORIGIN.Z) < 7.5 then
					sh.pos = Vector3.new(sh.pos.X, floor, sh.pos.Z)
					sh.vel = Vector3.new(sh.vel.X * 0.5, -sh.vel.Y * 0.3, sh.vel.Z * 0.5)
					sh.spin *= 0.5
				end
				sh.rot = sh.rot * CFrame.Angles(sh.spin.X * dt, sh.spin.Y * dt, sh.spin.Z * dt)
				sh.part.CFrame = CFrame.new(sh.pos) * sh.rot
				sh.part.Transparency = fade
			end
			RunService.RenderStepped:Wait()
		end
		for _, sh in shards do
			sh.part:Destroy()
		end
	end)
end

-- effet élémentaire de l'éclosion, propre à la famille (mêmes intentions que l'œuf de nid)
local function elementBurst(at: Attachment, family: string, color: Color3, amount: number)
	local accel = ({
		Feu = Vector3.new(0, 10, 0),
		Glace = Vector3.new(0, -6, 0),
		Nature = Vector3.new(0, -4, 0),
		Electricite = Vector3.zero,
		Cristal = Vector3.new(0, -2, 0),
		Lumiere = Vector3.new(0, 6, 0),
		Tenebres = Vector3.new(0, 4, 0),
		Cosmique = Vector3.zero,
	} :: any)[family] or Vector3.zero
	local e = emitter(at, color, {
		Speed = NumberRange.new(6, 16),
		SpreadAngle = Vector2.new(180, 180),
		Drag = 2.5,
		Acceleration = accel,
		Lifetime = NumberRange.new(0.9, 1.8),
		Rotation = NumberRange.new(0, 360),
		RotSpeed = NumberRange.new(-120, 120),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.15, if family == "Electricite" then 0.25 else 0.45),
			NumberSequenceKeypoint.new(1, 0),
		}),
		LightEmission = if family == "Tenebres" or family == "Nature" then 0.3 else 0.9,
	})
	e:Emit(math.floor(70 * amount))
end

-- s'arrête avec l'écran de la scène : un duel qui commence prend la caméra, et `skipRequested` repasse à faux aussitôt
local function cameraShake(gui: ScreenGui, cam: Camera, base: CFrame, amount: number, duration: number)
	task.spawn(function()
		local t0 = os.clock()
		while os.clock() - t0 < duration and not skipRequested and gui.Parent do
			local k = 1 - (os.clock() - t0) / duration
			cam.CFrame = base
				* CFrame.new(
					math.noise(os.clock() * 20, 1) * amount * k,
					math.noise(os.clock() * 20, 2) * amount * k,
					0
				)
			RunService.RenderStepped:Wait()
		end
	end)
end

-- ---------- séquence ----------
local function play(r: Reveal)
	local species = Catalog.Dragons[r.species]
	if not species then
		return
	end
	local prof = GraphicsProfile.get()
	-- V253 « game feel » : rythme selon la rareté (Logic/Sensations) : Commun court, Épique / Légendaire et plus
	-- longs et riches (plus de tremblements, montée sonore, suspense, geste de présentation)
	local rareInfo = Catalog.Rarities[species.rarity]
	local sens =
		Sensations.eclosion(if rareInfo then rareInfo.order else 1, SensationsJeu.Eclosion, SensationsJeu.RaretesMax)
	local speed = prof.cutsceneSpeed / sens.duree
	-- finalisation : éclosions groupées -> version express (×2,2) tant que d'autres révélations attendent
	if #queue > 0 then
		speed *= 2.2
	end
	local tier = tierOf(species.rarity)
	local rcol = Catalog.rarityTexte(species.rarity) -- lueurs et texte : « Secret » reste visible (audit F60)
	local elemCol = (ModelFactory.ElementColors :: any)[species.element] or rcol
	-- 2026-12-18 : l'œuf révélé est celui du nid et de l'incubateur (famille du biome) ; repli : élément du dragon
	local family = if r.famille and table.find(EggFamilies.List, r.famille)
		then r.famille
		else EggFamilies.ofElement(species.element)
	local fcol = FAMILY_COLORS[family] or FAMILY_COLORS.Nature
	local rnd = Random.new()
	skipRequested = GraphicsProfile.passerCinematiques -- réglage du joueur : directement le résultat

	local cam = Workspace.CurrentCamera
	local oldType, oldCF, oldFov = cam.CameraType, cam.CFrame, cam.FieldOfView
	local oldLight = {
		Ambient = Lighting.Ambient,
		OutdoorAmbient = Lighting.OutdoorAmbient,
		Brightness = Lighting.Brightness,
		ClockTime = Lighting.ClockTime,
		ExposureCompensation = Lighting.ExposureCompensation,
	}
	Lighting.Ambient = Color3.fromRGB(95, 88, 120)
	Lighting.OutdoorAmbient = Color3.fromRGB(110, 104, 140)
	Lighting.Brightness = 1.4
	Lighting.ClockTime = 14
	Lighting.ExposureCompensation = 0
	local pose = {}
	for k in oldLight do
		pose[k] = (Lighting :: any)[k]
	end
	local cc = Instance.new("ColorCorrectionEffect")
	cc.Name = "EclosionTeinte"
	cc.Parent = Lighting
	local scene = Instance.new("Model")
	scene.Name = "ScèneÉclosion"
	scene.Parent = Workspace
	local duel: RBXScriptConnection? = nil
	ranger = function() -- prêt avant l'écran : sa construction peut échouer elle aussi
		if duel then
			duel:Disconnect()
		end
		local ecran = player.PlayerGui:FindFirstChild("Eclosion")
		if ecran then
			ecran:Destroy()
		end
		scene:Destroy()
		cc:Destroy()
		cam.CameraType = if oldType == Enum.CameraType.Scriptable then Enum.CameraType.Custom else oldType
		cam.CFrame = oldCF
		cam.FieldOfView = oldFov
		for k, v in oldLight do
			-- audit F125 : le jour (ou la nuit) s'est levé pendant la scène : la valeur du serveur reste
			if (Lighting :: any)[k] == pose[k] then
				(Lighting :: any)[k] = v
			end
		end
		Scene.rendre()
	end
	local gui, skip, flash = buildGui()
	Scene.cacher("Eclosion") -- HUD du jeu masqué pendant la cinématique (retour Studio du 2026-12-09)
	-- audit F118 : un duel commence pendant la scène : on l'écourte et on rend la caméra (AreneFx reprend la sienne)
	duel = player:GetAttributeChangedSignal("EnDuel"):Connect(function()
		if player:GetAttribute("EnDuel") == true then
			skipRequested = true
			gui:Destroy()
		end
	end)

	-- Lot 24 (F442) : le dragon est créé et chargé pendant que l'œuf tremble. Créé au moment de l'éclat, son corps arrivait
	-- jusqu'à une seconde après ses cornes et ses cristaux, qui flottaient seuls au-dessus du socle vide.
	-- Il attend 60 studs plus bas : hors champ, mais assez près pour que MutationFx lui laisse ses ornements.
	local dragon = ModelFactory.dragon(species :: any, r.mutation, r.depart == true)
	dragon:PivotTo(CFrame.new(ORIGIN - Vector3.new(0, 60, 0)))
	dragon.Parent = scene
	local charge = false
	task.spawn(function()
		pcall(function()
			ContentProvider:PreloadAsync({ dragon })
		end)
		charge = true
		task.wait() -- pas dans l'image qui construit la scène
		Resultat.preparer(gui, species, r.mutation, r.depart) -- lot 25 : la carte montrait d'abord un autre dragon
	end)

	-- 1. socle et œuf
	buildPedestal(scene, rcol)
	local egg = buildEgg(scene, Color3.fromRGB(255, 244, 215):Lerp(rcol, 0.22), family)
	local eggHome = CFrame.new(ORIGIN + Vector3.new(0, 2.2, 0))
	local light: PointLight? = nil
	if prof.lights then
		local l = Instance.new("PointLight")
		l.Color = rcol
		l.Range = 18
		l.Brightness = 0.5
		l.Parent = egg
		light = l
	end
	-- 2. caméra
	cam.CameraType = Enum.CameraType.Scriptable
	cam.FieldOfView = 50
	cam.CFrame = CFrame.lookAt(ORIGIN + Vector3.new(0, 9, -30), ORIGIN + Vector3.new(0, 2, 0))
	tween(egg, 0.9 / speed, { CFrame = eggHome }, Enum.EasingStyle.Back)
	local approche = tween(
		cam,
		1.6 / speed,
		{ CFrame = CFrame.lookAt(ORIGIN + Vector3.new(0, 4.5, -14), ORIGIN + Vector3.new(0, 2.4, 0)) },
		Enum.EasingStyle.Sine
	)
	local ok = wait_(1.6, speed)

	-- 3. rotation et vacillement : l'œuf tremble DE PLUS EN PLUS (amplitude croissante, rythme qui s'accélère)
	if ok then
		local n = sens.tremblements
		for i = 1, n do
			local amp = Sensations.tremblement(i, n, sens.amplitude)
			local a = if i % 2 == 0 then -amp else amp
			local pas = 0.26 - 0.12 * (i - 1) / math.max(1, n - 1)
			tween(egg, pas * 0.85 / speed, { CFrame = eggHome * CFrame.Angles(0, math.rad(40 * i), math.rad(a)) })
			if i == n - 1 or i % 3 == 0 then
				sfx(gui, "fissure", 0.25, 0.7 + 0.1 * i / n) -- craquements sourds annonciateurs
			end
			ok = wait_(pas, speed)
			if not ok then
				break
			end
		end
		tween(egg, 0.2 / speed, { CFrame = eggHome })
	end

	-- 4. runes : glyphes lumineux sur des pierres autour du socle, allumage en cercle
	local runes: { BasePart } = {}
	if ok then
		for i = 1, 8 do
			local a = (i - 0.5) * math.pi / 4 -- Lot 23 : décalées d'un demi-pas, la 7e cachait l'œuf à la caméra
			local pos = ORIGIN + Vector3.new(math.cos(a) * 6.2, 0.6, math.sin(a) * 6.2)
			local stone = part(scene, {
				Name = "Rune",
				Size = Vector3.new(1.3, 1.9, 0.5),
				CFrame = CFrame.lookAt(pos, ORIGIN + Vector3.new(0, 0.6, 0)),
				Color = Color3.fromRGB(28, 24, 40),
				Material = Enum.Material.Slate,
			})
			-- incrustation lumineuse (losange + barre) sur les deux faces, éteinte au départ
			for _, zf in { -0.26, 0.26 } do
				part(stone, {
					Name = "Glyphe",
					Size = Vector3.new(0.5, 0.5, 0.05),
					CFrame = stone.CFrame * CFrame.new(0, 0.25, zf) * CFrame.Angles(0, 0, math.rad(45)),
					Color = Neon.pour(fcol.glow),
					Material = Enum.Material.Neon,
					Transparency = 1,
				})
				part(stone, {
					Name = "Glyphe",
					Size = Vector3.new(0.12, 1.3, 0.05),
					CFrame = stone.CFrame * CFrame.new(0, -0.1, zf),
					Color = Neon.pour(fcol.glow),
					Material = Enum.Material.Neon,
					Transparency = 1,
				})
			end
			table.insert(runes, stone)
		end
		for _, stone in runes do
			for _, g in stone:GetChildren() do
				if g.Name == "Glyphe" then
					tween(g, 0.25 / speed, { Transparency = 0 })
				end
			end
			ok = wait_(0.12, speed)
			if not ok then
				break
			end
		end
	end

	-- 5. charge d'énergie : particules aspirées vers l'œuf, liens runes → œuf, lumière qui monte
	local liens: { Beam } = {}
	local attract = emitter(egg, fcol.glow, {
		Shape = Enum.ParticleEmitterShape.Sphere,
		ShapeInOut = Enum.ParticleEmitterShapeInOut.Inward,
		ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
		Speed = NumberRange.new(6, 9),
		Lifetime = NumberRange.new(0.5, 0.8),
		Size = NumberSequence.new(0.35, 0),
		Rate = 60 * prof.particles * tier,
	})
	if ok then
		attract.Enabled = true
		sfx(gui, "charge", 0.55)
		if sens.montee then
			-- montée sonore : la hauteur grimpe jusqu'à l'explosion (son original, sinon « charge » déjà importé)
			local m = SensationsFx.son("MonteeEclosion", 0.8)
			if m then
				local fin = m.PlaybackSpeed * 1.6
				TweenService:Create(m, TweenInfo.new(2.6 / speed, Enum.EasingStyle.Quad), { PlaybackSpeed = fin })
					:Play()
				task.delay(3.2 / speed, function()
					if m.Parent then
						TweenService:Create(m, TweenInfo.new(0.25), { Volume = 0 }):Play()
					end
				end)
			end
		end
		if prof.beams and tier >= 2 then
			local a1 = Instance.new("Attachment")
			a1.Parent = egg
			for _, stone in runes do
				local a0 = Instance.new("Attachment")
				a0.Position = Vector3.new(0, 0.6, 0)
				a0.Parent = stone
				local b = Instance.new("Beam")
				b.Attachment0, b.Attachment1 = a0, a1
				b.Color = ColorSequence.new(fcol.glow)
				b.LightEmission = 1
				b.Width0, b.Width1 = 0.18, 0.05
				b.FaceCamera = true
				b.CurveSize0, b.CurveSize1 = rnd:NextNumber(-3, 3), rnd:NextNumber(2, 5)
				b.Transparency = NumberSequence.new(0.45, 0.85)
				b.TextureSpeed = 2
				b.Parent = stone
				table.insert(liens, b)
			end
		end
		if light then
			tween(light, 1.4 / speed, { Brightness = 2.8 })
		end
		tween(egg, 1.4 / speed, { CFrame = eggHome * CFrame.new(0, 0.6, 0) }, Enum.EasingStyle.Sine)
		ok = wait_(if tier >= 3 then 1.8 else 1.3, speed)
	end

	-- 6. fissures lumineuses (progressives)
	if ok then
		local cracks = {}
		for _ = 1, math.floor(prof.cracks * (0.6 + 0.2 * tier)) // 4 do
			for _, s in crack(scene, egg, fcol.glow, rnd) do
				table.insert(cracks, s)
			end
		end
		for i, s in cracks do
			s.Transparency = 0
			if i % 3 == 0 then
				if i % 6 == 0 then
					sfx(gui, "fissure", 0.5, rnd:NextNumber(0.85, 1.2))
				end
				egg.CFrame = eggHome * CFrame.new(0, 0.6, 0) * CFrame.Angles(0, 0, math.rad(rnd:NextNumber(-6, 6)))
				ok = wait_(0.05, speed)
				if not ok then
					break
				end
			end
		end
		if tier >= 3 and GraphicsProfile.secousses then
			cameraShake(gui, cam, cam.CFrame, 0.25, 0.8 / speed)
		end
		ok = ok and wait_(0.35, speed)
		-- suspense (raretés hautes) : l'œuf se fige, sa lumière culmine, un instant de silence avant l'explosion
		if ok and sens.suspense > 0 then
			egg.CFrame = eggHome * CFrame.new(0, 0.6, 0)
			if light then
				tween(light, sens.suspense / speed, { Brightness = 5, Range = 26 })
			end
			ok = wait_(sens.suspense, speed)
		end
	end

	-- connexion lente : l'œuf attend son dragon (3 s au plus ; 1 s si la scène est passée, rien si un duel commence)
	local debut = os.clock()
	while not charge and gui.Parent and os.clock() - debut < (if skipRequested then 1 else 3) do
		task.wait()
	end
	ok = ok and not skipRequested

	-- 7. ouverture de la coquille + 8. explosion
	attract.Enabled = false
	-- Lot 23 : l'œuf, ses fissures et les rubans des runes partent dans tous les cas. Scène passée, l'œuf restait planté dans
	-- le dragon ; et les rubans n'étaient jamais éteints, ils lui traversaient les pattes jusque sur sa carte
	local center = egg.Position
	egg.Transparency = 1
	for _, d in scene:GetChildren() do
		if d.Name == "Fissure" then
			d:Destroy()
		end
	end
	for _, b in liens do
		tween(b, if ok then 0.2 / speed else 0.01, { Width0 = 0, Width1 = 0 })
	end
	if ok then
		-- flash adouci (contrôle qualité phase 8 : trop lumineux) : teinté par la rareté, jamais plein écran blanc
		flash.BackgroundColor3 = Color3.new(1, 1, 1):Lerp(rcol, 0.35)
		flash.BackgroundTransparency = if tier >= 3 then 0.6 else 0.75
		tween(flash, 0.3 / speed, { BackgroundTransparency = 1 })
		sfx(gui, "eclat", 0.7)
		shellShards(scene, center, fcol.shell, math.floor(10 + 6 * prof.particles), speed, rnd)
		local at = Instance.new("Attachment")
		at.Parent = scene:FindFirstChild("Socle")
		at.WorldPosition = center
		-- lueur douce (quelques grosses particules rondes qui s'éteignent : plus de rayons géométriques)
		local glow = emitter(at, fcol.glow, {
			Speed = NumberRange.new(0, 1),
			Lifetime = NumberRange.new(0.35, 0.6),
			Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 3), NumberSequenceKeypoint.new(1, 9) }),
			Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(1, 1) }),
			LightEmission = 0.8,
		})
		glow:Emit(if tier >= 3 then 4 else 2)
		-- étincelles et effet élémentaire de la famille
		local burst = emitter(at, rcol, {
			Speed = NumberRange.new(10, 22),
			SpreadAngle = Vector2.new(180, 180),
			Lifetime = NumberRange.new(0.5, 1.1),
			Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 0) }),
			Drag = 3,
			Acceleration = Vector3.new(0, -8, 0),
		})
		burst:Emit(math.floor(60 * prof.particles * (0.6 + 0.4 * tier)))
		elementBurst(at, family, fcol.glow, prof.particles * (0.6 + 0.3 * tier))
		shockwave(scene, fcol.glow, speed, prof.particles)
		if tier >= 4 then
			task.delay(0.25 / speed, shockwave, scene, rcol, speed, prof.particles)
			cc.TintColor = Color3.fromRGB(235, 228, 255)
		end
		if light then
			light.Brightness = 3.5
			light.Color = fcol.glow
			tween(light, 1.2 / speed, { Brightness = 0.8 })
		end
		ok = wait_(0.35, speed)
	elseif light then
		tween(light, 0.01, { Brightness = 0.8 }) -- la charge l'aurait laissée à pleine force au milieu du dragon
	end

	-- 9. le dragon apparaît (petit → taille réelle)
	local full = dragon:GetScale()
	local box, ext = dragon:GetBoundingBox()
	local fit = math.clamp(9 / math.max(ext.X, ext.Y, ext.Z), 0.2, 3)
	-- pieds posés sur le socle quelle que soit l'origine du modèle (au sol pour les modèles Blender)
	local lift = (dragon:GetPivot().Position.Y - (box.Position.Y - ext.Y / 2)) * fit
	dragon:PivotTo(CFrame.new(ORIGIN + Vector3.new(0, 0.2 + lift, 0)))
	-- CQ V5 : la tête doit faire face à la caméra (côté -Z) ; vérification sur l'os ou la pièce « Tete »
	local headObj = dragon:FindFirstChild("Tete", true)
	local headPos = if headObj and headObj:IsA("Bone")
		then headObj.WorldPosition
		elseif headObj and headObj:IsA("BasePart") then headObj.Position
		else nil
	if headPos and headPos.Z > ORIGIN.Z then
		dragon:PivotTo(dragon:GetPivot() * CFrame.Angles(0, math.pi, 0))
	end
	local scaleVal = Instance.new("NumberValue")
	scaleVal.Value = full * fit * 0.1
	dragon:ScaleTo(scaleVal.Value)
	scaleVal.Changed:Connect(function(v)
		if dragon.Parent then
			dragon:ScaleTo(math.max(0.01, v))
		end
	end)
	tween(scaleVal, if ok then 0.6 / speed else 0.01, { Value = full * fit }, Enum.EasingStyle.Back)
	-- le dragon s'anime aussitôt : boucle de repos, puis son geste (salut, rugissement ou présentation). Audit F305 :
	-- cinématique passée, il restait figé à côté de sa fiche
	CreatureAnim.loop(dragon, "Repos")
	if ok then
		-- finalisation : nom de la rareté en grand, à la couleur de la rareté (lisible sur tout décor)
		local ban = Instance.new("TextLabel")
		ban.Name = "Rarete"
		ban.BackgroundTransparency = 1
		ban.AnchorPoint = Vector2.new(0.5, 0.5)
		ban.Position = UDim2.fromScale(0.5, 0.86) -- lot 25 : devant le socle ; en haut, il couvrait la tête d'un grand dragon
		ban.Size = UDim2.fromScale(0.6, 0.06)
		ban.Font = Enum.Font.FredokaOne
		ban.TextScaled = true
		local nomR = string.upper(if rareInfo then rareInfo.name else species.rarity)
		-- string.upper ignore les lettres accentuées (vu à l'image : « LéGENDAIRE »)
		for min, maj in
			{
				["é"] = "É",
				["è"] = "È",
				["ê"] = "Ê",
				["à"] = "À",
				["â"] = "Â",
				["ô"] = "Ô",
				["î"] = "Î",
				["û"] = "Û",
				["ç"] = "Ç",
			}
		do
			nomR = (string.gsub(nomR, min :: string, maj :: string))
		end
		ban.Text = nomR
		ban.TextColor3 = rcol
		local bord = Instance.new("UIStroke") -- audit F305 : illisible sur un ciel de la même couleur
		bord.Color = Color3.fromRGB(24, 12, 50)
		bord.Thickness = math.max(2, cam.ViewportSize.Y / 270)
		bord.Parent = ban
		ban.Parent = gui
		tween(ban, 0.35 / speed, { Size = UDim2.fromScale(0.6, 0.1 + 0.015 * tier) }, Enum.EasingStyle.Back)
		-- contre-jour (raretés hautes) : la silhouette sombre s'éclaire de face
		if tier >= 3 then
			cc.Brightness = -0.35
			tween(cc, 0.9 / speed, { Brightness = 0 })
		end
		sfx(gui, "revelation", 0.6)
		task.delay(0.45 / speed, function()
			if dragon.Parent and not skipRequested then
				CreatureAnim.oneShot(dragon, sens.geste)
			end
		end)
		if sens.riche then
			-- second éclat coloré et halo de rareté pendant la présentation
			task.delay(0.6 / speed, function()
				if gui.Parent and not skipRequested then
					flash.BackgroundColor3 = rcol
					flash.BackgroundTransparency = 0.72
					tween(flash, 0.5 / speed, { BackgroundTransparency = 1 })
				end
			end)
			local halo = Instance.new("PointLight")
			halo.Color = rcol
			halo.Range = 20
			halo.Brightness = 2.5
			halo.Parent = scene:FindFirstChild("Socle")
		end
	end
	emitter(scene:FindFirstChild("Socle") :: BasePart, elemCol, {
		Speed = NumberRange.new(1, 3),
		Lifetime = NumberRange.new(1.2, 2),
		Size = NumberSequence.new(0.3, 0),
		SpreadAngle = Vector2.new(60, 60),
		Rate = 25 * prof.particles * tier,
		Enabled = true,
	})

	-- 10. présentation : rotation lente sur le socle, caméra qui recule et orbite
	if ok then
		local t0 = os.clock()
		local pivot = dragon:GetPivot()
		local dur = sens.presentation / prof.cutsceneSpeed
		while os.clock() - t0 < dur and not skipRequested do
			local k = (os.clock() - t0) / dur
			dragon:PivotTo(pivot * CFrame.Angles(0, math.rad(40 * math.sin(k * math.pi)), 0))
			local a = math.rad(-90 + 50 * k)
			cam.CFrame = CFrame.lookAt(
				ORIGIN + Vector3.new(math.cos(a) * 17, 5 + 2 * k, math.sin(a) * 17),
				ORIGIN + Vector3.new(0, 3, 0)
			)
			RunService.RenderStepped:Wait()
		end
	end
	approche:Cancel() -- audit F128 : passée tôt, l'approche écrasait le cadrage de la fiche
	cam.CFrame = Resultat.cadrer(
		gui,
		CFrame.lookAt(ORIGIN + Vector3.new(-5.5, 7.4, -21.8), ORIGIN + Vector3.new(0, 1.2, 0)),
		cam.FieldOfView
	)

	-- 11. fiche
	skipRequested = false
	skip:Destroy()
	local ban = gui:FindFirstChild("Rarete")
	if ban then
		ban:Destroy() -- la fiche reprend la rareté
	end
	-- audit F305 : à côté de sa fiche, il déploie ses ailes de temps en temps (repliées tout du long avant)
	local fiche = true
	task.spawn(function()
		local geste = if CreatureAnim.dispo(dragon).Presentation then "Presentation" else "Salut"
		while fiche and dragon.Parent do
			CreatureAnim.oneShot(dragon, geste)
			task.wait(6)
		end
	end)
	showCard(gui, r, species, rcol)
	fiche = false
end

function HatchReveal.enqueue(r: Reveal)
	table.insert(queue, r)
	if playing then
		return
	end
	playing = true
	task.spawn(function()
		while #queue > 0 do
			Scene.attendre() -- la fin d'un duel et, Lot 23, d'une fusion ou d'une Renaissance : l'œuf reste dans la file
			local nxt = table.remove(queue, 1) :: Reveal
			local okRun, err = pcall(function()
				play(nxt)
			end)
			if not okRun then
				warn("[Éclosion] cinématique interrompue :", err)
			end
			local fin = ranger
			ranger = nil
			if fin then
				fin()
			end
		end
		playing = false
	end)
end

function HatchReveal.start()
	Net.event("HatchReveal").OnClientEvent:Connect(function(r: any)
		if typeof(r) == "table" and typeof(r.species) == "string" then
			HatchReveal.enqueue(r :: Reveal)
		end
	end)
end

return HatchReveal
