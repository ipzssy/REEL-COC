-- 2026-12-19 (retours du test joueur) : les installations personnelles ne servent qu'au PROPRIÉTAIRE de la base.
-- Vérification par lecture des sources (services Roblox, non exécutables sous Lune).
local fs = require("@lune/fs")

local function lire(chemin: string): string
	return fs.readFile("src/ServerScriptService/Server/Services/" .. chemin)
end

return function(T)
	local piste = lire("PisteService.luau")
	T.ok(string.find(piste, "if i ~= v.baseIndex then", 1, true) ~= nil, "piste : seul le propriétaire s'entraîne")
	local recolte = lire("HarvestService.luau")
	local _, n = string.gsub(recolte, "ownsBase%(player, base%)", "")
	T.ok(
		n >= 2,
		"collecteur et tapis de vente : contrôle du propriétaire (récolte, vente au contact ; V324 : plus de touche Vendre)"
	)
	local oeufs = lire("EggService.luau")
	T.ok(string.find(oeufs, "if v.baseIndex ~= ownerBase then", 1, true) ~= nil, "incubateurs : base du joueur")
	-- V312 (2026-12-19) : Roll lancé seulement DANS sa base (vérifié par le serveur, pas par l'interface)
	local roll = lire("RollService.luau")
	T.ok(string.find(roll, "if not RollService.dansSaBase(player) then", 1, true) ~= nil, "Roll : dans sa base")
	-- achats : aucune remote ne reçoit d'indice de base, elles n'agissent que sur le profil de l'acheteur
	local bases = lire("BaseService.luau")
	T.ok(
		string.find(bases, 'Guard.on("BuySlot", {}, function(player)', 1, true) ~= nil,
		"habitat : achat sans indice de base"
	)
	local amel = lire("UpgradeService.luau")
	T.ok(
		string.find(amel, '"BuyUpgrade",\n\t\t{ { kind = "string", oneOf = IDS }', 1, false) ~= nil,
		"améliorations : id seulement"
	)
end
