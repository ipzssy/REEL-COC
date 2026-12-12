--!strict
-- Plan de la carte, partagé serveur/client (aucune position n'a besoin d'être répliquée).
-- Axe -Z = vers la zone sauvage. Les 12 biomes sont COLLÉS bout à bout le long de -Z (carte linéaire).
--
--      Z+  [Base 3]   [Base 4]
--          [Base 1] Place [Base 2]
--      Z-  ===== Barrière / entrée sauvage =====
--          | Biome 1 | Biome 2 | ... | Biome 12 |  (vers -Z)

local Layout = {}

Layout.VillageSize = Vector3.new(560, 2, 460)
Layout.PlazaRadius = 46

-- Origine de chaque base (le devant de la base regarde la place centrale).
local function baseCF(x: number, z: number): CFrame
	local pos = Vector3.new(x, 0, z)
	return CFrame.lookAt(pos, Vector3.new(0, 0, z * 0.2))
end
Layout.Bases = {
	baseCF(-170, 60),
	baseCF(170, 60),
	baseCF(-170, 180),
	baseCF(170, 180),
}
Layout.BaseSize = Vector3.new(110, 1, 110)
-- Demi-ouverture de la clôture à l'avant. Le stand de vente occupe le milieu (± 8) : il reste un passage libre de
-- chaque côté, assez large pour une grande monture (CQ phase 7 : à 12, le stand fermait l'entrée des 4 bases).
Layout.GateHalf = 22

-- Positions LOCALES dans une base (X droite, Y haut, -Z = devant vers la place).
Layout.Local = {
	Vortex = Vector3.new(0, 78, 26),
	Funnel = Vector3.new(0, 14, 18),
	FunnelOutlet = Vector3.new(0, 3, 6),
	Collector = Vector3.new(0, 1, -10),
	SellZone = Vector3.new(0, 1, -44),
	UpgradePanel = Vector3.new(-30, 0, -42),
	Spawn = Vector3.new(0, 3, -36),
	Showcase = Vector3.new(30, 0, -38),
}

-- 21 perchoirs de dragons : 3 rangées de 7, en arc à l'arrière de la base.
function Layout.slotLocal(i: number): Vector3
	local row = (i - 1) // 7
	local col = (i - 1) % 7
	local x = (col - 3) * 12.5
	local z = 30 + row * 12 - math.abs(col - 3) * 2
	return Vector3.new(x, 2 + row * 3, z)
end

function Layout.incubatorLocal(i: number): Vector3
	return Vector3.new(-42, 1, 12 - (i - 1) * 11)
end

function Layout.rollLocal(i: number): Vector3
	return Vector3.new(42, 1, 12 - (i - 1) * 11)
end

-- Station de fusion (phase 7) : le long de la clôture gauche, entre le panneau et les incubateurs. Son axe X suit la
-- clôture ; son axe Z regarde l'intérieur de la base (côté caméra et joueur).
Layout.FusionScale = 0.85
function Layout.fusionCFrame(baseIndex: number): CFrame
	return Layout.Bases[baseIndex] * CFrame.new(-44.5, 0.3, -27) * CFrame.Angles(0, math.pi / 2, 0)
end

function Layout.toWorld(baseIndex: number, localPos: Vector3): Vector3
	return Layout.Bases[baseIndex]:PointToWorldSpace(localPos)
end

-- Phase 9 : station d'entraînement de vol, au village, à droite du chemin vers la zone sauvage (zone libre vérifiée).
-- -Z local = le pupitre et l'invite, tournés vers la place centrale.
Layout.TrainingStation = CFrame.new(80, 0, -120) * CFrame.Angles(0, math.pi, 0)

-- Zone sauvage
Layout.WildEntranceZ = -200 -- barrière
Layout.WildSpawn = CFrame.new(0, 4, -185) * CFrame.Angles(0, 0, 0)
Layout.BiomeLength = 260
Layout.BiomeWidth = 200
Layout.PathWidth = 70
Layout.BiomeCount = 12

function Layout.biomeCenter(i: number): Vector3
	return Vector3.new(0, 0, Layout.WildEntranceZ - Layout.BiomeLength * (i - 0.5))
end

-- Index du biome (1..12) contenant une position, 0 si village.
function Layout.biomeAt(pos: Vector3): number
	if pos.Z > Layout.WildEntranceZ then
		return 0
	end
	return math.clamp(math.floor((Layout.WildEntranceZ - pos.Z) / Layout.BiomeLength) + 1, 1, Layout.BiomeCount)
end

-- 3 nids par biome, alternés de part et d'autre du chemin.
function Layout.nestLocal(nestIndex: number): Vector3
	local side = if nestIndex % 2 == 0 then 1 else -1
	local z = (nestIndex - 2) * 70
	return Vector3.new(side * 62, 1, z)
end

return Layout
