local BL = require("../src/ReplicatedStorage/Shared/Logic/BiomeLight")
return function(T)
	local L, N = 260, 12
	local function biomeMid(b)
		return (b - 0.5) * L
	end
	T.eq(BL.at(-500, L, N), 0, "village : neutre")
	for b = 1, N do
		T.ok(math.abs(BL.at(biomeMid(b), L, N) - BL.Exposure[b]) < 1e-9, "centre du biome " .. b)
	end
	-- biomes à éclaircir (CQ V2)
	for _, b in { 2, 4, 10, 11 } do
		T.ok(BL.Exposure[b] >= 0.25, "biome " .. b .. " éclairci")
	end
	T.eq(BL.Exposure[6], 0.1, "volcan : pas d'effet glacé, à peine éclairci")
	-- continuité : aucune marche entre deux échantillons voisins
	for _, nuit in { 0, 1 } do
		local prev = BL.at(-100, L, N, nuit)
		local maxStep = 0
		for d = -100, N * L + 100 do
			local e = BL.at(d, L, N, nuit)
			maxStep = math.max(maxStep, math.abs(e - prev))
			prev = e
		end
		T.ok(maxStep < 0.02, "fondu continu (pas de saut d'exposition), nuit " .. nuit)
	end
	-- lot 25 : la nuit n'ajoute qu'aux biomes prévus ; le jour ne bouge pas
	for b = 1, N do
		T.eq(BL.at(biomeMid(b), L, N, 0), BL.at(biomeMid(b), L, N), "jour inchangé, biome " .. b)
		local ajout = BL.at(biomeMid(b), L, N, 1) - BL.at(biomeMid(b), L, N)
		T.ok(math.abs(ajout - (BL.Nuit[b] or 0)) < 1e-9, "ajout de nuit, biome " .. b)
	end
	T.ok(BL.Nuit[10] >= 0.8, "biome 10 : sol et berges lisibles la nuit")
	-- au milieu d'une frontière : moyenne des deux biomes
	T.ok(math.abs(BL.at(L, L, N) - (BL.Exposure[1] + BL.Exposure[2]) / 2) < 1e-9, "frontière 1-2")
	T.ok(math.abs(BL.at(N * L + 50, L, N) - BL.Exposure[N]) < 1e-9, "au-delà du dernier biome")
end
