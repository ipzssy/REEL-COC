--!strict
-- CQ V5 (point 7) : finition des biomes 1 à 3 (Prairie enchantée, Forêt ancestrale, Désert oublié).
-- Ajoute, HORS du chemin (large, jamais encombré) et hors des clairières des nids :
--   reliefs (terrain), végétation dense (modèles Blender du kit : ArbreVert, Cerisier, Buisson, Rocher, Cristaux,
--   Lanterne), plantes et fleurs, rochers, cristaux, ruines, habillage des nids, bordures du chemin,
--   transition douce vers le biome suivant et petits effets d'ambiance (lucioles, pétales, sable).
-- Tout est décoratif : ancré, sans collision ni requête (aucun impact sur les poursuites ni les gardiens).
-- Les biomes 4 à 12 gardent leur habillage actuel (traités après validation, cf. demande CQ V5).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Build = require(Shared.Util.Build)
local Layout = require(Shared.Config.Layout)

local BiomeDressing = {}

local C = Color3.fromRGB
local DECO = { CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false }
local SOLID = { CanCollide = false, CanQuery = false, CanTouch = false }

local rng = Random.new(51205)

-- Position autorisée pour le décor (repère local du biome) : hors chemin, hors clairière des nids, hors crêtes
local function free(x: number, z: number, margin: number?): boolean
	local m = margin or 0
	if math.abs(x) < Layout.PathWidth / 2 + 5 + m then
		return false
	end
	if math.abs(x) > Layout.BiomeWidth / 2 - 10 then
		return false
	end
	if math.abs(z) > Layout.BiomeLength / 2 - 4 then
		return false
	end
	for n = 1, 3 do
		local nl = Layout.nestLocal(n)
		if (Vector3.new(x, 0, z) - Vector3.new(nl.X, 0, nl.Z - 10)).Magnitude < 30 + m then
			return false
		end
	end
	return true
end

local function spot(margin: number?): (number?, number?)
	for _ = 1, 30 do
		local side = if rng:NextNumber() < 0.5 then -1 else 1
		local x = side * rng:NextNumber(Layout.PathWidth / 2 + 6, Layout.BiomeWidth / 2 - 10)
		local z = rng:NextNumber(-Layout.BiomeLength / 2 + 6, Layout.BiomeLength / 2 - 6)
		if free(x, z, margin) then
			return x, z
		end
	end
	return nil, nil
end

-- Modèle du kit Blender (origine au sol), mis à l'échelle à la hauteur voulue et teinté
local function kit(parent: Instance, name: string, at: Vector3, height: number, tint: Color3?): Model?
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local folder = assets and assets:FindFirstChild("Decor")
	local src = folder and folder:FindFirstChild(name)
	if not src or not src:IsA("Model") then
		return nil
	end
	local m = src:Clone()
	local size = m:GetExtentsSize()
	if size.Y > 0 then
		m:ScaleTo(m:GetScale() * height / size.Y)
	end
	m:PivotTo(CFrame.new(at) * CFrame.Angles(0, rng:NextNumber(0, math.pi * 2), 0))
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = false
			d.CanQuery = false
			d.CanTouch = false
		elseif d:IsA("SurfaceAppearance") and tint then
			d.Color = tint
		end
	end
	m.Parent = parent
	return m
end

-- ===== Éléments communs =====

local function rock(parent: Instance, at: Vector3, s: number, color: Color3, mat: Enum.Material)
	if kit(parent, "Rocher", at, 3 * s, color) then
		return
	end
	Build.shape(parent, "Rocher", Enum.PartType.Ball, Vector3.new(5, 3.4, 4.4) * s, CFrame.new(at), color, mat, SOLID)
end

