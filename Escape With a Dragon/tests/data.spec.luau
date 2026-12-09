-- Cohérence des catalogues JSON (comptes exigés par le cahier des charges).
local fs = require("@lune/fs")
local serde = require("@lune/serde")
local function load(f)
	return serde.decode("json", fs.readFile(f))
end
return function(T)
	local D = load("DRAGON_DATABASE.json")
	local L = load("LIZARD_DATABASE.json")
	local E = load("EGG_DATABASE.json")
	local M = load("MUTATIONS.json")
	T.eq(#D.dragons, 93, "93 dragons")
	T.eq(#L.lizards, 60, "60 lézards")
	T.eq(#D.biomes, 12, "12 biomes")
	T.eq(#M.mutations, 8, "8 mutations")
	local want = {
		Commun = 15,
		PeuCommun = 12,
		Rare = 12,
		Epique = 10,
		Legendaire = 10,
		Mythique = 8,
		Divin = 6,
		Cosmique = 6,
		Celeste = 5,
		Transcendant = 4,
		Secret = 3,
		Primordial = 2,
	}
	local got, ids = {}, {}
	for _, d in D.dragons do
		got[d.rarity] = (got[d.rarity] or 0) + 1
		T.ok(not ids[d.id], "id unique " .. d.id)
		ids[d.id] = true
	end
	for r, n in want do
		T.eq(got[r], n, "répartition " .. r)
	end
	T.eq(#E.sizes, 5, "5 tailles")
	for _, egg in E.eggs do
		for r in egg.rarityWeights do
			T.ok(got[r] ~= nil, "œuf " .. egg.id .. " -> rareté sans dragon " .. r)
		end
	end
	T.ok(ids.Brindeflamme, "dragon de départ présent")
end
