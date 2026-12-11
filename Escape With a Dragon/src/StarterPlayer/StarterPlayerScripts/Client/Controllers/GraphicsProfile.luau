--!strict
-- Profil graphique local (téléphone / tablette / PC / console) : borne le coût des effets et des créatures.
-- Détection heuristique (pas d'API Roblox « type d'appareil ») : tactile + petit écran = téléphone, tactile = tablette,
-- interface 10 pieds = console, sinon PC. Le niveau de qualité choisi par le joueur abaisse encore le profil.
-- PROVISOIRE : seuils à mesurer en Studio (émulateur d'appareils + MicroProfiler), voir TESTS.md.

local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local Workspace = game:GetService("Workspace")

export type Profile = {
	name: string,
	particles: number, -- multiplicateur des taux/rafales de particules
	beams: boolean, -- faisceaux décoratifs (rayons, liens runes → œuf)
	cracks: number, -- segments de fissures lumineuses sur l'œuf
	cutsceneSpeed: number, -- > 1 : cinématique plus courte
	creatureFull: number, -- créatures visibles dont le squelette est animé (Champ.luau)
	creatureFar: number, -- distance (studs) au-delà de laquelle les créatures sont masquées
	animFar: number, -- distance (studs) au-delà de laquelle les squelettes ne sont plus animés (LOD)
	lights: boolean, -- PointLight sur les effets
}

local PROFILES: { [string]: Profile } = {
	Telephone = {
		name = "Telephone",
		particles = 0.35,
		beams = false,
		cracks = 8,
		cutsceneSpeed = 1.5,
		creatureFull = 12,
		creatureFar = 200,
		animFar = 90,
		lights = false,
	},
	Tablette = {
		name = "Tablette",
		particles = 0.6,
		beams = true,
		cracks = 12,
		cutsceneSpeed = 1.2,
		creatureFull = 20,
		creatureFar = 260,
		animFar = 120,
		lights = false,
	},
	Console = {
		name = "Console",
		particles = 0.8,
		beams = true,
		cracks = 16,
		cutsceneSpeed = 1.0,
		creatureFull = 30,
		creatureFar = 320,
		animFar = 150,
		lights = true,
	},
	PC = {
		name = "PC",
		particles = 1.0,
		beams = true,
		cracks = 18,
		cutsceneSpeed = 1.0,
		creatureFull = 40,
		creatureFar = 340,
		animFar = 170,
		lights = true,
	},
}

local SANS = table.clone(PROFILES.Telephone)
SANS.particles, SANS.cracks = 0, 4

local GraphicsProfile = {}
-- réglages du joueur (Réglages > Effets)
GraphicsProfile.reducedEffects = false -- effets « Légers » ou « Aucun »
GraphicsProfile.sansEffets = false -- effets « Aucun » : plus aucune particule d'effet
GraphicsProfile.secousses = true -- secousses de caméra
GraphicsProfile.passerCinematiques = false -- éclosion et fusion : directement le résultat

function GraphicsProfile.device(): string
	if GuiService:IsTenFootInterface() then
		return "Console"
	end
	if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
		local cam = Workspace.CurrentCamera
		local short = if cam then math.min(cam.ViewportSize.X, cam.ViewportSize.Y) else 400
		return if short < 500 then "Telephone" else "Tablette"
	end
	return "PC"
end

function GraphicsProfile.get(): Profile
	local base = PROFILES[GraphicsProfile.device()]
	if GraphicsProfile.sansEffets then
		return SANS
	end
	local ok, level = pcall(function()
		return UserSettings().GameSettings.SavedQualityLevel.Value
	end)
	-- qualité automatique = 0 ; 1..3 sur 10 : on descend d'un cran
	local low = GraphicsProfile.reducedEffects or (ok and level > 0 and level <= 3)
	if low and base.name ~= "Telephone" then
		return PROFILES.Telephone
	end
	return base
end

return GraphicsProfile
