--!strict
-- Point d'entrée client.
local Controllers = script.Parent.Controllers
local UI = script.Parent.UI

require(Controllers.State).start()
require(UI.Hud).start()
require(UI.Tutoriel).start()
require(UI.Pupitres).start() -- finalisation : panneaux physiques d'amélioration (sa base seulement)
require(UI.AdminPanel).start() -- équipe seulement : rien n'est construit sans réponse du serveur
require(Controllers.Visuals).start()
require(Controllers.Bienvenue).start() -- V253 : accueil du dragon de départ (une fois par profil), 1re caresse
require(Controllers.HatchReveal).start()
require(Controllers.GuardianFx).start()
task.spawn(require(Controllers.GraphicsProfile).start) -- niveau graphique automatique (FPS mesurés)
task.spawn(require(Controllers.DecorLod).start) -- niveaux de détail du décor (attend Monde)
require(Controllers.Monde9Lod).start() -- CQ V7 : niveaux de détail du décor des maquettes
require(Controllers.VueDegagee).start() -- audit F310 : le décor qui cache le joueur s'efface
require(Controllers.Monde9Fx).start() -- CQ V8 : brume, particules, aurore et éclairs des biomes (réductibles)
require(Controllers.Ambiance).start() -- CQ V9 : ambiances sonores originales des biomes, volumes indépendants
require(Controllers.BiomeLightFx).start()
require(Controllers.MutationFx).start()
require(Controllers.FusionFx).start()
require(Controllers.VolFx).start() -- §0.4 : vrai vol à dos de dragon (Input Action System, caméra, chute contrôlée)
require(Controllers.MountFx).start()
require(Controllers.BaptemeFx).start() -- V253 : baptême de l'air (invite « Voler », compteur, « Atterrir »)
require(Controllers.ExplorerFx).start() -- phase 9 : lézards explorateurs
require(Controllers.OrbitesFx).start() -- V315 : orbes du collecteur et lucioles des nids en orbite
require(Controllers.SoclesFx).start() -- 2026-12-18 nuit : Roll en 3D sur les socles de la base
require(Controllers.PisteFx).start() -- 2026-12-18 : Piste draconique (course avec l'œuf, effets, interface)
require(Controllers.VenteFx).start() -- V324 : tapis de vente vert (animation de la vente automatique)
require(Controllers.IntroFx).start() -- V324 : introduction guidée (œuf lumineux, chemin de lumière, anneaux)
require(Controllers.CadeauxFx).start() -- V324 : cadeaux quotidiens (ouverture automatique après l introduction)
require(Controllers.RisqueOeuf).start() -- CQ final phase 1 : Accessible / Risqué / Très difficile avant le vol
require(Controllers.Mobilite).start() -- CQ final phase 1 : jamais immobilisé après une capture
require(Controllers.RenaissanceFx).start() -- finalisation : cinématique de Renaissance (locale, passable)
require(Controllers.AreneFx).start() -- finalisation : arène (combat, caméra, effets, pupitre du parvis)
