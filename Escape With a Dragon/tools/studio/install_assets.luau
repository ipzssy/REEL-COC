-- Installe les modèles Blender importés (assets Roblox du compte créateur) dans ReplicatedStorage.Assets.
-- À exécuter dans Studio en mode Édition (barre de commande ou MCP execute_luau), puis enregistrer le lieu.
-- Ré-exécutable : remplace ce qui existe déjà. Liste des assets : blender/ASSET_IDS.md.
--
-- Corrections appliquées :
--  * créatures : l'import Open Cloud les couche (axe Z Blender) et les met à l'échelle ×100 ; on remet le corps
--    à rotation identité, tête en haut et vers -Z, origine au sol (pivot aligné monde), plus grande dimension = len.
--  * animations : l'import ne garde que les os ; les actions Blender sont exportées en KeyframeSequence
--    (blender/scripts/export_anims.py) et uploadées en assets Animation (ids : Shared/Config/Animations.luau).
--  * décors : déjà debout ; échelle ×0.01 (Blender m -> studs), origine au sol.
--  * l'import fusionne les matériaux d'un FBX en un MeshPart : la couleur vient d'une texture cuite
--    (SurfaceAppearance.ColorMap, id d'un Decal converti en id d'image).

local RS = game:GetService("ReplicatedStorage")

-- image : id d'asset Image (prioritaire sur color) — textures « bleed » des lézards (CQ V4, tools/bleed_texture.py)
type Creature = {
	name: string,
	body: number,
	neon: number?,
	color: number,
	image: number?,
	neonColor: Color3?,
	len: number,
}
type Decor = { name: string, id: number, color: number }
-- CQ V5 : œufs de collection (blender/scripts/eggs_v5.py) ; color/normal = assets Image (textures « bleed »)
type Egg = { name: string, id: number, color: number, normal: number }
local EGGS: { Egg } = {
	{ name = "Feu", id = 77249786333765, color = 76217382611838, normal = 86656188204679 },
	{ name = "Glace", id = 110780258860761, color = 135362796702969, normal = 124075500736785 },
	{ name = "Nature", id = 87465027220324, color = 70757234871902, normal = 75670217129090 },
	{ name = "Electricite", id = 127537241620132, color = 124077540893463, normal = 71373590844807 },
	{ name = "Cristal", id = 116472516035819, color = 123024258172984, normal = 127228747324821 },
	{ name = "Lumiere", id = 80168744537050, color = 125107123808512, normal = 92740497706029 },
	{ name = "Tenebres", id = 72133759393645, color = 72278705808956, normal = 98888199688817 },
	{ name = "Cosmique", id = 78812686243913, color = 114596539784602, normal = 108518310131141 },
}

