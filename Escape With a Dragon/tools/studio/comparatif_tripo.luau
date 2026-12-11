-- Test comparatif Tripo / Blender (TRIPO_BLENDER_PIPELINE.md). Place de test PRIVÉE, mode Édition uniquement.
-- Pose côte à côte le dragon du jeu (A, copie) et la version Tripo retouchée (B) dans Workspace.ComparatifTripo.
-- Ne touche PAS à ReplicatedStorage.Assets.Dragons. Pour tout retirer : supprimer le dossier ComparatifTripo.
local AS = game:GetService("AssetService")
local RS = game:GetService("ReplicatedStorage")
local MODELE, COULEUR, RELIEF = 132367043571856, 81755827686106, 71596634384399
local LONGUEUR = 9
local CENTRE = Vector3.new(0, 1000, 0)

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

local ancien = workspace:FindFirstChild("ComparatifTripo")
if ancien then
	ancien:Destroy()
end
local dossier = Instance.new("Folder")
dossier.Name = "ComparatifTripo"

local lot = game:GetObjects("rbxassetid://" .. MODELE)[1] :: Model
local corps, neon = lot:FindFirstChild("Cryodrake") :: MeshPart, lot:FindFirstChild("Cryodrake_Neon") :: MeshPart
local b = Instance.new("Model")
b.Name = "B_Tripo_Blender"
local racine = Instance.new("Part")
racine.Name = "RootPart"
racine.Size = Vector3.new(2, 2, 1)
racine.Transparency = 1
racine.CFrame = CFrame.new()
racine.Parent = b
for _, mp in { corps, neon } do
	mp:ClearAllChildren()
	mp.Parent = b
	local j = Instance.new("Motor6D")
	j.Part0, j.Part1 = racine, mp
	j.C0 = racine.CFrame:ToObjectSpace(mp.CFrame)
	j.Parent = mp
end
local os_ = squelette(corps, racine)
corps.Name = "Corps"
b.PrimaryPart = corps
local sa = Instance.new("SurfaceAppearance")
sa.ColorMap = "rbxassetid://" .. COULEUR
sa.NormalMap = "rbxassetid://" .. RELIEF
sa.Parent = corps
neon.Name = "Neon"
neon.Material = Enum.Material.Neon
neon.Color = Color3.fromRGB(143, 240, 255)
neon.CastShadow = false
local t = corps.Size
b:ScaleTo(LONGUEUR / math.max(t.X, t.Y, t.Z))
local ac = Instance.new("AnimationController")
Instance.new("Animator").Parent = ac
ac.Parent = b
corps.PivotOffset = corps.CFrame:ToObjectSpace(CFrame.new(corps.Position - Vector3.new(0, corps.Size.Y / 2, 0)))
lot:Destroy()

local a = RS.Assets.Dragons.CryodrakeSouverain:Clone()
a.Name = "A_Blender_seul"
for i, m in { a, b } do
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide, d.CanQuery, d.CanTouch = false, false, false
		end
	end
	m:PivotTo(CFrame.new(CENTRE + Vector3.new((i - 1.5) * 13, 0, 0)))
	m.Parent = dossier
end
local sol = Instance.new("Part")
sol.Name = "Sol"
sol.Size = Vector3.new(40, 1, 24)
sol.Position = CENTRE - Vector3.new(0, 0.5, 0)
sol.Anchored = true
sol.Color = Color3.fromRGB(58, 72, 104)
sol.Material = Enum.Material.SmoothPlastic
sol.Parent = dossier
dossier.Parent = workspace
return `os {os_} ; corps B {corps.Size} ; corps A {(a.PrimaryPart :: BasePart).Size}`
