-- V253 : corps vivant (pattes repliées / tendues, respiration, clignements, queue, tête, ailes) : continuité,
-- bornes, désynchronisation entre dragons.
local CV = require("../src/ReplicatedStorage/Shared/Logic/CorpsVivant")
local TV = require("../src/ReplicatedStorage/Shared/Logic/TrajectoireVol")
local HV = require("../src/ReplicatedStorage/Shared/Config/HabitatsVol")

local C = HV.Corps
local V = HV.Vol

local function etat(phase, horloge, graine, repli)
	return {
		horloge = horloge,
		graine = graine,
		phase = phase,
		repli = repli or 0,
		respiration = CV.respiration(horloge, graine, math.huge, phase ~= "Repos", C),
		roulis = 0,
		regard = 0,
		regardBas = 0,
		clignement = CV.clignement(horloge, graine, C),
		complet = true,
	}
end

return function(T)
	local total, arrivee = TV.duree(4, V)
	local ph = TV.phases(total, arrivee, V)

	-- pattes : au sol avant le saut et après l'amorti, repliées en croisière, tendues juste avant le contact
	T.eq(CV.repliPattes(-1, ph, C), 0, "posé avant le vol")
	T.eq(CV.repliPattes(ph.accroupi, ph, C), 0, "accroupi : pattes au sol")
	T.ok(math.abs(CV.repliPattes((ph.decollage + ph.finAller) / 2, ph, C) - 1) < 1e-9, "aller : repliées")
	T.ok(
		math.abs(CV.repliPattes((ph.finDepot + ph.debutAtterrissage) / 2 - 0.5, ph, C) - 1) < 1e-9,
		"retour : repliées"
	)
	T.ok(CV.repliPattes(ph.total - 0.02, ph, C) < 0, "juste avant le contact : tendues vers l'avant")
	T.ok(CV.repliPattes(ph.debutAtterrissage, ph, C) < 1, "l'extension commence AVANT l'atterrissage")
	T.ok(math.abs(CV.repliPattes(ph.total + C.Amorti + 0.01, ph, C)) < 1e-9, "repos après l'amorti")
	T.eq(CV.repliPattes(3, nil, C), 0, "sans vol : posé")
	-- continuité (aucun saut de pose)
	local t, prec = -0.5, CV.repliPattes(-0.5, ph, C)
	while t < total + 2 do
		t += 0.01
		local r = CV.repliPattes(t, ph, C)
		T.ok(math.abs(r - prec) < 0.08, `repli continu à t = {t}`)
		T.ok(r <= 1 + 1e-9 and r >= C.ExtensionTendue - 1e-9, "repli borné")
		prec = r
	end

	-- respiration : bornée, plus ample juste après l'atterrissage, discrète en vol
	local maxRepos, maxEssouffle, maxVol = 0, 0, 0
	for k = 0, 2000 do
		local h = k * 0.01
		maxRepos = math.max(maxRepos, math.abs(CV.respiration(h, 0.3, math.huge, false, C)))
		maxEssouffle = math.max(maxEssouffle, math.abs(CV.respiration(h, 0.3, 0, false, C)))
		maxVol = math.max(maxVol, math.abs(CV.respiration(h, 0.3, math.huge, true, C)))
	end
	T.ok(maxRepos <= C.RespirationRepos + 1e-9 and maxRepos > C.RespirationRepos * 0.9, "respiration au repos")
	T.ok(maxEssouffle > maxRepos * 1.5, "essoufflement après le vol")
	T.ok(maxVol < maxRepos * 0.5, "souffle discret en vol")

	-- clignements : fréquents mais brefs, jamais au même instant pour deux dragons
	local fermes, simultanes, total1 = 0, 0, 0
	for k = 0, 60000 do
		local h = k * 0.005 -- 300 s
		local a = CV.clignement(h, 0.12, C)
		local b = CV.clignement(h, 0.67, C)
		T.ok(a >= 0 and a <= 1, "clignement borné")
		if a > 0.5 then
			fermes += 1
		end
		if a > 0.5 and b > 0.5 then
			simultanes += 1
		end
		total1 += 1
	end
	local part = fermes / total1
	T.ok(part > 0.01 and part < 0.06, `yeux fermés {part * 100} % du temps`)
	T.ok(simultanes < fermes * 0.2, "deux dragons ne clignent presque jamais ensemble")

	-- cadence selon la taille : grand = plus lent, borné
	T.ok(CV.cadenceTaille(30, C) < CV.cadenceTaille(10, C), "grand dragon : battements plus lents")
	T.ok(CV.cadenceTaille(1000, C) >= C.CadenceTailleMin, "cadence minimale")
	T.ok(CV.cadenceTaille(1, C) <= C.CadenceTailleMax, "cadence maximale")
	T.ok(CV.roulisTaille(40, C) < CV.roulisTaille(10, C), "grand dragon : s'incline moins")

	-- ailes proportionnées : espèce prioritaire, famille, borne
	T.eq(CV.facteurAiles("ArdentEternel", "Behemoth", HV.Ailes), HV.Ailes.Especes.ArdentEternel, "espèce")
	T.eq(CV.facteurAiles("Inconnu", "Behemoth", HV.Ailes), HV.Ailes.Familles.Behemoth, "famille")
	T.eq(CV.facteurAiles("Inconnu", "Raie", HV.Ailes), 1, "raie inchangée")
	T.ok(CV.facteurAiles("X", "Y", { Especes = { X = 9 }, Familles = {}, Max = 1.4 }) == 1.4, "borné")

	-- cabré : seulement pendant l'atterrissage, nul au contact
	T.eq(CV.cabre(ph.finAller, ph, C), 0, "pas de cabré en route")
	T.ok(CV.cabre((ph.debutAtterrissage + ph.total) / 2, ph, C) > 0, "cabré au freinage")
	T.ok(CV.cabre(ph.total - 1e-4, ph, C) < 0.01, "cabré effacé au contact")

	-- battement : détection du passage, y compris quand la boucle recommence
	T.ok(CV.battementPasse(0.2, 0.3, C), "passage simple")
	T.ok(not CV.battementPasse(0.3, 0.4, C), "déjà passé")
	T.ok(CV.battementPasse(0.9, 0.3, C), "boucle recommencée")
	T.ok(not CV.battementPasse(nil, 0.3, C), "phase inconnue")

	-- pose : pattes repliées en vol, aucune patte touchée au repos ; queue et tête désynchronisées
	local enVol = CV.pose(etat("Vol", 10, 0.4, 1), C)
	T.ok(enVol["Cuisse.L"] and enVol["Cuisse.L"].x == C.Repli.Cuisse, "cuisse repliée")
	T.ok(enVol["AvantBras.R"] and enVol["AvantBras.R"].x == C.Repli.AvantBras, "avant-bras replié")
	local repos = CV.pose(etat("Repos", 10, 0.4, 0), C)
	T.eq(repos["Cuisse.L"], nil, "pattes non touchées au repos")
	T.ok(repos.Torse ~= nil and repos.Queue5 ~= nil and repos.Tete ~= nil, "respiration, queue, tête")
	local autre = CV.pose(etat("Repos", 10, 0.9, 0), C)
	T.ok(math.abs(repos.Queue3.z - autre.Queue3.z) > 1e-3, "deux dragons : queues décalées")
	local reduit = etat("Vol", 10, 0.4, 1)
	reduit.complet = false
	local simple = CV.pose(reduit, C)
	T.eq(simple.Torse, nil, "niveau réduit : pattes seulement")
	T.ok(simple["Cuisse.L"] ~= nil, "niveau réduit : pattes gardées")
	-- tête bornée même dans un virage serré vers une cible lointaine
	local e = etat("Vol", 3, 0.2, 1)
	e.roulis, e.regard = math.rad(35), math.rad(80)
	local p = CV.pose(e, C)
	local total3 = p.Cou1.z + p.Cou2.z + p.Tete.z
	T.ok(total3 <= C.RegardMax + 1e-6, "regard borné")
	T.ok(p.Tete.y < 0, "la tête compense le roulis")
	-- freinage : ailes balayées à l'atterrissage seulement
	T.ok(CV.pose(etat("Atterrissage", 1, 0.5, -0.2), C)["AileBras.L"] ~= nil, "ailes freinent")
	T.eq(CV.pose(etat("Vol", 1, 0.5, 1), C)["AileBras.L"], nil, "ailes laissées aux pistes en croisière")

	-- audit (F516) : la gueule s'ouvre au lieu de rentrer dans le crâne. Rotation simulée : un angle en degrés.
	local mt = {}
	mt.__index = mt
	mt.__eq = function(a, b)
		return a.angle == b.angle
	end
	function mt.Inverse(a)
		return setmetatable({ angle = -a.angle }, mt)
	end
	local function rot(angle)
		return setmetatable({ angle = angle }, mt)
	end
	local ouverte = CV.machoire(rot(-32), nil)
	T.eq(ouverte.angle, 32, "rugissement : la mâchoire descend")
	T.eq(CV.machoire(ouverte, ouverte), nil, "Animator à l'arrêt : jamais retournée deux fois")
	T.eq(CV.machoire(rot(-20), ouverte).angle, 20, "image suivante : nouvelle pose remise à l'endroit")
	T.eq(CV.machoire(rot(0), nil).angle, 0, "gueule fermée : reste fermée")
	local os, ecrit = rot(0), nil -- une piste rejouée puis figée pendant dix images
	for _, a in { 0, -10, -30, -44, -44, -44, -30, -5, 0, 0 } do
		if not ecrit or -ecrit.angle ~= a then
			os = rot(a) -- l'Animator réécrit l'os
		end
		local t = CV.machoire(os, ecrit)
		if t then
			os, ecrit = t, t
		end
		T.eq(os.angle, -a, "toujours ouverte vers le bas")
	end
	-- chaque jeu de pistes de dragon est inscrit dans Animations.MachoireInversee (les lézards n'ont pas de mâchoire)
	local source = require("@lune/fs").readFile("src/ReplicatedStorage/Shared/Config/Animations.luau")
	source = string.gsub(source, "\r", "")
	local n = 0
	for nom in string.gmatch(source, "\n\t(Dragon_%w+) = {") do
		n += 1
		T.ok(string.find(source, "\n\t" .. nom .. " = true,", 1, true) ~= nil, "gueule à l'endroit : " .. nom)
	end
	T.ok(n >= 6, "les six squelettes de dragon sont trouvés")
end
