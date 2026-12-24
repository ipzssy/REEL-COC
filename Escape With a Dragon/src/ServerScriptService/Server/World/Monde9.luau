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
local Catalog = require(Shared.Catalog)
local Build = require(Shared.Util.Build)
local Sculptures = require(script.Parent.Sculptures)
local Complements = require(script.Parent.Monde9Complements)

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

-- Audit (F54) : biome sans maquette habillé du décor recoloré d'un autre biome (GameConfig.Monde9.Variantes), ou nil.
type Variante = { Source: number, Teinte: { number }, Lueur: string, Lueurs: { [string]: string } }
local function variante(index: number): Variante?
	return ((GameConfig.Monde9 :: any).Variantes or {})[index]
end

-- Un décor modelé est-il prévu pour ce biome (sa maquette ou une variante) ?
function Monde9.prevu(index: number): boolean
	return table.find(GameConfig.Monde9.Biomes, index) ~= nil or variante(index) ~= nil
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
	-- lot 23 : ces cristaux-là étaient restés en néon plat (barres lumineuses sans facettes)
	"Seuil8",
	"cristal_bleu",
	"conducteur",
	"eclats_sol",
	"glow_ff99e6", -- couronne de cristaux des nids du biome 8
}
local function isCrystal(name: string): boolean
	for _, k in CRYSTAL do
		if name:find(k, 1, true) then
			return true
		end
	end
	return false
end

-- Audit (F78, F79) : maillages remis à l'endroit par tools/studio/install_monde9_endroit.luau, qui règle aussi l'affichage
-- double face pièce par pièce (surfaces ouvertes seulement).
local function aLEndroit(): boolean
	local r = ServerStorage:FindFirstChild("Monde9Meshes")
	return r ~= nil and r:GetAttribute("Endroit") == true
end

