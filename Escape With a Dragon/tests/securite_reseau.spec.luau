-- CQ phase 1 (refonte V2) : contrôles serveur face à un réseau réel (latence, gigue, pertes, reprises), aux montures,
-- aux téléportations voulues par le jeu, et aux vrais tricheurs. Simulation déterministe : la position que le serveur
-- reçoit est celle du client, retardée par le réseau ; le serveur mesure toutes les 0,5 s (± retard d'ordonnancement).
local M = require("../src/ReplicatedStorage/Shared/Logic/MoveCheck")

local function rng(seed)
	local x = seed % 2147483647
	if x <= 0 then
		x += 2147483646
	end
	return function()
		x = (x * 48271) % 2147483647
		return x / 2147483647
	end
end

-- Une partie de `duree` secondes : le client court à `vitesse` × facteur (1 = honnête) ; renvoie (signalements, sauts).
-- reseau : ping de base, gigue, probabilité et durée des coupures (les positions reçues s'arrêtent puis rattrapent),
-- teleports : instants (s) où le jeu téléporte le joueur de 300 studs (retour à la base, évacuation de nuit…).
local function partie(seed, vitesse, triche, reseau, teleports)
	local r = rng(seed)
	local dt = 1 / 30
	local hist = {} -- positions du client : { t, x }
	local x, t = 0, 0
	local tr = M.newTracker()
	local last, lastAt = nil, 0
	local nextSample = 0.5
	local coupureFin, coupureDebut = -1, -1
	local tpi = 1
	local dir = 1
	while t < reseau.duree do
		t += dt
		-- le joueur change parfois de direction (les mesures restent horizontales et en valeur absolue)
		if r() < 0.01 then
			dir = -dir
		end
		x += dir * vitesse * triche * dt
		if teleports and teleports[tpi] and t >= teleports[tpi] then
			x += 300
			tpi += 1
		end
		table.insert(hist, { t, x })
		if t >= nextSample then
			nextSample = t + 0.5 + (r() - 0.3) * 0.15 -- ordonnancement du serveur : 0,455 à 0,605 s
			-- coupure réseau : plus rien n'arrive pendant 0,5 à reseau.coupure s, puis tout arrive d'un coup
			if t > coupureFin and r() < reseau.pCoupure then
				coupureDebut = t - reseau.ping
				coupureFin = t + 0.5 + r() * (reseau.coupure - 0.5)
			end
			local retard = reseau.ping + r() * reseau.gigue
			local vu = t - retard
			if t < coupureFin then
				vu = math.min(vu, coupureDebut) -- figé au début de la coupure
			end
			local pos = 0
			for i = #hist, 1, -1 do
				if hist[i][1] <= vu then
					pos = hist[i][2]
					break
				end
			end
			if last then
				M.feed(tr, M.judgeStep(math.abs(pos - last), t - lastAt, vitesse))
			end
			last, lastAt = pos, t
		end
	end
	return tr.flags, tr.jumps
end

return function(T)
	local reseaux = {
		{ nom = "bon (40 ms)", ping = 0.04, gigue = 0.03, pCoupure = 0, coupure = 0.5, duree = 120 },
		{
			nom = "mobile (150 ms, gigue 120 ms)",
			ping = 0.15,
			gigue = 0.12,
			pCoupure = 0.01,
			coupure = 1.5,
			duree = 120,
		},
		{
			nom = "mauvais (300 ms, gigue 250 ms, coupures 2 s)",
			ping = 0.3,
			gigue = 0.25,
			pCoupure = 0.03,
			coupure = 2,
			duree = 120,
		},
	}
	-- vitesses légitimes : marche, entraînement maximal, porteur d'œuf, monture au sol, monture au maximum
	local vitesses = { 18, 33, 14, 40, 60 }
	for _, R in reseaux do
		for _, v in vitesses do
			local faux = 0
			for seed = 1, 200 do
				faux += partie(seed * 13 + v, v, 1, R)
			end
			T.eq(
				faux,
				0,
				`réseau {R.nom}, {v} studs/s : aucun signalement d'un joueur honnête (200 parties de 2 min)`
			)
		end
	end
	-- téléportations voulues par le jeu : comptées comme « sauts », jamais comme vitesse anormale
	do
		local f, s = partie(7, 18, 1, reseaux[2], { 10, 30.2, 30.7, 60 })
		T.eq(f, 0, "téléportations légitimes (dont deux à 0,5 s d'écart) : aucun signalement")
		T.ok(s >= 3, "téléportations comptées à titre d'information")
	end
	-- vrais tricheurs : vitesse ×2 et ×3 signalés, même sur un bon réseau, en moins de 2 minutes
	for _, k in { 2, 3 } do
		local pris = 0
		for seed = 1, 50 do
			if partie(seed, 18, k, reseaux[1]) > 0 then
				pris += 1
			end
		end
		T.eq(pris, 50, `vitesse ×{k} : signalée dans les 50 parties`)
	end
	-- limite connue : une triche légère (×1,4) reste sous la tolérance (choix : aucun faux positif)
	local legers = 0
	for seed = 1, 50 do
		if partie(seed, 18, 1.4, reseaux[1]) > 0 then
			legers += 1
		end
	end
	T.eq(legers, 0, "limite connue : ×1,4 n'est pas signalé (tolérance ×1,5 + 6 studs/s)")

	-- retour d'œuf : un joueur honnête, même vu 300 ms en avance par le serveur, n'est jamais refusé ; un œuf « téléporté »
	-- (temps < distance / (vitesse × 1,5)) l'est
	for _, d in { 200, 600, 1500, 3000 } do
		for _, v in { 14, 18, 26, 60 } do
			T.ok(M.eggPlausible(d, d / v, v), `œuf rapporté honnêtement : {d} studs à {v}`)
			T.ok(M.eggPlausible(d, d / v - 0.3, v), `position client en avance de 300 ms tolérée : {d} studs à {v}`)
			T.ok(not M.eggPlausible(d, 0.5, v), `œuf téléporté refusé : {d} studs en 0,5 s`)
		end
	end
end
