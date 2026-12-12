--!strict
-- Point d'entrée client.
local Controllers = script.Parent.Controllers
local UI = script.Parent.UI

require(Controllers.State).start()
require(UI.Hud).start()
require(UI.Tutoriel).start()
require(UI.AdminPanel).start() -- équipe seulement : rien n'est construit sans réponse du serveur
require(Controllers.Visuals).start()
require(Controllers.HatchReveal).start()
require(Controllers.GuardianFx).start()
task.spawn(require(Controllers.DecorLod).start) -- niveaux de détail du décor (attend Monde)
require(Controllers.BiomeLightFx).start()
require(Controllers.MutationFx).start()
require(Controllers.FusionFx).start()
require(Controllers.MountFx).start()
