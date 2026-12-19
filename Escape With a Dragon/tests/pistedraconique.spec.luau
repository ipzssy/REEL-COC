-- Piste draconique (2026-12-18) : progression, migration des sauvegardes, effets sur la Force et la vitesse.
local P = require("../src/ReplicatedStorage/Shared/Logic/PisteDraconique")
local CFG = require("../src/ReplicatedStorage/Shared/Config/PisteDraconique")
local GC = require("../src/ReplicatedStorage/Shared/Config/GameConfig")

return function(T)
	T.eq(CFG.Max, GC.Upgrades.Strength.Max, "niveau max = Force max")
	-- progression rapide au début, puis plus exigeante
	T.eq(P.secondes(0, CFG), CFG.SecondesBase, "niveau 1 en SecondesBase")
	local prec = 0
	for L = 0, CFG.Max - 1 do
		local s = P.secondes(L, CFG)
		T.ok(s ~= nil and s >= prec, "temps par niveau croissant " .. L)
		prec = s
	end
	T.eq(P.secondes(CFG.Max, CFG), nil, "rien au-delà du maximum")
	T.ok(P.secondesCumulees(5, CFG) <= 90, "niveau 5 en moins de 1 min 30")
	T.ok(P.secondesCumulees(10, CFG) <= 300, "niveau 10 en moins de 5 min")
	local total = P.secondesCumulees(CFG.Max, CFG)
	T.ok(total >= 1.5 * 3600 and total <= 4 * 3600, "maximum entre 1 h 30 et 4 h de piste (" .. total .. " s)")
	local t30 = P.secondesCumulees(30, CFG)
	T.ok(t30 >= 20 * 60 and t30 <= 45 * 60, "niveau 30 entre 20 et 45 min (" .. t30 .. " s)")
	-- avancer : cumul exact, plusieurs niveaux d'un coup, plafond, durées négatives ignorées
	local e, g = P.avancer({ level = 0, progress = 0 }, 6, CFG)
	T.eq(e.level, 1, "6 s -> niveau 1")
	T.eq(g, 1, "un niveau gagné")
	e, g = P.avancer({ level = 0, progress = 0 }, P.secondesCumulees(4, CFG) + 1, CFG)
	T.eq(e.level, 4, "plusieurs niveaux d'un coup")
	T.near(e.progress, 1, 1e-9, "reste conservé")
	e, g = P.avancer({ level = 0, progress = 0 }, -50, CFG)
	T.eq(e.level, 0, "durée négative ignorée")
	T.eq(e.progress, 0, "progression intacte")
	e, g = P.avancer({ level = CFG.Max, progress = 3 }, 9999, CFG)
	T.eq(e.level, CFG.Max, "plafond")
	T.eq(g, 0, "rien au maximum")
	T.eq(e.progress, 0, "progression nulle au maximum")
	-- sauvegardes abîmées
	local n = P.normaliser({ level = -3, progress = 0 / 0 }, CFG)
	T.eq(n.level, 0, "niveau négatif -> 0")
	T.eq(n.progress, 0, "NaN -> 0")
	n = P.normaliser(nil, CFG)
	T.eq(n.level, 0, "absente -> 0")
	T.eq(P.normaliser({ level = 999 }, CFG).level, CFG.Max, "trop grand -> max")
	-- migration : rien n'est perdu
	T.eq(P.migrer(18, CFG).level, 18, "Force 18 -> piste 18")
	T.eq(P.migrer(80, CFG).level, CFG.Max, "Force hors bornes plafonnée")
	T.eq(P.force(3, 18), 18, "ancienne Force conservée")
	T.eq(P.force(25, 18), 25, "la piste dépasse l'ancienne Force")
	T.near(P.vitesse(0, 2.5, CFG), 2.5, 1e-9, "ancien bonus de vitesse conservé")
	T.near(P.vitesse(10, 0, CFG), 10 * CFG.VitesseParNiveau, 1e-9, "niveau 10 -> +5 stud/s (V318 : 0,5 par niveau)")
	T.near(P.vitesse(50, 0, CFG), CFG.VitesseMax, 1e-9, "vitesse plafonnée")
	-- œuf évolutif
	T.eq(P.palierOeuf(0, CFG.Oeufs), 1, "œuf de pierre au départ")
	T.eq(P.palierOeuf(12, CFG.Oeufs), 3, "œuf de givre au niveau 12")
	T.eq(P.palierOeuf(50, CFG.Oeufs), #CFG.Oeufs, "dernier œuf au maximum")
end
