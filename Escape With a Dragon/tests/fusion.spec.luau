-- Phase 7 : fusion — compatibilité, aperçu du résultat, coût, protection des dragons importants.
local F = require("../src/ReplicatedStorage/Shared/Logic/Fusion")
local fs = require("@lune/fs")
local serde = require("@lune/serde")
return function(T)
	local db = serde.decode("json", fs.readFile("MUTATIONS.json"))
	local R = db.fusionRecipes
	local rank = { Petit = 1, Moyen = 2, DemiGrand = 3, Grand = 4, Gros = 5 }
	local a = { species = "Braisillon", mutation = "Normal", size = "Petit", level = 3, power = 10, slot = 2 }
	local b = { species = "Braisillon", mutation = "Normal", size = "Grand", level = 1, speedLevel = 4, power = 14 }
	local ok, why, i = F.check(a, b, false, R)
	T.ok(ok, "même espèce, même mutation : compatible")
	local res = F.result(a, b, R[i], rank)
	T.eq(res.mutation, "Or", "Normal + Normal → Or")
	T.eq(res.size, "Grand", "garde la plus grande taille")
	T.eq(res.level, 3, "garde le meilleur niveau")
	T.eq(res.speedLevel, 4, "garde la meilleure vitesse de vol")
	T.eq(res.power, 14, "garde la meilleure puissance")
	T.eq(res.slot, 2, "reprend l'emplacement de production")
	T.ok(not F.check(a, a, true, R), "le même dragon deux fois : refusé")
	local c = { species = "Orageante", mutation = "Normal", size = "Petit" }
	ok, why = F.check(a, c, false, R)
	T.ok(not ok and why:find("espèce") ~= nil, "espèces différentes : refusé")
	local d = { species = "Braisillon", mutation = "Or", size = "Petit" }
	ok, why = F.check(a, d, false, R)
	T.ok(not ok and why:find("mutation") ~= nil, "mutations différentes : refusé")
	local locked = { species = "Braisillon", mutation = "Normal", size = "Petit", locked = true }
	ok, why = F.check(a, locked, false, R)
	T.ok(not ok and why:find("protégé") ~= nil, "dragon protégé : refusé")
	local x = { species = "Braisillon", mutation = "Astral", size = "Petit" }
	ok, why = F.check(x, x, false, R)
	T.ok(not ok and why:find("maximale") ~= nil, "Astral + Astral : aucune fusion")
	-- toute la chaîne
	local chain = { "Normal", "Or", "Diamant", "ArcEnCiel", "Radioactif", "Galactique", "Spectral", "Astral" }
	for k = 1, #chain - 1 do
		local _, r = F.findRecipe(R, chain[k], chain[k])
		T.eq(r and r.result, chain[k + 1], chain[k] .. " ×2 → " .. chain[k + 1])
	end
	T.eq(F.cost({ Enabled = true, Base = 100 }, 3, 1.5), 450, "coût = base × rareté × mutation")
	T.eq(F.cost({ Enabled = false, Base = 100 }, 3, 1.5), 0, "coût désactivable")
	local cfg = { ImportantRarityRank = 4, ImportantMutationRank = 2 }
	T.ok(F.isImportant(5, 0, cfg), "Légendaire+ : important")
	T.ok(F.isImportant(0, 3, cfg), "mutation Diamant+ : important")
	T.ok(not F.isImportant(1, 1, cfg), "Peu commun Or : pas important")
	-- bilan de production : Normal + Normal -> Or perd 25 % au cumul mais gagne 50 % par emplacement
	local bil = F.balance(100, 100, 150, 1, 1, true)
	T.eq(bil.before, 200, "cumul avant")
	T.near(bil.change, -0.25, 1e-9, "perte de 25 %")
	T.near(bil.perSlot, 0.5, 1e-9, "+50 % par emplacement")
	T.eq(bil.baseAfter - bil.baseBefore, -50, "les deux produisaient : la base perd 50")
	bil = F.balance(100, 100, 150, 1, 0, true)
	T.eq(bil.baseAfter - bil.baseBefore, 50, "un seul produisait : la base gagne 50")
	bil = F.balance(100, 100, 150, 0.5, 0, true)
	T.eq(bil.baseBefore, 50, "F328 : la monture produit à la moitié, elle compte dans le bilan")
	T.eq(F.balance(0, 0, 0, 0, 0, false).change, 0, "pas de division par zéro")
end
