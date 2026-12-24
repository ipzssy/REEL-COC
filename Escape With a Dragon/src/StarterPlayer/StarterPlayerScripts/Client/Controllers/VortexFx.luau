--!strict
-- Vortex magique de Rebirth au-dessus de chaque base, entièrement local au client.
-- Refonte V253 (contrôle qualité du 2026-12-17 : le vortex V248 n'est pas validé — segments plats visibles « comme des
-- planches », grands anneaux flottants au loin, 598 Beam / 21 émetteurs / 26 interfaces pour 4 vortex, 41 -> 53 im/s
-- en les masquant). Demande : « un tourbillon magique fluide, profond et élégant, avec beaucoup moins de Beams ».
--   * Bras LISSES : chaque bras est une spirale descendante tracée en 2 arcs de Bézier (Beam courbes) dont les
--     attachements suivent la tangente : aucune cassure, aucun « segment plat ». Texture de fumée qui s'écoule du bord
--     vers la gorge (TextureSpeed) : la matière est aspirée.
--   * PROFONDEUR : bras sombres intérieurs plus rapides (cisaillement des couches), colonne centrale sombre (gorge)
--     prolongée par la queue lumineuse qui descend vers la base (Layout.Local.QueueVortex), bord lumineux au sommet.
--   * Particules maîtrisées : étincelles aspirées en spirale (émetteur cylindrique solidaire d'une pièce tournante),
--     brume douce, tourbillon à l'embouchure de la queue. Plus aucune rune en interface 3D (BillboardGui).
--   * Niveaux de détail (Shared/Logic/VortexLod, testé) selon la distance à la caméra, avec hystérésis, choisis 4 fois
--     par seconde ; hors du champ : animation et particules en pause. Profil graphique faible : version légère seule.
--   * Rotation fluide (chaque image) seulement pour les vortex visibles.
-- Le rendu dépend UNIQUEMENT du stade de Rebirth (Shared/Config/VortexStages : couleurs, nombre de bras, éclairs,
-- orbiteurs, couronne, arc-en-ciel, échelle) : deux bases au même stade ont le même vortex.
-- V318 : les dragons volent jusqu'au bout de la queue (Layout.Local.QueueVortex) pour y prendre leurs orbes.
-- Valeurs visuelles PROVISOIRES (table V) : à régler en jeu puis à valider par le propriétaire.

local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")

local Shared = game.ReplicatedStorage.Shared
local Layout = require(Shared.Config.Layout)
local Neon = require(Shared.Util.Neon)
local VortexStages = require(Shared.Config.VortexStages)
local VortexLod = require(Shared.Logic.VortexLod)
local GraphicsProfile = require(script.Parent.GraphicsProfile)

local VortexFx = {}

-- Textures intégrées à Roblox (aucun téléversement) : fumée douce pour l'écoulement, étincelles pour le bord et la queue
local SMOKE = "rbxasset://textures/particles/smoke_main.dds"
local SPARKLE = "rbxasset://textures/particles/sparkles_main.dds"
-- V318 : 38 -> 26. La tornade est hors de la base (Layout.Local.Vortex) : plus besoin de la garder au-dessus des
-- caméras ; plus basse, sa queue lumineuse descend à hauteur de vol, là où les dragons viennent collecter les orbes.
local BOTTOM_Y = 26 -- hauteur locale du bas du vortex
local TAU = math.pi * 2

-- PROVISOIRE : réglages visuels et de performance du vortex V253
local V = {
	-- niveaux de détail (studs) : complet en deçà de GraphicsProfile.vortexNear, léger au-delà de Leger, minimal
	-- au-delà de Minimal ; Marge = hystérésis ; Frequence = choix du niveau (fois par seconde)
	Leger = 250,
	Minimal = 900,
	Marge = 25,
	Frequence = 4,
	-- bras lumineux : tours de spiral du bord à la gorge, hauteur relative atteinte en bas, largeurs (× échelle)
	BrasTours = 0.85,
	BrasBas = 0.04,
	BrasLargeurHaut = 9,
	BrasLargeurBas = 1.4,
	BrasTexture = 16, -- longueur de répétition de la fumée (studs)
	BrasEcoulement = 0.9, -- vitesse d'écoulement de base (s'ajoute au spin du stade)
	-- bras sombres intérieurs : du milieu jusque sous le bas du vortex (ils plongent dans la gorge)
	IntHaut = 0.6,
	IntBas = -0.12,
	IntRayon = 0.5,
	IntTours = 0.55,
	IntLargeurHaut = 6.5,
	IntLargeurBas = 1.2,
	-- rotation (part du spin du stade) : l'intérieur tourne plus vite que le bord, comme un vrai tourbillon
	RotorBras = 0.45,
	RotorInterieur = 1.1,
	RotorAspiration = 0.8,
	Sombre = Color3.fromRGB(10, 5, 22), -- teinte de la gorge (mélangée au cœur du stade)
	PartSombre = 0.8,
	EclatMax = 0.62, -- LightEmission maximale (CQ V4 : 1 saturait sous le bloom ; V319 : 0,5 -> 0,62, plus lisible)
	-- V319 : la tornade, hors de la base, doit se lire de jour comme de nuit dès le stade 0
	-- (validé à l'image le 2026-12-19 : de jour, le mélange additif se fondait dans le ciel)
	Opacite = 0.55, -- facteur appliqué à la transparence des bras et du bord (plus opaque)
	EmissionBras = 0.15, -- LightEmission des bras et du bord : couleurs pleines, lisibles sur le ciel de jour
	Saturation = 1.6, -- renforcement de la saturation des bras et du bord
	OrbeTaille = 1.35, -- taille de base d'une orbe interne (× échelle du stade)
	TraineeLargeur = 2.2, -- largeur de la traînée (× taille de l'orbe)
	BordLargeur = 2.2,
	CouronneLargeur = 3.2, -- stades à couronne : bord plus large et étincelant
	-- particules : débits (par seconde, avant le facteur du profil graphique)
	EtincellesMax = 24,
	EtincellesPart = 0.5, -- part de VortexStages.sparkRate
	BrumeTaux = 1.0,
	EmbouchureTaux = 4,
	Lumiere = 1.0,
	PorteeLumiere = 36,
	EclairDistance = 300, -- studs : pas d'éclair au-delà
	EclairDuree = 0.12,
}

type Rotor = { part: Part, vitesse: number, angle: number, decalage: CFrame }
-- V319 : orbe interne : f = part du rayon (intérieur plus rapide), ph = phase, w/ph2 = montée et descente lentes
type Orbe = { part: Part, trainee: Trail, f: number, ph: number, w: number, ph2: number, vit: number }

type Etat = {
	stage: number,
	spin: number,
	signature: string,
	niveau: number,
	dossier: Folder,
	fixe: Part,
	rotors: { Rotor },
	emetteurs: { ParticleEmitter },
	orbiteurs: { BasePart },
	orbes: { Orbe },
	eclair: Beam?,
	eclairA: Attachment?,
	eclairB: Attachment?,
	finEclair: number,
	nextBolt: number,
	visible: boolean,
	reprise: number, -- images à attendre avant de rallumer les traînées (voir animer)
	height: number,
}

local etats: { [number]: Etat } = {}
local prochainChoix = 0
local connexion: RBXScriptConnection? = nil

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

local function beam(a0: Attachment, a1: Attachment, parent: Instance, props: { [string]: any }): Beam
	local b = Instance.new("Beam")
	b.Attachment0 = a0
	b.Attachment1 = a1
	b.FaceCamera = true
	b.LightEmission = 0.4
	b.LightInfluence = 0 -- couleur indépendante du soleil : vortex lisible en plein jour
	b.Segments = 24 -- courbes longues : assez de segments pour rester lisses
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

-- Luminance perçue (0..1) : les stades clairs saturaient en blanc sous le bloom
local function lum(c: Color3): number
	return 0.3 * c.R + 0.59 * c.G + 0.11 * c.B
end

-- V319 : couleur plus saturée et un peu plus sombre (lisible sur le ciel de jour)
local function sature(c: Color3): Color3
	local h, s, v = c:ToHSV()
	return Color3.fromHSV(h, math.min(1, s * V.Saturation + 0.15), v * 0.85)
end

-- Interpolation linéaire par morceaux : points = { {u, valeur}, ... } triés par u
local function interp(points: { { number } }, u: number): number
	if u <= points[1][1] then
		return points[1][2]
	end
	for k = 2, #points do
		local a, b = points[k - 1], points[k]
		if u <= b[1] then
			return a[2] + (b[2] - a[2]) * (u - a[1]) / (b[1] - a[1])
		end
	end
	return points[#points][2]
end

-- Repère d'un attachement : axe X = tangente de la courbe (Beam : poignées de Bézier le long de l'axe X)
local function repere(p: Vector3, tangente: Vector3): CFrame
	local t = if tangente.Magnitude > 1e-6 then tangente.Unit else Vector3.yAxis
	local up = if math.abs(t:Dot(Vector3.yAxis)) > 0.98 then Vector3.xAxis else Vector3.yAxis
	local z = t:Cross(up).Unit
	local y = z:Cross(t).Unit
	return CFrame.fromMatrix(p, t, y)
end

-- Courbe lisse en nSeg Beam : f(u) (u de 0 à 1) en coordonnées locales de `host`, angleTotal = angle balayé autour
-- de l'axe (radians) pour régler les poignées. props(k, u0, u1) donne les propriétés du k-ième Beam.
local function courbe(
	host: BasePart,
	f: (number) -> Vector3,
	nSeg: number,
	angleTotal: number,
	props: (number, number, number) -> { [string]: any }
): { Beam }
	local atts: { Attachment } = {}
	local vitesses: { number } = {}
	local e = 1e-3
	for k = 0, nSeg do
		local u = k / nSeg
		local u0, u1 = math.max(0, u - e), math.min(1, u + e)
		local d = (f(u1) - f(u0)) / (u1 - u0) -- dérivée dp/du
		local att = Instance.new("Attachment")
		att.CFrame = repere(f(u), d)
		att.Parent = host
		atts[k + 1] = att
		vitesses[k + 1] = d.Magnitude
	end
	local du = 1 / nSeg
	local dTheta = math.abs(angleTotal) / nSeg
	-- poignée = |dp/du| · du · facteur ; facteur = 1/3 (Hermite) pour un segment droit, optimal pour un arc de cercle
	local facteur = if dTheta > 0.01 then VortexLod.poignee(dTheta) / dTheta else 1 / 3
	local beams: { Beam } = {}
	for k = 1, nSeg do
		local p = props(k, (k - 1) * du, k * du)
		p.CurveSize0 = vitesses[k] * du * facteur
		p.CurveSize1 = vitesses[k + 1] * du * facteur
		table.insert(beams, beam(atts[k], atts[k + 1], host, p))
	end
	return beams
end

-- Séquences sur un Beam couvrant [u0, u1] d'une courbe : 3 points (début, milieu, fin)
local function couleurs(f: (number) -> Color3, u0: number, u1: number): ColorSequence
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, f(u0)),
		ColorSequenceKeypoint.new(0.5, f((u0 + u1) / 2)),
		ColorSequenceKeypoint.new(1, f(u1)),
	})
