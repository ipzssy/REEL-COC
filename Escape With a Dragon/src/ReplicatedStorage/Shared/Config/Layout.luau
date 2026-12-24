--!strict
-- Plan de la carte, partagé serveur/client (aucune position n'a besoin d'être répliquée).
-- Axe -Z = vers la zone sauvage. Les 12 biomes sont COLLÉS bout à bout le long de -Z (carte linéaire).
--
-- Corrections du propriétaire (2026-12-16 nuit) : VILLAGE COMPACT (voir VILLAGE_COMPACT.md). Les 12 biomes, la
-- barrière d'entrée (WildEntranceZ) et leurs dimensions sont INCHANGÉS ; seuls la zone des bases et le village bougent.
--
--      Z+        (réserve du futur Colisée, au nord, hors des murs actuels)
--          [Base 3] →  avenue des classements  ← [Base 4]
--                         ( Place )
--          [Base 1] →     allée principale    ← [Base 2]
--      Z-  ===== Arche / barrière / entrée sauvage (z = -200) =====
--          | Biome 1 | Biome 2 | ... | Biome 12 |  (vers -Z)

local HabitatsVol = require(script.Parent.HabitatsVol)
local ECHELLE = require(script.Parent.EchelleBase)

local Layout = {}

Layout.WildEntranceZ = -200 -- barrière (NE PAS CHANGER : début du biome 1)

-- Place centrale : au milieu des 4 entrées de base (avant : centre (0, 0, 0), rayon 46).
Layout.PlazaCenter = Vector3.new(0, 0, -45)
Layout.PlazaRadius = 40

-- Bases parallèles, face à l'axe central (BASES_MONDE §1.6, option A) : plus aucun chevauchement des parcelles
-- (avant : lookAt(0, 0, z × 0,2) → parcelles 1/3 et 2/4 superposées de 12,4 studs). Écart entre parcelles : 10 studs.
-- Bases compactes (2026-12-18, EchelleBase 0,8) : centres rapprochés pour que l'entrée reste au même endroit (x = ±85) ;
-- chaque nouvelle parcelle tient dans l'ancienne (aucun décor du village ne se retrouve dessus).
Layout.Echelle = ECHELLE
-- V312 (2026-12-19, test joueur) : bases compactes de 84 studs bruts (67 en jeu) ; centres rapprochés de la place
Layout.BaseOffsetX = 85 + 42 * ECHELLE -- centre de parcelle à x = ±118,6 (avant ±129)
Layout.BaseOffsetZ = 50 -- centres à z = place ± 50 (avant ± 60)
local function baseCF(x: number, z: number): CFrame
	local pos = Vector3.new(x, 0, z)
	return CFrame.lookAt(pos, Vector3.new(0, 0, z))
end
Layout.Bases = {
	baseCF(-Layout.BaseOffsetX, Layout.PlazaCenter.Z - Layout.BaseOffsetZ),
	baseCF(Layout.BaseOffsetX, Layout.PlazaCenter.Z - Layout.BaseOffsetZ),
	baseCF(-Layout.BaseOffsetX, Layout.PlazaCenter.Z + Layout.BaseOffsetZ),
	baseCF(Layout.BaseOffsetX, Layout.PlazaCenter.Z + Layout.BaseOffsetZ),
}
Layout.BaseSizeBrut = Vector3.new(84, 1, 84) -- V312 (avant 110 × 110) -- cotes de construction (WorldBuilder), avant réduction
Layout.BaseSize = Layout.BaseSizeBrut * ECHELLE
-- Bande libre devant chaque parcelle (z local de -55 à -88) : station de Force (Local.Entrainement), arrivée des
-- joueurs, futures portes de base. Aucun décor de village n'y est posé.
Layout.FrontReserve = 33

