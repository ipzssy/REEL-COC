-- Évolution du vortex : chaque Rebirth change le stade (couleur et effets), sans plafond brutal.
local roblox = require("@lune/roblox")
local fs = require("@lune/fs")
local luau = require("@lune/luau")
-- Le module utilise la globale Roblox Color3 : chargement avec un environnement qui la fournit.
local src = fs.readFile("src/ReplicatedStorage/Shared/Config/VortexStages.luau")
local ok, VS = pcall(function()
	return luau.load(src, { debugName = "VortexStages", environment = { Color3 = roblox.Color3, math = math } })()
end)
return function(T)
	T.ok(ok, "module chargé : " .. tostring(VS))
	if not ok then
		return
	end
	local prev = VS.forRebirths(0)
	T.eq(prev.name, "Améthyste", "stade 0 = violet des maquettes")
	for r = 1, VS.Count - 1 do
		local s = VS.forRebirths(r)
		T.ok(s.name ~= prev.name, `Rebirth {r} : nouveau stade`)
		T.ok(s.core ~= prev.core, `Rebirth {r} : nouvelle couleur`)
		T.ok(s.strands >= prev.strands and s.sparkRate > prev.sparkRate, `Rebirth {r} : effets en hausse`)
		T.ok(s.scale > prev.scale, `Rebirth {r} : taille en hausse`)
		prev = s
	end
	local a, b = VS.forRebirths(VS.Count - 1), VS.forRebirths(VS.Count + 5)
	T.ok(b.sparkRate > a.sparkRate and b.scale > a.scale, "au-delà du dernier stade : intensification continue")
	T.eq(VS.forRebirths(-3).index, 0, "valeur négative bornée")
	T.ok(VS.forRebirths(1000).scale < 2.2, "taille bornée (optimisation)")
	-- V319 : orbes lumineuses dès le stade 0, plus nombreuses et plus éclatantes à chaque Renaissance, bornées
	T.ok(VS.forRebirths(0).orbes >= 6, "stade 0 : orbes internes visibles")
	for r = 1, VS.Count + 8 do
		local p, q = VS.forRebirths(r - 1), VS.forRebirths(r)
		T.ok(q.orbes >= p.orbes and q.trainee >= p.trainee and q.eclat >= p.eclat, `Renaissance {r} : pas de recul`)
		T.ok(q.orbes > p.orbes or q.trainee > p.trainee or q.eclat > p.eclat, `Renaissance {r} : plus spectaculaire`)
	end
	T.ok(VS.forRebirths(1000).orbes <= 34, "orbes bornées (4 vortex : performances)")
end
