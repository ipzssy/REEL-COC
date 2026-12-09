--!strict
-- Point d'entrée serveur : construit le monde puis démarre les services dans un ordre déterministe.
local Services = script.Parent.Services
local WorldBuilder = require(script.Parent.World.WorldBuilder)

WorldBuilder.build()

local DataService = require(Services.DataService)
DataService.init()

local order = {
	"BaseService",
	"ProductionService",
	"HarvestService",
	"LizardService",
	"UpgradeService",
	"RollService",
	"RebirthService",
	"DayNightService",
	"EggService",
	"OfflineService",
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
print("[Escape With a Dragon] serveur prêt")