local function flowerPatch(parent: Instance, at: Vector3, colors: { Color3 }, count: number)
	for _ = 1, count do
		local o = Vector3.new(rng:NextNumber(-4, 4), 0, rng:NextNumber(-4, 4))
		local h = rng:NextNumber(0.8, 1.6)
		Build.part(
			parent,
			"Tige",
			Vector3.new(0.15, h, 0.15),
			CFrame.new(at + o + Vector3.new(0, h / 2, 0)),
			C(70, 150, 60),
			Enum.Material.Grass,
			DECO
		)
		Build.shape(
			parent,
			"Fleur",
			Enum.PartType.Ball,
			Vector3.one * rng:NextNumber(0.6, 1),
			CFrame.new(at + o + Vector3.new(0, h, 0)),
			colors[rng:NextInteger(1, #colors)],
			Enum.Material.SmoothPlastic,
			DECO
		)
	end
end

local function grassTuft(parent: Instance, at: Vector3, color: Color3, h: number)
	for k = 1, 3 do
		local a = k * 2.1 + rng:NextNumber(-0.3, 0.3)
		Build.wedge(
			parent,
			"Herbe",
			Vector3.new(0.2, h * rng:NextNumber(0.7, 1.1), 1.1),
			CFrame.new(at + Vector3.new(0, h / 2, 0)) * CFrame.Angles(0, a, rng:NextNumber(-0.2, 0.2)),
			color:Lerp(C(255, 255, 200), rng:NextNumber(0, 0.15)),
			Enum.Material.Grass
		).CanCollide =
			false
	end
end

-- Bordure du chemin : pierres plates irrégulières le long des deux bords
local function pathBorder(parent: Instance, center: Vector3, color: Color3, mat: Enum.Material)
	for _, side in { -1, 1 } do
		local z = -Layout.BiomeLength / 2 + 3
		while z < Layout.BiomeLength / 2 - 3 do
			local w = rng:NextNumber(2.4, 4)
			Build.part(
				parent,
				"Bordure",
				Vector3.new(rng:NextNumber(1.6, 2.4), rng:NextNumber(0.5, 0.9), w),
				CFrame.new(center + Vector3.new(side * (Layout.PathWidth / 2 + 1), 0.25, z))
					* CFrame.Angles(0, rng:NextNumber(-0.15, 0.15), 0),
				color:Lerp(C(0, 0, 0), rng:NextNumber(0, 0.15)),
				mat,
				DECO
			)
			z += w + rng:NextNumber(0.6, 2.4)
		end
	end
end

-- Habillage du nid : couronne de brindilles, pierres et petite lueur de la couleur du biome
local function nestDressing(parent: Instance, nest: BasePart, accent: Color3, stone: Color3)
	local top = nest.Position + Vector3.new(0, nest.Size.X / 2, 0)
	local r = nest.Size.Z / 2
	for k = 0, 13 do
		local a = k / 14 * math.pi * 2
		Build.part(
			parent,
			"Brindille",
			Vector3.new(0.5, 0.5, rng:NextNumber(3.5, 5)),
			CFrame.new(top + Vector3.new(math.cos(a) * (r - 0.6), 0.2, math.sin(a) * (r - 0.6)))
				* CFrame.Angles(rng:NextNumber(-0.25, 0.25), -a, 0),
			C(120, 85, 50):Lerp(C(80, 55, 35), rng:NextNumber()),
			Enum.Material.Wood,
			DECO
		)
	end
	for k = 0, 5 do
		local a = k / 6 * math.pi * 2 + 0.3
		rock(
			parent,
			nest.Position + Vector3.new(math.cos(a) * (r + 2.5), 0.4, math.sin(a) * (r + 2.5)),
			rng:NextNumber(0.5, 0.8),
			stone,
			Enum.Material.Slate
		)
	end
	local glow = Build.part(
		parent,
		"LueurNid",
		Vector3.new(0.2, 0.2, 0.2),
		CFrame.new(top + Vector3.new(0, 2, 0)),
		accent,
		Enum.Material.Neon,
		DECO
	)
	glow.Transparency = 1
	Build.light(glow, accent, 16, 0.8)
end

-- Ruine : colonnes brisées, linteau tombé, dalles
local function ruin(parent: Instance, at: Vector3, stone: Color3, mat: Enum.Material, moss: Color3?)
	local yaw = rng:NextNumber(0, math.pi * 2)
	local base = CFrame.new(at) * CFrame.Angles(0, yaw, 0)
	Build.part(
		parent,
		"Dalle",
		Vector3.new(16, 0.8, 10),
		base * CFrame.new(0, 0.4, 0),
		stone:Lerp(C(0, 0, 0), 0.1),
		mat,
		SOLID
	)
	for k, x in { -6, -2, 2, 6 } do
		local h = if k == 2 or k == 4 then rng:NextNumber(3, 6) else rng:NextNumber(8, 12)
		Build.shape(
			parent,
			"Colonne",
			Enum.PartType.Cylinder,
			Vector3.new(h, 2.2, 2.2),
			base * CFrame.new(x, 0.8 + h / 2, -3) * CFrame.Angles(0, 0, math.pi / 2),
			stone,
			mat,
			SOLID
		)
		Build.part(
			parent,
			"Chapiteau",
			Vector3.new(3, 0.8, 3),
			base * CFrame.new(x, 0.8 + h + 0.4, -3),
			stone:Lerp(C(255, 255, 255), 0.1),
			mat,
			DECO
		)
		if moss and k % 2 == 1 then
			Build.part(
				parent,
				"Mousse",
				Vector3.new(3.2, 0.5, 3.2),
				base * CFrame.new(x, 0.8 + h + 0.95, -3),
				moss,
				Enum.Material.Grass,
				DECO
			)
		end
	end
	Build.part(
		parent,
		"Linteau",
		Vector3.new(10, 1.6, 2.4),
		base * CFrame.new(1, 1.6, 2) * CFrame.Angles(0, 0.4, 0.25),
		stone,
		mat,
		SOLID
	)
	for _ = 1, 4 do
		rock(
			parent,
			(base * CFrame.new(rng:NextNumber(-8, 8), 0.3, rng:NextNumber(-5, 5))).Position,
			rng:NextNumber(0.4, 0.7),
			stone,
			mat
		)
	end
end

-- Relief : buttes de terrain douces, hors chemin et nids
local function mounds(center: Vector3, count: number, mat: Enum.Material, height: number)
	local t = Workspace.Terrain
	for _ = 1, count do
		local x, z = spot(10)
		if x and z then
			local r = rng:NextNumber(9, 16)
			t:FillBall(center + Vector3.new(x, -r + rng:NextNumber(1.5, height), z), r, mat)
		end
	end
end

local function ambientParticles(parent: Instance, center: Vector3, color: ColorSequence, opts: { [string]: any })
	for _, side in { -1, 1 } do
		local a = Build.part(
			parent,
			"Ambiance",
			Vector3.new(Layout.BiomeWidth / 2 - Layout.PathWidth / 2, 1, Layout.BiomeLength),
			CFrame.new(
				center
					+ Vector3.new(
						side * (Layout.PathWidth / 2 + (Layout.BiomeWidth / 2 - Layout.PathWidth / 2) / 2),
						opts.y or 4,
						0
					)
			),
			C(255, 255, 255),
			Enum.Material.SmoothPlastic,
			DECO
		)
		a.Transparency = 1
		local e = Instance.new("ParticleEmitter")
		e.Color = color
		e.Texture = opts.texture or "rbxasset://textures/particles/sparkles_main.dds"
		e.LightEmission = opts.light or 0.4
		e.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.2, opts.size or 0.4),
			NumberSequenceKeypoint.new(1, 0),
		})
		e.Transparency = NumberSequence.new(0.2, 1)
		e.Lifetime = NumberRange.new(3, 6)
		e.Speed = NumberRange.new(0.5, 1.5)
		e.SpreadAngle = Vector2.new(180, 180)
		e.Acceleration = opts.accel or Vector3.zero
		e.RotSpeed = NumberRange.new(-60, 60)
		e.Rate = opts.rate or 6
		e.Parent = a
	end
