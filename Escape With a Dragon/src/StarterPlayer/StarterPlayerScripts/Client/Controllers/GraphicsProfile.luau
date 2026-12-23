--!strict
-- Profils graphiques locaux (CQ V4 phase 9) : quatre niveaux FAIBLE, MOYEN, ÉLEVÉ, ULTRA. Côté client seulement :
-- le serveur, les collisions et le gameplay ne changent jamais.
-- Choix du joueur (Réglages > Affichage > Qualité) : « auto » ou un niveau fixe.
-- Auto : niveau de départ selon l'appareil (téléphone = faible, tablette = moyen, PC / console = élevé), abaissé par
-- la qualité graphique Roblox du joueur, puis ADAPTÉ aux FPS réellement mesurés (descend d'un niveau si la cadence
-- reste sous l'objectif, remonte jusqu'au niveau de départ si elle est largement au-dessus). Ultra : choix manuel.
-- Détection heuristique (pas d'API Roblox « type d'appareil ») : tactile + petit écran = téléphone, tactile = tablette,
-- interface 10 pieds = console, sinon PC.
-- PROVISOIRE : seuils et distances à confirmer sur de vrais appareils (voir OPTIMIZATION.md).

local GuiService = game:GetService("GuiService")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local Appareil = require(game.ReplicatedStorage.Shared.Util.Appareil)
local Lighting = game:GetService("Lighting")

export type Profile = {
	name: string, -- Faible, Moyen, Eleve, Ultra (ou SansEffets)
	device: string, -- Telephone, Tablette, PC, Console
	particles: number, -- multiplicateur des taux/rafales de particules
	beams: boolean, -- faisceaux décoratifs (rayons, liens runes → œuf)
	cracks: number, -- segments de fissures lumineuses sur l'œuf
	cutsceneSpeed: number, -- > 1 : cinématique plus courte
	creatureFull: number, -- créatures visibles dont le squelette est animé (Champ.luau)
	creatureFar: number, -- distance (studs) au-delà de laquelle les créatures sont masquées
	animFar: number, -- distance (studs) au-delà de laquelle les squelettes ne sont plus animés (LOD)
	lights: boolean, -- PointLight sur les effets
	decorLights: number, -- distance des lumières du décor (DecorLod)
	decorParticles: number, -- distance des particules du décor (DecorLod)
	-- CQ V7 : décor des maquettes (Monde9Lod). Modèle complet en deçà de decorNear, version allégée jusqu'à decorFar,
	-- masqué au-delà ; petits éléments sans version allégée masqués au-delà de smallFar. PROVISOIRE (à mesurer).
	decorNear: number,
	decorFar: number,
	smallFar: number,
	uniqueFar: number, -- structures uniques des biomes éloignés (Monde9Lod, niveau 4)
	vortexNear: number, -- vortex complet en deçà (VortexFx) ; 0 = jamais complet
	shadows: boolean, -- ombres globales (Lighting.GlobalShadows, réglage local)
	guardianFar: number, -- gardiens masqués au-delà (GuardianFx)
	fpsTarget: number, -- objectif de l'adaptation automatique
}

local LEVELS = { "Faible", "Moyen", "Eleve", "Ultra" }

local BASE: { [string]: Profile } = {
	Faible = {
		name = "Faible",
		device = "",
		particles = 0.35,
		beams = false,
		cracks = 8,
		cutsceneSpeed = 1.5,
		creatureFull = 12,
		creatureFar = 200,
		animFar = 90,
		lights = false,
		decorLights = 70,
		decorParticles = 160,
		decorNear = 110,
		decorFar = 300,
		smallFar = 200,
		uniqueFar = 520,
		vortexNear = 0,
		shadows = false,
		guardianFar = 220,
		fpsTarget = 30,
	},
	Moyen = {
		name = "Moyen",
		device = "",
		particles = 0.6,
		beams = true,
		cracks = 12,
		cutsceneSpeed = 1.2,
		creatureFull = 20,
		creatureFar = 260,
		animFar = 120,
		lights = false,
		decorLights = 120,
		decorParticles = 200,
		decorNear = 150,
		decorFar = 400,
		smallFar = 280,
		uniqueFar = 600,
		vortexNear = 130,
		shadows = true,
		guardianFar = 260,
		fpsTarget = 30,
	},
	Eleve = {
		name = "Eleve",
		device = "",
		particles = 1.0,
		beams = true,
		cracks = 18,
		cutsceneSpeed = 1.0,
		creatureFull = 40,
		creatureFar = 340,
		animFar = 170,
		lights = true,
		decorLights = 240,
		decorParticles = 300,
		decorNear = 200,
		decorFar = 520,
		smallFar = 360,
		uniqueFar = 700,
		vortexNear = 200,
		shadows = true,
		guardianFar = 300,
		fpsTarget = 60,
	},
	Ultra = {
		name = "Ultra",
		device = "",
		particles = 1.0,
		beams = true,
		cracks = 22,
		cutsceneSpeed = 1.0,
		creatureFull = 60,
		creatureFar = 420,
		animFar = 240,
		lights = true,
		decorLights = 360,
		decorParticles = 420,
		decorNear = 280,
		decorFar = 700,
		smallFar = 480,
		uniqueFar = 900,
		vortexNear = 320,
		shadows = true,
		guardianFar = 380,
		fpsTarget = 60,
	},
}

