--!strict
-- Point d'entrée serveur : construit le monde puis démarre les services dans un ordre déterministe.
local Services = script.Parent.Services
local WorldBuilder = require(script.Parent.World.WorldBuilder)

WorldBuilder.build()

local DataService = require(Services.DataService)
DataService.init()

local order = {
	"BaseService",
	"IntroService", -- V324 : introduction des 90 premières secondes
	"CadeauxService", -- V324 : cadeaux quotidiens
	"ProductionService",
	"HarvestService",
	"LizardService",
	"UpgradeService",
	"RollService",
	"RebirthService",
	"DayNightService",
	"EggService",
	"MutationService",
	"FusionService",
	"MountService",
	"PisteService", -- 2026-12-18 : Piste draconique (remplace TrainingService et ForceService)
	"AssistanceService", -- refonte V2 : remplace TutorialService (ordre imposé)
	"BaptemeService", -- V253 : baptême de l'air (monture temporaire, une fois par profil)
	"OfflineService",
	"LeaderboardService",
	"AdminService",
	"MoveWatchService",
	"RecuperationService", -- corrections du propriétaire : récupération des chutes
	"ArenaService", -- finalisation : arène « Colisée des Blasons » (duels 1 contre 1)
}
for _, name in order do
	local ok, err = pcall(function()
		(require(Services:FindFirstChild(name) :: ModuleScript) :: any).start()
	end)
	if not ok then
		warn(`[Main] échec du démarrage de {name} : {err}`)
	end
end
-- Les données démarrent en dernier : tous les écouteurs de chargement sont branchés.
DataService.start()
-- Outils de test de charge : Studio uniquement, jamais en jeu publié.
if game:GetService("RunService"):IsStudio() then
	(require(script.Parent.StudioTestHook) :: any).start()
end
print("[Escape With a Dragon] serveur prêt")
