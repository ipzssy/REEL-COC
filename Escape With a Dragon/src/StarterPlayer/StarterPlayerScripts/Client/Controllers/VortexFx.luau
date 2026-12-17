--!strict
-- Vortex magique de Rebirth au-dessus de chaque base, entièrement local au client.
-- Refonte V248 (contrôle qualité du propriétaire : « une véritable sensation de profondeur et de magie ») :
--   * trois COQUES concentriques de bras en spirale, chacune sur son propre rotor : la coque extérieure (bord
--     lumineux, couleur du stade) tourne lentement, la coque médiane en sens inverse, la coque intérieure (sombre)
--     tourne le plus vite, comme un vrai tourbillon (vitesse angulaire plus forte près de l'axe) ;
--   * les bras se resserrent et se tordent en descendant, la texture défile vers le bas : la spirale « s'enfonce » ;
--   * anneaux horizontaux étagés du clair (haut, bord) au sombre (bas, gorge) : effet de perspective, de puits ;
--   * cœur sombre (gorge) au centre, bord lumineux en haut, halo doux (particules très transparentes) ;
--   * runes (glyphes dessinés en interface 3D) et étincelles qui tournent autour, éclairs selon le stade.
-- Les stades (Shared/Config/VortexStages) gardent leurs couleurs, leur échelle, leurs filaments, éclairs, orbiteurs,
-- couronne et arc-en-ciel. Aucune pièce collidable ni interrogeable. Niveaux de détail : complet de près, allégé à
-- distance moyenne (ou téléphone / effets réduits), coques extérieure et intérieure seules au loin.
-- Valeurs visuelles PROVISOIRES (table V) : à régler en jeu puis à valider par le propriétaire.

local Workspace = game:GetService("Workspace")
local Debris = game:GetService("Debris")

local Shared = game.ReplicatedStorage.Shared
local Layout = require(Shared.Config.Layout)
local GraphicsProfile = require(script.Parent.GraphicsProfile)
local VortexStages = require(Shared.Config.VortexStages)

local VortexFx = {}

local SMOKE = "rbxasset://textures/particles/smoke_main.dds"
local SPARKLE = "rbxasset://textures/particles/sparkles_main.dds"
local BOTTOM_Y = 38 -- hauteur locale du bas du vortex (au-dessus des caméras ; la queue descend dans le collecteur)
local POINTS = 9 -- attachements par bras (8 segments)

-- PROVISOIRE : réglages visuels du vortex V248
local V = {
	-- coques : facteur de rayon, vitesse relative au spin du stade, torsion totale (tours), profondeur sous le bas
	-- (part de la hauteur : la coque intérieure plonge dans la gorge), transparence haut/bas
	Coques = {
		{ rayon = 1.0, vitesse = 0.55, torsion = 0.85, profondeur = 0, tHaut = 0.72, tBas = 0.42, largeur = 1.0 },
		{ rayon = 0.7, vitesse = -0.9, torsion = -1.05, profondeur = 0.06, tHaut = 0.62, tBas = 0.32, largeur = 0.8 },
		{ rayon = 0.4, vitesse = 1.7, torsion = 1.4, profondeur = 0.14, tHaut = 0.5, tBas = 0.12, largeur = 0.65 },
	},
	BrasInterieurs = 3, -- bras de la coque sombre
	Anneaux = 5, -- anneaux horizontaux étagés (perspective)
	PointsAnneau = 12,
	Sombre = Color3.fromRGB(10, 5, 22), -- teinte de la gorge (mélangée au cœur du stade)
	PartSombre = 0.8, -- part de sombre dans la coque intérieure et la gorge
	EclatMax = 0.5, -- LightEmission maximale (CQ V4 : 1 saturait sous le bloom ; « magique mais pas aveuglant »)
	Runes = 6, -- runes autour du vortex (+1 tous les 2 stades, au plus RunesMax)
	RunesMax = 12,
	RuneTaille = 2.4, -- studs
	RuneVitesse = -0.18, -- tours/s (sens inverse, lent)
	RuneHauteur = 0.5, -- part de la hauteur
	RuneDistance = 300, -- studs : au-delà, runes masquées
	HaloTaux = 1.2, -- particules/s du halo doux
	Lumiere = 1.0, -- luminosité de la PointLight
}

type Rotor = { part: Part, vitesse: number, angle: number }
type Lod = { beam: Beam?, gui: BillboardGui?, niveau: number } -- niveau : 0 = détail complet seulement, 1 = jusqu'au palier 1

type Fx = {
	baseIndex: number,
	stage: number,
	rotors: { Rotor },
	runeRotor: Rotor,
	fixed: BasePart,
	strands: { Attachment },
	emitters: { ParticleEmitter },
	orbiters: { BasePart },
	runes: { { att: Attachment, phase: number, y: number } },
	lods: { Lod },
	tier: number,
	nextBolt: number,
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
	b.LightEmission = 0.4
	b.LightInfluence = 0 -- couleur indépendante du soleil : vortex lisible en plein jour
	b.Segments = 10
	for k, v in props do
		(b :: any)[k] = v
	end
	b.Parent = parent
	return b
end

-- Rayon du vortex à la hauteur relative t (0 = bas, 1 = haut) : entonnoir évasé
local function radiusAt(t: number, scale: number): number
	return (3 + 24 * math.max(0, t) ^ 1.5) * scale
end

local function clearFx(fx: Fx)
	for _, r in fx.rotors do
		r.part:Destroy()
	end
	fx.runeRotor.part:Destroy()
	fx.fixed:Destroy()
end

-- Luminance perçue (0..1) : les stades clairs (Céleste, Glacier) saturaient en blanc sous le bloom
local function lum(c: Color3): number
	return 0.3 * c.R + 0.59 * c.G + 0.11 * c.B
end

-- Rune : glyphe dessiné avec des cadres (losange + barres), aucune image ni police particulière requise
local function rune(att: Attachment, couleur: Color3, variante: number): BillboardGui
	local g = Instance.new("BillboardGui")
	g.Name = "Rune"
	g.Size = UDim2.fromScale(V.RuneTaille, V.RuneTaille)
	g.LightInfluence = 0
	g.Brightness = 1.4
	g.MaxDistance = V.RuneDistance
	g.AlwaysOnTop = false
	local function barre(x: number, y: number, w: number, h: number, rot: number)
		local f = Instance.new("Frame")
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Position = UDim2.fromScale(x, y)
		f.Size = UDim2.fromScale(w, h)
		f.Rotation = rot
		f.BackgroundColor3 = couleur
		f.BackgroundTransparency = 0.15
		f.BorderSizePixel = 0
		f.Parent = g
	end
	-- cercle doux derrière le glyphe (lueur)
	local lueur = Instance.new("Frame")
	lueur.AnchorPoint = Vector2.new(0.5, 0.5)
	lueur.Position = UDim2.fromScale(0.5, 0.5)
	lueur.Size = UDim2.fromScale(0.95, 0.95)
	lueur.BackgroundColor3 = couleur
	lueur.BackgroundTransparency = 0.82
	lueur.BorderSizePixel = 0
	local coin = Instance.new("UICorner")
	coin.CornerRadius = UDim.new(0.5, 0)
	coin.Parent = lueur
	lueur.Parent = g
	-- tige centrale + deux branches selon la variante (5 glyphes différents)
	barre(0.5, 0.5, 0.09, 0.7, 0)
	local v = variante % 5
	if v == 0 then
		barre(0.38, 0.32, 0.08, 0.34, 40)
		barre(0.62, 0.32, 0.08, 0.34, -40)
	elseif v == 1 then
		barre(0.62, 0.3, 0.08, 0.3, -45)
		barre(0.62, 0.55, 0.08, 0.3, 45)
	elseif v == 2 then
		barre(0.5, 0.5, 0.34, 0.34, 45) -- losange plein, évidé par la lueur : lecture « œil »
		barre(0.5, 0.5, 0.2, 0.2, 45)
	elseif v == 3 then
		barre(0.38, 0.68, 0.08, 0.34, -40)
		barre(0.62, 0.68, 0.08, 0.34, 40)
	else
		barre(0.5, 0.36, 0.42, 0.07, 0)
		barre(0.5, 0.64, 0.42, 0.07, 0)
	end
	g.Adornee = att
	g.Parent = att
	return g
end

local function build(baseIndex: number, rebirths: number, parent: Instance): Fx
	local st = VortexStages.forRebirths(rebirths)
	local moyenne = st.edge:Lerp(st.core, 0.5)
	local glow = V.EclatMax * (1 - 0.7 * lum(moyenne))
	local voile = 0.06 + 0.16 * lum(moyenne) -- stades clairs : un peu plus transparents
	local sombre = st.core:Lerp(V.Sombre, V.PartSombre)
	local bord = st.edge:Lerp(st.spark, 0.3)
	local origin = Layout.Bases[baseIndex]
	local top = Layout.Local.Vortex.Y + 8
	local height = (top - BOTTOM_Y) * st.scale
	local center = origin * CFrame.new(0, BOTTOM_Y, Layout.Local.Vortex.Z)
	local fixed = anchorPart("VortexFlux", parent, center)
	local rotors: { Rotor } = {}
	for i, c in V.Coques do
		table.insert(rotors, { part = anchorPart("VortexCoque" .. i, parent, center), vitesse = c.vitesse, angle = 0 })
	end
	local runeRotor: Rotor = { part = anchorPart("VortexRunes", parent, center), vitesse = V.RuneVitesse, angle = 0 }
	local strands: { Attachment } = {}
	local emitters: { ParticleEmitter } = {}
	local lods: { Lod } = {}

	-- 1. Coques de bras en spirale : extérieure (bord lumineux), médiane (cœur du stade), intérieure (sombre)
	for ci, c in V.Coques do
		local host = rotors[ci].part
		local bras = if ci == 3 then V.BrasInterieurs elseif ci == 2 then math.max(3, st.strands - 1) else st.strands
		for s = 1, bras do
			local phase = (s - 1) / bras * math.pi * 2 + ci * 0.9
			local prev: Attachment? = nil
			for k = 0, POINTS - 1 do
				local t = k / (POINTS - 1)
				-- y : la coque intérieure descend plus bas que les autres (elle plonge dans la gorge)
				local y = (t * (1 + c.profondeur) - c.profondeur) * height
				local r = radiusAt(t, st.scale) * c.rayon
				-- torsion plus forte en bas : la spirale se resserre en s'enfonçant
				local a = phase + (1 - t) ^ 1.3 * c.torsion * math.pi * 2
				local att = Instance.new("Attachment")
				att.Position = Vector3.new(math.cos(a) * r, y, math.sin(a) * r)
				att.Parent = host
				if ci == 1 then
					table.insert(strands, att)
				end
				if prev then
					local t1 = math.min(1, t)
					local t0 = math.max(0, t - 1 / (POINTS - 1))
					local c0: Color3, c1: Color3
					if ci == 3 then
						c0, c1 = sombre, sombre:Lerp(st.core, 0.35 * t1)
					elseif st.rainbow then
						c0 = Color3.fromHSV(((s / bras) + t0 * 0.3 + ci * 0.1) % 1, 0.65, 1)
						c1 = Color3.fromHSV(((s / bras) + t1 * 0.3 + ci * 0.1) % 1, 0.65, 1)
					elseif ci == 1 then
						-- bas : couleur du cœur assombrie ; haut : bord lumineux
						c0, c1 = sombre:Lerp(bord, 0.35 + 0.65 * t0), sombre:Lerp(bord, 0.35 + 0.65 * t1)
					else
						c0, c1 = sombre:Lerp(st.core, 0.3 + 0.7 * t0), sombre:Lerp(st.core, 0.3 + 0.7 * t1)
					end
					local b = beam(prev, att, host, {
						Color = seq(c0, c1),
						Width0 = (1.2 + 6 * t0) * st.scale * c.largeur,
						Width1 = (1.2 + 6 * t1) * st.scale * c.largeur,
						Transparency = NumberSequence.new(
							math.min(0.95, voile + c.tBas + (c.tHaut - c.tBas) * t0),
							math.min(0.95, voile + c.tBas + (c.tHaut - c.tBas) * t1)
						),
						Texture = SMOKE,
						TextureMode = Enum.TextureMode.Wrap,
						TextureLength = 6,
						-- défilement vers le bas (de Attachment1 vers Attachment0) : la matière est aspirée
						TextureSpeed = -(1.2 + st.spin) * (1 + 0.4 * ci),
						CurveSize0 = r * 0.25,
						CurveSize1 = -r * 0.25,
						LightEmission = if ci == 3 then 0 else glow * (if ci == 1 then 1 else 0.7),
					})
					-- coque médiane : un bras sur deux seulement à distance moyenne
					if ci == 2 and s % 2 == 0 then
						table.insert(lods, { beam = b, niveau = 0 })
					elseif ci == 2 then
						table.insert(lods, { beam = b, niveau = 1 })
					end
				end
				prev = att
			end
		end
	end

	-- 2. Anneaux étagés : du sombre (bas, gorge) au lumineux (haut, bord) -> perspective de puits
	for k = 1, V.Anneaux do
		local t = 0.18 + 0.8 * (k - 1) / math.max(1, V.Anneaux - 1)
		local ri = if k % 2 == 0 then 2 else 1
		local host = rotors[ri].part
		local r = radiusAt(t, st.scale) * (0.55 + 0.4 * t)
		local atts: { Attachment } = {}
		for q = 0, V.PointsAnneau - 1 do
			local a = q / V.PointsAnneau * math.pi * 2 + k * 0.7
			local att = Instance.new("Attachment")
			att.Position = Vector3.new(math.cos(a) * r, t * height + math.sin(a * 2) * 0.6, math.sin(a) * r)
			att.Parent = host
			atts[q + 1] = att
		end
		local c = if st.rainbow then Color3.fromHSV((k / V.Anneaux) % 1, 0.55, 1) else sombre:Lerp(bord, t ^ 1.4)
		for q = 1, V.PointsAnneau do
			local b = beam(atts[q], atts[q % V.PointsAnneau + 1], host, {
				Color = seq(c, c:Lerp(st.spark, 0.2 * t)),
				Width0 = (0.8 + 2.6 * t) * st.scale,
				Width1 = (0.8 + 2.6 * t) * st.scale,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.7 - 0.25 * t),
					NumberSequenceKeypoint.new(0.5, 0.5 - 0.25 * t),
					NumberSequenceKeypoint.new(1, 0.7 - 0.25 * t),
				}),
				LightEmission = glow * t,
				CurveSize0 = r * 0.13,
				CurveSize1 = -r * 0.13,
				Segments = 6,
			})
			table.insert(lods, { beam = b, niveau = if k % 2 == 0 then 0 else 1 })
		end
	end

	-- 3. Bord lumineux au sommet (toujours) + couronne du stade (st.halo) un peu au-dessus
	do
		local n = 10
		local r = radiusAt(1, st.scale) * 1.02
		local atts: { Attachment } = {}
		for k = 0, n - 1 do
			local a = k / n * math.pi * 2
			local att = Instance.new("Attachment")
			att.Position = Vector3.new(math.cos(a) * r, height, math.sin(a) * r)
			att.Parent = rotors[1].part
			atts[k + 1] = att
		end
		for k = 1, n do
			beam(atts[k], atts[k % n + 1], rotors[1].part, {
				Color = seq(bord, st.spark),
				Width0 = 1.6 * st.scale,
				Width1 = 1.6 * st.scale,
				Transparency = NumberSequence.new(0.3 + voile),
				Texture = SPARKLE,
				TextureSpeed = 1.5,
				TextureLength = 5,
				LightEmission = glow,
				CurveSize0 = r * 0.105,
				CurveSize1 = -r * 0.105,
				Segments = 8,
			})
		end
	end
	if st.halo then
		local n = 8
		local r = radiusAt(1, st.scale) * 1.12
		local atts: { Attachment } = {}
		for k = 0, n - 1 do
			local a = k / n * math.pi * 2
			local att = Instance.new("Attachment")
			att.Position = Vector3.new(math.cos(a) * r, height + 2.5, math.sin(a) * r)
			att.Parent = runeRotor.part
			atts[k + 1] = att
		end
		for k = 1, n do
			beam(atts[k], atts[k % n + 1], runeRotor.part, {
				Color = seq(st.spark, st.edge),
				Width0 = 1.1,
				Width1 = 1.1,
				Transparency = NumberSequence.new(0.2),
				LightEmission = glow,
				CurveSize0 = r * 0.13,
				CurveSize1 = -r * 0.13,
			})
		end
	end

	-- 4. Gorge sombre : colonne centrale opaque en bas, qui s'efface vers le haut (le « vide » au cœur du vortex)
	local coreB = Instance.new("Attachment")
	coreB.Position = Vector3.new(0, -0.14 * height, 0)
	coreB.Parent = fixed
	local coreT = Instance.new("Attachment")
	coreT.Position = Vector3.new(0, height * 0.95, 0)
	coreT.Parent = fixed
	beam(coreB, coreT, fixed, {
		Color = seq(V.Sombre, sombre),
		Width0 = 2.5 * st.scale,
		Width1 = radiusAt(0.95, st.scale) * 0.7,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.05),
			NumberSequenceKeypoint.new(0.5, 0.35),
			NumberSequenceKeypoint.new(1, 0.85),
		}),
		Texture = SMOKE,
		TextureSpeed = -0.6,
		TextureLength = 12,
		LightEmission = 0,
	})
	-- point de lumière au fond de la gorge (l'œil du vortex) : petit, doux
	local oeil = Instance.new("ParticleEmitter")
	oeil.Texture = SPARKLE
	oeil.Color = seq(st.spark, st.core)
	oeil.LightEmission = 0.6
	oeil.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.5),
		NumberSequenceKeypoint.new(0.5, 2.2 * st.scale),
		NumberSequenceKeypoint.new(1, 0.3),
	})
	oeil.Transparency = NumberSequence.new(0.35, 1)
	oeil.Lifetime = NumberRange.new(0.8, 1.2)
	oeil.Speed = NumberRange.new(0)
	oeil.Rate = 3
	oeil.RotSpeed = NumberRange.new(-90, 90)
	oeil.Parent = coreB
	table.insert(emitters, oeil)

	-- 5. Queue : 3 filaments hélicoïdaux qui se resserrent jusque dans le collecteur (Layout.Local.QueueVortex)
	local funnelAtt = Instance.new("Attachment")
	funnelAtt.Parent = fixed
	funnelAtt.WorldPosition = (origin * CFrame.new(Layout.Local.QueueVortex)).Position
	local tailTop = Vector3.zero
	local tailBottom = fixed.CFrame:PointToObjectSpace(funnelAtt.WorldPosition + Vector3.new(0, 1, 0))
	for s = 1, 3 do
		local phase = s / 3 * math.pi * 2
		local prev: Attachment? = nil
		for k = 0, 6 do
			local t = k / 6 -- 0 = embouchure, 1 = bas du vortex
			local r = 0.8 + radiusAt(0, st.scale) * t
			local a = phase + t * math.pi * 2.4
			local att = Instance.new("Attachment")
			att.Position = tailBottom:Lerp(tailTop, t) + Vector3.new(math.cos(a) * r, 0, math.sin(a) * r)
			att.Parent = fixed
			if prev then
				beam(prev, att, fixed, {
					Color = seq(st.spark:Lerp(st.core, t), st.core:Lerp(sombre, 0.4)),
					Width0 = 0.7 + 1.4 * t,
					Width1 = 0.7 + 1.4 * (t + 1 / 6),
					Transparency = NumberSequence.new(0.35),
					LightEmission = 0.35,
					CurveSize0 = r * 0.4,
					CurveSize1 = -r * 0.4,
				})
			end
			prev = att
		end
	end
	beam(coreB, funnelAtt, fixed, {
		Color = seq(st.core, st.spark),
		Width0 = 2.2,
		Width1 = 1.2,
		Transparency = NumberSequence.new(0.35, 0.6),
		Texture = SPARKLE,
		TextureSpeed = -2.5,
		TextureLength = 4,
	})
	local mouth = Instance.new("Attachment")
	mouth.Parent = fixed
	mouth.WorldPosition = funnelAtt.WorldPosition + Vector3.new(0, 2, 0)
	local swirl = Instance.new("ParticleEmitter")
	swirl.Texture = SMOKE
	swirl.Shape = Enum.ParticleEmitterShape.Disc
	swirl.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface
	swirl.ShapeInOut = Enum.ParticleEmitterShapeInOut.InAndOut
	swirl.Color = seq(st.core, st.spark)
	swirl.LightEmission = 0.35
	swirl.Size = NumberSequence.new(2, 0.5)
	swirl.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.3, 0.65),
		NumberSequenceKeypoint.new(1, 1),
	})
	swirl.Lifetime = NumberRange.new(1, 1.6)
	swirl.Speed = NumberRange.new(1, 2)
	swirl.Acceleration = Vector3.new(0, 3, 0)
	swirl.Rate = 6
	swirl.RotSpeed = NumberRange.new(90, 160)
	swirl.Parent = mouth
	table.insert(emitters, swirl)

	-- 6. Étincelles aspirées : émises du bord supérieur vers l'intérieur et le bas ; la coque tourne -> spirales
	for k = 1, 4 do
		local a = k / 4 * math.pi * 2
		local r = radiusAt(0.92, st.scale)
		local att = Instance.new("Attachment")
		local pos = Vector3.new(math.cos(a) * r, height * 0.92, math.sin(a) * r)
		-- axe Y de l'attachement : vers l'axe du vortex et vers le bas
		local dir = (Vector3.new(-math.cos(a), -0.9, -math.sin(a))).Unit
		att.CFrame = CFrame.fromMatrix(pos, dir:Cross(Vector3.yAxis).Unit, dir)
		att.Parent = rotors[1].part
		local pe = Instance.new("ParticleEmitter")
		pe.Texture = SPARKLE
		pe.Color = seq(st.spark, st.core)
		pe.LightEmission = 0.55
		pe.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.2),
			NumberSequenceKeypoint.new(0.3, 0.9 * st.scale),
			NumberSequenceKeypoint.new(1, 0),
		})
		pe.Transparency = NumberSequence.new(0.1, 1)
		pe.Lifetime = NumberRange.new(1.6, 2.4)
		pe.Speed = NumberRange.new(9, 14)
		pe.SpreadAngle = Vector2.new(12, 12)
		pe.EmissionDirection = Enum.NormalId.Top
		pe.Drag = 0.6
		pe.Rate = st.sparkRate / 4
		pe.RotSpeed = NumberRange.new(-180, 180)
		pe.Parent = att
		table.insert(emitters, pe)
	end

	-- 7. Halo doux : grandes particules très transparentes autour du haut du vortex
	local haloAtt = Instance.new("Attachment")
	haloAtt.Position = Vector3.new(0, height * 0.75, 0)
	haloAtt.Parent = fixed
	local halo = Instance.new("ParticleEmitter")
	halo.Texture = SMOKE
	halo.Color = seq(st.edge, st.core)
	halo.LightEmission = 0.3
	halo.LightInfluence = 0
	halo.Size = NumberSequence.new(radiusAt(0.75, st.scale) * 1.8, radiusAt(1, st.scale) * 2.2)
	halo.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.4, 0.88),
		NumberSequenceKeypoint.new(1, 1),
	})
	halo.Lifetime = NumberRange.new(4, 5)
	halo.Speed = NumberRange.new(0.5, 1)
	halo.Rate = V.HaloTaux
	halo.RotSpeed = NumberRange.new(-15, 15)
	halo.Parent = haloAtt
	table.insert(emitters, halo)

	-- 8. Runes qui tournent lentement autour de la taille du vortex (sens inverse, légère ondulation)
	local runes: { { att: Attachment, phase: number, y: number } } = {}
	local nRunes = math.min(V.RunesMax, V.Runes + math.floor(st.index / 2))
	local yRune = height * V.RuneHauteur
	local rRune = radiusAt(V.RuneHauteur, st.scale) * 1.2 + 2
	for k = 1, nRunes do
		local a = k / nRunes * math.pi * 2
		local att = Instance.new("Attachment")
		att.Position = Vector3.new(math.cos(a) * rRune, yRune, math.sin(a) * rRune)
		att.Parent = runeRotor.part
		local c = if st.rainbow then Color3.fromHSV(k / nRunes, 0.5, 1) else st.spark:Lerp(st.edge, 0.25)
		local g = rune(att, c, k)
		table.insert(lods, { gui = g, niveau = 1 })
		table.insert(runes, { att = att, phase = a, y = yRune })
	end

	-- 9. Orbes en orbite (stades avancés) : plus petites, discrètes
	local orbiters: { BasePart } = {}
	for k = 1, st.orbiters do
		local o = anchorPart("Orbiteur", fixed, center, Vector3.one * 1.1 * st.scale)
		o.Shape = Enum.PartType.Ball
		o.Material = Enum.Material.Glass
		o.Color = if st.rainbow then Color3.fromHSV(k / st.orbiters, 0.6, 1) else st.spark
		o.Transparency = 0.35
		o:SetAttribute("Phase", k / st.orbiters * math.pi * 2)
		table.insert(orbiters, o)
	end

	local light = Instance.new("PointLight")
	light.Color = st.core
	light.Range = 36
	light.Brightness = V.Lumiere
	light.Parent = fixed

	return {
		baseIndex = baseIndex,
		stage = rebirths,
		rotors = rotors,
		runeRotor = runeRotor,
		fixed = fixed,
		strands = strands,
		emitters = emitters,
		orbiters = orbiters,
		runes = runes,
		lods = lods,
		tier = -1,
		nextBolt = 0,
	}