end

-- Transition vers le biome suivant : bande mêlant les deux sols au niveau de la porte
local function transition(parent: Instance, center: Vector3, from: Color3, to: Color3, mat: Enum.Material)
	local z = center.Z - Layout.BiomeLength / 2
	for k = 0, 11 do
		local x = -Layout.BiomeWidth / 2 + (k + 0.5) * Layout.BiomeWidth / 12
		if math.abs(x) > Layout.PathWidth / 2 then
			Build.part(
				parent,
				"Transition",
				Vector3.new(Layout.BiomeWidth / 12 + 2, 0.2, rng:NextNumber(10, 22)),
				CFrame.new(x, 0.05, z + rng:NextNumber(2, 8)),
				from:Lerp(to, 0.5),
				mat,
				DECO
			)
		end
	end
end

-- ===== Biomes =====

local function prairie(parent: Instance, center: Vector3)
	mounds(center, 10, Enum.Material.Grass, 3.5)
	for _ = 1, 9 do
		local x, z = spot(4)
		if x and z then
			kit(parent, "Cerisier", center + Vector3.new(x, 0, z), rng:NextNumber(14, 20))
		end
	end
	for _ = 1, 14 do
		local x, z = spot()
		if x and z then
			kit(parent, "Buisson", center + Vector3.new(x, 0, z), rng:NextNumber(3, 5), C(170, 220, 150))
		end
	end
	for _ = 1, 22 do
		local x, z = spot()
		if x and z then
			flowerPatch(
				parent,
				center + Vector3.new(x, 0, z),
				{ C(255, 150, 210), C(255, 235, 120), C(200, 160, 255), C(255, 255, 255) },
				9
			)
		end
	end
	for _ = 1, 40 do
		local x, z = spot()
		if x and z then
			grassTuft(parent, center + Vector3.new(x, 0, z), C(120, 210, 90), rng:NextNumber(1.2, 2.2))
		end
	end
	for _ = 1, 10 do
		local x, z = spot()
		if x and z then
			rock(
				parent,
				center + Vector3.new(x, 0.5, z),
				rng:NextNumber(0.8, 1.6),
				C(190, 185, 200),
				Enum.Material.Slate
			)
		end
	end
	-- cristaux roses (accent du biome) et vieux sanctuaire
	for _ = 1, 4 do
		local x, z = spot(4)
		if x and z then
			kit(parent, "Cristaux", center + Vector3.new(x, 0, z), rng:NextNumber(4, 6), C(255, 170, 220))
		end
	end
	local x, z = spot(10)
	if x and z then
		ruin(parent, center + Vector3.new(x, 0, z), C(225, 220, 210), Enum.Material.Limestone, C(120, 200, 100))
	end
	for _, zz in { -90, -30, 30, 90 } do
		for _, side in { -1, 1 } do
			kit(parent, "Lanterne", center + Vector3.new(side * (Layout.PathWidth / 2 + 3), 0, zz), 7)
		end
	end
	pathBorder(parent, center, C(205, 195, 175), Enum.Material.Cobblestone)
	ambientParticles(parent, center, ColorSequence.new(C(255, 180, 220), C(255, 240, 250)), {
		accel = Vector3.new(0.6, -0.4, 0),
		size = 0.35,
		light = 0.1,
		rate = 5,
	})
