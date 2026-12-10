-- Phase 7 : chaque mutation change l'apparence ET les statistiques (production, vitesse de vol, puissance).
local MS = require("../src/ReplicatedStorage/Shared/Logic/MutationStats")
local fs = require("@lune/fs")
local serde = require("@lune/serde")
return function(T)
	local db = serde.decode("json", fs.readFile("MUTATIONS.json"))
	T.eq(#db.mutations, 8, "8 mutations")
	local prev = nil
	for i, m in db.mutations do
		if i > 1 then
			T.ok(MS.productionMult(m) > MS.productionMult(prev), m.id .. " : production croissante")
			T.ok(MS.speed(10, m) > MS.speed(10, prev), m.id .. " : vitesse de vol croissante")
			T.ok(MS.power(0, m) > MS.power(0, prev), m.id .. " : puissance croissante")
		end
		prev = m
	end
	T.eq(MS.speed(10, db.mutations[1]), 10, "Normal : vitesse inchangée")
	T.eq(MS.power(7, nil), 7, "sans mutation : puissance inchangée")
	T.eq(#db.mutationItems, 7, "7 fioles (une par mutation hors Normal)")
	for _, it in db.mutationItems do
		local found = false
		for _, m in db.mutations do
			found = found or m.id == it.applies
		end
		T.ok(found, it.id .. " vise une mutation existante")
	end
	T.ok(not (MS.canApply("Or", "Or")), "fiole identique refusée")
	T.ok((MS.canApply("Normal", "Astral")), "fiole différente acceptée")
end