-- Audit (F80) : l'export de Blender perd la transparence des matières lumineuses, tout devenait un néon opaque (écume des
-- cascades en blocs blancs aveuglants, rayons du palais solaire en rideau jaune). Réglée ici d'après le nom de la pièce ;
-- mat = matière ordinaire au lieu du néon.
local VOILES: { { nom: string, transparence: number, mat: boolean? } } = {
	{ nom = "_glow_f9fcff$", transparence = 0.12, mat = true }, -- écume
	{ nom = "_glow_f5faff$", transparence = 0.78, mat = true }, -- embrun
	{ nom = "^U_Cascade.*_glow_f3fbff$", transparence = 0.45 }, -- filets d'eau et ondes
	{ nom = "^U_PalaisSolaire_glow_fff2c0$", transparence = 0.9 }, -- rayons
	{ nom = "Aurore", transparence = 0.85 }, -- CQ V9 : voile léger (Monde9Fx l'efface hors du biome 5)
	{ nom = "U_Fissures", transparence = 0.6 }, -- CQ V9 : fissures du biome 6 trop agressives (traits rouges vifs)
	-- lot 23 : chutes des îles volantes (blocs bleus aveuglants), halo des nids électriques, cœur du temple céleste
	{ nom = "^[ML]_ile.*_glow_c2ecff$", transparence = 0.55 },
	{ nom = "^U_Nid7_.*_glow_dff3ff$", transparence = 0.65 },
	{ nom = "^U_Temple_glow_ffe69f$", transparence = 0.35 },
}
-- Audit (F84) : le néon de Roblox rougit les couleurs. La lave orange de la maquette s'affichait rouge pur.
local NEON: { [string]: string } = { ff5a14 = "ffa028" }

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
	if p:IsA("MeshPart") and not aLEndroit() and not p.Name:find("^U_Terrain") then
		(p :: any).DoubleSided = true -- anciens maillages, importés à l'envers : sinon ils paraissent creux
	end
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
		p.Color = Color3.fromHex(NEON[class[2]] or class[2] :: string)
		p.CastShadow = false
		for _, v in VOILES do
			if p.Name:find(v.nom) then
				p.Transparency = v.transparence
				if v.mat then
					p.Material = Enum.Material.SmoothPlastic
				end
				break
			end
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
-- CQ V10 : le relief est désormais creusé dans Blender sous l'eau et la lave (cq10.creuse) ; le relèvement provisoire du
-- CQ V9 (eau +2,3, lave +2,0) n'a plus lieu d'être.
-- Lot 23 : la coque des nids de cristal montait à 8,4 studs et cachait l'œuf.
local LIFT: { [string]: number } = { U_GeodeNid = -3 }
-- Lot 23 : l'eau du marais était une grille de carrés de 3 studs, au bord en dents de scie, posée 0,35 stud au-dessus du
-- chemin. Un simple plan un peu plus bas par côté : la berge creusée dans le relief dessine la rive.
local EAU_MARAIS = -0.15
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
-- famille d'une pièce répétée : « M_pylone_glow_6ad0ff » et « L_pylone_vc » -> « pylone »
local function famille(name: string): string?
	local f = name:match("^[ML]_(.+)$")
	return if f then (f:gsub("_glow_%x+$", ""):gsub("_vc$", ""):gsub("_verre$", "")) else nil
end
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
	local c = Layout.biomeCenter(index)
	local function distance(x: number, z: number): number
		return Vector3.new(pos.X - x, 0, pos.Z - z).Magnitude
	end
	-- lot 23 : un champignon géant poussait dans le gardien (biomes 2, 4 et 10), un rocher volant dans le nid perché
	local np = Layout.NidPercheLocal
	if name:find("champi", 1, true) and distance(62, c.Z - 19) < 16 then
		return true
	elseif name:find("roc_flottant", 1, true) and distance(np.X, c.Z + np.Z) < 24 then
		return true
	end
	if not name:lower():find("colonne", 1, true) then
		return false
	end
	local spots = {
		Vector3.new(-62, 0, c.Z + 70),
		Vector3.new(62, 0, c.Z),
		Vector3.new(-62, 0, c.Z - 70),
		Vector3.new(62, 0, c.Z - 19), -- gardien au repos
	}
	for _, s in spots do
		if distance(s.X, s.Z) < 16 then
			return true
		end
	end
	return false
end

-- Lot 23 : pieds des décors reposés sur le relief (World/PiedsBiomes, généré par tools/pieds_monde9.py). Clé : rang de la
-- pièce dans les données de sa maquette.
type Pied = { action: string, valeur: number }
local function piedsDe(source: number): { [number]: Pied }
	local mod = script.Parent:FindFirstChild("PiedsBiomes")
	local pieds: { [number]: Pied } = {}
	local brut = if mod and mod:IsA("ModuleScript") then (require :: any)(mod)[source] else nil
	if brut then
		for rang, action, valeur in (brut :: string):gmatch("(%d+)(%a)([%d%.]*)") do
			pieds[tonumber(rang) :: number] = { action = action :: string, valeur = tonumber(valeur) or 0 }
		end
	end
	return pieds
end

-- Lot 23 : réglages propres à un biome (couleur multipliée par celles du maillage)
local REGLAGES: { { biome: number, nom: string, couleur: Color3, transparence: number? } } = {
	{ biome = 9, nom = "^U_Terrain9_vc$", couleur = Color3.fromRGB(226, 230, 241) }, -- sol blanc aveuglant en plein jour
	{ biome = 12, nom = "nuage", couleur = Color3.new(0.8, 0.76, 1), transparence = 0.2 }, -- boules bleu nuit opaques
}

-- Range d'une PointLight depuis l'énergie Blender (W) : approximation PROVISOIRE, à régler à l'image dans Studio.
local function range(energy: number): number
	return math.clamp(math.sqrt(energy) / 3, 8, 40)
end

-- Blocs prototypes posés par WorldBuilder.decor, enfants directs du biome : rangés dès que le décor modelé est là.
-- CQ V9 : « Cristal » (pylônes jaunes du biome 7, cristaux des biomes 5 et 8). Audit avant lancement : restaient encore
-- visibles 24 champignons (biome 4), 22 rochers et coulées (biome 6) et 15 nuages-boules (biome 9).
local PROTOTYPES: { [string]: boolean } = {
	Cristal = true,
	Monolithe = true,
	Pied = true,
	Chapeau = true,
	Coulee = true,
	Roche = true,
	Nuage = true,
	Tronc = true,
	Feuillage = true,
	Cactus = true,
}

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
	-- blocs prototypes encore visibles au milieu du décor de la maquette : archivés (pas supprimés), comme l'ancien
	-- habillage
	for _, p in model:GetChildren() do
		if p:IsA("BasePart") and PROTOTYPES[p.Name] then
			local arch = ServerStorage:FindFirstChild("ArchivesDecor") or Instance.new("Folder")
			arch.Name = "ArchivesDecor"
			arch.Parent = ServerStorage
			p.Name = string.format("Biome%02d_%s", index, p.Name)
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
	-- lot 23 : au bout du monde, les dernières boules de ces crêtes dépassaient encore de 14 studs
	local bout = if index == Layout.BiomeCount then 40 else 0
	workspace.Terrain:FillBlock(
		CFrame.new(c.X, 100, c.Z - bout / 2),
		Vector3.new(Layout.BiomeWidth + 700, 300, Layout.BiomeLength + bout),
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
function Monde9.berges(model: Model, index: number, source: number?)
	local mod = script.Parent:FindFirstChild("BergesBiomes")
	if not mod or not mod:IsA("ModuleScript") then
		return
	end
	local data = ((require :: any)(mod) :: { [number]: { gauche: { number }, droite: { number } } })[source or index]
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

-- Audit (F44) : plaque gravée d'un panneau de porte. Visible du côté -Z de `cf`. fond = false : texte seul (le panneau
-- sculpté de la maquette sert de fond).
local function plaque(parent: Instance, nom: string, texte: string, cf: CFrame, fond: boolean)
	local p = Instance.new("Part")
	p.Name = nom
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Material = Enum.Material.SmoothPlastic
	p.Color = Color3.fromRGB(38, 28, 66)
	p.Transparency = if fond then 0 else 1
	p.Size = Vector3.new(46, 7.2, 0.3)
	p.CFrame = cf
	local g = Instance.new("SurfaceGui")
	g.Name = "Gravure"
	g.Face = Enum.NormalId.Front
	g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	g.PixelsPerStud = 20
	g.LightInfluence = 0.15
	g.MaxDistance = 260 -- une face gravée reste dessinée même si la pièce est masquée de loin (Monde9Lod)
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Size = UDim2.fromScale(0.86, 0.62)
	t.Position = UDim2.fromScale(0.07, 0.19)
	t.Font = Enum.Font.FredokaOne
	t.TextScaled = true
	t.TextColor3 = Color3.fromRGB(255, 251, 243)
	t.Text = texte
	local s = Instance.new("UIStroke")
	s.Thickness = 4
	s.Color = Color3.fromRGB(24, 14, 46)
	s.Parent = t
	t.Parent = g
	g.Parent = p
	p:SetAttribute("M9Lod", 4)
	CollectionService:AddTag(p, "M9Lod")
	p.Parent = parent
end

-- Audit (F44) : l'arche de blocs du village occupait exactement la place du seuil sculpté du biome 1 et le cachait
-- (son titre était de plus coupé par la poutre). Masquée, pas supprimée, quand le seuil sculpté est posé.
local function retireArcheVillage(model: Model)
	local zone = model.Parent
	local racine = zone and zone.Parent
	local village = racine and racine:FindFirstChild("Village")
	if not village then
		return
	end
	for _, p in village:GetChildren() do
		if p:IsA("BasePart") and p.Name:match("^Arche_[GDH]") then
			p.Transparency = 1
			p.CanCollide = false
			p.CanQuery = false
			for _, g in p:GetChildren() do
				if g:IsA("BillboardGui") then
					g.Enabled = false
				end
			end
		end
	end
end

-- Audit : la clé de voûte du seuil 1 n'était qu'un cube rose au néon. Deux bustes de dragon en marbre, cornes d'or, sont
-- posés dos à dos au sommet de l'arche (l'un regarde le village, l'autre la prairie) ; yeux de la lueur rose d'origine.
local function clefDeVoute(parent: Instance, at: Vector3, lueur: string)
	for _, a in { 0, math.pi } do
		Sculptures.poser(
			parent,
			"TeteDragon",
			CFrame.new(at + Vector3.new(0, 2.8, 0)) * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, -3),
			17,
			{
				Tete = { couleur = Color3.fromRGB(232, 222, 200), matiere = Enum.Material.Marble },
				Cornes = { couleur = Color3.fromRGB(250, 205, 100), matiere = Enum.Material.Foil },
				Yeux = { couleur = Color3.fromHex(lueur), matiere = Enum.Material.Neon },
			}
		)
	end
