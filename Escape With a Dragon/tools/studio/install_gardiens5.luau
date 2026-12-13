-- Phase 9, lot 3 (CQ gardiens V3 -> V5) : installe les 12 gardiens-boss SCULPTÉS (blender/scripts/monde9/gardiens5.py,
-- export_gardiens5.py) dans ReplicatedStorage.Assets.Gardiens.Gardien<n>. Mode Édition (execute_luau), puis enregistrer.
-- Les modèles V4 en place sont d'abord ARCHIVÉS dans ServerStorage.ArchivesGardiens.V4 (retour arrière : les recopier
-- dans Assets.Gardiens, ou relancer tools/studio/install_gardiens.luau). Ré-exécutable.
--
-- Pièces : Corps (PrimaryPart) · Tete, Tete2, Tete3 + Machoire(2,3) · AileG/AileD · PatteAVG/AVD/ARG/ARD ·
-- Queue1/Queue2 · Anneaux ; lueurs Neon « Lueur<Piece> » (couleur lue dans le nom exporté). Chaque pièce animée
-- reçoit un attachement « Charniere » (GuardianFx). Tête vers -Z, pivot au sol sous le corps.

local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")

-- V5.1 (2026-12-12) : plaques de coude retirées, plaques biseautées, obsidienne/roche affinées, cœurs lumineux réduits.
-- Les V5.0 sont archivés dans ServerStorage.ArchivesGardiens.V5 (identifiants dans blender/ASSET_IDS.md).
-- V5.2 (G6, G8 : écailles refaites) : champ `v` ; les V5.1 remplacés vont dans ArchivesGardiens.V5.1.
-- Un gardien déjà à la bonne version n'est pas réinstallé.
local VERSION = "V5.1"
local IDS: { { model: number, color: number, v: string? } } = {
	{ model = 83774457093485, color = 88767007186936 },
	{ model = 133886222097295, color = 133021291653998 },
	{ model = 72454546312130, color = 140162534116120 },
	{ model = 79304316621658, color = 79318296768734 },
	{ model = 117699706844303, color = 110559674570469 },
	{ model = 92597218477775, color = 77372808711632, v = "V5.2" }, -- V5.1 : 103172031828463 / 90264880832768
	{ model = 135051970604743, color = 116219376432599 },
	{ model = 89978837537223, color = 96597014223746, v = "V5.2" }, -- V5.1 : 114714420001842 / 72617527622681
	{ model = 114665801552686, color = 104871869846913 },
	{ model = 133703494698009, color = 93932982037354 },
	{ model = 116193507666244, color = 103608759679951 },
	{ model = 135095395652279, color = 78238819568492 },
}

local assets = RS:FindFirstChild("Assets") or Instance.new("Folder")
assets.Name = "Assets"
assets.Parent = RS
local folder = assets:FindFirstChild("Gardiens") or Instance.new("Folder")
folder.Name = "Gardiens"
folder.Parent = assets

-- archive des modèles en place (une seule fois par version)
local arch = SS:FindFirstChild("ArchivesGardiens") or Instance.new("Folder")
arch.Name = "ArchivesGardiens"
arch.Parent = SS
local function cible(name: string): string
	local i = tonumber(string.match(name, "%d+"))
	return (i and IDS[i] and IDS[i].v) or VERSION
end
for _, m in folder:GetChildren() do
	local v = m:GetAttribute("Version") or "V4"
	if v ~= cible(m.Name) then
		local dst = arch:FindFirstChild(v) or Instance.new("Folder")
		dst.Name = v
		dst.Parent = arch
		if not dst:FindFirstChild(m.Name) then
			m:Clone().Parent = dst
		end
	end
end

local function attach(p: BasePart, pos: Vector3)
	local a = p:FindFirstChild("Charniere") or Instance.new("Attachment")
	a.Name = "Charniere"
	a.Parent = p;
	(a :: Attachment).WorldPosition = pos
end