-- interrupteur de MESURE (Studio seulement) : Workspace « LodTest » = "off" rétablit l'état d'avant l'optimisation
local SANS_LOD: Profile = table.clone(BASE.Ultra)
SANS_LOD.name, SANS_LOD.decorLights, SANS_LOD.decorParticles, SANS_LOD.vortexNear = "SansLod", 1e9, 1e9, 1e9
SANS_LOD.decorNear, SANS_LOD.decorFar, SANS_LOD.smallFar, SANS_LOD.uniqueFar = 1e9, 1e9, 1e9, 1e9 -- modèles complets partout
SANS_LOD.guardianFar, SANS_LOD.creatureFull, SANS_LOD.creatureFar, SANS_LOD.animFar = 300, 40, 340, 170

local SANS = table.clone(BASE.Faible)
SANS.name, SANS.particles, SANS.cracks = "SansEffets", 0, 4

local GraphicsProfile = {}
-- réglages du joueur
GraphicsProfile.reducedEffects = false -- effets « Légers » ou « Aucun »
GraphicsProfile.sansEffets = false -- effets « Aucun » : plus aucune particule d'effet
GraphicsProfile.secousses = true -- secousses de caméra
GraphicsProfile.passerCinematiques = false -- éclosion et fusion : directement le résultat
GraphicsProfile.choix = "auto" -- auto, faible, moyen, eleve, ultra
GraphicsProfile.adapte = 0 -- niveaux retirés par l'adaptation automatique (0 à 3)
GraphicsProfile.fpsMedian = 0 -- dernière mesure (affichée dans l'Admin)

local function lireAppareil(): string
	if GuiService:IsTenFootInterface() then
		return "Console"
	end
	if Appareil.mobile() then
		local cam = Workspace.CurrentCamera
		local short = if cam then math.min(cam.ViewportSize.X, cam.ViewportSize.Y) else 400
		return if short < 500 then "Telephone" else "Tablette"
	end
	return "PC"
end

local function _indexOf(name: string): number
	for i, n in LEVELS do
		if n == name then
			return i
		end
	end
	return 3
end

local function lireDepart(dev: string): number
	local i = if dev == "Telephone" then 1 elseif dev == "Tablette" then 2 else 3
	local ok, level = pcall(function()
		return UserSettings().GameSettings.SavedQualityLevel.Value
	end)
	-- qualité Roblox : automatique = 0 ; 1..3 → faible ; 4..6 → moyen au plus
	if ok and level > 0 then
		i = math.min(i, if level <= 3 then 1 elseif level <= 6 then 2 else 3)
	end
	return i
end

-- Relus une fois par seconde. Avant, ils l'étaient à chaque appel, plusieurs fois par image : un dixième du temps des
-- scripts au réglage téléphone (audit F331).
local appareil, depart, relire = "PC", 3, 0
local function actualiser()
	local t = os.clock()
	if t >= relire then
		relire = t + 1
		appareil = lireAppareil()
		depart = lireDepart(appareil)
	end
end

function GraphicsProfile.device(): string
	actualiser()
	return appareil
end

-- niveau de départ du mode automatique (avant l'adaptation aux FPS)
function GraphicsProfile.autoStart(): number
	actualiser()
	return depart
end

function GraphicsProfile.level(): string
	local c = GraphicsProfile.choix
	if c ~= "auto" then
		return if c == "faible"
			then "Faible"
			elseif c == "moyen" then "Moyen"
			elseif c == "ultra" then "Ultra"
			else "Eleve"
	end
	local i = math.max(1, GraphicsProfile.autoStart() - GraphicsProfile.adapte)
	if GraphicsProfile.reducedEffects then
		i = math.min(i, 1)
	end
	return LEVELS[i]
end

local cache: { [string]: Profile } = {}
function GraphicsProfile.get(): Profile
	if GraphicsProfile.sansEffets then
		return SANS
	end
	if Workspace:GetAttribute("LodTest") == "off" and RunService:IsStudio() then
		return SANS_LOD
	end
	local name = GraphicsProfile.level()
	local dev = GraphicsProfile.device()
	local key = name .. dev
	local found = cache[key]
	if found then
		return found
	end
	local p: Profile = table.clone(BASE[name] or BASE.Eleve)
	p.device = dev
	if dev == "Telephone" or dev == "Tablette" then
		p.fpsTarget = 30 -- objectif mobile
	end
	cache[key] = p
	return p
end

-- adaptation automatique : FPS médian sur 8 s ; descend si < 85 % de l'objectif, remonte si > 98 % pendant 3 mesures
-- 2026-12-18 nuit (mesure V307, 4 bases pleines) : 2 193 PETITES pièces décoratives projetaient une ombre (créneaux,
-- fleurs, branches des bases, dalles et runes de la piste, détails des autels). Leur ombre fait moins d'un studio :
-- invisible en jeu mais calculée à chaque image. On la coupe localement (pièces < 3 studs, bases / pistes / socles ;
-- jamais les 12 biomes). Les grosses pièces (murs, toits, arbres, statues) gardent leur ombre.
local ZONES_ALLEGEES = { "Base1", "Base2", "Base3", "Base4", "PistesDraconiques" }
local function allegerOmbre(d: Instance)
	if d:IsA("BasePart") and d.CastShadow and d.Size.Magnitude < 3 then
		d.CastShadow = false
	end
end
local function allegerZone(z: Instance)
	for _, d in z:GetDescendants() do
		allegerOmbre(d)
	end
	z.DescendantAdded:Connect(allegerOmbre)
end
function GraphicsProfile.allegerOmbres()
	task.spawn(function()
		local monde = Workspace:WaitForChild("Monde", 60)
		if monde then
			for _, nom in ZONES_ALLEGEES do
				local z = monde:WaitForChild(nom, 60)
				if z then
					allegerZone(z)
				end
			end
		end
		local socles = Workspace:WaitForChild("SoclesRoll", 60)
		if socles then
			allegerZone(socles)
		end
	end)
end

function GraphicsProfile.start()
	GraphicsProfile.allegerOmbres()
	local frames: { number } = {}
	local good = 0
	-- Un niveau qui n'a pas tenu n'est réessayé qu'après une attente quatre fois plus longue. Avant, le jeu ne retenait
	-- rien : il remontait toutes les 24 s et redescendait 8 s après (225 changements par heure, ombres comprises).
	local attente = 3 -- relevés de 8 s au-dessus de l'objectif avant de remonter
	local depuis = math.huge -- relevés passés depuis la dernière remontée
	RunService.RenderStepped:Connect(function(dt)
		table.insert(frames, dt)
	end)
	while true do
		task.wait(8)
		local n = #frames
		if n > 10 then
			table.sort(frames)
			local fps = 1 / frames[math.ceil(n / 2)]
			GraphicsProfile.fpsMedian = math.floor(fps + 0.5)
			local p = GraphicsProfile.get()
			if GraphicsProfile.choix == "auto" then
				if fps < p.fpsTarget * 0.85 and GraphicsProfile.autoStart() - GraphicsProfile.adapte > 1 then
					if depuis <= 3 then
						attente = math.min(attente * 4, 200)
					end
					depuis = math.huge
					GraphicsProfile.adapte += 1
					good = 0
				elseif fps > p.fpsTarget * 0.98 and GraphicsProfile.adapte > 0 then
					good += 1
					if good >= attente then
						GraphicsProfile.adapte -= 1
						good = 0
						depuis = 0
					end
				else
					good = 0
				end
				depuis += 1
			end
		end
		frames = {}
		-- ombres : réglage local (n'est jamais renvoyé au serveur)
		local sh = GraphicsProfile.get().shadows
		if Lighting.GlobalShadows ~= sh then
			Lighting.GlobalShadows = sh
		end
		Workspace:SetAttribute("NiveauGraphique", GraphicsProfile.get().name)
	end
end

return GraphicsProfile