end

local function foret(parent: Instance, center: Vector3)
	mounds(center, 12, Enum.Material.LeafyGrass, 4.5)
	for _ = 1, 22 do
		local x, z = spot(4)
		if x and z then
			kit(parent, "ArbreVert", center + Vector3.new(x, 0, z), rng:NextNumber(22, 34), C(150, 200, 140))
		end
	end
	for _ = 1, 18 do
		local x, z = spot()
		if x and z then
			kit(parent, "Buisson", center + Vector3.new(x, 0, z), rng:NextNumber(3.5, 6), C(110, 170, 100))
		end
	end
	-- troncs couchés et souches moussues
	for _ = 1, 6 do
		local x, z = spot(6)
		if x and z then
			local at = center + Vector3.new(x, 0, z)
			local yaw = rng:NextNumber(0, math.pi)
			local len = rng:NextNumber(12, 18)
			Build.shape(
				parent,
				"TroncCouche",
				Enum.PartType.Cylinder,
				Vector3.new(len, 2.6, 2.6),
				CFrame.new(at + Vector3.new(0, 1.2, 0)) * CFrame.Angles(0, yaw, 0),
				C(105, 75, 50),
				Enum.Material.Wood,
				SOLID
			)
			Build.part(
				parent,
				"Mousse",
				Vector3.new(len * 0.7, 0.6, 2.2),
				CFrame.new(at + Vector3.new(0, 2.5, 0)) * CFrame.Angles(0, yaw, 0),
				C(90, 150, 70),
				Enum.Material.Grass,
				DECO
			)
		end
	end
	-- champignons lumineux en grappes, fougères
	for _ = 1, 14 do
		local x, z = spot()
		if x and z then
			local at = center + Vector3.new(x, 0, z)
			for k = 1, rng:NextInteger(2, 4) do
				local o = Vector3.new(rng:NextNumber(-2, 2), 0, rng:NextNumber(-2, 2))
				local h = rng:NextNumber(0.8, 1.8)
				Build.shape(
					parent,
					"Pied",
					Enum.PartType.Cylinder,
					Vector3.new(h, 0.4, 0.4),
					CFrame.new(at + o + Vector3.new(0, h / 2, 0)) * CFrame.Angles(0, 0, math.pi / 2),
					C(235, 225, 205),
					Enum.Material.SmoothPlastic,
					DECO
				)
				local cap = Build.shape(
					parent,
					"Chapeau",
					Enum.PartType.Ball,
					Vector3.new(1.6, 0.7, 1.6) * (0.7 + k * 0.15),
					CFrame.new(at + o + Vector3.new(0, h, 0)),
					C(120, 255, 170),
					Enum.Material.Neon,
					DECO
				)
				if k == 1 then
					Build.light(cap, C(120, 255, 170), 10, 0.6)
				end
			end
		end
	end
	for _ = 1, 36 do
		local x, z = spot()
		if x and z then
			grassTuft(parent, center + Vector3.new(x, 0, z), C(60, 140, 70), rng:NextNumber(1.8, 3))
		end
	end
	for _ = 1, 12 do
		local x, z = spot()
		if x and z then
			rock(parent, center + Vector3.new(x, 0.5, z), rng:NextNumber(1, 2.2), C(120, 140, 110), Enum.Material.Slate)
		end
	end
	for _ = 1, 2 do
		local x, z = spot(10)
		if x and z then
			ruin(parent, center + Vector3.new(x, 0, z), C(150, 160, 140), Enum.Material.Cobblestone, C(80, 150, 70))
		end
	end
	for _ = 1, 3 do
		local x, z = spot(4)
		if x and z then
			kit(parent, "Cristaux", center + Vector3.new(x, 0, z), rng:NextNumber(3.5, 5), C(150, 255, 190))
		end
	end
	pathBorder(parent, center, C(130, 120, 100), Enum.Material.Slate)
	-- lucioles
	ambientParticles(parent, center, ColorSequence.new(C(200, 255, 150), C(255, 255, 180)), {
		accel = Vector3.new(0, 0.2, 0),
		size = 0.3,
		light = 1,
		rate = 8,
		y = 3,
	})
