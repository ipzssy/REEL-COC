-- Corrections du propriétaire (2026-12-16) : entraînement de FORCE du personnage (Shared/Logic/EntrainementForce).
local EF = require("../src/ReplicatedStorage/Shared/Logic/EntrainementForce")
local CFG = require("../src/ReplicatedStorage/Shared/Config/EntrainementForce")
local GC = require("../src/ReplicatedStorage/Shared/Config/GameConfig")
return function(T)
	local c = { RepIntervalSeconds = 1, RepBurst = 2, RepsBase = 10, RepsPente = 1, RepsExposant = 1 }
	-- paliers : base + pente × L^exposant, croissants
	T.eq(EF.repetitionsPourNiveau(1, c), 11, "niveau 1")
	T.eq(EF.repetitionsPourNiveau(5, c), 15, "niveau 5")
	T.eq(EF.repetitionsPourNiveau(0, c), 0, "niveau 0 : rien à faire")
	T.eq(EF.repetitionsCumulees(3, c), 11 + 12 + 13, "cumul")
	T.eq(EF.secondesCumulees(3, c), 36, "temps minimal = répétitions × cadence")

	-- courbe réelle : strictement croissante, douce (jamais plus du double d'un niveau au suivant après le 3e)
	local max = GC.Upgrades.Strength.Max
	local avant = 0
	for L = 1, max do
		local r = EF.repetitionsPourNiveau(L, CFG)
		T.ok(r >= avant, "croissante au niveau " .. L)
		if L > 3 then
			T.ok(r <= avant * 2, "croissance douce au niveau " .. L)
		end
		avant = r
	end

	-- progression : un niveau gagné quand le palier est atteint, le reste repart de 0
	local n, e, g = 0, { reps = 0, total = 0 }, 0
	for _ = 1, 10 do
		n, e, g = EF.repetition(n, e, 50, c)
		T.eq(g, 0, "pas encore de niveau")
	end
	n, e, g = EF.repetition(n, e, 50, c)
	T.ok(g == 1 and n == 1 and e.reps == 0 and e.total == 11, "niveau 1 après 11 répétitions")
	T.near(EF.fraction(n, { reps = 6, total = 0 }, 50, c), 0.5, 1e-9, "jauge à moitié du niveau 2 (12 rép.)")

	-- les niveaux ACHETÉS avant sont conservés : on repart du niveau actuel
	n, e, g = EF.repetition(23, { reps = 0, total = 0 }, 50, c)
	T.ok(n == 23 and e.reps == 1, "niveau acheté 23 conservé, progression vers 24")
	-- maximum : rien ne dépasse, la jauge est pleine, les répétitions comptent dans le total
	n, e, g = EF.repetition(50, { reps = 7, total = 100 }, 50, c)
	T.ok(n == 50 and g == 0 and e.reps == 0 and e.total == 101, "maximum respecté")
	T.eq(EF.fraction(50, e, 50, c), 1, "jauge pleine au maximum")
	n = EF.repetition(80, { reps = 0, total = 0 }, 50, c)
	T.eq(n, 50, "niveau hors bornes ramené au maximum")

	-- sauvegarde abîmée : rien d'invalide ne passe
	local z = EF.normaliser({ reps = 0 / 0, total = -5 })
	T.ok(z.reps == 0 and z.total == 0, "NaN et négatifs remis à 0")
	z = EF.normaliser(nil)
	T.ok(z.reps == 0 and z.total == 0, "état absent")
	z = EF.normaliser({ reps = 3.7, total = 9 })
	T.eq(z.reps, 3, "entier")

	-- cadence (seau de jetons) : une répétition par seconde au plus en moyenne
	local ok, credit = EF.cadence(1, 0, 0, c)
	T.ok(ok and credit == 0, "première répétition de la séance")
	ok, credit = EF.cadence(credit, 0, 0.3, c)
	T.ok(not ok, "trop rapide : refusée")
	ok, credit = EF.cadence(credit, 0.3, 1.0, c)
	T.ok(ok, "après une seconde : acceptée")
	-- gigue : deux messages rapprochés après une attente sont acceptés (crédit 2 au plus)
	ok, credit = EF.cadence(0, 0, 2.5, c)
	T.ok(ok and math.abs(credit - 1) < 1e-9, "crédit plafonné à 2, une répétition consommée")
	ok, credit = EF.cadence(credit, 2.5, 2.55, c)
	T.ok(ok, "message rapproché accepté grâce au crédit")
	ok = EF.cadence(credit, 2.55, 2.6, c)
	T.ok(not ok, "troisième message rapproché refusé")
	-- aucun gain hors ligne ni rattrapage : une heure d'absence ne donne qu'un crédit plafonné
	local acceptees, cr, t = 0, 0, 3600
	for _ = 1, 100 do
		local a
		a, cr = EF.cadence(cr, if acceptees == 0 then 0 else t, t, c)
		if a then
			acceptees += 1
		end
	end
	T.eq(acceptees, 2, "une heure d'attente = 2 répétitions au plus (crédit), jamais 3600")
	-- horloge qui recule : aucun crédit
	ok = EF.cadence(0, 10, 5, c)
	T.ok(not ok, "temps qui recule refusé")

	-- cadence soutenue de tricheur (100 messages/s pendant 60 s) : au plus 60 + 2 répétitions
	local nb, cr2, last = 0, 0, 0
	for i = 1, 6000 do
		local now = i / 100
		local a
		a, cr2 = EF.cadence(cr2, last, now, c)
		last = now
		if a then
			nb += 1
		end
	end
	T.ok(nb <= 62 and nb >= 58, "tricheur borné à la cadence (" .. nb .. ")")

	-- configuration réelle : valeurs saines
	T.ok(CFG.RepIntervalSeconds >= 0.5 and CFG.RepBurst >= 1 and CFG.RepBurst <= 3, "cadence raisonnable")
	T.ok(EF.secondesCumulees(max, CFG) > 3600, "le maximum demande plus d'une heure d'entraînement")
end
