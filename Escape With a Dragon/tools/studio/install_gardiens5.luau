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

local IDS: { { model: number, color: number } } = {
	{ model = 136162313827727, color = 79088893515791 },
	{ model = 101592638073036, color = 113310645835256 },
	{ model = 120928473211459, color = 83266960285440 },
	{ model = 111555633152782, color = 125569625403681 },
	{ model = 113607151138548, color = 107903456067649 },
	{ model = 105226689949172, color = 83527693333307 },
	{ model = 124481244382747, color = 126576115268853 },
	{ model = 126335367085496, color = 93431450118919 },
	{ model = 124110756000343, color = 135634617094998 },
	{ model = 77241641091296, color = 121636704176769 },
	{ model = 117539022931558, color = 91192619495992 },
	{ model = 125300545452722, color = 126622347253609 },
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
for _, m in folder:GetChildren() do
	local v = m:GetAttribute("Version") or "V4"
	if v ~= "V5" then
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
	a.Parent = p
	;(a :: Attachment).WorldPosition = pos
end

local report = {}
for i, ids in IDS do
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
	m:SetAttribute("Version", "V5")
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