-- Bord nord du village (les parcelles 3/4 s'arrêtent à z = 70) et emprise du village (murs invisibles).
Layout.VillageNorthZ = 80
Layout.VillageSize = Vector3.new(420, 2, Layout.VillageNorthZ - Layout.WildEntranceZ) -- avant 560 × 460
Layout.VillageCenter = Vector3.new(0, 0, (Layout.WildEntranceZ + Layout.VillageNorthZ) / 2)
-- Avenue nord (des classements vers le futur Colisée) : demi-largeur laissée libre sur l'axe central.
Layout.AvenueHalf = 16
-- Réserve du Colisée (PREPARATION/ARENE : emprise 150 × 190 parvis compris, centre proposé). Son corps (±70) passe
-- au nord des parcelles 3/4 ; le parvis (z 53 → 82) prolonge l'avenue. À l'intégration, le mur nord du village
-- est déplacé au-delà (VillageNorthZ) et la prairie de réserve devient le sol de l'arène. Rien n'est posé dedans.
Layout.ColiseeCenter = Vector3.new(0, 0, 180)
Layout.ColiseeReserve = Vector3.new(150, 0, 197) -- x ±75, z de 53 à 250
-- Demi-ouverture de la clôture à l'avant. Le stand de vente occupe le milieu (± 8) : il reste un passage libre de
-- chaque côté, assez large pour une grande monture (CQ phase 7 : à 12, le stand fermait l'entrée des 4 bases).
Layout.GateHalf = 22

-- Positions LOCALES dans une base (X droite, Y haut, -Z = devant vers la place), aux cotes de CONSTRUCTION (brutes).
-- Le jeu lit Layout.Local (mêmes points, réduits de Layout.Echelle) ; seul WorldBuilder lit Layout.LocalBrut.
Layout.LocalBrut = {
	-- V312 (2026-12-19) : disposition compacte (PLAN_REORGANISATION_V312.md). Avant : voir l'historique git.
	-- V318 (2026-12-19, demande du propriétaire) : la tornade est DERRIÈRE la base, à l'extérieur du rempart du fond
	-- (axe du mur à z = 40,9 brut) ; les dragons vont y chercher leurs orbes (Shared/Logic/TrajectoireVol). Avant : (0, 78, 22).
	Vortex = Vector3.new(0, 66, 66),
	-- 2026-12-17 : l'entonnoir doré est supprimé ; ce point est désormais le cristal flottant du collecteur magique,
	-- où plonge la queue de la tornade (VortexFx). FunnelOutlet n'est plus utilisé (gardé pour compatibilité).
	Funnel = Vector3.new(0, 5.5, -7.5),
	-- Bas de la queue de la tornade (2026-12-18, PROVISOIRE) : presque à la verticale sous la tornade (Vortex), au-dessus
	-- des habitats et des vols ; elle ne traverse plus la cour jusqu'au collecteur (vu en jeu le 2026-12-18).
	-- V318 : bout de la queue = point de collecte des dragons, 21 studs bruts derrière le mur, à hauteur de vol (12 en jeu).
	QueueVortex = Vector3.new(0, 15, 62),
	FunnelOutlet = Vector3.new(0, 3, -7.5),
	Collector = Vector3.new(0, 1, -7.5), -- centre de la cour
	SellZone = Vector3.new(16.5, 1, -7.5), -- comptoir juste à droite du collecteur : le trajet des lézards se voit
	UpgradePanel = Vector3.new(-14, 0, -21), -- entre les deux grands panneaux (Client/UI/Pupitres)
	-- V253 (PROVISOIRE) : apparition au bord sud de la cour pavée, rond dégagé de 7 studs, tournée vers l'habitat 1
	-- (BaseService.homeCFrame). Avant : (0, 3, -36), dans l'échoppe de vente (caméra bloquée derrière le comptoir).
	Spawn = Vector3.new(0, 3, -32), -- V312 : juste derrière la porte, entre les deux panneaux
	Showcase = Vector3.new(30, 0, -38),
	-- Corrections du propriétaire (2026-12-16 nuit) : station d'entraînement de FORCE du personnage, juste devant la
	-- base, à gauche de l'entrée (hors clôture). La zone du village doit laisser ~30 studs libres devant chaque base.
	Entrainement = Vector3.new(-34, 0, -72),
}
Layout.Local = {} :: { [string]: Vector3 }
for k, v in Layout.LocalBrut :: any do
	Layout.Local[k] = v * ECHELLE
end
-- Trajets des lézards (cotes de jeu, repère de la base), dans leur ordre d'arrivée, un côté puis l'autre. Chacun a son
-- couloir, de la ligne d'attente (z -12) à la vente (z 1) : aucun n'en croise un autre. Lot 24 (F462, F467) : ils passent
-- entre les cristaux du tapis, l'abreuvoir et les paniers ; les deux premiers attendent devant le collecteur, de part et
-- d'autre de son compteur, et font le tour du bassin (ils traversaient la margelle). Vérifié par tests/basereference.
Layout.CouloirsLezards = { Gauche = { 7.8, 12.7, 17.1, 21.6, 19.4 }, Droite = { 7.6, 11.7, 14.7, 19, 22 } }
Layout.AttenteLezard = 4.3
-- les quatre points de la courbe : attente, deux points de contrôle, vente
function Layout.trajetLezard(i: number): (Vector3, Vector3, Vector3, Vector3)
	local cote, k, rangee = if i % 2 == 0 then -1 else 1, ((i - 1) // 2) % 5 + 1, (i - 1) // 10
	local x = cote * (if cote < 0 then Layout.CouloirsLezards.Gauche else Layout.CouloirsLezards.Droite)[k]
		+ rangee * 2.1
	local vente = Vector3.new(x, 0, Layout.Local.SellZone.Z + 7)
	local z = Layout.Local.Collector.Z - 6 + rangee * 7.5 -- plus de dix lézards : une seconde ligne, décalée
	if k > 1 then
		local attente = Vector3.new(x, 0, z)
		return attente, attente:Lerp(vente, 1 / 3), attente:Lerp(vente, 2 / 3), vente
	end
	-- un peu en retrait : la tête au-dessus de la margelle, les pattes devant
	return Vector3.new(cote * Layout.AttenteLezard + rangee * 2.1, 0, z - 1.5),
		Vector3.new(x, 0, z + 0.5),
		Vector3.new(x, 0, vente.Z - 6),
		vente
end

-- Ancienne station de Force (retirée le 2026-12-18) : sa place, devant l'entrée à gauche, accueille la Piste draconique
Layout.Local.Entrainement = Vector3.new(-34 * ECHELLE, 0, -55 * ECHELLE - 17)
-- Piste draconique (2026-12-18) : centre au sol, devant l'entrée à gauche (miroir des panneaux d'amélioration, à droite).
-- Zone vérifiée libre dans les 4 bases (relevé de cases en jeu). PROVISOIRE.
Layout.Local.Piste = Vector3.new(0, 0, 9) -- V312 : DANS la base, entre le collecteur et les habitats

-- Habitats de dragons (2026-12-17, PROVISOIRE) : au plus 8, positions variées dans Shared/Config/HabitatsVol
-- (remplacent les 21 perchoirs en 3 rangées de 7). Renvoie le dessus du lit de l'habitat i.
function Layout.slotLocal(i: number): Vector3
	local h = HabitatsVol.habitat(i)
	return Vector3.new(h.x, h.sol, h.z)
end

function Layout.slotLocalBrut(i: number): Vector3
	local h = HabitatsVol.habitatBrut(i)
	return Vector3.new(h.x, h.sol, h.z)
end

function Layout.incubatorLocalBrut(i: number): Vector3
	return Vector3.new(-34, 1, 6 - (i - 1) * 11) -- V312 : nids le long du rempart gauche
end
function Layout.incubatorLocal(i: number): Vector3
	return Layout.incubatorLocalBrut(i) * ECHELLE
end

function Layout.rollLocalBrut(i: number): Vector3
	return Vector3.new(34, 1, 10 - (i - 1) * 10) -- V312 : socles le long du rempart droit
end
function Layout.rollLocal(i: number): Vector3
	return Layout.rollLocalBrut(i) * ECHELLE
end

-- Station de fusion (phase 7) : le long de la clôture gauche, entre le panneau et les incubateurs. Son axe X suit la
-- clôture ; son axe Z regarde l'intérieur de la base (côté caméra et joueur).
-- Audit avant lancement (F57) : l'autel (0,85, à x -30) cachait les cartes du bas du panneau PRODUCTION. Plus petit et
-- serré contre le rempart : le panneau se lit en entier depuis l'entrée. PROVISOIRE (réglé à l'image).
Layout.FusionScale = 0.66
local FUSION_BRUT = Vector3.new(-31.9, 0.3, -29.2)
function Layout.fusionCFrameBrut(baseIndex: number): CFrame
	return Layout.Bases[baseIndex] * CFrame.new(FUSION_BRUT) * CFrame.Angles(0, math.pi / 2, 0)
end
function Layout.fusionCFrame(baseIndex: number): CFrame
	return Layout.Bases[baseIndex] * CFrame.new(FUSION_BRUT * ECHELLE) * CFrame.Angles(0, math.pi / 2, 0)
end

function Layout.toWorld(baseIndex: number, localPos: Vector3): Vector3
	return Layout.Bases[baseIndex]:PointToWorldSpace(localPos)
end

-- Phase 9 : station d'entraînement de vol, au village, à droite de l'allée près de l'arche (village compact :
-- avant (80, 0, -120), désormais entre l'arche et la base 2, hors de la bande libre de la base 2).
-- -Z local = le pupitre et l'invite, tournés vers la place centrale.
Layout.TrainingStation = CFrame.new(62, 0, -178) * CFrame.Angles(0, math.pi, 0)

-- Zone sauvage (WildEntranceZ est défini en tête de fichier)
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

-- V324 (brief §13) : nid PERCHÉ de chaque biome (4e nid), au sommet d'un piton rocheux qu'on n'atteint qu'en vol à dos
-- de dragon. Côté opposé au nid 3, hors du chemin (demi-largeur 35) et loin des 3 nids au sol. PROVISOIRE.
Layout.NidPerche = 4
Layout.NidPercheLocal = Vector3.new(74, 30, 96) -- y = dessus de la plateforme

-- Fin de la carte (fond du biome 12).
Layout.EndZ = Layout.WildEntranceZ - Layout.BiomeLength * Layout.BiomeCount

-- Village compact : vrai si la position (XZ) tombe sur une parcelle de base ou sa bande libre avant (marge en studs).
function Layout.inBaseArea(pos: Vector3, margin: number): boolean
	local half = Layout.BaseSize.X / 2 + margin
	for _, o in Layout.Bases do
		local l = o:PointToObjectSpace(Vector3.new(pos.X, 0, pos.Z))
		if
			math.abs(l.X) <= half
			and l.Z <= Layout.BaseSize.Z / 2 + margin
			and l.Z >= -(Layout.BaseSize.Z / 2 + Layout.FrontReserve) - margin
		then
			return true
		end
	end
	return false
end

-- Vrai si un décor de village peut être posé en pos (rayon d'encombrement r) : hors parcelles et bandes libres,
-- hors allée principale et avenue nord, hors place, hors station de vol, hors réserve du Colisée, dans les murs.
function Layout.villageFree(pos: Vector3, r: number): boolean
	local p = Vector3.new(pos.X, 0, pos.Z)
	local half = Layout.VillageSize.X / 2
	if math.abs(p.X) > half - r - 4 or p.Z < Layout.WildEntranceZ + r + 4 or p.Z > Layout.VillageNorthZ - r - 4 then
		return false
	end
	if Layout.inBaseArea(p, r) then
		return false
	end
	local pc = Layout.PlazaCenter
	if (p - pc).Magnitude < Layout.PlazaRadius + 12 + r then
		return false -- place et sa couronne (cerisiers, lanternes, cristaux)
	end
	if p.Z < pc.Z and math.abs(p.X) < Layout.PathWidth / 2 + r + 2 then
		return false -- allée principale (arche → place)
	end
	if p.Z >= pc.Z and math.abs(p.X) < Layout.AvenueHalf + 14 + r then
		return false -- avenue nord et ses panneaux de classement (x = ±24)
	end
	for _, o in Layout.Bases do
		-- allée pavée de la place à l'entrée de la base (WorldBuilder.dressVillage), 11 studs de large
		local e = o:PointToWorldSpace(Vector3.new(0, 0, -(Layout.BaseSizeBrut.Z / 2 * ECHELLE + 6))) -- V312 : porte compacte
		local to = Vector3.new(e.X, 0, e.Z)
		local seg = to - pc
		local t = math.clamp((p - pc):Dot(seg) / seg:Dot(seg), 0, 1)
		if (pc + seg * t - p).Magnitude < 8 + r then
			return false
		end
	end
	local ts = Layout.TrainingStation.Position
	if (Vector3.new(ts.X, 0, ts.Z) - p).Magnitude < 22 + r then
		return false
	end
	local c, s = Layout.ColiseeCenter, Layout.ColiseeReserve
	if math.abs(p.X - c.X) < s.X / 2 + r and p.Z > c.Z - 127 - r then
		return false
	end
	return true
end

return Layout