end

-- Lot 23 : la membrane entière des ailes de Fulgurion et d'Abyssal était un néon uni (en jeu : un aplat rose ou cyan) ;
-- voile translucide, où l'aile et ses os se lisent
local VOILES_AILES: { [string]: Color3 } = {
	Gardien7 = Color3.fromRGB(64, 138, 232),
	Gardien11 = Color3.fromRGB(90, 42, 176),
}
-- Audit (F78) : les maillages des gardiens ont été importés retournés, on voyait l'intérieur vide de leur corps et de
-- leurs ailes. Roblox dessine maintenant leurs deux faces (aucun coût mesurable). Appelé par WorldBuilder.build.
function Monde9.facesPleines(racine: Instance?)
	if not racine then
		return
	end
	for _, p in racine:GetDescendants() do
		if p:IsA("MeshPart") then
			(p :: any).DoubleSided = true
		end
	end
	for nom, couleur in VOILES_AILES do
		local gardien = racine:FindFirstChild(nom)
		local membres: { Instance } = if gardien then gardien:GetChildren() else {}
		for _, p in membres do
			if p:IsA("BasePart") and p.Name:find("^LueurAile") then
				p.Material = Enum.Material.SmoothPlastic
				p.Color = couleur
				p.Transparency = 0.35
				p.CastShadow = false
			end
		end
	end
	-- lot 23 : le joyau du poitrail d'Auréon n'était qu'une boule blanche lumineuse
	local aureon = racine:FindFirstChild("Gardien9")
	local joyau = aureon and aureon:FindFirstChild("Lueur")
	if joyau and joyau:IsA("BasePart") and joyau.Material == Enum.Material.Neon then
		joyau.Material = Enum.Material.Foil
		joyau.Color = Color3.fromRGB(242, 193, 74)
		joyau.Size *= 0.6
	end
