-- CQ V5 : chaque biome et chaque élément mène à l'une des 8 familles d'œufs ; les 5 tailles grandissent.
local fs = require("@lune/fs")
local serde = require("@lune/serde")
local F = require("../src/ReplicatedStorage/Shared/Logic/EggFamilies")
return function(T)
	T.eq(#F.List, 8, "8 familles")
	local valid = {}
	for _, f in F.List do
		valid[f] = true
	end
	local D = serde.decode("json", fs.readFile("DRAGON_DATABASE.json"))
	local used = {}
	for _, b in D.biomes do
		local f = F.ofBiome(b.id)
		T.ok(valid[f], "biome " .. b.id .. " -> famille connue")
		used[f] = true
		for _, e in b.elements do
			T.ok(valid[F.ofElement(e)], "élément " .. e .. " -> famille connue")
		end
	end
	local n = 0
	for _ in used do
		n += 1
	end
	T.eq(n, 8, "les 12 biomes couvrent les 8 familles")
	local E = serde.decode("json", fs.readFile("EGG_DATABASE.json"))
	local prev, prevInc = -1, 0
	for _, s in { "Petit", "Moyen", "DemiGrand", "Grand", "Gros" } do
		local sz
		for _, x in E.sizes do
			if x.id == s then
				sz = x
			end
		end
		T.ok(sz ~= nil, "taille " .. s)
		local h = F.height(sz.incubationT)
		T.ok(h > prev, "taille " .. s .. " plus grande que la précédente")
		prev = h
		local inc = F.incubatorHeight(sz.incubationT)
		T.ok(inc > prevInc and inc < 2.88, "taille " .. s .. " : tient sous la cloche de l'incubateur")
		prevInc = inc
	end
end
