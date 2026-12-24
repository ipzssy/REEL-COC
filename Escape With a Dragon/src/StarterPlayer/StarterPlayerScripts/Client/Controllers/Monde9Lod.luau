--!strict
-- CQ V7 (optimisation) : niveaux de détail du décor des maquettes (World/Monde9). Côté client seulement : le serveur,
-- les collisions et le gameplay ne changent pas (le décor n'a aucune collision).
-- Chaque pièce du décor porte l'étiquette « M9Lod » et l'attribut « M9Lod » :
--   1 = modèle répété complet : visible en deçà de decorNear ;
--   2 = sa version allégée (~30 % des triangles) : visible entre decorNear et decorFar ;
--   3 = petit modèle répété sans version allégée : visible en deçà de smallFar ;
--   4 = structure unique (repaire, porte, nids, structure emblématique) : visible en deçà de uniqueFar, soit au moins
--       deux biomes autour du joueur. Le relief n'a pas d'étiquette : jamais masqué (horizon).
-- Distances : GraphicsProfile (PROVISOIRE). Workspace « LodTest » = "off" (Studio) : tout reste complet, pour mesurer.
local CollectionService = game:GetService("CollectionService")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")

local GraphicsProfile = require(script.Parent.GraphicsProfile)
local Layout = require(game.ReplicatedStorage.Shared.Config.Layout)

-- V248 (contrôle qualité : « éléments flottants visibles depuis les bases ») : le relief des biomes (U_Terrain<i>,
-- 841 studs de large) s'arrête net à l'entrée de la zone sauvage, sans face côté village ; vu du village, ce bord
-- est invisible (faces arrière) et les arbres des collines extérieures (|x| jusqu'à 370, y de 30 à 100) semblent
-- flotter dans le ciel. Les biomes ne sont PAS modifiés : seule la caméra située dans le village masque le décor
-- étiqueté posé hors du couloir jouable. Dans la zone sauvage, tout réapparaît (en quelques images).
local HORS_COULOIR = Layout.BiomeWidth / 2 + 20 -- PROVISOIRE : |x| au-delà duquel le décor est masqué depuis le village

local Monde9Lod = {}

type Entry = { part: BasePart, level: number, pos: Vector3, shown: boolean? }

local list: { Entry } = {}
local index: { [Instance]: Entry } = {}
local BATCH = 400 -- pièces examinées par image (≈ 2 400 pièces pour 12 biomes : tour complet en 6 images)

local function add(inst: Instance)
	if index[inst] or not inst:IsA("BasePart") then
		return
	end
	local e: Entry = { part = inst, level = (inst:GetAttribute("M9Lod") :: number?) or 3, pos = inst.Position }
	index[inst] = e
	table.insert(list, e)
end

local function remove(inst: Instance)
	local e = index[inst]
	if not e then
		return
	end
	index[inst] = nil
	local i = table.find(list, e)
	if i then
		list[i] = list[#list]
		list[#list] = nil
	end
end

local function visible(level: number, d: number, p: any): boolean
	if level == 1 then
		return d < p.decorNear
	elseif level == 2 then
		return d >= p.decorNear and d < p.decorFar
	elseif level == 4 then
		return d < p.uniqueFar
	end
	return d < p.smallFar
end

function Monde9Lod.count(): number
	return #list
end

function Monde9Lod.start()
	for _, inst in CollectionService:GetTagged("M9Lod") do
		add(inst)
	end
	CollectionService:GetInstanceAddedSignal("M9Lod"):Connect(add)
	CollectionService:GetInstanceRemovedSignal("M9Lod"):Connect(remove)
	local cursor = 1
	RunService.Heartbeat:Connect(function()
		local n = #list
		if n == 0 then
			return
		end
		local cam = Workspace.CurrentCamera
		if not cam then
			return
		end
		local camPos = cam.CFrame.Position
		local p = GraphicsProfile.get()
		for _ = 1, math.min(BATCH, n) do
			if cursor > n then
				cursor = 1
			end
			local e = list[cursor]
			cursor += 1
			-- distance horizontale : le couloir est long, la hauteur de la caméra ne doit pas tout masquer
			local dx, dz = e.pos.X - camPos.X, e.pos.Z - camPos.Z
			local show = visible(e.level, math.sqrt(dx * dx + dz * dz), p)
			if show and camPos.Z > Layout.WildEntranceZ and math.abs(e.pos.X) > HORS_COULOIR then
				show = false -- caméra au village : collines extérieures des biomes masquées (voir HORS_COULOIR)
			end
			if show ~= e.shown then
				e.shown = show
				-- une pièce entièrement transparente n'est pas dessinée (aucun triangle envoyé au rendu)
				e.part.LocalTransparencyModifier = if show then 0 else 1
				-- le nom gravé d'une porte part avec sa plaque, sinon il resterait seul en l'air
				for _, g in e.part:GetChildren() do
					if g:IsA("SurfaceGui") then
						g.Enabled = show
					end
				end
			end
		end
	end)
end

return Monde9Lod
