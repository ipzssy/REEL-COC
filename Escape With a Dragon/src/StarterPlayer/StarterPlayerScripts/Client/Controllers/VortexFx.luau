--!strict
-- Tornade magique animée au-dessus de chaque base (maquette 06), entièrement locale au client.
-- Construite en Beams et ParticleEmitters avec les textures intégrées de Roblox (aucun upload requis) :
--   * filaments lumineux en spirale qui s'évasent vers le haut, texture qui défile (écoulement vers le haut)
--   * flux de lumière qui descend dans l'entonnoir (là où tombent les orbes)
--   * étincelles aspirées en spirale, éclairs, orbes en orbite, couronne de lumière selon le stade
-- Évolue à CHAQUE Rebirth via Shared/Config/VortexStages. Aucune pièce collidable ni interrogeable :
-- la caméra, les joueurs et les clics ne sont jamais gênés. Bas de la tornade à ~40 studs au-dessus du sol.

local Workspace = game:GetService("Workspace")
local Debris = game:GetService("Debris")

local Shared = game.ReplicatedStorage.Shared
local Layout = require(Shared.Config.Layout)
local GraphicsProfile = require(script.Parent.GraphicsProfile)
local VortexStages = require(Shared.Config.VortexStages)

local VortexFx = {}

local SMOKE = "rbxasset://textures/particles/smoke_main.dds"
local SPARKLE = "rbxasset://textures/particles/sparkles_main.dds"
local BOTTOM_Y = 38 -- hauteur locale du bas de la tornade (au-dessus des caméras ; la queue descend dans l'entonnoir)
local POINTS = 9 -- attachements par filament (CQ V5 : 7 -> 9, spirales plus fluides)

type Fx = {
	baseIndex: number,
	stage: number,
	holder: BasePart, -- tourne (filaments, étincelles, orbiteurs)
	counter: BasePart, -- tourne en sens inverse (filaments intérieurs)
	fixed: BasePart, -- immobile (flux vers l'entonnoir)
	strands: { Attachment },
	emitters: { ParticleEmitter },
	orbiters: { BasePart },
	rings: { { beam: Beam, k: number } }, -- anneaux de volume (128 faisceaux) : niveaux de détail
	tier: number, -- 0 complet, 1 un anneau sur deux, 2 filaments seulement
	nextBolt: number,
	angle: number,
	angle2: number,
}

local fxByBase: { [number]: Fx } = {}

local function anchorPart(name: string, parent: Instance, cf: CFrame, size: Vector3?): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Transparency = 1
	p.Size = size or Vector3.one
	p.CFrame = cf
	p.Parent = parent
	return p
end

local function seq(a: Color3, b: Color3): ColorSequence
	return ColorSequence.new(a, b)
end

local function beam(a0: Attachment, a1: Attachment, parent: Instance, props: { [string]: any }): Beam
	local b = Instance.new("Beam")
	b.Attachment0 = a0
	b.Attachment1 = a1
	b.FaceCamera = true
	b.LightEmission = 0.55 -- CQ V4 : 1 saturait sous le bloom (tornade blanche, formes masquées)
	b.LightInfluence = 0 -- couleur indépendante du soleil : tornade lisible en plein jour
	b.Segments = 12
	for k, v in props do
		(b :: any)[k] = v
	end
	b.Parent = parent
	return b
end

-- Rayon de la tornade à la hauteur relative t (0 = bas, 1 = haut) : entonnoir évasé
local function radiusAt(t: number, scale: number): number
	return (3 + 24 * t ^ 1.5) * scale
end

local function clearFx(fx: Fx)
	fx.holder:Destroy()
	fx.counter:Destroy()
	fx.fixed:Destroy()
end

-- Luminance perçue (0..1) : les stades clairs (Céleste, Glacier) saturaient en blanc sous le bloom
local function lum(c: Color3): number
	return 0.3 * c.R + 0.59 * c.G + 0.11 * c.B
end

local function build(baseIndex: number, rebirths: number, parent: Instance): Fx
	local st = VortexStages.forRebirths(rebirths)
	local glow = 0.55 * (1 - 0.7 * lum(st.edge:Lerp(st.core, 0.5)))
	local veil = 0.08 + 0.18 * lum(st.edge:Lerp(st.core, 0.5))
	local origin = Layout.Bases[baseIndex]
	local top = Layout.Local.Vortex.Y + 8
	local height = (top - BOTTOM_Y) * st.scale
	local center = origin * CFrame.new(0, BOTTOM_Y, Layout.Local.Vortex.Z)
	local holder = anchorPart("VortexTournant", parent, center)
	local counter = anchorPart("VortexInverse", parent, center)
	local fixed = anchorPart("VortexFlux", parent, center)
	local strands: { Attachment } = {}
	local emitters: { ParticleEmitter } = {}
	local rings: { { beam: Beam, k: number } } = {}

	-- Filaments en spirale (moitié externes sur holder, moitié internes sur counter)
	for s = 1, st.strands do
		local inner = s % 2 == 0
		local host = if inner then counter else holder
		local phase = (s - 1) / st.strands * math.pi * 2
		local prev: Attachment? = nil
		for k = 0, POINTS - 1 do
			local t = k / (POINTS - 1)
			local r = radiusAt(t, st.scale) * (if inner then 0.62 else 1)
			local a = phase + t * math.pi * 1.6 * (if inner then -1 else 1)
			local att = Instance.new("Attachment")
			att.Position = Vector3.new(math.cos(a) * r, t * height, math.sin(a) * r)
			att.Parent = host
			table.insert(strands, att)
			if prev then
				local c0 = if st.rainbow then Color3.fromHSV(((s / st.strands) + t * 0.3) % 1, 0.7, 1) else st.core
				local c1 = if st.rainbow
					then Color3.fromHSV(((s / st.strands) + t * 0.3 + 0.15) % 1, 0.7, 1)
					else st.edge
				beam(prev, att, host, {
					Color = seq(c0:Lerp(c1, t), c0:Lerp(c1, math.min(1, t + 0.17))),
					Width0 = (1.6 + 7 * t) * st.scale,
					Width1 = (1.6 + 7 * (t + 1 / (POINTS - 1))) * st.scale,
					-- CQ V5 : voile plus transparent vers le haut, et d'autant plus que le stade est clair
					Transparency = NumberSequence.new(veil + 0.3 * t, veil + 0.3 * math.min(1, t + 1 / (POINTS - 1))),
					Texture = SMOKE,
					TextureMode = Enum.TextureMode.Wrap,
					TextureLength = 6,
					TextureSpeed = 1.6 + st.spin,
					CurveSize0 = r * 0.28,
					CurveSize1 = -r * 0.28,
					LightEmission = glow,
				})
			end
			prev = att
		end
	end

	-- Voile central (cœur lumineux)
	local coreB = Instance.new("Attachment")
	coreB.Parent = fixed
	local coreT = Instance.new("Attachment")
	coreT.Position = Vector3.new(0, height, 0)
	coreT.Parent = fixed
	beam(coreB, coreT, fixed, {
		Color = seq(st.core, st.edge),
		Width0 = 3 * st.scale,
		Width1 = 30 * st.scale,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.35),
			NumberSequenceKeypoint.new(0.6, 0.55),
			NumberSequenceKeypoint.new(1, 0.9),
		}),
		Texture = SMOKE,
		TextureSpeed = 0.8,
		TextureLength = 10,
		Segments = 10,
	})
	-- Flux descendant vers l'entonnoir (là où tombent les orbes)
	local funnelAtt = Instance.new("Attachment")
	funnelAtt.Parent = fixed
	funnelAtt.WorldPosition = (origin * CFrame.new(Layout.Local.Funnel + Vector3.new(0, 4, 0))).Position
	-- Queue de la tornade (CQ V4) : 3 filaments hélicoïdaux qui se resserrent jusque dans l'embouchure,
	-- fixes (le rotor tourne autour d'un axe décalé de l'entonnoir), le défilement de texture les anime -> la tornade « plonge » visiblement dans l'entonnoir (plus de vide entre les deux)
	local tailTop = Vector3.zero
	local tailBottom = fixed.CFrame:PointToObjectSpace(funnelAtt.WorldPosition + Vector3.new(0, 1, 0))
	for s = 1, 3 do
		local phase = s / 3 * math.pi * 2
		local prev: Attachment? = nil
		for k = 0, 6 do
			local t = k / 6 -- 0 = embouchure, 1 = bas de la tornade
			local r = 0.8 + radiusAt(0, st.scale) * t
			local a = phase + t * math.pi * 2.4
			local att = Instance.new("Attachment")
			att.Position = tailBottom:Lerp(tailTop, t) + Vector3.new(math.cos(a) * r, 0, math.sin(a) * r)
			att.Parent = fixed
			if prev then
				beam(prev, att, fixed, {
					Color = seq(st.spark:Lerp(st.core, t), st.core),
					Width0 = 0.8 + 1.6 * t,
					Width1 = 0.8 + 1.6 * (t + 1 / 6),
					Transparency = NumberSequence.new(0.3),
					LightEmission = 0.4,
					CurveSize0 = r * 0.4,
					CurveSize1 = -r * 0.4,
				})
			end
			prev = att
		end
	end
	-- Volume de brume dans tout le cône (émetteur sur une pièce invisible -> particules dans le volume)
	local vol = anchorPart(
		"VortexVolume",
		fixed,
		center * CFrame.new(0, height * 0.45, 0) * CFrame.Angles(0, 0, math.pi / 2),
		Vector3.new(height * 0.8, radiusAt(0.5, st.scale) * 1.6, radiusAt(0.5, st.scale) * 1.6)
	)
	vol.Shape = Enum.PartType.Cylinder
	local fog = Instance.new("ParticleEmitter")
	fog.Texture = SMOKE
	fog.Shape = Enum.ParticleEmitterShape.Cylinder
	fog.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	fog.Color = seq(st.core, st.edge)
	fog.LightEmission = 0.35
	fog.LightInfluence = 0.2
	fog.Size = NumberSequence.new(5 * st.scale, 9 * st.scale)
	fog.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.4, 0.72),
		NumberSequenceKeypoint.new(1, 1),
	})
	fog.Lifetime = NumberRange.new(2.5, 3.5)
	fog.Speed = NumberRange.new(2, 4)
	fog.EmissionDirection = Enum.NormalId.Right
	fog.Rate = 10 + st.index
	fog.RotSpeed = NumberRange.new(-50, 50)
	fog.Parent = vol
	table.insert(emitters, fog)
	beam(coreB, funnelAtt, fixed, {
		Color = seq(st.core, st.spark),
		Width0 = 2.6,
		Width1 = 1.4,
		Transparency = NumberSequence.new(0.25, 0.55),
		Texture = SPARKLE,
		TextureSpeed = -2.5,
		TextureLength = 4,
	})

	-- Volume (CQ V4) : anneaux translucides superposés, alternativement sur les deux rotors -> couches qui
	-- glissent l'une sur l'autre et donnent l'épaisseur de la tornade
	local RINGS, RPTS = 8, 16
	for k = 1, RINGS do
		local t = k / (RINGS + 1)
		local host = if k % 2 == 0 then counter else holder
		local r = radiusAt(t, st.scale) * 0.86
		local atts: { Attachment } = {}
		for q = 0, RPTS - 1 do
			local a = q / RPTS * math.pi * 2 + k * 0.7
			local att = Instance.new("Attachment")
			att.Position = Vector3.new(math.cos(a) * r, t * height + math.sin(a * 2) * 0.8, math.sin(a) * r)
			att.Parent = host
			atts[q + 1] = att
		end
		local c = if st.rainbow then Color3.fromHSV((k / RINGS) % 1, 0.6, 1) else st.core:Lerp(st.edge, t)
		for q = 1, RPTS do
			local rb = beam(atts[q], atts[q % RPTS + 1], host, {
				Color = seq(c, c:Lerp(st.spark, 0.3)),
				Width0 = (1.6 + 4.5 * t) * st.scale,
				Width1 = (1.6 + 4.5 * t) * st.scale,
				-- bandes pleines (sans texture) : la texture de fumée intégrée est trop vaporeuse en plein jour
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.55 + 0.1 * t),
					NumberSequenceKeypoint.new(0.5, 0.35 + 0.1 * t),
					NumberSequenceKeypoint.new(1, 0.55 + 0.1 * t),
				}),
				LightEmission = glow * 0.6,
				CurveSize0 = r * 0.1,
				CurveSize1 = -r * 0.1,
				Segments = 8,
			})
			table.insert(rings, { beam = rb, k = k })
		end
	end
	-- Traînées de fumée en spirale : émetteurs portés par le rotor, éjection tangentielle et montante
	for k = 1, 6 do
		local t = 0.1 + (k % 3) * 0.25
		local a = k / 6 * math.pi * 2
		local r = radiusAt(t, st.scale) * 0.8
		local att = Instance.new("Attachment")
		att.Position = Vector3.new(math.cos(a) * r, t * height, math.sin(a) * r)
		-- axe Y de l'attachement : tangent au cercle et incliné vers le haut
		local tangent = Vector3.new(-math.sin(a), 0.8, math.cos(a)).Unit
		att.CFrame = CFrame.fromMatrix(att.Position, tangent:Cross(Vector3.yAxis).Unit, tangent)
		att.Parent = holder
		local pe = Instance.new("ParticleEmitter")
		pe.Texture = SMOKE
		pe.Color = seq(st.core, st.edge)
		pe.LightEmission = 0.4
		pe.LightInfluence = 0.3
		pe.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1.2 * st.scale),
			NumberSequenceKeypoint.new(1, 5 * st.scale),
		})
		pe.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.2, 0.55),
			NumberSequenceKeypoint.new(1, 1),
		})
		pe.Lifetime = NumberRange.new(1.6, 2.6)
		pe.Speed = NumberRange.new(5, 9)
		pe.SpreadAngle = Vector2.new(8, 8)
		pe.EmissionDirection = Enum.NormalId.Top
		pe.Rate = 4 + st.index * 0.5
		pe.RotSpeed = NumberRange.new(-60, 60)
		pe.Parent = att
		table.insert(emitters, pe)
	end

	-- Étincelles aspirées : émises depuis le bord (holder tourne → trajectoires en spirale)
	for k = 1, 3 do
		local a = k / 3 * math.pi * 2
		local att = Instance.new("Attachment")
		att.Position =
			Vector3.new(math.cos(a) * radiusAt(0.15, st.scale), height * 0.15, math.sin(a) * radiusAt(0.15, st.scale))
		att.Parent = holder
		local pe = Instance.new("ParticleEmitter")
		pe.Texture = SPARKLE
		pe.Color = seq(st.spark, st.core)
		pe.LightEmission = 0.7
		pe.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.2),
			NumberSequenceKeypoint.new(0.3, 1.1 * st.scale),
			NumberSequenceKeypoint.new(1, 0),
		})
		pe.Transparency = NumberSequence.new(0, 1)
		pe.Lifetime = NumberRange.new(1.4, 2.4)
		pe.Speed = NumberRange.new(10, 18)
		pe.SpreadAngle = Vector2.new(20, 20)
		pe.EmissionDirection = Enum.NormalId.Top
		pe.Acceleration = Vector3.new(0, 4, 0)
		pe.Rate = st.sparkRate / 3
		pe.RotSpeed = NumberRange.new(-180, 180)
		pe.Parent = att
		table.insert(emitters, pe)
	end
	-- Raccord avec l'entonnoir : couronne de brume aspirée à l'embouchure
	local mouth = Instance.new("Attachment")
	mouth.Parent = fixed
	mouth.WorldPosition = funnelAtt.WorldPosition + Vector3.new(0, 2, 0)
	local swirl = Instance.new("ParticleEmitter")
	swirl.Texture = SMOKE
	swirl.Shape = Enum.ParticleEmitterShape.Disc
	swirl.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface
	swirl.ShapeInOut = Enum.ParticleEmitterShapeInOut.InAndOut
	swirl.Color = seq(st.core, st.spark)
	swirl.LightEmission = 0.4
	swirl.Size = NumberSequence.new(2, 0.5)
	swirl.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.3, 0.6),
		NumberSequenceKeypoint.new(1, 1),
	})
	swirl.Lifetime = NumberRange.new(1, 1.6)
	swirl.Speed = NumberRange.new(1, 2)
	swirl.Acceleration = Vector3.new(0, 3, 0)
	swirl.Rate = 8
	swirl.RotSpeed = NumberRange.new(90, 160)
	swirl.Parent = mouth
	table.insert(emitters, swirl)

	-- Brume colorée en bas de la tornade
	local mist = Instance.new("ParticleEmitter")
	mist.Texture = SMOKE
	mist.Color = seq(st.core, st.edge)
	mist.LightEmission = 0.8
	mist.Size = NumberSequence.new(4 * st.scale, 9 * st.scale)
	mist.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.3, 0.6),
		NumberSequenceKeypoint.new(1, 1),
	})
	mist.Lifetime = NumberRange.new(2, 3)
	mist.Speed = NumberRange.new(6, 10)
	mist.SpreadAngle = Vector2.new(25, 25)
	mist.Rate = 6
	mist.RotSpeed = NumberRange.new(-40, 40)
	mist.Parent = coreB
	table.insert(emitters, mist)

	-- Orbes en orbite
	local orbiters: { BasePart } = {}
	for k = 1, st.orbiters do
		local o = anchorPart("Orbiteur", holder, center, Vector3.one * 1.6 * st.scale)
		o.Shape = Enum.PartType.Ball
		o.Material = Enum.Material.Glass
		o.Color = if st.rainbow then Color3.fromHSV(k / st.orbiters, 0.6, 1) else st.spark
		o.Transparency = 0.25
		o:SetAttribute("Phase", k / st.orbiters * math.pi * 2)
		table.insert(orbiters, o)
	end

	-- Couronne de lumière au sommet (cercle lisse de beams courbés)
	if st.halo then
		local n = 8
		local r = radiusAt(1, st.scale) * 1.08
		local atts: { Attachment } = {}
		for k = 0, n - 1 do
			local a = k / n * math.pi * 2
			local att = Instance.new("Attachment")
			att.Position = Vector3.new(math.cos(a) * r, height + 2, math.sin(a) * r)
			att.Parent = holder
			atts[k + 1] = att
		end
		for k = 1, n do
			beam(atts[k], atts[k % n + 1], holder, {
				Color = seq(st.spark, st.edge),
				Width0 = 1.4,
				Width1 = 1.4,
				Transparency = NumberSequence.new(0.1),
				CurveSize0 = r * 0.13,
				CurveSize1 = -r * 0.13,
			})
		end
	end

	local light = Instance.new("PointLight")
	light.Color = st.core
	light.Range = 40
	light.Brightness = 1.2
	light.Parent = fixed

	return {
		baseIndex = baseIndex,
		stage = rebirths,
		holder = holder,
		counter = counter,
		fixed = fixed,
		strands = strands,
		emitters = emitters,
		orbiters = orbiters,
		rings = rings,
		tier = 0,
		nextBolt = 0,
		angle = 0,
		angle2 = 0,
	}