end

-- Audit (F8) : le piton du nid perché était un empilement de cubes, remplacé par une strate des falaises redimensionnée.
-- Lot 23 : cette strate a une plaque rectangulaire et des bosses au sommet, qui traversaient le nid, et elle est plus étroite
-- que lui. Piton taillé exprès (forme « Piton », tools/studio/install_formes.luau) : même place, même hauteur, sommet plat qui
-- porte tout le nid, teinte des roches du biome. Un cylindre invisible porte les collisions.
local PITON = Vector3.new(24, 33, 22) -- strate de secours, si la forme n'est pas installée
local ROCHES = { "929293", "6d6c55", "bf7e4b", "5f5c4f", "88b8d8", "4a383c", "3a3f5a", "4f4075", "e1dbe8" }
function Monde9.piton(model: Model, index: number)
	local va = variante(index)
	local source = if va then va.Source else index
	local f = meshFolder(source)
	local src = f and f:FindFirstChild(string.format("M_strate%d_0_vc", source), true)
	local piton = model:FindFirstChild("PitonNidPerche")
	if not piton or not src or not src:IsA("MeshPart") then
		return -- maillage absent : les cubes d'origine restent
	end
	for _, p in piton:GetChildren() do
		if p.Name == "Plateforme" and p:IsA("BasePart") then
			p.Transparency = 1 -- garde une surface d'atterrissage parfaitement plate sous le nid
		else
			p:Destroy()
		end
	end
	local np = Layout.NidPercheLocal
	local pied = Layout.biomeCenter(index) + Vector3.new(np.X, 0, np.Z)
	local tour = CFrame.Angles(0, index * 2.4, 0)
	local roc = Color3.fromHex(ROCHES[source])
	if va then
		roc = Color3.new(roc.R * va.Teinte[1], roc.G * va.Teinte[2], roc.B * va.Teinte[3])
	end
	local taille = np.Y + 4 -- enfoncé de 4 studs, sommet au ras de la plateforme
	if
		not Build.forme(
			piton,
			"Roche",
			"Piton",
			Vector3.one * taille,
			CFrame.new(pied - Vector3.new(0, 4.05, 0)) * tour,
			roc
		)
	then
		local roche = src:Clone()
		roche.Name = "Roche"
		roche.Size = PITON
		roche.CFrame = CFrame.new(pied + Vector3.new(0, PITON.Y / 2 - 2, 0)) * tour
		style(roche, { "vc" }, PITON)
		if va then
			roche.Color = Color3.new(va.Teinte[1], va.Teinte[2], va.Teinte[3])
		end
		roche.Parent = piton
	end
	local corps = Instance.new("Part")
	corps.Name = "Corps"
	corps.Shape = Enum.PartType.Cylinder
	corps.Anchored = true
	corps.Transparency = 1
	corps.CastShadow = false
	corps.Size = Vector3.new(np.Y - 1, 22, 22)
	corps.CFrame = CFrame.new(pied + Vector3.new(0, (np.Y - 1) / 2, 0)) * CFrame.Angles(0, 0, math.pi / 2)
	corps.Parent = piton
