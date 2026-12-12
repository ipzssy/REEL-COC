-- Phase 9, lot 3 : installe les 12 gardiens exclusifs V2 (blender/scripts/monde9/export_gardiens.py) dans
-- ReplicatedStorage.Assets.Gardiens.Gardien<n>. Mode Édition (execute_luau), puis enregistrer le lieu.
-- Ré-exécutable. Identifiants : blender/ASSET_IDS.md (section « Gardiens V2 »).
--
-- Chaque modèle : Corps (PrimaryPart, texture de couleur cuite), AileG/AileD (animées par GuardianFx autour de
-- l'attachement « Charniere »), Lueur_<hex> (Neon de la couleur indiquée). Tête vers -Z, pivot au sol sous le corps.

local RS = game:GetService("ReplicatedStorage")

-- export à l'échelle 0,25 : aucune pièce ne dépasse 2048 unités à l'import (sinon Roblox la réduit seule)
local IDS: { { model: number, color: number } } = {
	{ model = 139607495380419, color = 103948330539912 },
	{ model = 88128411517179, color = 91088664626356 },
	{ model = 139183279108129, color = 123400012856719 },
	{ model = 130131304434354, color = 111631773934097 },
	{ model = 102484599594010, color = 80852813831230 },
	{ model = 72437128710141, color = 111575325161810 },
	{ model = 72518203346181, color = 74968676321974 },
	{ model = 102452957710342, color = 120656041206498 },
	{ model = 130184429365173, color = 112213476078885 },
	{ model = 73962469055451, color = 96848191781326 },
	{ model = 133108484336904, color = 102316002504432 },
	{ model = 99466479007415, color = 70945310258463 },
}

local assets = RS:FindFirstChild("Assets") or Instance.new("Folder")
assets.Name = "Assets"
assets.Parent = RS
local folder = assets:FindFirstChild("Gardiens") or Instance.new("Folder")
folder.Name = "Gardiens"
folder.Parent = assets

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
	local corps: MeshPart? = nil
	local wings = {}
	for _, d in m:GetDescendants() do
		if d:IsA("MeshPart") then
			d.Anchored = true
			d.CanCollide = false
			d.CanQuery = false
			d.CanTouch = false
			d.CastShadow = true
			d.DoubleSided = false
			local hex = string.match(d.Name, "^Lueur_(%x%x%x%x%x%x)")
			if hex then
				d.Name = "Lueur"
				d.TextureID = ""
				d.Material = Enum.Material.Neon
				d.Color = Color3.fromHex(hex)
				d.CastShadow = false
			else
				d.TextureID = "rbxassetid://" .. ids.color
				d.Material = Enum.Material.SmoothPlastic
				d.Color = Color3.new(1, 1, 1)
				if d.Name == "Corps" then
					corps = d
				elseif d.Name == "AileG" or d.Name == "AileD" then
					table.insert(wings, d)
				end
			end
		end
	end
	assert(corps, "gardien " .. i .. " : Corps absent")
	local body = corps :: MeshPart
	m.PrimaryPart = body
	-- pivot : au sol, sous le centre du corps, aligné sur le monde (tête vers -Z). Avec un PrimaryPart,
	-- le pivot est PrimaryPart.PivotOffset (l'import le laisse tourné de 90°) : on le remplace.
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
	-- charnière des ailes : bord intérieur, bas de l'aile (axe de battement parallèle à Z)
	local c = body.Position
	for _, w in wings do
		local inner = if w.Position.X > c.X then w.Position.X - w.Size.X / 2 else w.Position.X + w.Size.X / 2
		local a = Instance.new("Attachment")
		a.Name = "Charniere"
		a.Parent = w
		a.WorldPosition = Vector3.new(inner, w.Position.Y - w.Size.Y * 0.25, w.Position.Z)
	end
	m:SetAttribute("Exclusif", true)
	local old = folder:FindFirstChild(m.Name)
	if old then
		old:Destroy()
	end
	m.Parent = folder
	local l3, h3 = box()
	local s3 = h3 - l3
	table.insert(report, string.format("%s : %d parties, %d ailes, %.0fx%.0fx%.0f", m.Name, #m:GetChildren(), #wings, s3.X, s3.Y, s3.Z))
end
return table.concat(report, "\n")
