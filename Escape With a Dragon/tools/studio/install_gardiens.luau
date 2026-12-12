-- Phase 9, lot 3 : installe les 12 gardiens exclusifs V2 (blender/scripts/monde9/export_gardiens.py) dans
-- ReplicatedStorage.Assets.Gardiens.Gardien<n>. Mode Édition (execute_luau), puis enregistrer le lieu.
-- Ré-exécutable. Identifiants : blender/ASSET_IDS.md (section « Gardiens V2 »).
--
-- Chaque modèle : Corps (PrimaryPart, texture de couleur cuite), AileG/AileD (animées par GuardianFx autour de
-- l'attachement « Charniere »), Lueur_<hex> (Neon de la couleur indiquée). Tête vers -Z, pivot au sol sous le corps.

local RS = game:GetService("ReplicatedStorage")

-- export à l'échelle 0,25 : aucune pièce ne dépasse 2048 unités à l'import (sinon Roblox la réduit seule)
-- V4 : sans couleurs de sommets (Roblox les multipliait par la texture : modèles 3 à 5 fois trop sombres), tête et
-- mâchoire séparées (articulées), lueurs rattachées à leur pièce (LueurTete, LueurAileG...).
local IDS: { { model: number, color: number } } = {
	{ model = 98792655865764, color = 79011289147632 },
	{ model = 114133539220348, color = 119436121519578 },
	{ model = 120162760325886, color = 122752093617564 },
	{ model = 102864780084012, color = 127106462888755 },
	{ model = 92128396845930, color = 136930000435502 },
	{ model = 129314355188768, color = 114495063466336 },
	{ model = 71537261060207, color = 71579576536020 },
	{ model = 115783597306014, color = 74222990372094 },
	{ model = 92182206617756, color = 75090193550965 },
	{ model = 138966488550817, color = 120151717721530 },
	{ model = 84024641171034, color = 105388148786599 },
	{ model = 75457768125355, color = 119035225228776 },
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
	local tete: MeshPart? = nil
	local machoire: MeshPart? = nil
	for _, d in m:GetDescendants() do
		if d:IsA("MeshPart") then
			d.Anchored = true
			d.CanCollide = false
			d.CanQuery = false
			d.CanTouch = false
			d.CastShadow = true
			d.DoubleSided = false
			local owner, hex = string.match(d.Name, "^Lueur(%a*)_(%x%x%x%x%x%x)")
			if hex then
				d.Name = "Lueur" .. owner -- « Lueur » (corps) ou « LueurTete », « LueurAileG »...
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
				elseif d.Name == "Tete" then
					tete = d
				elseif d.Name == "Machoire" then
					machoire = d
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
	-- tête : pivote à l'arrière du crâne (jonction du cou), à mi-hauteur ; mâchoire : arrière, haut de la mâchoire
	local function hingeAt(p: BasePart?, fy: number)
		if p then
			local a = Instance.new("Attachment")
			a.Name = "Charniere"
			a.Parent = p
			a.WorldPosition = Vector3.new(p.Position.X, p.Position.Y + p.Size.Y * fy, p.Position.Z + p.Size.Z * 0.4)
		end
	end
	hingeAt(tete, 0)
	hingeAt(machoire, 0.45)
	m:SetAttribute("Exclusif", true)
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
			"%s : %d parties, %d ailes, tête %s, %.0fx%.0fx%.0f",
			m.Name,
			#m:GetChildren(),
			#wings,
			tostring(tete ~= nil),
			s3.X,
			s3.Y,
			s3.Z
		)
	)
end
return table.concat(report, "\n")