end

-- Audit (F59) : là où deux reliefs voisins n'ont pas la même hauteur, on voyait la mer sous la colline d'à côté. Parois de
-- roche fabriquées une fois dans Studio (tools/studio/install_monde9_retouches.luau), absentes = rien n'est posé.
local function coutures(folder: Instance, index: number): number
	local racine = ServerStorage:FindFirstChild("Monde9Meshes")
	local dossier = racine and racine:FindFirstChild("Coutures")
	local poses = 0
	for _, cote in { "E", "O" } do
		local src = dossier and dossier:FindFirstChild(string.format("Couture_%02d_%s", index, cote))
		local centre = src and src:GetAttribute("Centre")
		if src and src:IsA("MeshPart") and typeof(centre) == "Vector3" then
			local paroi = src:Clone()
			style(paroi, { "vc" }, paroi.Size)
			paroi.CFrame = CFrame.new(centre)
			paroi.Parent = folder
			poses += 1
		end
	end
	if index == 7 then
		-- le lit de lave est creusé jusqu'au bord du biome 6 : marche de 1,6 stud ouverte sur la mer
		local marche = Instance.new("Part")
		marche.Name = "Couture_07_Lit"
		marche.Size = Vector3.new(66, 2.6, 0.8)
		style(marche :: any, { "vc" }, marche.Size)
		marche.Color = Color3.fromRGB(56, 48, 66)
		marche.CFrame = CFrame.new(-69, -1.4, -1760.2)
		marche.Parent = folder
		poses += 1
	end
	return poses
end

-- Audit (F81) : l'étang du sanctuaire englouti était un disque vert opaque qui flottait au-dessus de sa rive, sous dix
-- boules blanches (la brume, transparente dans Blender). Même eau que le reste du marais.
local function etang(folder: Instance, z: number, couleur: string)
	local e = Instance.new("Part")
	e.Name = "EtangSanctuaire"
	e.Shape = Enum.PartType.Cylinder
	-- plus à l'est : le sol descend avant x = 104, le bord du disque y flottait ; lot 23 : nappe mince (la tranche d'un stud
	-- se voyait tout autour), rive de rochers et de roseaux dans Monde9Complements
	e.Size = Vector3.new(0.3, 48, 48)
	e.CFrame = CFrame.new(130, 1.1, z) * CFrame.Angles(0, 0, math.pi / 2)
	style(e :: any, { "water", couleur }, e.Size)
	e:SetAttribute("M9Lod", 4)
	CollectionService:AddTag(e, "M9Lod")
	e.Parent = folder
end

-- « Royaume du néant » → « ROYAUME DU NÉANT » (string.upper ignore les lettres accentuées)
local ACCENTS = {
	["é"] = "É",
	["è"] = "È",
	["ê"] = "Ê",
	["à"] = "À",
	["â"] = "Â",
	["î"] = "Î",
	["ô"] = "Ô",
	["û"] = "Û",
	["ç"] = "Ç",
}
local function capitales(texte: string): string
	return (texte:upper():gsub(utf8.charpattern, ACCENTS))
end

