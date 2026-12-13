--!strict
-- CQ V6 lot 2 (carte) : décor des maquettes V2 exporté de Blender (blender/scripts/monde9/export_monde9.py).
-- VISUEL UNIQUEMENT : ancré, sans collision, sans requête, sans contact. Le sol, les murs et les nids de jeu restent
-- ceux de WorldBuilder (rendus invisibles, collisions conservées) : aucune trajectoire de joueur ni de gardien changée.
-- Retour arrière : retirer le biome de GameConfig.Monde9.Biomes (l'ancien habillage est archivé, pas supprimé).
local AssetService = game:GetService("AssetService")
local ServerStorage = game:GetService("ServerStorage")

local Shared = game.ReplicatedStorage.Shared
local GameConfig = require(Shared.Config.GameConfig)
local Assets = require(script.Parent.Monde9Assets)

local Monde9 = {}

type Placement = { t: string, cf: { number }, size: { number } }
type Unique = { t: string, class: { any }, cf: { number }, size: { number } }
type Light = { pos: { number }, color: string, energy: number }
type BiomeData = {
	templates: { [string]: { class: { any }, tris: number } },
	placements: { Placement },
	uniques: { Unique },
	lights: { Light },
}

local function dataOf(index: number): BiomeData?
	local folder = script.Parent:FindFirstChild("Monde9Data")
	local mod = folder and folder:FindFirstChild(string.format("Biome%02d", index))
	if not mod or not mod:IsA("ModuleScript") then
		return nil
	end
	return (require :: any)(mod) :: BiomeData
end

-- Tous les maillages du biome sont-ils téléversés ? Sinon on ne touche à rien (pas de décor à moitié posé).
function Monde9.missing(index: number): { string }
	local miss = {}
	local d = dataOf(index)
	if not d then
		return { "données absentes" }
	end
	for name in d.templates do
		if not Assets[index .. "/" .. name] then
			table.insert(miss, name)
		end
	end
	for _, u in d.uniques do
		if not Assets[index .. "/" .. u.t] then
			table.insert(miss, u.t)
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
	elseif kind == "water" then
		p.Material = Enum.Material.Glass
		p.Color = Color3.fromHex(class[2] :: string)
		p.Transparency = 0.35
		p.CastShadow = false
	end
end

local function cframe(t: { number }): CFrame
	return CFrame.new(t[1], t[2], t[3], t[4], t[5], t[6], t[7], t[8], t[9], t[10], t[11], t[12])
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
			end
		end
	end
	for _, p in model:GetChildren() do
		if p:IsA("BasePart") and p.Name:match("^Nid%d$") then
			p.Transparency = 1 -- nid décoré de la maquette à la même place
		end
	end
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
		warn(
			string.format(
				"[Monde9] biome %d : %d maillage(s) non téléversé(s), ancien décor conservé",
				index,
				#miss
			)
		)
		return false
	end
	local base: { [string]: MeshPart? } = {}
	local function mesh(name: string): MeshPart?
		if not base[name] then
			local id = Assets[index .. "/" .. name]
			local ok, mp = pcall(function()
				return (AssetService :: any):CreateMeshPartAsync("rbxassetid://" .. id)
			end)
			if not ok or not mp then
				warn(string.format("[Monde9] biome %d : maillage %s illisible (%s)", index, name, tostring(mp)))
				return nil
			end
			base[name] = mp
		end
		return base[name]
	end
	local folder = Instance.new("Folder")
	folder.Name = "Monde9"
	local count = 0
	for _, p in d.placements do
		local src = mesh(p.t)
		if src then
			local part = src:Clone()
			part.Name = p.t
			local size = Vector3.new(p.size[1], p.size[2], p.size[3])
			part.Size = size
			part.CFrame = cframe(p.cf)
			style(part, d.templates[p.t].class, size)
			part.Parent = folder
			count += 1
		end
	end
	for _, u in d.uniques do
		local src = mesh(u.t)
		if src then
			local part = src:Clone()
			part.Name = u.t
			local size = Vector3.new(u.size[1], u.size[2], u.size[3])
			part.Size = size
			part.CFrame = cframe(u.cf)
			style(part, u.class, size)
			part.Parent = folder
			count += 1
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
		a.WorldPosition = Vector3.new(l.pos[1], l.pos[2], l.pos[3])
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
