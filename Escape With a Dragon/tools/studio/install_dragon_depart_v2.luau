-- Installe Brindeflamme « Braise malicieuse » v2 (blender/dragon_depart_v2/, PROPOSITION PROVISOIRE) comme VARIANTE :
-- ReplicatedStorage.Assets.DragonsVariantes.Brindeflamme_BraiseMalicieuseV2, attribut VarianteDepart = "BraiseMalicieuseV2".
-- Le modèle actuel (Assets.Dragons.Brindeflamme) et la variante v1 ne sont NI modifiés NI supprimés.
-- Le jeu l'utilise dès qu'elle est installée si Shared/Config/DragonDepart.luau a Variante = "BraiseMalicieuseV2"
-- (mettre Variante = nil pour revenir au modèle actuel).
--
-- À exécuter dans Studio en mode Édition, dans la place PRIVÉE, APRÈS install_assets.luau. Ré-exécutable.
-- Avant : envoyer sur Roblox (Open Cloud, comme les lots v4) :
--   1. blender/dragon_depart_v2/Brindeflamme_BraiseMalicieuseV2.fbx           (Model)  -> MODELE
--   2. blender/dragon_depart_v2/textures/BraiseMalicieuseV2_Color.png         (Image)  -> COULEUR
--   3. blender/dragon_depart_v2/textures/BraiseMalicieuseV2_Roughness.png     (Image)  -> RUGOSITE
--   4. blender/dragon_depart_v2/textures/BraiseMalicieuseV2_Normal.png        (Image)  -> NORMALE (facultatif, 0 = sans)
--   5. (facultatif) blender/dragon_depart_v2/anims/*.rbxmx (Animation) -> identifiants dans Config/DragonDepart.luau
-- puis remplacer les 0 ci-dessous par les identifiants obtenus.

local AS = game:GetService("AssetService")
local RS = game:GetService("ReplicatedStorage")

local MODELE = 97563173846103 -- téléversé le 2026-12-17 (Open Cloud)
local COULEUR, RUGOSITE = 139710267882489, 72425922490958 -- téléversées le 2026-12-17
local NORMALE = 93602846155629 -- téléversée le 2026-12-17
-- Même échelle que v1 (9 studs pour 10,955 unités Blender) : la plus grande dimension du maillage v2 est l'envergure
-- de liaison (16,732 unités, ailes ouvertes) -> 13,75 studs ; le corps (12,935 unités) mesure 10,6 studs. ×1,35 en jeu.
local LONGUEUR = 16.732 * 9 / 10.955
local ESPECE = "Brindeflamme"
local VARIANTE = "BraiseMalicieuseV2"
local NOM = ESPECE .. "_" .. VARIANTE -- nom cherché par ModelFactory.dragon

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
m.Name = NOM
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
if NORMALE ~= 0 then
	sa.NormalMap = "rbxassetid://" .. NORMALE
end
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
m:SetAttribute("AnimSetPropose", "Dragon_BraiseMalicieuseV2") -- ajouté par Config/Animations.luau
m:SetAttribute("Provisoire", true)
local ancien = dossier:FindFirstChild(NOM)
if ancien then
	ancien:Destroy()
end
m.Parent = dossier
lot:Destroy()
return string.format(
	"Variante %s installée : %d os (43 attendus), %s, taille %s",
	VARIANTE,
	nOs,
	if neon then "braise Neon" else "sans Neon",
	tostring(corps.Size)
)
