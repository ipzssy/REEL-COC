-- Installe les 60 lézards par espèce (blender/scripts/lezard_especes.py, PACK=10) dans ReplicatedStorage.Assets.Lezards.
-- À exécuter dans Studio en mode Édition, Rojo connecté (lit Shared/Config/Lezards). Ré-exécutable.
-- Même principe que install_dragons.luau : 10 espèces par FBX, squelettes relus dans les maillages.

local AS = game:GetService("AssetService")
local RS = game:GetService("ReplicatedStorage")

local LOTS = {
	99281039545221,
	107585555512952,
	129735200305384,
	101236586374900,
	103001951220652,
	87507873301365,
}
-- textures de 1024 px, 4 espèces chacune, dans l'ordre du catalogue
local TEXTURES = {
	84687479442359,
	88031621514374,
	114908828396166,
	107761820990134,
	85280813715308,
	108076735021764,
	93245944172733,
	116064200759563,
	137021830330712,
	109932833697098,
	107769286441408,
	102546077931011,
	111065049953966,
	128538079326644,
	89900325105025,
}
local IDS = {} -- même ordre que le catalogue
for _, l in require(RS.Shared.Catalog).LizardList do
	table.insert(IDS, l.id)
end
local TAILLES = require(RS.Shared.Config.Lezards)

local assets = RS:FindFirstChild("Assets") or Instance.new("Folder")
assets.Name = "Assets"
assets.Parent = RS
local dossier = assets:FindFirstChild("Lezards") or Instance.new("Folder")
dossier.Name = "Lezards"
dossier.Parent = assets

local function squelette(corps: MeshPart, racine: BasePart): number
	local em = AS:CreateEditableMeshAsync(corps.MeshContent)
	local parId: { [number]: Bone } = {}
	local ids = em:GetBones()
	for _, b in ids do
		local o = Instance.new("Bone")
		o.Name = em:GetBoneName(b)
		parId[b] = o
	end
	for _, b in ids do
		local p = em:GetBoneParent(b)
		local monde = corps.CFrame * em:GetBoneCFrame(b)
		if p ~= 0 and parId[p] then
			parId[b].CFrame = (corps.CFrame * em:GetBoneCFrame(p)):ToObjectSpace(monde)
			parId[b].Parent = parId[p]
		else
			parId[b].CFrame = racine.CFrame:ToObjectSpace(monde)
			parId[b].Parent = racine
		end
	end
	em:Destroy()
	return #ids
end

local function installer(lot: Model, corps: MeshPart)
	local id = corps.Name
	local neon = lot:FindFirstChild(id .. "_Neon") :: MeshPart?
	local m = Instance.new("Model")
	m.Name = id
	local racine = Instance.new("Part")
	racine.Name = "RootPart"
	racine.Size = Vector3.new(2, 2, 1)
	racine.Transparency = 1
	racine.CFrame = CFrame.new()
	racine.Parent = m
	for _, mp in { corps, neon :: any } do
		mp:ClearAllChildren()
		mp.Parent = m
		local j = Instance.new("Motor6D")
		j.Part0, j.Part1 = racine, mp
		j.C0 = racine.CFrame:ToObjectSpace(mp.CFrame)
		j.Parent = mp
	end
	local n = squelette(corps, racine)
	corps.Name = "Corps"
	corps.PivotOffset = CFrame.new()
	m.PrimaryPart = corps
	local sa = Instance.new("SurfaceAppearance")
	sa.ColorMap = "rbxassetid://" .. TEXTURES[(table.find(IDS, id) :: number - 1) // 4 + 1]
	sa.Parent = corps
	if neon then
		neon.Name = "Neon"
		neon.Material = Enum.Material.Neon
		neon.CastShadow = false
	end
	local t = corps.Size
	m:ScaleTo(TAILLES[id].long / math.max(t.X, t.Y, t.Z))
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide, d.CanQuery, d.CanTouch = false, false, false
		end
	end
	local ac = Instance.new("AnimationController")
	Instance.new("Animator").Parent = ac
	ac.Parent = m
	-- pivot : sous le milieu du tronc (os Racine), au niveau des pattes, aligné monde
	local r = (racine:FindFirstChild("Racine", true) :: Bone).WorldPosition
	corps.PivotOffset = corps.CFrame:ToObjectSpace(CFrame.new(r.X, corps.Position.Y - corps.Size.Y / 2, r.Z))
	m:PivotTo(CFrame.new())
	local ancien = dossier:FindFirstChild(id)
	if ancien then
		ancien:Destroy()
	end
	m.Parent = dossier
	return n
end

local rapport = {}
for i, lotId in LOTS do
	local lot = game:GetObjects("rbxassetid://" .. lotId)[1] :: Model
	local corps = {}
	for _, c in lot:GetChildren() do
		if c:IsA("MeshPart") and not c.Name:find("_Neon$") then
			table.insert(corps, c)
		end
	end
	for _, c in corps do
		local nom = c.Name
		local ok, r = pcall(installer, lot, c)
		table.insert(rapport, nom .. "=" .. tostring(r) .. (if ok then "" else " ERREUR"))
	end
	lot:Destroy()
	task.wait()
end
return #dossier:GetChildren() .. " lézards : " .. table.concat(rapport, " ")