end

local function bolt(fx: Fx, st: VortexStages.Stage, now: number)
	if not st.lightning or now < fx.nextBolt or #fx.strands < 2 then
		return
	end
	fx.nextBolt = now + (if st.index >= 8 then 0.5 else 1.1) + math.random() * 1.2
	local a = fx.strands[math.random(1, #fx.strands)]
	local b = fx.strands[math.random(1, #fx.strands)]
	if a == b then
		return
	end
	local p0, p1 = a.WorldPosition, b.WorldPosition
	local prev = Instance.new("Attachment")
	prev.Parent = fx.fixed -- parent d'abord : WorldPosition hors parent = décalage de toute la position de la base
	prev.WorldPosition = p0
	local created: { Instance } = { prev }
	for k = 1, 4 do
		local att = Instance.new("Attachment")
		local p = if k == 4
			then p1
			else p0:Lerp(p1, k / 4) + Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 5
		att.Parent = fx.fixed
		att.WorldPosition = p
		local bm = beam(prev, att, fx.fixed, {
			Color = ColorSequence.new(Color3.new(1, 1, 1), st.spark),
			Width0 = 0.6,
			Width1 = 0.4,
			Transparency = NumberSequence.new(0),
			Segments = 1,
		})
		table.insert(created, att)
		table.insert(created, bm)
		prev = att
	end
	for _, inst in created do
		Debris:AddItem(inst, 0.12)
	end
end

-- Appelé ~20 fois par seconde par Visuals (attribut Rebirths de chaque base, qualité)
function VortexFx.update(dt: number, now: number, camPos: Vector3, reduced: boolean)
	local monde = Workspace:FindFirstChild("Monde")
	if not monde then
		return
	end
	local parent = Workspace:FindFirstChild("VisuelsLocaux") or Workspace
	for i = 1, #Layout.Bases do
		local base = monde:FindFirstChild("Base" .. i)
		if not base then
			continue
		end
		local reb = (base:GetAttribute("Rebirths") :: number?) or 0
		local existing: Fx? = fxByBase[i]
		if existing and existing.stage ~= reb then
			clearFx(existing)
			existing = nil
		end
		local f: Fx = if existing then existing else build(i, reb, parent)
		fxByBase[i] = f
		local st = VortexStages.forRebirths(reb)
		f.angle += dt * st.spin * math.pi * 2
		f.angle2 -= dt * st.spin * math.pi * 1.3
		local c = f.fixed.CFrame
		f.holder.CFrame = c * CFrame.Angles(0, f.angle, 0)
		f.counter.CFrame = c * CFrame.Angles(0, f.angle2, 0)
		-- Niveaux de détail : particules coupées au loin ou en mode effets réduits
		local dist = (c.Position - camPos).Magnitude
		local on = dist < 420 and not reduced
		for _, pe in f.emitters do
			pe.Enabled = on
		end
		-- Optimisation (profilage 4 bases pleines) : 760 faisceaux actifs, dont 512 dans les anneaux de volume.
		-- Complet de près ; un anneau sur deux à distance moyenne (ou téléphone / effets réduits) ; au loin, filaments seuls.
		local prof = GraphicsProfile.get()
		local near = prof.vortexNear -- 0 (faible) … 320 (ultra) ; mesure « sans LOD » : toujours complet
		local tier = if dist > math.max(420, near) then 2 elseif dist > near or reduced then 1 else 0
		if tier ~= f.tier then
			f.tier = tier
			for _, r in f.rings do
				r.beam.Enabled = tier == 0 or (tier == 1 and r.k % 2 == 1)
			end
		end
		local height = (Layout.Local.Vortex.Y + 8 - BOTTOM_Y) * st.scale
		for _, o in f.orbiters do
			local ph = (o:GetAttribute("Phase") :: number) + now * 0.9
			local h = (0.35 + 0.25 * math.sin(now * 0.7 + ph)) * height
			local r = radiusAt(h / height, st.scale) + 3
			o.CFrame = c * CFrame.new(math.cos(ph) * r, h, math.sin(ph) * r)
		end
		if on and dist < 300 then
			bolt(f, st, now)
		end
	end
end

return VortexFx
