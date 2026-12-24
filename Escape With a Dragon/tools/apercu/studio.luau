--!nocheck
-- Lot 23 : remplace, hors Studio (Lune), ce que les scripts tools/studio/install_*.luau demandent à Studio : maillages
-- modifiables, publication, ApplyMesh. Les VRAIS scripts de retouche tournent ainsi sur les maquettes de Blender
-- (build/mailles/biomeN.json, écrites par tools/apercu/mailles.py) ; rien n'est publié, rien n'est modifié dans la place.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")
local serde = require("@lune/serde")
local V3, C3 = roblox.Vector3, roblox.Color3
local ECH = 0.411 -- studs du jeu par unité de maillage importé (mesuré dans Studio)

-- modèles : échelle, encombrement et déplacement, non émulés par Lune (encombrement dans les axes du monde)
local CF = roblox.CFrame
local function bornesModele(self)
	local mn, mx = V3.new(1e9, 1e9, 1e9), V3.new(-1e9, -1e9, -1e9)
	for _, d in self:GetDescendants() do
		if d:IsA("BasePart") then
			for i = 0, 7 do
				local coin = V3.new(i % 2 - 0.5, math.floor(i / 2) % 2 - 0.5, math.floor(i / 4) - 0.5)
				local w = d.CFrame * (d.Size * coin)
				mn, mx = mn:Min(w), mx:Max(w)
			end
		end
	end
	if mn.X > mx.X then
		return CF.new(), V3.new(0, 0, 0)
	end
	return CF.new((mn + mx) / 2), mx - mn
end
local function pivotDe(self)
	if self.PrimaryPart then
		return self.PrimaryPart.CFrame
	end
	local ok, p = pcall(function()
		return self.WorldPivot
	end)
	return if ok and p then p else (bornesModele(self))
end
roblox.implementMethod("Model", "GetScale", function()
	return 1
end)
roblox.implementMethod("Model", "GetPivot", pivotDe)
roblox.implementMethod("Model", "GetBoundingBox", bornesModele)
roblox.implementMethod("Model", "ScaleTo", function(self, k)
	local pivot = pivotDe(self)
	for _, d in self:GetDescendants() do
		if d:IsA("BasePart") then
			local rel = pivot:ToObjectSpace(d.CFrame)
			d.CFrame = pivot * CF.new(rel.Position * k) * (rel - rel.Position)
			d.Size = d.Size * k
		end
	end
end)
roblox.implementMethod("Model", "PivotTo", function(self, cf)
	local d0 = cf * pivotDe(self):Inverse()
	for _, d in self:GetDescendants() do
		if d:IsA("BasePart") then
			d.CFrame = d0 * d.CFrame
		end
	end
	self.WorldPivot = cf
end)

local Banc = { mailles = {}, compte = 0 }

-- maillage modifiable : mêmes méthodes que l'EditableMesh de Roblox, pour ce qu'en utilisent les scripts
local M = {}
M.__index = M
local function vide()
	return setmetatable({ pos = {}, faces = {}, cols = {}, nors = {}, ns = 0, nf = 0, nc = 0, nn = 0 }, M)
end
Banc.vide = vide
function M:AddVertex(p)
	self.ns += 1
	self.pos[self.ns] = p
	return self.ns
end
function M:AddTriangle(a, b, c)
	assert(self.pos[a] and self.pos[b] and self.pos[c], "sommet absent")
	self.nf += 1
	self.faces[self.nf] = { a, b, c }
	return self.nf
end
function M:AddNormal(n)
	self.nn += 1
	self.nors[self.nn] = n
	return self.nn
end
function M:AddColor(c)
	self.nc += 1
	self.cols[self.nc] = c
	return self.nc
end
function M:SetFaceNormals(f, l)
	self.faces[f].n = table.clone(l)
end
function M:SetFaceColors(f, l)
	self.faces[f].c = table.clone(l)
end
function M:GetFaceVertices(f)
	local q = self.faces[f]
	return { q[1], q[2], q[3] }
