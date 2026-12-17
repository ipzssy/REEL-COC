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

-- Cristaux (biomes 7-8) rendus en verre coloré au lieu du Néon : voir style().
local CRYSTAL = {
	"geode",
	"prismes",
	"cristal_titan",
	"ArcheCristal",
	"GeodeNid",
	"GrotteGeode",
	"Cathedrale",
	"CoteGrotte",
	"Miroir8",
}
local function isCrystal(name: string): boolean
	for _, k in CRYSTAL do
		if name:find(k, 1, true) then
			return true
		end
	end
	return false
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
	-- CQ V10 : les pièces fines (U_Passerelle, U_SolChemin*) ont RenderFidelity = Precise, réglé à l'import en mode
	-- Édition dans ServerStorage.Monde9Meshes (propriété non modifiable par un script en jeu).
	local kind = class[1]
	if kind == "glow" and isCrystal(p.Name) then
		-- CQ V9 : un cristal entier en Néon devenait une silhouette lumineuse sans facettes. Verre coloré : facettes
		-- ombrées et reflets conservés ; la lueur vient des lumières ponctuelles du biome. PROVISOIRE (réglé à l'image).
		local c = Color3.fromHex(class[2] :: string)
		local h, sat, v = c:ToHSV()
		p.Material = Enum.Material.Glass
		-- CQ V10 lot 2 : moins de surexposition (cristaux du biome 8 presque blancs) : teinte plus saturée, plus sombre,
		-- reflet réduit pour que les facettes et les nuances se lisent.
		p.Color = Color3.fromHSV(h, math.min(1, sat * 1.25 + 0.12), v * 0.72)
		p.Transparency = 0.12
		p.Reflectance = 0.08
		p.CastShadow = false
	elseif kind == "glow" then
		p.Material = Enum.Material.Neon
		p.Color = Color3.fromHex(class[2] :: string)
		p.CastShadow = false
		if p.Name:find("Aurore", 1, true) then
			p.Transparency = 0.85 -- CQ V9 : voile léger (Monde9Fx l'efface hors du biome 5)
		elseif p.Name:find("U_Fissures", 1, true) then
			p.Transparency = 0.45 -- CQ V9 : fissures du biome 6 trop agressives (traits rouges vifs)
		elseif p.Name:find("U_PalaisSolaire_glow_fff2c0", 1, true) then
			p.Transparency = 0.65 -- CQ V9 : faisceau jaune du palais surexposé
		end
	elseif kind == "verre" then
		-- CQ V10 : cristaux de glace à facettes (couleurs par sommet : bleus, blancs, cyan) en verre légèrement
		-- transparent. PROVISOIRE : si Roblox n'affiche pas les couleurs par sommet sur le verre, repasser en
		-- SmoothPlastic + Transparency (réglé à l'image dans Studio).
		p.Material = Enum.Material.Glass
		p.Transparency = 0.18
		p.Reflectance = 0.12
		p.CastShadow = false
	elseif kind == "water" then
		p.Material = Enum.Material.Glass
		p.Color = Color3.fromHex(class[2] :: string)
		p.Transparency = 0.22 -- CQ V10 lot 2 : eau du marais plus présente (était 0,35). PROVISOIRE (à l'image)
		p.Reflectance = 0.18
		p.CastShadow = false
	end
end

-- CQ V9 : l'eau du marais (biome 4) et la rivière de lave (biome 6) étaient sous le relief des bords (mesuré dans
-- Studio : relief à 1,9-2,3 studs, eau à 0,3). Relevées au-dessus, en attendant de creuser le relief dans Blender.
-- Visuel seulement (pièces sans collision). PROVISOIRE.
-- CQ V10 : vide. Le relief est désormais creusé dans Blender sous l'eau et la lave (cq10.creuse) ; le relèvement
-- provisoire du CQ V9 (eau +2,3, lave +2,0) n'a plus lieu d'être. Table gardée pour d'éventuels réglages à l'image.
local LIFT: { [string]: number } = {}
local function lift(name: string): number
	for prefix, dy in LIFT do
		if name:sub(1, #prefix) == prefix then
			return dy
		end
	end
	return 0
end

-- CQ V9 : colonnes décoratives qui traversaient le gardien ou un nid (biome 9). Une colonne posée à moins de
-- 16 studs (horizontalement) d'un nid ou de la place du gardien n'est pas posée.
-- CQ V10 final : un grand décor (≥ 10 studs de haut) posé entre le chemin et un nid ou la place du gardien
-- (même côté, à moins de 14 studs en profondeur) cachait le gardien (géodes du biome 8, nuage du biome 9).
-- Le sol, le chemin, l'eau, la lave, les nids et les falaises restent toujours posés.
local GARDER =
	{ "terrain", "sol", "chemin", "passerelle", "nid", "eau", "lave", "cote", "falaise", "bordure", "palais" }
local function hidesSpot(name: string, pos: Vector3, size: Vector3, index: number): boolean
	if size.Y < 10 then
		return false
	end
	local low = name:lower()
	for _, k in GARDER do
		if low:find(k, 1, true) then
			return false
		end
	end
	local c = Layout.biomeCenter(index)
	for _, s in
		{
			Vector3.new(-62, 0, c.Z + 70),
			Vector3.new(62, 0, c.Z),
			Vector3.new(-62, 0, c.Z - 70),
			Vector3.new(62, 0, c.Z - 19),
		}
	do
		local memeCote = pos.X * s.X > 0
		if memeCote and math.abs(pos.X) >= 20 and math.abs(pos.X) <= 70 and math.abs(pos.Z - s.Z) < 14 then
			return true
		end
	end
	return false
end

local function blocksGameplay(name: string, pos: Vector3, index: number, size: Vector3?): boolean
	if size and hidesSpot(name, pos, size, index) then
		return true
	end
	if not name:lower():find("colonne", 1, true) then
		return false
	end
	local c = Layout.biomeCenter(index)
	local spots = {
		Vector3.new(-62, 0, c.Z + 70),
		Vector3.new(62, 0, c.Z),
		Vector3.new(-62, 0, c.Z - 70),
		Vector3.new(62, 0, c.Z - 19), -- gardien au repos
	}
	for _, s in spots do
		if Vector3.new(pos.X - s.X, 0, pos.Z - s.Z).Magnitude < 16 then
			return true
		end
	end
	return false
end

-- Range d'une PointLight depuis l'énergie Blender (W) : approximation PROVISOIRE, à régler à l'image dans Studio.
local function range(energy: number): number
	return math.clamp(math.sqrt(energy) / 3, 8, 40)
end

-- Cache l'ancien visuel du biome (collisions et attributs conservés) et archive l'habillage prototype.
local function retire(model: Model, index: number)
	for _, name in { "Sol", "Chemin", "Falaise", "Porte", "PortePilier" } do
		for _, p in model:GetChildren() do
			if p.Name == name and p:IsA("BasePart") then
				p.Transparency = 1
				if name == "PortePilier" then
					-- le seuil sculpté de la maquette (Seuil<i>) a ses propres piliers, sans collision : un pilier
					-- invisible mais solide serait un obstacle fantôme
					p.CanCollide = false
					p.CanQuery = false
				end
				-- l'ancien titre flottant de la porte doublerait le panneau sculpté de la maquette
				for _, g in p:GetChildren() do
					if g:IsA("BillboardGui") or g:IsA("SurfaceGui") then
						(g :: any).Enabled = false
					end
				end
			end
		end
	end
	-- CQ V9 : blocs prototypes « Cristal » (pylônes jaunes du biome 7, cristaux des biomes 5 et 8) encore visibles
	-- au milieu du décor de la maquette : archivés (pas supprimés), comme l'ancien habillage.
	for _, p in model:GetChildren() do
		if p:IsA("BasePart") and p.Name == "Cristal" then
			local arch = ServerStorage:FindFirstChild("ArchivesDecor") or Instance.new("Folder")
			arch.Name = "ArchivesDecor"
			arch.Parent = ServerStorage
			p.Name = string.format("Biome%02d_Cristal", index)
			p.Parent = arch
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

-- Corrections du propriétaire (2026-12-16) : le relief visuel de la maquette remonte entre |x| = 92 et la falaise
-- (|x| = 100) alors que le sol de collision reste plat (y = 0) : on s'enfonçait de 1 à 8 studs dans la pente, et
-- les décors posés sur elle semblaient flotter. Rampes de collision invisibles (coins) qui suivent la pente mesurée
-- (World/BergesBiomes, généré par tools/berges_monde9.py), par tronçons de 10 studs. Rien n'est posé sur le chemin
-- ni près des nids (|x| ≥ 93). Seulement si le décor Monde9 du biome est réellement posé.
local BERGE_SEG = 10
local BERGE_X0, BERGE_X1 = 93, 100
function Monde9.berges(model: Model, index: number)
	local mod = script.Parent:FindFirstChild("BergesBiomes")
	if not mod or not mod:IsA("ModuleScript") then
		return
	end
	local data = ((require :: any)(mod) :: { [number]: { gauche: { number }, droite: { number } } })[index]
	if not data then
		return
	end
	local folder = Instance.new("Folder")
	folder.Name = "Berges"
	local top = Layout.biomeCenter(index).Z + Layout.BiomeLength / 2
	local width = BERGE_X1 - BERGE_X0
	for _, side in { -1, 1 } do
		local hs: { number } = if side < 0 then data.gauche else data.droite
		for k, h in ipairs(hs) do
			if h < 0.4 then
				continue
			end
			local z = top - (k - 0.5) * BERGE_SEG
			local center = Vector3.new(side * (BERGE_X0 + width / 2), h / 2, z)
			local w = Instance.new("WedgePart")
			w.Name = "Berge"
			w.Anchored = true
			w.Transparency = 1
			w.CanTouch = false
			w.CastShadow = false
			-- le côté haut d'un coin est à +Z local : on le tourne vers la falaise
			w.Size = Vector3.new(BERGE_SEG + 0.2, h, width)
			w.CFrame = CFrame.lookAt(center, center - Vector3.new(side, 0, 0))
			w.Parent = folder
		end
	end
	folder.Parent = model
end
local berges = Monde9.berges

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
	local count, retires = 0, 0
	for _, p in d.parts do
		local n = d.names[p.k]
		if blocksGameplay(n[1], p.cf.Position, index, p.size) then
			retires += 1
			continue
		end
		local src = f:FindFirstChild(n[1], true) :: MeshPart
		local part = src:Clone()
		part.Name = n[1]
		part.Size = p.size
		part.CFrame = p.cf + Vector3.new(0, lift(n[1]), 0)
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
	berges(model, index)
	folder:SetAttribute("DecorRetire", retires) -- CQ V10 final : décors non posés devant nids et gardien
	folder.Parent = model
	model:SetAttribute("Monde9", count)
	return true
end

return Monde9