end

local function desert(parent: Instance, center: Vector3)
	mounds(center, 14, Enum.Material.Sand, 5.5) -- dunes
	-- mesas / arches de grès
	for _ = 1, 4 do
		local x, z = spot(12)
		if x and z then
			local at = center + Vector3.new(x, 0, z)
			local h = rng:NextNumber(10, 18)
			local w = rng:NextNumber(8, 14)
			for k = 0, 2 do
				Build.part(
					parent,
					"Mesa",
					Vector3.new(w - k * 1.6, h / 3, w * 0.8 - k * 1.2),
					CFrame.new(at + Vector3.new(0, h / 6 + k * h / 3, 0))
						* CFrame.Angles(0, rng:NextNumber(-0.2, 0.2), 0),
					C(215, 150, 95):Lerp(C(240, 190, 130), k / 3),
					Enum.Material.Sandstone,
					SOLID
				)
			end
		end
	end
	local x, z = spot(12)
	if x and z then
		local at = center + Vector3.new(x, 0, z)
		for _, sx in { -5, 5 } do
			Build.part(
				parent,
				"PilierArche",
				Vector3.new(3.5, 12, 4),
				CFrame.new(at + Vector3.new(sx, 6, 0)),
				C(220, 160, 105),
				Enum.Material.Sandstone,
				SOLID
			)
		end
		Build.part(
			parent,
			"Arche",
			Vector3.new(14, 3, 4.4),
			CFrame.new(at + Vector3.new(0, 13, 0)),
			C(230, 175, 120),
			Enum.Material.Sandstone,
			SOLID
		)
	end
	-- cactus à bras
	for _ = 1, 16 do
		local cx, cz = spot(2)
		if cx and cz then
			local at = center + Vector3.new(cx, 0, cz)
			local h = rng:NextNumber(6, 11)
			local green = C(80, 150, 80):Lerp(C(110, 170, 90), rng:NextNumber())
			Build.shape(
				parent,
				"Cactus",
				Enum.PartType.Cylinder,
				Vector3.new(h, 2, 2),
				CFrame.new(at + Vector3.new(0, h / 2, 0)) * CFrame.Angles(0, 0, math.pi / 2),
				green,
				Enum.Material.Grass,
				SOLID
			)
			Build.shape(
				parent,
				"CactusTete",
				Enum.PartType.Ball,
				Vector3.one * 2,
				CFrame.new(at + Vector3.new(0, h, 0)),
				green,
				Enum.Material.Grass,
				DECO
			)
			for _, side in { -1, 1 } do
				if rng:NextNumber() < 0.7 then
					local ay = h * rng:NextNumber(0.4, 0.65)
					local al = rng:NextNumber(2.5, 4)
					Build.shape(
						parent,
						"Bras",
						Enum.PartType.Cylinder,
						Vector3.new(2, 1.3, 1.3),
						CFrame.new(at + Vector3.new(side * 1.4, ay, 0)),
						green,
						Enum.Material.Grass,
						DECO
					)
					Build.shape(
						parent,
						"Bras",
						Enum.PartType.Cylinder,
						Vector3.new(al, 1.3, 1.3),
						CFrame.new(at + Vector3.new(side * 2.3, ay + al / 2, 0)) * CFrame.Angles(0, 0, math.pi / 2),
						green,
						Enum.Material.Grass,
						DECO
					)
				end
			end
			if rng:NextNumber() < 0.4 then
				Build.shape(
					parent,
					"FleurCactus",
					Enum.PartType.Ball,
					Vector3.one * 0.9,
					CFrame.new(at + Vector3.new(0, h + 1, 0)),
					C(255, 120, 160),
					Enum.Material.SmoothPlastic,
					DECO
				)
			end
		end
	end
	-- ossements de grande créature (côtes)
	for _ = 1, 2 do
		local bx, bz = spot(8)
		if bx and bz then
			local at = center + Vector3.new(bx, 0, bz)
			local yaw = rng:NextNumber(0, math.pi)
			for k = -3, 3 do
				Build.part(
					parent,
					"Cote",
					Vector3.new(0.9, 8 - math.abs(k), 0.9),
					CFrame.new(at)
						* CFrame.Angles(0, yaw, 0)
						* CFrame.new(0, 0, k * 2.2)
						* CFrame.new(0, 3, 0)
						* CFrame.Angles(0, 0, 0.5),
					C(240, 230, 205),
					Enum.Material.SmoothPlastic,
					DECO
				)
				Build.part(
					parent,
					"Cote",
					Vector3.new(0.9, 8 - math.abs(k), 0.9),
					CFrame.new(at)
						* CFrame.Angles(0, yaw, 0)
						* CFrame.new(0, 0, k * 2.2)
						* CFrame.new(0, 3, 0)
						* CFrame.Angles(0, 0, -0.5),
					C(240, 230, 205),
					Enum.Material.SmoothPlastic,
					DECO
				)
			end
			Build.shape(
				parent,
				"Colonne",
				Enum.PartType.Cylinder,
				Vector3.new(16, 1.2, 1.2),
				CFrame.new(at + Vector3.new(0, 0.6, 0)) * CFrame.Angles(0, yaw + math.pi / 2, 0),
				C(230, 220, 195),
				Enum.Material.SmoothPlastic,
				DECO
			)
		end
	end
	for _ = 1, 14 do
		local rx, rz = spot()
		if rx and rz then
			rock(
				parent,
				center + Vector3.new(rx, 0.5, rz),
				rng:NextNumber(1, 2.4),
				C(215, 165, 110),
				Enum.Material.Sandstone
			)
		end
	end
	for _ = 1, 24 do
		local gx, gz = spot()
		if gx and gz then
			grassTuft(parent, center + Vector3.new(gx, 0, gz), C(190, 170, 90), rng:NextNumber(1, 1.8)) -- herbes sèches
		end
	end
	for _ = 1, 2 do
		local rx, rz = spot(10)
		if rx and rz then
			ruin(parent, center + Vector3.new(rx, 0, rz), C(230, 190, 140), Enum.Material.Sandstone, nil)
		end
	end
	for _ = 1, 3 do
		local kx, kz = spot(4)
		if kx and kz then
			kit(parent, "Cristaux", center + Vector3.new(kx, 0, kz), rng:NextNumber(3.5, 5), C(255, 200, 110))
		end
	end
	pathBorder(parent, center, C(200, 150, 100), Enum.Material.Sandstone)
	ambientParticles(parent, center, ColorSequence.new(C(240, 210, 160), C(220, 180, 120)), {
		accel = Vector3.new(3, 0, 0),
		size = 0.5,
		light = 0,
		rate = 7,
		y = 2,
		texture = "rbxasset://textures/particles/smoke_main.dds",
	})
