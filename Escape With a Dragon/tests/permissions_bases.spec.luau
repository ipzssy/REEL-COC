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
	T.ok(n >= 3, "collecteur et vente : contrôle du propriétaire (récolte, vente, vente au contact)")
	local oeufs = lire("EggService.luau")
	T.ok(string.find(oeufs, "if v.baseIndex ~= ownerBase then", 1, true) ~= nil, "incubateurs : base du joueur")
end