end

local function transparences(f: (number) -> number, u0: number, u1: number): NumberSequence
	local function c(x: number): number
		return math.clamp(x, 0, 1)
	end
	return NumberSequence.new({
		NumberSequenceKeypoint.new(0, c(f(u0))),
		NumberSequenceKeypoint.new(0.5, c(f((u0 + u1) / 2))),
		NumberSequenceKeypoint.new(1, c(f(u1))),
	})
end

type Options = { niveau: number, particules: number, lumiere: boolean }

local function construire(baseIndex: number, rebirths: number, opt: Options, parent: Instance, ancien: Etat?): Etat
	local st = VortexStages.forRebirths(rebirths)
	local plan = VortexLod.plan(opt.niveau, st.strands, st.lightning)
	if opt.particules <= 0 then
		plan.particules = 0
	end
	local moyenne = st.edge:Lerp(st.core, 0.5)
	local glow = V.EclatMax * (1 - 0.7 * lum(moyenne))
	local voile = 0.06 + 0.16 * lum(moyenne) -- stades clairs : un peu plus transparents
	local sombre = st.core:Lerp(V.Sombre, V.PartSombre)
	local bord = st.edge:Lerp(st.spark, 0.3)
	local origin = Layout.Bases[baseIndex]
	local height = (Layout.Local.Vortex.Y + 8 - BOTTOM_Y) * st.scale
	local center = origin * CFrame.new(0, BOTTOM_Y, Layout.Local.Vortex.Z)

	local dossier = Instance.new("Folder")
	dossier.Name = "VortexBase" .. baseIndex -- préfixe « Vortex » : reconnu par tools/studio/mesure_perf_client
	local fixe = anchorPart("VortexFixe", dossier, center)
	local function angleDe(k: number): number
		return if ancien and ancien.rotors[k] then ancien.rotors[k].angle else 0
	end
	local yAsp = height * 0.85
	local rotors: { Rotor } = {
		{
			part = anchorPart("VortexBras", dossier, center),
			vitesse = V.RotorBras,
			angle = angleDe(1),
			decalage = CFrame.identity,
		},
		{
			part = anchorPart("VortexGorge", dossier, center),
			vitesse = V.RotorInterieur,
			angle = angleDe(2),
			decalage = CFrame.identity,
		},
	}
	local emetteurs: { ParticleEmitter } = {}

	-- 1. Bras lumineux en spirale : du bord (haut, lumineux) à la gorge (bas, sombre), 2 arcs lisses par bras
	if plan.bras > 0 then
		local host = rotors[1].part
		for s = 1, plan.bras do
			local phase = (s - 1) / plan.bras * TAU
			local function f(u: number): Vector3
				local t = 1 + (V.BrasBas - 1) * u
				local a = phase + u * V.BrasTours * TAU
				local r = radiusAt(t, st.scale)
				return Vector3.new(math.cos(a) * r, t * height, math.sin(a) * r)
			end
			local function couleurBrute(u: number): Color3
				if st.rainbow then
					return Color3.fromHSV((s / plan.bras + u * 0.3) % 1, 0.65, 1 - 0.6 * u * u)
				elseif u < 0.5 then
					return bord:Lerp(st.core, u / 0.5)
				end
				return st.core:Lerp(sombre, (u - 0.5) / 0.5)
			end
			local function couleur(u: number): Color3
				return sature(couleurBrute(u))
			end
			local function alpha(u: number): number
				-- bord externe doux, matière dense au milieu, s'efface dans la gorge
				return (voile + interp({ { 0, 0.78 }, { 0.22, 0.3 }, { 0.7, 0.38 }, { 1, 0.72 } }, u)) * V.Opacite
			end
			local function largeur(u: number): number
				return (V.BrasLargeurHaut + (V.BrasLargeurBas - V.BrasLargeurHaut) * u ^ 0.8) * st.scale
			end
			courbe(host, f, plan.segmentsBras, V.BrasTours * TAU, function(_k, u0, u1)
				return {
					Name = "Bras",
					Color = couleurs(couleur, u0, u1),
					Transparency = transparences(alpha, u0, u1),
					Width0 = largeur(u0),
					Width1 = largeur(u1),
					Texture = SMOKE,
					TextureMode = Enum.TextureMode.Wrap,
					TextureLength = V.BrasTexture * st.scale,
					-- défilement de Attachment0 (bord) vers Attachment1 (gorge) : la matière est aspirée
					TextureSpeed = V.BrasEcoulement + st.spin,
					LightEmission = V.EmissionBras,
				}
			end)
		end
	end

	-- 2. Bras sombres intérieurs (gorge) : tournent plus vite, plongent sous le bas du vortex -> profondeur
	if plan.interieur > 0 then
		local host = rotors[2].part
		for s = 1, plan.interieur do
			local phase = (s - 1) / plan.interieur * TAU + 0.8
			local function f(u: number): Vector3
				local t = V.IntHaut + (V.IntBas - V.IntHaut) * u
				local a = phase + u * V.IntTours * TAU
				local r = radiusAt(t, st.scale) * V.IntRayon
				return Vector3.new(math.cos(a) * r, t * height, math.sin(a) * r)
			end
			local function couleur(u: number): Color3
				return sombre:Lerp(V.Sombre, u)
			end
			local function alpha(u: number): number
				return interp({ { 0, 0.8 }, { 0.3, 0.35 }, { 1, 0.2 } }, u)
			end
			local function largeur(u: number): number
				return (V.IntLargeurHaut + (V.IntLargeurBas - V.IntLargeurHaut) * u) * st.scale
			end
			courbe(host, f, 1, V.IntTours * TAU, function(_k, u0, u1)
				return {
					Name = "Interieur",
					Color = couleurs(couleur, u0, u1),
					Transparency = transparences(alpha, u0, u1),
					Width0 = largeur(u0),
					Width1 = largeur(u1),
					Texture = SMOKE,
					TextureMode = Enum.TextureMode.Wrap,
					TextureLength = 10 * st.scale,
					TextureSpeed = 1.4 + st.spin,
					LightEmission = 0, -- mélange normal : assombrit réellement le centre
				}
			end)
		end
	end

	-- 3. Bord lumineux au sommet : 2 demi-cercles parfaitement ronds ; stades à couronne : plus large, étincelant
	if plan.bord > 0 then
		local r = radiusAt(1, st.scale) * 1.02
		local function f(u: number): Vector3
			local a = u * TAU
			return Vector3.new(math.cos(a) * r, height, math.sin(a) * r)
		end
		courbe(rotors[1].part, f, plan.bord, TAU, function(_k, _u0, _u1)
			return {
				Name = "Bord",
				Color = ColorSequence.new(sature(bord), sature(st.spark)),
				Transparency = NumberSequence.new(math.clamp((0.3 + voile) * V.Opacite, 0, 1)),
				Width0 = (if st.halo then V.CouronneLargeur else V.BordLargeur) * st.scale,
				Width1 = (if st.halo then V.CouronneLargeur else V.BordLargeur) * st.scale,
				Texture = if st.halo then SPARKLE else SMOKE,
				TextureMode = Enum.TextureMode.Wrap,
				TextureLength = if st.halo then 5 else 12,
				TextureSpeed = 1.5,
				LightEmission = V.EmissionBras,
			}
		end)
	end

	-- 4. Gorge : colonne centrale, lumineuse au bout de la queue, très sombre au cœur, effacée vers le haut
	local queueLocale = Layout.Local.QueueVortex - Vector3.new(0, BOTTOM_Y, Layout.Local.Vortex.Z)
	local haut = Vector3.new(0, height * 0.92, 0)
	if plan.gorge > 0 then
		local a0 = Instance.new("Attachment")
		a0.CFrame = repere(queueLocale, Vector3.yAxis)
		a0.Parent = fixe
		local a1 = Instance.new("Attachment")
		a1.CFrame = repere(haut, Vector3.yAxis)
		a1.Parent = fixe
		local total = (haut - queueLocale).Magnitude
		local fq = math.clamp(queueLocale.Magnitude / math.max(1, total), 0.05, 0.6) -- part « queue » de la colonne
		beam(a0, a1, fixe, {
			Name = "Gorge",
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, st.spark:Lerp(st.core, 0.4)),
				ColorSequenceKeypoint.new(fq, st.core:Lerp(sombre, 0.5)),
				ColorSequenceKeypoint.new(math.min(0.95, fq + 0.15), V.Sombre),
				ColorSequenceKeypoint.new(1, sombre),
			}),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.45),
				NumberSequenceKeypoint.new(fq, 0.3),
				NumberSequenceKeypoint.new(math.min(0.95, fq + 0.15), 0.08),
				NumberSequenceKeypoint.new(1, 0.88),
			}),
			Width0 = 1.4,
			Width1 = radiusAt(0.92, st.scale) * 0.75,
			Texture = SMOKE,
			TextureMode = Enum.TextureMode.Wrap,
			TextureLength = 14,
			TextureSpeed = -0.6, -- défilement vers le bas
			LightEmission = 0,
			CurveSize0 = 0,
			CurveSize1 = 0,
		})
	end

	-- 5. Filament lumineux de la queue : demi-tour d'hélice du bas du vortex jusqu'au bout de la queue
	if plan.queue > 0 then
		local depart = Vector3.new(0, height * 0.06, 0)
		local r0 = radiusAt(0, st.scale) * 0.9
		local function f(u: number): Vector3
			local a = u * math.pi
			local r = r0 + (0.5 - r0) * u
			return depart:Lerp(queueLocale, u) + Vector3.new(math.cos(a) * r, 0, math.sin(a) * r)
		end
		courbe(fixe, f, 1, math.pi, function(_k, _u0, _u1)
			return {
				Name = "Queue",
				Color = ColorSequence.new(st.core, st.spark),
				Transparency = NumberSequence.new(0.3, 0.5),
				Width0 = 2.2 * st.scale,
				Width1 = 0.8,
				Texture = SPARKLE,
				TextureMode = Enum.TextureMode.Wrap,
				TextureLength = 4,
				TextureSpeed = 2.5, -- de Attachment0 (vortex) vers Attachment1 (queue) : la magie descend
				LightEmission = 0.4,
			}
		end)
	end

	-- 6. Éclair (stades à éclairs) : UN Beam réutilisé, allumé brièvement entre deux points du tourbillon
	local eclair: Beam?, eclairA: Attachment?, eclairB: Attachment? = nil, nil, nil
	if plan.eclair > 0 then
		local a = Instance.new("Attachment")
		a.Parent = fixe
		local b = Instance.new("Attachment")
		b.Parent = fixe
		eclair = beam(a, b, fixe, {
			Name = "Eclair",
			Color = ColorSequence.new(st.spark, st.edge),
			Width0 = 0.5,
			Width1 = 0.25,
			Transparency = NumberSequence.new(0.1),
			LightEmission = 0.6,
			Segments = 5, -- légèrement anguleux : lecture « électrique »
			Enabled = false,
		})
		eclairA, eclairB = a, b
	end

	-- 7. Particules maîtrisées
	if plan.particules >= 1 then
		-- étincelles aspirées : émises par la paroi d'un cylindre solidaire d'une pièce TOURNANTE (LockedToPart),
		-- elles partent vers l'axe en tournant -> vraie spirale d'aspiration
		local r = radiusAt(0.85, st.scale) * 0.95
		local asp =
			anchorPart("VortexAspiration", dossier, center * CFrame.new(0, yAsp, 0), Vector3.new(2 * r, 6, 2 * r))
		table.insert(rotors, {
			part = asp,
			vitesse = V.RotorAspiration,
			angle = angleDe(3),
			decalage = CFrame.new(0, yAsp, 0),
		})
		local pe = Instance.new("ParticleEmitter")
		pe.Name = "Etincelles"
		pe.Texture = SPARKLE
		pe.Shape = Enum.ParticleEmitterShape.Cylinder
		pe.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface
		pe.ShapeInOut = Enum.ParticleEmitterShapeInOut.Inward
		pe.LockedToPart = true
		pe.Color = ColorSequence.new(st.spark, st.core)
		pe.LightEmission = 0.6
		pe.LightInfluence = 0
		pe.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.2),
			NumberSequenceKeypoint.new(0.3, 0.9 * st.scale),
			NumberSequenceKeypoint.new(1, 0),
		})
		pe.Transparency = NumberSequence.new(0.1, 1)
		pe.Lifetime = NumberRange.new(1.6, 2.4)
		pe.Speed = NumberRange.new(5, 9)
		pe.Acceleration = Vector3.new(0, -6, 0)
		pe.Drag = 0.5
		pe.Rate = math.min(V.EtincellesMax, st.sparkRate * V.EtincellesPart) * opt.particules
		pe.RotSpeed = NumberRange.new(-180, 180)
		pe.Parent = asp
		table.insert(emetteurs, pe)
	end
	if plan.particules >= 2 then
		-- brume douce : grandes particules très transparentes autour du haut du vortex
		local att = Instance.new("Attachment")
		att.Position = Vector3.new(0, height * 0.75, 0)
		att.Parent = fixe
		local pe = Instance.new("ParticleEmitter")
		pe.Name = "Brume"
		pe.Texture = SMOKE
		pe.Color = ColorSequence.new(st.edge, st.core)
		pe.LightEmission = 0.3
		pe.LightInfluence = 0
		pe.Size = NumberSequence.new(radiusAt(0.75, st.scale) * 1.8, radiusAt(1, st.scale) * 2.2)
		pe.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.4, 0.88),
			NumberSequenceKeypoint.new(1, 1),
		})
		pe.Lifetime = NumberRange.new(4, 5)
		pe.Speed = NumberRange.new(0.5, 1)
		pe.Rate = V.BrumeTaux * opt.particules
		pe.RotSpeed = NumberRange.new(-15, 15)
		pe.Parent = att
		table.insert(emetteurs, pe)
	end
	if plan.particules >= 3 then
		-- tourbillon à l'embouchure de la queue
		local att = Instance.new("Attachment")
		att.Position = queueLocale + Vector3.new(0, 2, 0)
		att.Parent = fixe
		local pe = Instance.new("ParticleEmitter")
		pe.Name = "Embouchure"
		pe.Texture = SMOKE
		pe.Shape = Enum.ParticleEmitterShape.Disc
		pe.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface
		pe.ShapeInOut = Enum.ParticleEmitterShapeInOut.InAndOut
		pe.Color = ColorSequence.new(st.core, st.spark)
		pe.LightEmission = 0.35
		pe.LightInfluence = 0
		pe.Size = NumberSequence.new(2, 0.5)
		pe.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.3, 0.65),
			NumberSequenceKeypoint.new(1, 1),
		})
		pe.Lifetime = NumberRange.new(1, 1.6)
		pe.Speed = NumberRange.new(1, 2)
		pe.Acceleration = Vector3.new(0, 3, 0)
		pe.Rate = V.EmbouchureTaux * opt.particules
		pe.RotSpeed = NumberRange.new(90, 160)
		pe.Parent = att
		table.insert(emetteurs, pe)
	end

	-- 8. Orbes en orbite (stades avancés) : petites, discrètes
	local orbiteurs: { BasePart } = {}
	if plan.orbiteurs then
		for k = 1, st.orbiters do
			local o = anchorPart("Orbiteur", dossier, center, Vector3.one * 1.1 * st.scale)
			o.Shape = Enum.PartType.Ball
			o.Material = Enum.Material.Glass
			o.Color = if st.rainbow then Color3.fromHSV(k / st.orbiters, 0.6, 1) else st.spark
			o.Transparency = 0.35
			o:SetAttribute("Phase", k / st.orbiters * TAU)
			table.insert(orbiteurs, o)
		end
	end

	-- 8b. V319 : orbes lumineuses dans l'entonnoir. Elles tournent dans le sens du tourbillon (les plus proches de l'axe
	-- plus vite), montent et descendent lentement ; leur traînée dessine des spirales magiques. Nombre, longueur des
	-- traînées et éclat augmentent à chaque Renaissance (VortexStages : orbes, trainee, eclat).
	local orbes: { Orbe } = {}
	if plan.orbiteurs then
		local n = if opt.niveau <= VortexLod.COMPLET then st.orbes else math.ceil(st.orbes / 2)
		-- Lot 25 : teintes du stade, moins pâles ; la nuit, les traînées claires s'additionnaient en un anneau blanc
		local teintes = { st.core:Lerp(st.spark, 0.35), st.core, st.edge }
		-- Lot 24 (F461) : aux stades clairs (Solaire, Glacier, Aurore, Tempête, Céleste), orbes et traînées brûlaient en blanc
		-- sur le ciel de jour : couleurs franches du stade, traînées moins lumineuses
		local clair = not st.rainbow and lum(st.core) > 0.7
		if clair then
			teintes = { sature(st.core:Lerp(st.spark, 0.3)), sature(st.core), sature(st.edge) }
		end
		for k = 1, n do
			local g = (k * 0.618034) % 1
			local taille = (V.OrbeTaille + 0.45 * ((k * 0.29) % 1)) * st.scale
			local o = anchorPart("OrbeVortex", dossier, center, Vector3.one * taille)
			o.Shape = Enum.PartType.Ball
			o.Material = Enum.Material.Neon
			o.Transparency = 0
			-- lot 25 : stade Cosmique, 28 traînées pastel l'une sur l'autre donnaient un entonnoir blanc : arc-en-ciel franc
			local c = if st.rainbow then Color3.fromHSV(g, 0.9, 1) else teintes[(k % #teintes) + 1]
			o.Color = Neon.pour(c)
			local a0 = Instance.new("Attachment")
			a0.Position = Vector3.new(0, taille * 0.4 * V.TraineeLargeur, 0)
			a0.Parent = o
			local a1 = Instance.new("Attachment")
			a1.Position = Vector3.new(0, -taille * 0.4 * V.TraineeLargeur, 0)
			a1.Parent = o
			local tr = Instance.new("Trail")
			tr.Attachment0 = a0
			tr.Attachment1 = a1
			tr.Lifetime = st.trainee
			tr.MinLength = 0.05
			tr.FaceCamera = true
			tr.LightEmission = math.min(1, 0.3 * st.eclat) * (if clair or st.rainbow then 0.4 else 0.6)
			tr.LightInfluence = 0
			tr.Color = ColorSequence.new(
				c,
				if clair then sature(st.core) elseif st.rainbow then Color3.fromHSV((g + 0.12) % 1, 0.9, 1) else st.core
			)
			tr.Enabled = false -- rallumée par animer, une fois l'orbe à sa place
			tr.Transparency = NumberSequence.new(0, 1)
			tr.WidthScale = NumberSequence.new(1, 0.2)
			tr.Parent = o
			table.insert(orbes, {
				part = o,
				trainee = tr,
				f = 0.3 + 0.62 * g,
				ph = k / n * TAU,
				w = 0.18 + 0.16 * ((k * 0.37) % 1),
				ph2 = (k * 2.39) % TAU,
				vit = 1.9 - 0.9 * g,
			})
		end
	end

	-- 9. Lumière douce (une seule par vortex, de près, si le profil graphique l'autorise)
	if plan.lumiere > 0 and opt.lumiere then
		local att = Instance.new("Attachment")
		att.Position = Vector3.new(0, height * 0.4, 0)
		att.Parent = fixe
		local light = Instance.new("PointLight")
		light.Color = st.core
		light.Range = V.PorteeLumiere * math.min(1.5, st.eclat)
		light.Brightness = V.Lumiere * st.eclat -- V319 : plus lumineux à chaque Renaissance
		light.Parent = att
	end

	-- comptage lisible en jeu (Propriétés du dossier) : vérification du budget
	dossier:SetAttribute("Stade", st.index)
	dossier:SetAttribute("NomStade", st.name)
	dossier:SetAttribute("Niveau", opt.niveau)
	dossier:SetAttribute("Beams", VortexLod.beams(plan))
	dossier:SetAttribute("Emetteurs", #emetteurs)
	dossier.Parent = parent

	return {
		stage = rebirths,
		spin = st.spin,
		signature = "",
		niveau = opt.niveau,
		dossier = dossier,
		fixe = fixe,
		rotors = rotors,
		emetteurs = emetteurs,
		orbiteurs = orbiteurs,
		orbes = orbes,
		eclair = eclair,
		eclairA = eclairA,
		eclairB = eclairB,
		finEclair = 0,
		nextBolt = 0,
		visible = true,
		reprise = 2,
		height = height,
	}
end

-- Animation à chaque image, seulement pour les vortex visibles (rotation fluide des couches, orbes, fin d'éclair)
local function animer(dt: number)
	local horloge = os.clock()
	for _, e in etats do
		if e.dossier.Parent == nil then
			continue -- masqué (outil de mesure) ou détruit
		end
		local ec = e.eclair
		if ec and ec.Enabled and horloge >= e.finEclair then
			ec.Enabled = false
		end
		if not e.visible or e.niveau >= VortexLod.MINIMAL then
			continue
		end
		local c = e.fixe.CFrame
		for _, r in e.rotors do
			r.angle = (r.angle + dt * e.spin * r.vitesse * TAU) % TAU
			r.part.CFrame = c * r.decalage * CFrame.Angles(0, r.angle, 0)
		end
		if #e.orbes > 0 then
			-- V319 : orbes internes (déplacement groupé, une seule écriture par image)
			local st = VortexStages.forRebirths(e.stage)
			local parts: { BasePart } = table.create(#e.orbes) :: any
			local cfs: { CFrame } = table.create(#e.orbes)
			for k, o in e.orbes do
				local t = 0.12 + 0.72 * (0.5 + 0.5 * math.sin(horloge * o.w + o.ph2))
				local a = o.ph + horloge * e.spin * TAU * o.vit
				local r = radiusAt(t, st.scale) * o.f
				parts[k] = o.part
				cfs[k] = c * CFrame.new(math.cos(a) * r, t * e.height, math.sin(a) * r)
			end
			Workspace:BulkMoveTo(parts, cfs, Enum.BulkMoveMode.FireCFrameChanged)
			-- lot 25 : vortex reconstruit ou revenu dans le champ, l'orbe saute d'un coup à sa place ; traînée allumée, un long
			-- ruban droit barrait la tornade pendant une seconde
			if e.reprise > 0 then
				e.reprise -= 1
				if e.reprise == 0 then
					for _, o in e.orbes do
						o.trainee.Enabled = true
					end
				end
			end
		end
		if #e.orbiteurs > 0 then
			local st = VortexStages.forRebirths(e.stage)
			for _, o in e.orbiteurs do
				local ph = (o:GetAttribute("Phase") :: number) + horloge * 0.9
				local h = (0.35 + 0.25 * math.sin(horloge * 0.7 + ph)) * e.height
				local r = radiusAt(h / e.height, st.scale) + 3
				o.CFrame = c * CFrame.new(math.cos(ph) * r, h, math.sin(ph) * r)
			end
		end
	end
end

-- Éclair : deux points au hasard sur la paroi du tourbillon, courbure aléatoire, allumé V.EclairDuree secondes
local function eclairer(e: Etat, st: VortexStages.Stage, horloge: number)
	local ec, a, b = e.eclair, e.eclairA, e.eclairB
	if not ec or not a or not b or horloge < e.nextBolt then
		return
	end
	e.nextBolt = horloge + (if st.index >= 8 then 0.6 else 1.3) + math.random() * 1.2
	local function point(): Vector3
		local t = 0.3 + math.random() * 0.65
		local ang = math.random() * TAU
		local r = radiusAt(t, st.scale) * (0.6 + 0.4 * math.random())
		return Vector3.new(math.cos(ang) * r, t * e.height, math.sin(ang) * r)
	end
	local p0, p1 = point(), point()
	local function axe(): CFrame
		return CFrame.Angles(math.random() * TAU, math.random() * TAU, math.random() * TAU)
	end
	a.CFrame = CFrame.new(p0) * axe()
	b.CFrame = CFrame.new(p1) * axe()
	local d = (p1 - p0).Magnitude
	ec.CurveSize0 = (math.random() - 0.5) * d * 0.8
	ec.CurveSize1 = (math.random() - 0.5) * d * 0.8
	ec.Enabled = true
	e.finEclair = horloge + V.EclairDuree
end

-- Demi-angle (radians) de la diagonale du champ de la caméra
local function demiChamp(cam: Camera): number
	local vp = cam.ViewportSize
	local aspect = vp.X / math.max(1, vp.Y)
	return math.atan(math.tan(math.rad(cam.FieldOfView) / 2) * math.sqrt(1 + aspect * aspect))
end

-- Appelé ~20 fois par seconde par Visuals (attribut Rebirths de chaque base, effets réduits). API inchangée.
function VortexFx.update(_dt: number, _now: number, camPos: Vector3, reduced: boolean)
	local monde = Workspace:FindFirstChild("Monde")
	if not monde then
		return
	end
	if not connexion then
		connexion = RunService.Heartbeat:Connect(animer)
	end
	local parent = Workspace:FindFirstChild("VisuelsLocaux") or Workspace
	local horloge = os.clock()
	local choix = horloge >= prochainChoix -- niveaux et champ : V.Frequence fois par seconde seulement
	if choix then
		prochainChoix = horloge + 1 / V.Frequence
	end
	local prof = GraphicsProfile.get()
	local cam = Workspace.CurrentCamera
	local seuils = VortexLod.seuils(prof.vortexNear, V.Leger, V.Minimal)
	local plancher = if prof.vortexNear <= 0
		then VortexLod.LEGER
		elseif reduced then VortexLod.ALLEGE
		else VortexLod.COMPLET
	local particules = if reduced or GraphicsProfile.sansEffets then 0 else prof.particles
	for i = 1, #Layout.Bases do
		local base = monde:FindFirstChild("Base" .. i)
		if not base then
			continue
		end
		local reb = (base:GetAttribute("Rebirths") :: number?) or 0
		local e: Etat? = etats[i]
		if e and e.dossier.Parent == nil then
			continue -- masqué par l'outil de mesure : ne pas le reconstruire
		end
		local st = VortexStages.forRebirths(reb)
		local height = (Layout.Local.Vortex.Y + 8 - BOTTOM_Y) * st.scale
		local centre = Layout.Bases[i]:PointToWorldSpace(Vector3.new(0, BOTTOM_Y + height * 0.4, Layout.Local.Vortex.Z))
		local dist = (centre - camPos).Magnitude
		local niveau = if e then e.niveau else nil
		if choix or not e or e.stage ~= reb then
			niveau = VortexLod.choisir(niveau, dist, seuils, V.Marge, plancher)
		end
		local n: number = niveau or VortexLod.COMPLET
		local lumiere = prof.lights
		local signature = `{reb}|{n}|{particules}|{lumiere}`
		if not e or e.signature ~= signature then
			local ancien = e
			local nouveau =
				construire(i, reb, { niveau = n, particules = particules, lumiere = lumiere }, parent, ancien)
			nouveau.signature = signature
			if ancien then
				nouveau.nextBolt = ancien.nextBolt
				ancien.dossier:Destroy()
			end
			etats[i] = nouveau
			e = nouveau
		end
		local f = e :: Etat
		-- hors du champ : pause de l'animation et des particules (les Beam hors champ ne sont pas dessinés)
		if choix and cam then
			local rayon = math.max(height * 0.6, radiusAt(1, st.scale)) + 10
			local vers = centre - camPos
			local cosA = if dist > 1e-3 then cam.CFrame.LookVector:Dot(vers / dist) else 1
			local visible = VortexLod.dansChamp(cosA, dist, rayon, demiChamp(cam))
			if visible ~= f.visible then
				f.visible = visible
				for _, pe in f.emetteurs do
					pe.Enabled = visible
				end
				f.reprise = 2
				for _, o in f.orbes do
					o.trainee.Enabled = false
				end
			end
		end
		if f.visible and dist < V.EclairDistance then
			eclairer(f, st, horloge)
		end
	end
end

-- Comptage des instances des vortex (vérification du budget en jeu ; aussi visible en attributs des dossiers
-- VisuelsLocaux/VortexBaseN : Niveau, Beams, Emetteurs)
export type Comptage = {
	beams: number,
	emetteurs: number,
	interfaces: number,
	lumieres: number,
	vortex: { [number]: { niveau: number, beams: number, emetteurs: number, visible: boolean } },
}

function VortexFx.compter(): Comptage
	local res: Comptage = { beams = 0, emetteurs = 0, interfaces = 0, lumieres = 0, vortex = {} }
	for i, e in etats do
		local b, pe = 0, 0
		for _, d in e.dossier:GetDescendants() do
			if d:IsA("Beam") then
				b += 1
			elseif d:IsA("ParticleEmitter") then
				pe += 1
			elseif d:IsA("BillboardGui") or d:IsA("SurfaceGui") then
				res.interfaces += 1
			elseif d:IsA("PointLight") then
				res.lumieres += 1
			end
		end
		res.beams += b
		res.emetteurs += pe
		res.vortex[i] = { niveau = e.niveau, beams = b, emetteurs = pe, visible = e.visible }
	end
	return res
end

return VortexFx