end

-- Couleurs de sol des biomes 1 à 4 (transition vers le suivant)
local GROUNDS = { C(110, 205, 90), C(56, 128, 64), C(235, 200, 120), C(70, 96, 64) }
local GROUND_MATS = { Enum.Material.Grass, Enum.Material.LeafyGrass, Enum.Material.Sand, Enum.Material.Mud }

function BiomeDressing.dress(model: Model, index: number, nests: { BasePart })
	if index > 3 then
		return
	end
	local center = Layout.biomeCenter(index)
	local folder = Instance.new("Folder")
	folder.Name = "Habillage"
	folder.Parent = model
	local accents = { C(255, 140, 210), C(120, 255, 160), C(255, 190, 60) }
	local stones = { C(200, 195, 210), C(130, 145, 120), C(215, 165, 110) }
	for _, nest in nests do
		nestDressing(folder, nest, accents[index], stones[index])
	end
	-- chemin : revêtement propre à chaque biome (le matériau « Ground » rendait un brun terne uniforme)
	local path = model:FindFirstChild("Chemin")
	if path and path:IsA("BasePart") then
		local colors = { C(226, 208, 168), C(140, 108, 74), C(232, 196, 138) }
		local mats = { Enum.Material.Cobblestone, Enum.Material.Ground, Enum.Material.Sandstone }
		path.Color = colors[index]
		path.Material = mats[index]
	end
	if index == 3 then
		Workspace.Terrain:SetMaterialColor(Enum.Material.Sand, C(236, 204, 140)) -- dunes dorées
	end
	if index == 1 then
		prairie(folder, center)
	elseif index == 2 then
		foret(folder, center)
	else
		desert(folder, center)
	end
	transition(folder, center, GROUNDS[index], GROUNDS[index + 1], GROUND_MATS[index + 1])
end

-- Pour les tests : position autorisée ?
BiomeDressing.free = free

return BiomeDressing