function Monde9.apply(model: Model, index: number): boolean
	if not Monde9.prevu(index) then
		return false
	end
	local va = variante(index)
	local source = if va then va.Source else index
	local d = dataOf(source)
	local miss = Monde9.missing(source)
	if not d or #miss > 0 then
		warn(string.format("[Monde9] biome %d : %d maillage(s) absent(s), ancien décor conservé", index, #miss))
		return false
	end
	local f = meshFolder(source) :: Instance
	local folder = Instance.new("Folder")
	folder.Name = "Monde9"
	-- les 12 biomes ont la même disposition : le décor d'un autre biome se pose par simple décalage
	local centre = Layout.biomeCenter(index)
	local decalage = centre - Layout.biomeCenter(source)
	local np, n2 = Layout.NidPercheLocal, Layout.nestLocal(2)
	local perche = Vector3.new(np.X - n2.X, np.Y - 0.6, np.Z - n2.Z) -- -0,6 : œuf au même niveau dans le nid qu'au sol
	local function lueur(hex: string): string
		return if va then va.Lueurs[hex] or va.Lueur else hex
	end
	local count, retires = 0, 0
	local pieds = piedsDe(source)
	-- un décor retiré l'est en entier : la boule lumineuse d'un pylône ou l'or d'une colonne restait seule en l'air
	local absents: { [string]: { Vector3 } } = {}
	for rang, p in d.parts do
		local nom = d.names[p.k][1] :: string
		local pied = pieds[rang]
		if (pied and pied.action == "x") or blocksGameplay(nom, p.cf.Position, source, p.size) then
			local fam = famille(nom)
			if fam then
				absents[fam] = absents[fam] or {}
				table.insert(absents[fam], p.cf.Position)
			end
		end
	end
	local function absent(nom: string, pos: Vector3): boolean
		local fam = famille(nom)
		local places: { Vector3 } = if fam and absents[fam] then absents[fam] else {}
		for _, q in places do
			if Vector3.new(q.X - pos.X, 0, q.Z - pos.Z).Magnitude < 4 then
				return true
			end
		end
		return false
	end
	for rang, p in d.parts do
		local n = d.names[p.k]
		local nom = n[1] :: string
		if va and nom:find("^U_Txt") then
			continue -- nom du biome d'origine : le vrai nom est gravé plus bas
		end
		if blocksGameplay(nom, p.cf.Position, source, p.size) or absent(nom, p.cf.Position) then
			retires += 1
			continue
		end
		if nom == "U_Seuil1_glow_ff8fd0" and Sculptures.disponible("TeteDragon") then
			clefDeVoute(folder, p.cf.Position + decalage, n[3] :: string)
			continue
		end
		-- lot 23 : copie sans couleur propre des lueurs vertes et jaunes, qui faussaient les teintes des biomes 10 et 11
		-- (tools/studio/install_monde9_lot23.luau)
		local src = (va and f:FindFirstChild(nom .. "_blanc", true) or f:FindFirstChild(nom, true)) :: MeshPart
		local part: MeshPart = src:Clone()
		part.Name = nom
		local taille = p.size
		local cf = p.cf + decalage + Vector3.new(0, lift(nom), 0)
		if nom:find("^U_Terrain") then
			-- audit (F59) : relief de 258 studs centré à +1 pour un biome de 260 : fente de 2 studs sur le vide entre deux
			-- biomes. Étiré de moins de 1 % et recentré : les reliefs se rejoignent.
			taille = Vector3.new(taille.X, taille.Y, Layout.BiomeLength + 0.4)
			cf = CFrame.new(cf.X, cf.Y, centre.Z) * cf.Rotation
		elseif nom:find("^U_Txt") then
			-- lot 23 : lettres épaisses d'un demi-stud ; de biais, leur tranche doublait chaque titre de porte
			taille = Vector3.new(taille.X, taille.Y, 0.08)
			cf *= CFrame.new(0, 0, -0.15)
		elseif nom:find("^U_GeodeNid") then
			-- lot 23 : l'ouverture de ces coquilles de cristal regardait la falaise ; tournée vers le chemin
			local nid = CFrame.new(63 * math.sign(cf.X), 0, centre.Z + 70 * math.round((cf.Z - centre.Z) / 70))
			cf = nid * CFrame.Angles(0, math.rad(122), 0) * nid:Inverse() * cf
		elseif nom:find("^U_EauMarais") then
			part = Instance.new("Part") :: any
			part.Name = nom
			taille = Vector3.new(66.2, 0.06, 212)
			cf = CFrame.new(math.sign(cf.X) * 69.4, EAU_MARAIS, centre.Z - 0.5)
		elseif nom:find("nenuphars", 1, true) then
			-- lot 23 : posés au fond du marais depuis que son lit est creusé, on ne les voyait plus
			cf += Vector3.new(0, math.max(0, EAU_MARAIS + taille.Y / 2 - 0.03 - cf.Y), 0)
		elseif nom == "U_Temple_glow_ffe69f" then
			taille *= 0.56
		end
		local pied = pieds[rang]
		if pied and pied.action == "e" then
			taille += Vector3.new(0, pied.valeur, 0) -- pile de roche allongée vers le bas : son sommet ne bouge pas
			cf -= Vector3.new(0, pied.valeur / 2, 0)
		elseif pied then
			cf -= Vector3.new(0, pied.valeur, 0)
		end
		part.Size = taille
		part.CFrame = cf
		style(part, { n[2], if n[3] then lueur(n[3]) else nil, n[4] }, taille)
		if va and (n[2] == "vc" or n[2] == "verre") then
			part.Color = Color3.new(va.Teinte[1], va.Teinte[2], va.Teinte[3]) -- multiplie les couleurs par sommet
		end
		if nom:find("^U_Txt") then
			part.Color = Color3.fromRGB(235, 230, 220) -- blanc plein : le néon débordait des lettres
		end
		for _, r in REGLAGES do
			if r.biome == index and nom:find(r.nom) then
				part.Color = r.couleur
				part.Transparency = r.transparence or part.Transparency
			end
		end
		if p.lod > 0 then
			part:SetAttribute("M9Lod", p.lod)
			CollectionService:AddTag(part, "M9Lod")
			if p.lod == 2 then
				part.CastShadow = false -- version lointaine : ombre invisible à cette distance
			end
		end
		part.Parent = folder
		if nom:find("^U_Nid%d+_1_") then
			-- audit (F8) : le nid perché n'avait aucun décor (œuf posé sur un disque) : copie du nid sculpté du biome
			local haut = part:Clone()
			haut.CFrame = cf + perche
			haut:SetAttribute("Perche", true)
			haut.Parent = folder
			count += 1
		end
		count += 1
		if count % 200 == 0 then
			task.wait()
		end
	end
	count += coutures(folder, index)
	count += Complements.poser(folder, f, index, source, centre, style :: any, if va then va.Teinte else nil)
	if source == 4 then
		etang(folder, centre.Z + 75, lueur("3f8974"))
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
	local posees = 0
	for _, l in d.lights do
		local place = l.pos + decalage
		if math.abs(place.Z - centre.Z) > Layout.BiomeLength / 2 + 15 then
			continue -- lumière de la maquette restée à l'origine, hors de ce biome
		end
		-- audit F197 : les lumières ignorées comptaient dans le plafond ; la porte ou la grotte restait sans la sienne
		posees += 1
		if posees > GameConfig.Monde9.MaxLightsPerBiome then
			break
		end
		local a = Instance.new("Attachment")
		a.Parent = holder -- AVANT WorldPosition : sans parent, l'attache oublie la place de son support et part au loin
		a.WorldPosition = place
		local pl = Instance.new("PointLight")
		pl.Color = Color3.fromHex(lueur(l.color))
		pl.Range = range(l.energy)
		pl.Brightness = 1.2
		pl.Shadows = false
		pl.Parent = a
	end
	-- audit (F44) : vu depuis les biomes, le dos des panneaux n'était qu'un rectangle lumineux vide ; il indique
	-- maintenant le chemin du retour, le liseré lumineux de la maquette servant de cadre
	local porte = centre.Z + Layout.BiomeLength / 2
	plaque(
		folder,
		"PanneauRetour",
		if index == 1 then "VILLAGE" else "VERS LE VILLAGE",
		CFrame.new(0, 31, porte - 0.3),
		true
	)
	if va then
		plaque(
			folder,
			"PanneauNom",
			string.format("%d. %s", index, capitales(Catalog.Biomes[index].name)), -- comme les panneaux sculptés 2 à 9
			CFrame.new(0, 31, porte + 2.3) * CFrame.Angles(0, math.pi, 0),
			false
		)
	end
	retire(model, index)
	berges(model, index, source)
	if index == 1 then
		retireArcheVillage(model)
	end
	folder:SetAttribute("DecorRetire", retires) -- CQ V10 final : décors non posés devant nids et gardien
	folder.Parent = model
	model:SetAttribute("Monde9", count)
	return true
end

return Monde9