local IDS: { creatures: { Creature }, decor: { Decor } } = {
	creatures = {
		-- Dragons de référence v2 (noms = champ `model` du catalogue : Dragon_<Archetype>)
		{
			name = "Dragon_Quadrupede",
			body = 139282779869407,
			neon = 104123251442405,
			color = 71940668094987,
			neonColor = Color3.fromRGB(255, 120, 30),
			len = 9,
		}, -- Braisillon
		{
			name = "Dragon_Wyverne",
			body = 72952120064073,
			neon = 87839305794859,
			color = 128296190067344,
			neonColor = Color3.fromRGB(70, 220, 255),
			len = 9,
		}, -- Orageante
		{
			name = "Dragon_Serpentin",
			body = 78541003894938,
			neon = 102963324763323,
			color = 84633502476691,
			neonColor = Color3.fromRGB(170, 140, 255),
			len = 10,
		}, -- Astreon
		-- Lézards transporteurs quadrupèdes (Lizard_<Archetype> ; les autres archétypes s'y rattachent, voir ModelFactory)
		-- v4 (2026-12-10) : 4 morphologies, os pondérés (pattes, queue, tête, paupières), animations dans Config/Animations
		{ name = "Lizard_Gecko", body = 121934428218889, color = 125007141557934, image = 102686695447726, len = 3.8 },
		{ name = "Lizard_Varan", body = 108296938420831, color = 132857516509759, image = 76381500757837, len = 4.8 },
		{ name = "Lizard_Basilic", body = 105584929494625, color = 117816775685488, image = 73736881321660, len = 4.4 },
		{
			name = "Lizard_Collerette",
			body = 133785264555758,
			color = 126698756354180,
			image = 110389018912234,
			len = 4.4,
		},
	},
	decor = {
		{ name = "ArbreVert", id = 114575596106598, color = 92343993697125 },
		{ name = "Buisson", id = 134008079770592, color = 119300848503788 },
		{ name = "Cerisier", id = 106071359200336, color = 139562440330517 },
		{ name = "Cloture", id = 114316130038441, color = 88418722075176 },
		{ name = "Cristaux", id = 128030030450031, color = 97250085109300 },
		{ name = "Entonnoir", id = 122569399723188, color = 117421690541209 },
		{ name = "Incubateur", id = 86760617076776, color = 137227210507043 },
		{ name = "Lanterne", id = 127439470688377, color = 101582502619143 },
		{ name = "Orbe", id = 83852333272073, color = 120373018772383 },
		{ name = "PanneauAmeliorations", id = 122552395798306, color = 108557855086646 },
		{ name = "Perchoir", id = 113253406736505, color = 120364385825388 },
		{ name = "Rocher", id = 125375296965459, color = 74252916495505 },
		{ name = "StandVente", id = 78801025927522, color = 98607798577343 },
		{ name = "StationRoll", id = 71395242796898, color = 99993477946313 },
	},
}

local assets = RS:FindFirstChild("Assets") or Instance.new("Folder")
assets.Name = "Assets"
assets.Parent = RS
local decorFolder = assets:FindFirstChild("Decor") or Instance.new("Folder")
decorFolder.Name = "Decor"
decorFolder.Parent = assets

local function load(id: number): Model
	local m = game:GetObjects("rbxassetid://" .. id)[1]
	assert(m and m:IsA("Model"), "asset " .. id .. " : pas un Model")
	return m :: Model
end

local function imageOf(decalId: number): string
	return (game:GetObjects("rbxassetid://" .. decalId)[1] :: Decal).Texture
end

local function texture(mp: MeshPart, decalId: number)
	local sa = Instance.new("SurfaceAppearance")
	sa.ColorMap = imageOf(decalId)
	sa.Parent = mp
end

-- Boîte englobante alignée monde (GetBoundingBox suit l'orientation du pivot).
local function worldBox(m: Model): (Vector3, Vector3)
	local lo, hi = Vector3.one * math.huge, -Vector3.one * math.huge
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			local h = d.Size / 2
			for _, sx in { -1, 1 } do
				for _, sy in { -1, 1 } do
					for _, sz in { -1, 1 } do
						local w = d.CFrame:PointToWorldSpace(Vector3.new(sx * h.X, sy * h.Y, sz * h.Z))
						lo, hi = lo:Min(w), hi:Max(w)
					end
				end
			end
		end
	end
	return lo, hi
end

local function rotateWorld(m: Model, q: CFrame)
	local pv = m:GetPivot()
	m:PivotTo(CFrame.new(pv.Position) * q * pv.Rotation)
end

-- Pivot = centre du sol, aligné monde, puis modèle posé à l'origine.
local function groundPivot(m: Model, primary: BasePart)
	m.PrimaryPart = primary
	local lo, hi = worldBox(m)
	local c = (lo + hi) / 2
	primary.PivotOffset = primary.CFrame:ToObjectSpace(CFrame.new(c.X, lo.Y, c.Z))
	m:PivotTo(CFrame.new())
end

local function finish(m: Model)
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = false
			d.CanQuery = false
			d.CanTouch = false
		end
	end
end

local function replace(folder: Instance, m: Model, name: string)
	m.Name = name
	local old = folder:FindFirstChild(name)
	if old then
		old:Destroy()
	end
	m.Parent = folder
end

local function headPos(m: Model): Vector3?
	for _, d in m:GetDescendants() do
		if d:IsA("Bone") and d.Name == "Tete" then
			return d.WorldPosition
		end
	end
	return nil
end

local function creature(c: Creature)
	local body = load(c.body)
	local corps = body:FindFirstChildWhichIsA("MeshPart", true) :: MeshPart
	corps.Name = "Corps"
	corps.PivotOffset = CFrame.new()
	body.PrimaryPart = corps
	if c.image then
		local sa = Instance.new("SurfaceAppearance")
		sa.ColorMap = "rbxassetid://" .. c.image
		sa.Parent = corps
	else
		texture(corps, c.color)
	end
	if c.neon then
		-- même origine Blender que le corps : fusion AVANT toute rotation ou mise à l'échelle
		local neon = load(c.neon)
		for _, d in neon:GetChildren() do
			if d:IsA("MeshPart") then
				d.Name = "Neon"
				d.Material = Enum.Material.Neon
				d.Color = c.neonColor or Color3.new(1, 1, 1)
				d.CastShadow = false
				d.Parent = body
			end
		end
		neon:Destroy()
	end
	rotateWorld(body, corps.CFrame.Rotation:Inverse())
	local lo, hi = worldBox(body)
	local h = headPos(body)
	if h and h.Y < (lo.Y + hi.Y) / 2 - 0.2 * (hi.Y - lo.Y) then
		rotateWorld(body, CFrame.Angles(math.pi, 0, 0))
	end
	lo, hi = worldBox(body)
	h = headPos(body)
	if h and h.Z > (lo.Z + hi.Z) / 2 then
		rotateWorld(body, CFrame.Angles(0, math.pi, 0))
	end
	lo, hi = worldBox(body)
	local size = hi - lo
	body:ScaleTo(body:GetScale() * c.len / math.max(size.X, size.Y, size.Z))
	finish(body)
	-- contrôleur d'animation conservé : les animations Blender (assets Animation) sont jouées côté client
	local ac = body:FindFirstChildWhichIsA("AnimationController") or Instance.new("AnimationController")
	ac.Parent = body
	if not ac:FindFirstChildWhichIsA("Animator") then
		Instance.new("Animator").Parent = ac
	end
	groundPivot(body, corps)
	replace(assets, body, c.name)
end

local function decor(d: Decor)
	local m = load(d.id)
	local mp = m:FindFirstChildWhichIsA("MeshPart", true) :: MeshPart
	texture(mp, d.color)
	m:ScaleTo(m:GetScale() * 0.01)
	finish(m)
	groundPivot(m, mp)
	replace(decorFolder, m, d.name)
end

local eggFolder = assets:FindFirstChild("Oeufs") or Instance.new("Folder")
eggFolder.Name = "Oeufs"
eggFolder.Parent = assets

local function egg(e: Egg)
	local m = load(e.id)
	local mp = m:FindFirstChildWhichIsA("MeshPart", true) :: MeshPart
	mp.Name = "Coquille"
	local sa = Instance.new("SurfaceAppearance")
	sa.ColorMap = "rbxassetid://" .. e.color
	sa.NormalMap = "rbxassetid://" .. e.normal
	sa.Parent = mp
	m:ScaleTo(m:GetScale() * 0.01)
	finish(m)
	groundPivot(m, mp)
	replace(eggFolder, m, e.name)
end

local report = {}
for _, e in EGGS do
	egg(e)
	local lo, hi = worldBox(eggFolder[e.name])
	local mp = eggFolder[e.name]:FindFirstChildWhichIsA("MeshPart", true) :: MeshPart
	table.insert(report, "Oeufs/" .. e.name .. " " .. tostring(hi - lo) .. " rot " .. tostring(mp.CFrame.Rotation))
end
for _, c in IDS.creatures do
	creature(c)
	local lo, hi = worldBox(assets[c.name])
	table.insert(report, c.name .. " " .. tostring(hi - lo))
end
for _, d in IDS.decor do
	decor(d)
	local lo, hi = worldBox(decorFolder[d.name])
	table.insert(report, "Decor/" .. d.name .. " " .. tostring(hi - lo))
end
return table.concat(report, "\n")
