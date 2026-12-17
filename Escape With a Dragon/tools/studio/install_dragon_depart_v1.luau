-- Installe Brindeflamme « Braise malicieuse » v1 (blender/dragon_depart_v1/, PROPOSITION PROVISOIRE) comme VARIANTE de
-- prototype : ReplicatedStorage.Assets.DragonsVariantes.Brindeflamme, attribut VarianteDepart = "BraiseMalicieuse".
-- Le modèle actuel (Assets.Dragons.Brindeflamme, v4) n'est NI modifié NI supprimé. Le jeu n'utilise la variante que si
-- le réglage PROVISOIRE décrit dans blender/dragon_depart_v1/README.md (« Branchement ») est ajouté et activé.
--
-- À exécuter dans Studio en mode Édition, dans la place PRIVÉE, APRÈS install_assets.luau. Ré-exécutable.
-- Avant : envoyer sur Roblox (Open Cloud, comme les lots v4) :
--   1. blender/dragon_depart_v1/Brindeflamme_BraiseMalicieuse.fbx        (Model)  -> MODELE
--   2. blender/dragon_depart_v1/textures/BraiseMalicieuse_Color.png      (Image)  -> COULEUR
--   3. blender/dragon_depart_v1/textures/BraiseMalicieuse_Roughness.png  (Image)  -> RUGOSITE
--   4. (facultatif) blender/dragon_depart_v1/anims/{Repos,Vol,Plane}.rbxmx (Animation) -> voir README
-- puis remplacer les 0 ci-dessous par les identifiants obtenus.

local AS = game:GetService("AssetService")
local RS = game:GetService("ReplicatedStorage")

local MODELE = 0 -- PROVISOIRE : identifiant du FBX envoyé
local COULEUR, RUGOSITE = 0, 0 -- PROVISOIRE : identifiants des deux images
local LONGUEUR = 9 -- studs, plus grande dimension du corps (comme les dragons v4 ; ×1,35 en jeu = 12,15 studs)
local ESPECE = "Brindeflamme"
local VARIANTE = "BraiseMalicieuse"
local JEU_ANIMS = "Dragon_BraiseMalicieuse" -- jeu proposé (Animations.luau) ; repli : Dragon_Quadrupede

assert(MODELE ~= 0 and COULEUR ~= 0 and RUGOSITE ~= 0, "Renseigner MODELE, COULEUR et RUGOSITE avant d'exécuter")

local assets = RS:FindFirstChild("Assets") or Instance.new("Folder")
assets.Name = "Assets"
assets.Parent = RS
local dossier = assets:FindFirstChild("DragonsVariantes") or Instance.new("Folder")
dossier.Name = "DragonsVariantes"
dossier.Parent = assets

-- Même méthode que install_dragons_v4.luau : on relit les os de liaison du maillage (EditableMesh) et on les recrée.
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

local lot = game:GetObjects("rbxassetid://" .. MODELE)[1] :: Model
local corps = lot:FindFirstChild(ESPECE, true) :: MeshPart
local neon = lot:FindFirstChild(ESPECE .. "_Neon", true) :: MeshPart?
assert(corps and corps:IsA("MeshPart"), "MeshPart « Brindeflamme » introuvable dans l'envoi")

local m = Instance.new("Model")
m.Name = ESPECE
local racine = Instance.new("Part")
racine.Name = "RootPart"
racine.Size = Vector3.new(2, 2, 1)
racine.Transparency = 1
racine.CFrame = CFrame.new()
racine.Parent = m
for _, mp in { corps, neon :: any } do
	if mp then
		mp:ClearAllChildren()
		mp.Parent = m
		local j = Instance.new("Motor6D")
		j.Part0, j.Part1 = racine, mp
		j.C0 = racine.CFrame:ToObjectSpace(mp.CFrame)
		j.Parent = mp
	end
end
local nOs = squelette(corps, racine)
corps.Name = "Corps"
m.PrimaryPart = corps
local sa = Instance.new("SurfaceAppearance")
sa.ColorMap = "rbxassetid://" .. COULEUR
sa.RoughnessMap = "rbxassetid://" .. RUGOSITE
sa.Parent = corps
if neon then
	-- seule surface lumineuse : la petite braise du bout de la queue (le jeu la teinte et l'atténue, CQ V5)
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
local h = corps.Size / 2
corps.PivotOffset = corps.CFrame:ToObjectSpace(CFrame.new(corps.Position - Vector3.new(0, h.Y, 0)))
m:PivotTo(CFrame.new())
m:SetAttribute("VarianteDepart", VARIANTE)
m:SetAttribute("AnimSetPropose", JEU_ANIMS)
m:SetAttribute("Provisoire", true)
local ancien = dossier:FindFirstChild(ESPECE)
if ancien then
	ancien:Destroy()
end
m.Parent = dossier
lot:Destroy()
return string.format(
	"Variante %s installée : %d os, %s, taille %s",
	VARIANTE,
	nOs,
	if neon then "braise Neon" else "sans Neon",
	tostring(corps.Size)
)
