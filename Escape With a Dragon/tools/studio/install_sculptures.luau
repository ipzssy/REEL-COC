--!strict
-- V315 (2026-12-19) : installe les sculptures Blender (blender/scripts/sculptures_v315.py) dans
-- ReplicatedStorage.Assets.Decor.<Nom> de la place OUVERTE (mode Édition), puis l'enregistrer. Ids : blender/ASSET_IDS.md.
-- Pivot : centre de la base posée au sol, avant (-Z Roblox) = direction du centre vers les yeux (tête) ou vers la
-- pointe du talon (griffe), calculée ici : aucune hypothèse sur les axes de l'export FBX.
local SCULPTURES = {
	{ nom = "TeteDragon", id = 83451179238337, avant = "Yeux" },
	{ nom = "Griffe", id = 125243464502037, avant = "Griffe" },
}

local assets = game:GetService("ReplicatedStorage"):FindFirstChild("Assets") or Instance.new("Folder")
assets.Name = "Assets"
assets.Parent = game:GetService("ReplicatedStorage")
local decor = assets:FindFirstChild("Decor") or Instance.new("Folder")
decor.Name = "Decor"
decor.Parent = assets

local rapport = {}
for _, s in SCULPTURES do
	local m = game:GetObjects("rbxassetid://" .. s.id)[1] :: Model
	assert(m and m:IsA("Model"), s.nom .. " : pas un Model")
	local parts: { MeshPart } = {}
	for _, d in m:GetDescendants() do
		if d:IsA("MeshPart") then
			d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch = true, false, false, false
			table.insert(parts, d)
		end
	end
	-- Boîte englobante calculée dans le MONDE : les MeshPart importées sont tournées, un PrimaryPart (ou
	-- GetBoundingBox, orienté selon lui) fausserait le haut et l'avant (erreur vue en jeu le 2026-12-19).
	m.PrimaryPart = nil
	local lo, hi = Vector3.one * math.huge, -Vector3.one * math.huge
	for _, p in parts do
		local h = p.Size / 2
		for _, sx in { -1, 1 } do
			for _, sy in { -1, 1 } do
				for _, sz in { -1, 1 } do
					local c = p.CFrame:PointToWorldSpace(Vector3.new(sx * h.X, sy * h.Y, sz * h.Z))
					lo, hi = lo:Min(c), hi:Max(c)
				end
			end
		end
	end
	local centre = (lo + hi) / 2
	local repere: BasePart? = nil
	for _, p in parts do
		if string.find(p.Name, s.avant, 1, true) then
			repere = p
		end
	end
	assert(repere, s.nom .. " : partie " .. s.avant .. " introuvable")
	local cible = (repere :: BasePart).Position -- yeux / talon : tous deux en avant du centre du modèle
	local d = Vector3.new(cible.X - centre.X, 0, cible.Z - centre.Z)
	if d.Magnitude < 0.01 then
		d = Vector3.new(0, 0, -1)
	end
	local sol = Vector3.new(centre.X, lo.Y, centre.Z)
	m.WorldPivot = CFrame.lookAt(sol, sol + d.Unit)
	m:PivotTo(CFrame.new())
	m.Name = s.nom
	local old = decor:FindFirstChild(s.nom)
	if old then
		old:Destroy()
	end
	m.Parent = decor
	local noms = {}
	for _, p in parts do
		table.insert(noms, p.Name .. "(" .. #p.MeshId .. ")")
	end
	table.insert(rapport, s.nom .. " taille " .. tostring(hi - lo) .. " parties " .. table.concat(noms, ","))
end
return table.concat(rapport, "\n")
