-- Installe les 92 dragons v4 (blender/scripts/dragon_especes_v4.py, PACK=10 ; v3 : install_dragons.luau) dans ReplicatedStorage.Assets.Dragons.
-- À exécuter dans Studio en mode Édition, APRÈS install_assets.luau. Ré-exécutable. Braisillon garde son modèle v2.
--
-- Un lot = 10 dragons dans un FBX : l'import Open Cloud fusionne les squelettes de même nom. Chaque maillage conserve
-- cependant son propre squelette de liaison : on le relit (EditableMesh) et on recrée les os de l'espèce.

local AS = game:GetService("AssetService")
local RS = game:GetService("ReplicatedStorage")

local LOTS = {
	103758880572944,
	135306994224132,
	108197172545575,
	74099537375271,
	113621337186375,
	117230825457655,
	101538777560687,
	80009145046855,
	111140988436297,
	116678206332260,
}
local COLOR, ROUGHNESS, METALNESS = 137888840348258, 72710693907567, 123038211335439
local LONGUEUR = 9 -- studs, plus grande dimension du corps (comme les modèles v2)

local assets = RS:FindFirstChild("Assets") or Instance.new("Folder")
assets.Name = "Assets"
assets.Parent = RS
local dossier = assets:FindFirstChild("Dragons") or Instance.new("Folder")
dossier.Name = "Dragons"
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
	sa.ColorMap = "rbxassetid://" .. COLOR
	sa.RoughnessMap = "rbxassetid://" .. ROUGHNESS
	sa.MetalnessMap = "rbxassetid://" .. METALNESS
	sa.Parent = corps
	if neon then
		neon.Name = "Neon"
		neon.Material = Enum.Material.Neon
		neon.CastShadow = false
	end
	local t = corps.Size
	m:ScaleTo(LONGUEUR / math.max(t.X, t.Y, t.Z))
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide, d.CanQuery, d.CanTouch = false, false, false
		end
	end
	local ac = Instance.new("AnimationController")
	Instance.new("Animator").Parent = ac
	ac.Parent = m
	-- pivot : centre du sol, aligné monde
	local h = corps.Size / 2
	corps.PivotOffset = corps.CFrame:ToObjectSpace(CFrame.new(corps.Position - Vector3.new(0, h.Y, 0)))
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
return #dossier:GetChildren() .. " dragons : " .. table.concat(rapport, " ")