end
function M:GetFaceColors(f)
	local c = self.faces[f].c
	return c and table.clone(c) or nil
end
function M:GetVertices()
	local l = {}
	for i = 1, self.ns do
		if self.pos[i] then
			table.insert(l, i)
		end
	end
	return l
end
function M:GetFaces()
	local l = {}
	for i = 1, self.nf do
		if self.faces[i] then
			table.insert(l, i)
		end
	end
	return l
end
function M:GetColors()
	local l = {}
	for i = 1, self.nc do
		if self.cols[i] then
			table.insert(l, i)
		end
	end
	return l
end
function M:GetColor(id)
	return self.cols[id]
end
function M:SetColor(id, c)
	self.cols[id] = c
end
function M:GetPosition(id)
	return self.pos[id]
end
function M:SetPosition(id, p)
	assert(self.pos[id], "sommet absent")
	self.pos[id] = p
end
function M:RemoveFace(f)
	assert(self.faces[f], "face absente")
	self.faces[f] = nil
end
function M:BatchGetValues(ids)
	local l = {}
	for i, id in ids do
		l[i] = self.pos[id]
	end
	return l
end
function M:BatchGetFaceAttributes(quoi, faces)
	local l = {}
	for i, f in faces do
		local q = self.faces[f]
		l[i] = if quoi == "Vertex" then { q[1], q[2], q[3] } elseif quoi == "Color" then q.c else q.n
	end
	return l
end
function M:RemoveUnused()
	local vus = {}
	for _, q in self.faces do
		vus[q[1]], vus[q[2]], vus[q[3]] = true, true, true
	end
	for i = 1, self.ns do
		if not vus[i] then
			self.pos[i] = nil
		end
	end
end
function M:Destroy() end
function M:copie()
	local n = vide()
	n.ns, n.nf, n.nc, n.nn = self.ns, self.nf, self.nc, self.nn
	n.pos, n.cols, n.nors = table.clone(self.pos), table.clone(self.cols), table.clone(self.nors)
	for i, q in self.faces do
		n.faces[i] = { q[1], q[2], q[3], c = q.c, n = q.n }
	end
	return n
end
function M:bornes()
	local mn, mx = V3.new(1e9, 1e9, 1e9), V3.new(-1e9, -1e9, -1e9)
	for _, q in self.faces do
		for k = 1, 3 do
			mn, mx = mn:Min(self.pos[q[k]]), mx:Max(self.pos[q[k]])
		end
	end
	return mn, mx
end

local function ranger(em)
	Banc.compte += 1
	Banc.mailles[tostring(Banc.compte)] = em
	return tostring(Banc.compte)
end
-- MeshPart dont le maillage est rangé dans le banc (attributs Maille et TailleMaille, gardés par Clone)
local function piece(nom, id)
	local p = roblox.Instance.new("MeshPart")
	p.Name = nom
	local mn, mx = Banc.mailles[id]:bornes()
	p:SetAttribute("Maille", id)
	p:SetAttribute("TailleMaille", mx - mn)
	p.Size = mx - mn
	return p
end
Banc.piece = piece
roblox.implementMethod("MeshPart", "ApplyMesh", function(self, autre)
	self:SetAttribute("Maille", autre:GetAttribute("Maille"))
	self:SetAttribute("TailleMaille", autre:GetAttribute("TailleMaille"))
end)

local AssetService = {}
function AssetService:CreateEditableMeshAsync(id)
	return Banc.mailles[id]:copie()
end
function AssetService:CreateEditableMesh()
	return vide()
end
function AssetService:CreatePlatformContentAsync(em)
	return { Uri = "rbxassetid://" .. ranger(em:copie()) }
end
function AssetService:CreateMeshPartAsync(id)
	return piece("MeshPart", id)
end

