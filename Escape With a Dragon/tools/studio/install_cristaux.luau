--!nocheck
-- Audit avant lancement (F137) : deux cristaux à facettes, créés dans Studio (mode Édition) sans aucun fichier à importer.
-- Rangés dans ServerStorage.Monde9Meshes.Cristaux ; Shared/Util/Build.luau s'en sert à la place des pavés de verre
-- (cristal du collecteur, grappes des bases, cristaux flottants des Rebirths, statue du village).
-- Rejouable : ne refait rien si le dossier existe (le supprimer pour recommencer).
local AssetService = game:GetService("AssetService")
local source = game:GetService("ServerStorage").Monde9Meshes
if source:FindFirstChild("Cristaux") then
	return "cristaux déjà en place"
end

local function publier(em, titre: string): string
	for _ = 1, 8 do
		local ok, r = pcall(function()
			return AssetService:CreatePlatformContentAsync(em, Enum.AssetType.Mesh, { Name = titre })
		end)
		if ok then
			return tostring(r.Uri):match("%d+") :: string
		elseif typeof(r) == "table" and r.Code == "RateLimited" then
			task.wait((r.RetryAfter or 20) + 1)
		elseif typeof(r) == "table" and r.Code == "UploadFailed" and r.Retryable then
			task.wait(3)
		else
			error(if typeof(r) == "table" then r.Code .. " " .. r.Message else tostring(r), 0)
		end
	end
	error("trop d'essais", 0)
end

-- bas : pointe du bas (nil : base plate, plantée dans le sol) ; rayons un peu inégaux, comme une vraie pierre
local INEGAL = { 0.5, 0.45, 0.49, 0.44, 0.5, 0.46 }
local function cristal(bas: Vector3?, yBas: number, rBas: number, yHaut: number, haut: Vector3)
	local em = AssetService:CreateEditableMesh({ FixedSize = false })
	local pos, A, B = {}, {}, {}
	local function sommet(p: Vector3): number
		local id = em:AddVertex(p)
		pos[id] = p
		return id
	end
	for k = 1, 6 do
		local a = (k - 1) * math.pi / 3
		local r = INEGAL[k]
		A[k] = sommet(Vector3.new(math.cos(a) * r * rBas, yBas + (k % 2) * 0.03, math.sin(a) * r * rBas))
		B[k] = sommet(Vector3.new(math.cos(a) * r, yHaut + (k % 3) * 0.045, math.sin(a) * r))
	end
	local h, b = sommet(haut), sommet(bas or Vector3.new(0, yBas, 0))
	local milieu = Vector3.new(0, (yBas + yHaut) / 2, 0)
	local function face(i: number, j: number, k: number, clarte: number)
		local p, q, s = pos[i], pos[j], pos[k]
		local n = (q - p):Cross(s - p)
		if n:Dot((p + q + s) / 3 - milieu) < 0 then -- toujours vers l'extérieur
			j, k = k, j
			n = -n
		end
		local f = em:AddTriangle(i, j, k)
		local ni = em:AddNormal(n.Unit)
		em:SetFaceNormals(f, { ni, ni, ni })
		local c = em:AddColor(Color3.new(clarte, clarte, clarte), 1)
		em:SetFaceColors(f, { c, c, c })
	end
	for k = 1, 6 do
		local s = k % 6 + 1
		local clarte = if k % 2 == 0 then 0.78 else 0.94 -- une facette sur deux plus sombre : l'arête se lit de loin
		face(A[k], A[s], B[s], clarte)
		face(A[k], B[s], B[k], clarte)
		face(B[k], B[s], h, math.min(1, clarte + 0.08))
		face(A[k], A[s], b, clarte - 0.1)
	end
	return em
end

local dossier = Instance.new("Folder")
dossier.Name = "Cristaux"
for nom, em in
	{
		Double = cristal(Vector3.new(0.03, -0.5, -0.02), -0.14, 0.86, 0.12, Vector3.new(-0.04, 0.5, 0.05)),
		Pointe = cristal(nil, -0.5, 0.8, 0.14, Vector3.new(0.06, 0.5, -0.04)),
	}
do
	local p = AssetService:CreateMeshPartAsync(
		Content.fromUri("rbxassetid://" .. publier(em, "Decor Cristal " .. nom)),
		{ CollisionFidelity = Enum.CollisionFidelity.Box, RenderFidelity = Enum.RenderFidelity.Performance }
	)
	p.Name = nom
	p.Anchored = true
	p.Parent = dossier
	em:Destroy()
end
dossier.Parent = source
return #dossier:GetChildren() .. " cristaux"