end

local function bolt(fx: Fx, st: VortexStages.Stage, now: number)
	if not st.lightning or now < fx.nextBolt or #fx.strands < 2 then
		return
	end
	fx.nextBolt = now + (if st.index >= 8 then 0.6 else 1.3) + math.random() * 1.2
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
			Color = ColorSequence.new(st.spark, st.edge),
			Width0 = 0.5,
			Width1 = 0.3,
			Transparency = NumberSequence.new(0.1),
			LightEmission = 0.6,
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
		local c = f.fixed.CFrame
		-- chaque coque tourne à sa propre vitesse (l'intérieure le plus vite) : couches qui glissent -> profondeur
		for _, r in f.rotors do
			r.angle = (r.angle + dt * st.spin * r.vitesse * math.pi * 2) % (math.pi * 2)
			r.part.CFrame = c * CFrame.Angles(0, r.angle, 0)
		end
		local rr = f.runeRotor
		rr.angle = (rr.angle + dt * rr.vitesse * math.pi * 2) % (math.pi * 2)
		rr.part.CFrame = c * CFrame.Angles(0, rr.angle, 0)
		-- Niveaux de détail : particules coupées au loin ou en mode effets réduits
		local dist = (c.Position - camPos).Magnitude
		local on = dist < 420 and not reduced
		for _, pe in f.emitters do
			pe.Enabled = on
		end
		local prof = GraphicsProfile.get()
		local near = prof.vortexNear -- 0 (faible) … 320 (ultra)
		local tier = if dist > math.max(420, near) then 2 elseif dist > near or reduced then 1 else 0
		if tier ~= f.tier then
			f.tier = tier
			for _, l in f.lods do
				local actif = tier <= l.niveau
				if l.beam then
					l.beam.Enabled = actif
				end
				if l.gui then
					l.gui.Enabled = actif
				end
			end
		end
		if tier <= 1 then
			-- runes : légère ondulation verticale
			for _, r in f.runes do
				local p = r.att.Position
				r.att.Position = Vector3.new(p.X, r.y + math.sin(now * 1.3 + r.phase * 2) * 0.8, p.Z)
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