-- biomes des maquettes, rangés comme dans la place : ServerStorage.Monde9Meshes.BiomeNN.<pièce>
function Banc.charger(game, sources)
	local racine = game:GetService("ServerStorage"):FindFirstChild("Monde9Meshes")
	racine:SetAttribute("Endroit", true)
	for _, b in sources do
		local d = serde.decode("json", fs.readFile("build/mailles/biome" .. b .. ".json"))
		local dossier = roblox.Instance.new("Folder")
		dossier.Name = string.format("Biome%02d", b)
		dossier.Parent = racine
		for nom, m in d do
			local em = vide()
			for i = 1, #m.v, 3 do
				em:AddVertex(V3.new(m.v[i] / ECH, m.v[i + 1] / ECH, m.v[i + 2] / ECH))
			end
			for _, c in m.p do
				em:AddColor(C3.new(c[1], c[2], c[3]))
			end
			for i = 1, #m.f, 3 do
				local f = em:AddTriangle(m.f[i], m.f[i + 1], m.f[i + 2])
				em:SetFaceColors(f, { m.c[i], m.c[i + 1], m.c[i + 2] })
			end
			piece(nom, ranger(em)).Parent = dossier
		end
	end
	return racine
end

-- lance un script de tools/studio dans cet environnement ; remplacements = { { texte exact, nouveau }, ... }
function Banc.lancer(game, chemin, remplacements, exiger)
	local src = fs.readFile(chemin)
	for _, r in remplacements or {} do
		local a, b = src:find(r[1], 1, true)
		assert(a, chemin .. " : texte introuvable : " .. r[1])
		src = src:sub(1, a - 1) .. r[2] .. src:sub(b + 1)
	end
	src = src:gsub('game:GetService%("AssetService"%)', "AssetServiceFactice")
		:gsub("%.MeshContent", ':GetAttribute("Maille")')
		:gsub("%.MeshSize", ':GetAttribute("TailleMaille")')
		:gsub("%.MeshId", ':GetAttribute("Maille")')
		:gsub("%f[%w]p%.CollisionFidelity", "nil")
		:gsub("%f[%w]p%.RenderFidelity", "nil")
	local env = setmetatable({
		AssetServiceFactice = AssetService,
		game = game,
		workspace = game.Workspace,
		Content = {
			fromUri = function(u)
				return u:match("%d+")
			end,
		},
		Random = {
			new = function(graine)
				local s = graine or 1
				local function suivant(_, a, b)
					s = (s * 1103515245 + 12345) % 2147483648
					return (a or 0) + s / 2147483648 * ((b or 1) - (a or 0))
				end
				return {
					NextNumber = suivant,
					NextInteger = function(_, a, b)
						return math.floor(suivant(nil, a, b + 1))
					end,
				}
			end,
		},
		task = {
			wait = function()
				return 0
			end,
			spawn = function(f, ...)
				f(...)
			end,
		},
		require = exiger,
		typeof = roblox.typeof or typeof,
		_G = { BANC = true },
	}, {})
	-- Lune ignore la métatable d'un environnement : tout est recopié
	for k, v in roblox do
		env[k] = env[k] or v
	end
	for _, k in
		{
			"math",
			"string",
			"table",
			"print",
			"pairs",
			"ipairs",
			"tostring",
			"tonumber",
			"type",
			"setmetatable",
			"pcall",
		}
	do
		env[k] = getfenv(1)[k]
	end
	for _, k in { "error", "select", "next", "assert", "os", "unpack", "getmetatable", "utf8", "bit32" } do
		env[k] = getfenv(1)[k]
	end
	env.Enum = setmetatable({
		MeshAttribute = { Vertex = "Vertex", Color = "Color", Normal = "Normal", UV = "UV" },
		AssetType = { Mesh = "Mesh" },
		CollisionFidelity = { Box = "Box", Default = "Default" },
		RenderFidelity = { Performance = "Performance", Automatic = "Automatic", Precise = "Precise" },
	}, {
		__index = function(_, k)
			return roblox.Enum[k]
		end,
	})
	return luau.load(luau.compile(src), { debugName = chemin:match("[^/]+$"), environment = env })()
end

return Banc
