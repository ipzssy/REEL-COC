--!strict
-- CQ V6 lot 2 (carte) : décor des maquettes V2 exporté de Blender (blender/scripts/monde9/export_monde9.py).
-- VISUEL UNIQUEMENT : ancré, sans collision, sans requête, sans contact. Le sol, les murs et les nids de jeu restent
-- ceux de WorldBuilder (rendus invisibles, collisions conservées) : aucune trajectoire de joueur ni de gardien changée.
-- Retour arrière : retirer le biome de GameConfig.Monde9.Biomes (l'ancien habillage est archivé, pas supprimé).
local CollectionService = game:GetService("CollectionService")
local ServerStorage = game:GetService("ServerStorage")

local Shared = game.ReplicatedStorage.Shared
local GameConfig = require(Shared.Config.GameConfig)
local Layout = require(Shared.Config.Layout)

local Monde9 = {}

-- Maillages : un Model par biome téléversé une fois (Biome<ii>_Tout.fbx, ids dans World/Monde9Assets), importé dans
-- ServerStorage.Monde9Meshes.Biome<ii> (MeshParts nommés comme les pièces) et enregistré avec la place.
-- lod : 0 jamais masqué ; 1 modèle complet ; 2 version allégée ; 3 petit modèle (Monde9Lod, côté client)
type Part = { k: number, cf: CFrame, size: Vector3, lod: number }
type Light = { pos: Vector3, color: string, energy: number }
type BiomeData = { names: { { any } }, parts: { Part }, lights: { Light } }

local function numbers(line: string): { number }
	local t = {}
	for w in line:gmatch("%S+") do
		table.insert(t, tonumber(w) or 0)
	end
	return t
end

local function dataOf(index: number): BiomeData?
	local folder = script.Parent:FindFirstChild("Monde9Data")
	local mod = folder and folder:FindFirstChild(string.format("Biome%02d", index))
	if not mod or not mod:IsA("ModuleScript") then
		return nil
	end
	local raw = (require :: any)(mod)
	local parts: { Part } = {}
	for line in (raw.parts :: string):gmatch("[^\n]+") do
		local t = numbers(line)
		if #t == 16 or #t == 17 then
			table.insert(parts, {
				k = t[1],
				cf = CFrame.new(t[2], t[3], t[4], t[5], t[6], t[7], t[8], t[9], t[10], t[11], t[12], t[13]),
				size = Vector3.new(t[14], t[15], t[16]),
				lod = t[17] or 0,
			})
		end
	end
	local lights: { Light } = {}
	for line in (raw.lights :: string):gmatch("[^\n]+") do
		local w = string.split(line, " ")
		if #w == 5 then
			table.insert(lights, {
				pos = Vector3.new(tonumber(w[1]) or 0, tonumber(w[2]) or 0, tonumber(w[3]) or 0),
				color = w[4],
				energy = tonumber(w[5]) or 0,
			})
		end
	end
	return { names = raw.names, parts = parts, lights = lights }
end

local function meshFolder(index: number): Instance?
	local root = ServerStorage:FindFirstChild("Monde9Meshes")
	return root and root:FindFirstChild(string.format("Biome%02d", index))
end

-- Tous les maillages du biome sont-ils importés ? Sinon on ne touche à rien (pas de décor à moitié posé).
function Monde9.missing(index: number): { string }
	local d = dataOf(index)
	if not d then
		return { "données absentes" }
	end
	local f = meshFolder(index)
	local miss = {}
	for _, n in d.names do
		local m = f and f:FindFirstChild(n[1], true)
		if not (m and m:IsA("MeshPart")) then
			table.insert(miss, n[1])
		end
	end
	return miss
end

local function style(p: MeshPart, class: { any }, size: Vector3)
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Massless = true
	p.Material = Enum.Material.SmoothPlastic
	p.Color = Color3.new(1, 1, 1) -- couleurs par sommet du maillage
	-- ombres seulement pour les grands éléments (coût de rendu)
	p.CastShadow = size.Magnitude > 12
	local kind = class[1]
	if kind == "glow" then
		p.Material = Enum.Material.Neon
		p.Color = Color3.fromHex(class[2] :: string)
		p.CastShadow = false
		if p.Name:find("Aurore", 1, true) then
			p.Transparency = 0.7 -- CQ V7 : opaque, l'aurore du biome 5 paraissait une plaque plate vue des biomes voisins
		end
	elseif kind == "water" then
		p.Material = Enum.Material.Glass
		p.Color = Color3.fromHex(class[2] :: string)
		p.Transparency = 0.35
		p.CastShadow = false
	end
end

-- Range d'une PointLight depuis l'énergie Blender (W) : approximation PROVISOIRE, à régler à l'image dans Studio.
local function range(energy: number): number
	return math.clamp(math.sqrt(energy) / 3, 8, 40)
end

-- Cache l'ancien visuel du biome (collisions et attributs conservés) et archive l'habillage prototype.
local function retire(model: Model, index: number)
	for _, name in { "Sol", "Chemin", "Falaise", "Porte" } do
		for _, p in model:GetChildren() do
			if p.Name == name and p:IsA("BasePart") then
				p.Transparency = 1
				-- l'ancien titre flottant de la porte doublerait le panneau sculpté de la maquette
				for _, g in p:GetChildren() do
					if g:IsA("BillboardGui") or g:IsA("SurfaceGui") then
						(g :: any).Enabled = false
					end
				end
			end
		end
	end
	for _, p in model:GetChildren() do
		if p:IsA("BasePart") and p.Name:match("^Nid%d$") then
			p.Transparency = 1 -- nid décoré de la maquette à la même place
		end
	end
	-- relief prototype en Terrain Roblox (crêtes de WorldAmbience, buttes de BiomeDressing) : remplacé par les falaises
	-- de la maquette. Effacé seulement sur l'emprise exacte du biome (village et autres biomes intacts) ; les murs
	-- de collision restent les pièces « Falaise » invisibles.
	local c = Layout.biomeCenter(index)
	workspace.Terrain:FillBlock(
		CFrame.new(c.X, 100, c.Z),
		Vector3.new(Layout.BiomeWidth + 700, 300, Layout.BiomeLength),
		Enum.Material.Air
	)
	local old = model:FindFirstChild("Habillage")
	if old then
		local arch = ServerStorage:FindFirstChild("ArchivesDecor") or Instance.new("Folder")
		arch.Name = "ArchivesDecor"
		arch.Parent = ServerStorage
		old.Name = string.format("Biome%02d_Habillage", index)
		old.Parent = arch
	end
end

function Monde9.apply(model: Model, index: number): boolean
	if not table.find(GameConfig.Monde9.Biomes, index) then
		return false
	end
	local d = dataOf(index)
	local miss = Monde9.missing(index)
	if not d or #miss > 0 then
		warn(string.format("[Monde9] biome %d : %d maillage(s) absent(s), ancien décor conservé", index, #miss))
		return false
	end
	local f = meshFolder(index) :: Instance
	local folder = Instance.new("Folder")
	folder.Name = "Monde9"
	local count = 0
	for _, p in d.parts do
		local n = d.names[p.k]
		local src = f:FindFirstChild(n[1], true) :: MeshPart
		local part = src:Clone()
		part.Name = n[1]
		part.Size = p.size
		part.CFrame = p.cf
		style(part, { n[2], n[3], n[4] }, p.size)
		if p.lod > 0 then
			part:SetAttribute("M9Lod", p.lod)
			CollectionService:AddTag(part, "M9Lod")
			if p.lod == 2 then
				part.CastShadow = false -- version lointaine : ombre invisible à cette distance
			end
		end
		part.Parent = folder
		count += 1
		if count % 200 == 0 then
			task.wait()
		end
	end
	-- lumières de la maquette (nombre plafonné pour les performances)
	local holder = Instance.new("Part")
	holder.Name = "Lumieres"
	holder.Anchored = true
	holder.CanCollide = false
	holder.CanQuery = false
	holder.CanTouch = false
	holder.Transparency = 1
	holder.Size = Vector3.one
	holder.CFrame = model:GetPivot()
	holder.Parent = folder
	for k, l in d.lights do
		if k > GameConfig.Monde9.MaxLightsPerBiome then
			break
		end
		local a = Instance.new("Attachment")
		a.WorldPosition = l.pos
		a.Parent = holder
		local pl = Instance.new("PointLight")
		pl.Color = Color3.fromHex(l.color)
		pl.Range = range(l.energy)
		pl.Brightness = 1.2
		pl.Shadows = false
		pl.Parent = a
	end
	retire(model, index)
	folder.Parent = model
	model:SetAttribute("Monde9", count)
	return true
end

return Monde9