local report = {}
for i, ids in IDS do
	local cur = folder:FindFirstChild("Gardien" .. i)
	if cur and cur:GetAttribute("Version") == (ids.v or VERSION) then
		continue
	end
	local src = game:GetObjects("rbxassetid://" .. ids.model)[1]
	assert(src and src:IsA("Model"), "gardien " .. i .. " : pas un Model")
	local m = src :: Model
	m.Name = "Gardien" .. i
	for _, d in m:GetDescendants() do
		if d:IsA("PackageLink") then
			d:Destroy()
		end
	end
	local parts: { [string]: MeshPart } = {}
	local tris = 0
	for _, d in m:GetDescendants() do
		if d:IsA("MeshPart") then
			d.Anchored = true
			d.CanCollide = false
			d.CanQuery = false
			d.CanTouch = false
			d.CastShadow = true
			d.DoubleSided = false
			local owner, hex = string.match(d.Name, "^Lueur(%w*)_(%x%x%x%x%x%x)")
			if hex then
				d.Name = "Lueur" .. owner
				d.TextureID = ""
				d.Material = Enum.Material.Neon
				d.Color = Color3.fromHex(hex)
				d.CastShadow = false
			else
				d.TextureID = "rbxassetid://" .. ids.color
				d.Material = Enum.Material.SmoothPlastic
				d.Color = Color3.new(1, 1, 1)
				parts[d.Name] = d
			end
		end
	end
	local body = parts.Corps
	assert(body, "gardien " .. i .. " : Corps absent")
	m.PrimaryPart = body
	local function box(): (Vector3, Vector3)
		local lo, hi = Vector3.one * math.huge, -Vector3.one * math.huge
		for _, d in m:GetChildren() do
			if d:IsA("BasePart") then
				lo = lo:Min(d.Position - d.Size / 2)
				hi = hi:Max(d.Position + d.Size / 2)
			end
		end
		return lo, hi
	end
	local lo, hi = box()
	body.PivotOffset = body.CFrame:ToObjectSpace(CFrame.new(body.Position.X, lo.Y, body.Position.Z))
	m:ScaleTo(m:GetScale() * 40 / (hi.Z - lo.Z)) -- échelle de travail ; GuardianFx recale sur la hitbox
	local c = body.Position
	for name, p in parts do
		local pos, size = p.Position, p.Size
		if name == "AileG" or name == "AileD" then
			-- bord intérieur, bas de l'aile (battement autour de l'axe Z)
			local inner = if pos.X > c.X then pos.X - size.X / 2 else pos.X + size.X / 2
			attach(p, Vector3.new(inner, pos.Y - size.Y * 0.25, pos.Z))
		elseif string.match(name, "^Tete") then
			attach(p, Vector3.new(pos.X, pos.Y, pos.Z + size.Z * 0.4)) -- arrière du crâne
		elseif string.match(name, "^Machoire") then
			attach(p, Vector3.new(pos.X, pos.Y + size.Y * 0.45, pos.Z + size.Z * 0.4))
		elseif string.match(name, "^Patte") then
			attach(p, Vector3.new(pos.X, pos.Y + size.Y * 0.42, pos.Z)) -- épaule / hanche
		elseif string.match(name, "^Queue") then
			attach(p, Vector3.new(pos.X, pos.Y, pos.Z - size.Z * 0.46)) -- racine (côté corps)
		elseif name == "Anneaux" then
			attach(p, pos)
		end
	end
	for _, d in m:GetChildren() do
		if d:IsA("MeshPart") then
			tris += 1
		end
	end
	m:SetAttribute("Exclusif", true)
	m:SetAttribute("Version", ids.v or VERSION)
	m:SetAttribute("Terrestre", parts.AileG == nil)
	local old = folder:FindFirstChild(m.Name)
	if old then
		old:Destroy()
	end
	m.Parent = folder
	local l3, h3 = box()
	local s3 = h3 - l3
	table.insert(
		report,
		string.format(
			"%s : %d pièces, ailes %s, %.0fx%.0fx%.0f",
			m.Name,
			tris,
			tostring(parts.AileG ~= nil),
			s3.X,
			s3.Y,
			s3.Z
		)
	)
end
return table.concat(report, "\n")
