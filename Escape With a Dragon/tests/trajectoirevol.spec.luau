-- Trajectoire des vols groupés (2026-12-17) : continuité (aucune téléportation), passages obligés, ailes.
local TV = require("../src/ReplicatedStorage/Shared/Logic/TrajectoireVol")
local HV = require("../src/ReplicatedStorage/Shared/Config/HabitatsVol")

local CFG = HV.Vol
local COLLECTEUR = TV.v(0, 1, -10)

local function dist(a, b)
	return TV.len(TV.sub(a, b))
end

return function(T)
	-- profil de vitesse : bornes, monotone, vitesse nulle aux extrémités
	T.near(TV.profil(0, 0.3), 0, 1e-9, "profil(0)")
	T.near(TV.profil(1, 0.3), 1, 1e-9, "profil(1)")
	local prec = 0
	for k = 1, 100 do
		local s = TV.profil(k / 100, 0.3)
		T.ok(s >= prec - 1e-12, "profil croissant")
		prec = s
	end
	T.ok(TV.profil(0.001, 0.3) < 1e-5, "départ à vitesse nulle")
	T.ok(1 - TV.profil(0.999, 0.3) < 1e-5, "arrivée à vitesse nulle")

	for i, h in HV.Habitats do
		local perchoir = TV.v(h.x, h.sol + 1, h.z)
		local stat = TV.stationnaire(COLLECTEUR, perchoir, CFG)
		local aller = TV.chemin(TV.pointsAller(perchoir, stat, h.sortie, CFG))
		local duree = TV.dureeAller(aller.longueur, 16, CFG)
		T.ok(duree >= CFG.AllerMin and duree <= CFG.AllerMax, `habitat {i} : durée bornée`)
		local total, arrivee = TV.duree(duree, CFG)
		local vol = TV.vol(perchoir, COLLECTEUR, h.sortie, total, arrivee, CFG)
		-- passages obligés
		T.ok(dist(TV.position(vol, 0, CFG), perchoir) < 1e-6, `habitat {i} : part du lit`)
		T.ok(dist(TV.position(vol, arrivee, CFG), vol.stat) < 1e-6, `habitat {i} : au-dessus du collecteur`)
		T.ok(dist(TV.position(vol, total, CFG), perchoir) < 1e-6, `habitat {i} : revient sur le lit`)
		T.ok(dist(TV.position(vol, total + 5, CFG), perchoir) < 1e-6, `habitat {i} : posé ensuite`)
		T.ok(vol.stat.y > COLLECTEUR.y + 5, `habitat {i} : dépôt au-dessus du bassin`)
		-- continuité : entre deux instants proches, le déplacement reste petit (aucun saut, même aux changements
		-- de phase) ; vitesse maximale plausible pour la durée du trajet
		local dt = 0.01
		local vmax = 0
		local t = -1
		local p = TV.position(vol, t, CFG)
		local plusBas = math.huge
		while t < total + 2 do
			t += dt
			local q = TV.position(vol, t, CFG)
			local d = dist(p, q)
			vmax = math.max(vmax, d / dt)
			T.ok(d < 1.2, `habitat {i} : saut de {d} studs à t = {t}`)
			if t > arrivee * 0.3 and t < arrivee * 0.7 then
				plusBas = math.min(plusBas, q.y)
			end
			p = q
		end
		T.ok(vmax < 3 * aller.longueur / (arrivee - CFG.Accroupi) + 5, `habitat {i} : vitesse max {vmax}`)
		-- en croisière, le dragon passe au-dessus de son habitat de départ (évite le sol et les murs bas)
		T.ok(plusBas > perchoir.y + 2, `habitat {i} : croisière trop basse ({plusBas})`)
		-- client en retard : la position ne dépend que du temps (même valeur recalculée à froid)
		local vol2 = TV.vol(perchoir, COLLECTEUR, h.sortie, total, arrivee, CFG)
		T.ok(dist(TV.position(vol, total * 0.37, CFG), TV.position(vol2, total * 0.37, CFG)) < 1e-9, "reprise exacte")
	end

	-- phases dans l'ordre
	local total, arrivee = TV.duree(4, CFG)
	local ph = TV.phases(total, arrivee, CFG)
	local ordre = {}
	local t = -0.5
	while t < total + 0.5 do
		local n = TV.nomPhase(t, ph)
		if ordre[#ordre] ~= n then
			table.insert(ordre, n)
		end
		t += 0.05
	end
	T.eq(table.concat(ordre, ","), "Repos,Accroupi,Decollage,Vol,Depot,Retour,Atterrissage,Repos", "ordre des phases")

	-- secousse amortie : nulle au contact et après
	T.eq(TV.secousse(0, CFG), 0, "secousse au contact")
	T.eq(TV.secousse(CFG.SecousseDuree, CFG), 0, "secousse finie")
	T.ok(TV.secousse(CFG.SecousseDuree * 0.15, CFG) < 0, "le corps s'écrase d'abord")

	-- ailes : battements forts au décollage, plané en descente rapide, cadence bornée en montée
	local a, c = TV.ailes("Decollage", 0, 0, 16, CFG)
	T.eq(a, "Vol", "décollage : battements")
	T.eq(c, CFG.CadenceDecollage, "décollage : cadence forte")
	a = TV.ailes("Vol", -4, 14, 16, CFG)
	T.eq(a, "Plane", "descente rapide : plané")
	a, c = TV.ailes("Vol", 30, 10, 16, CFG)
	T.eq(c, CFG.CadenceMax, "montée : cadence plafonnée")
	T.eq((TV.ailes("Repos", 0, 0, 16, CFG)), "Repos", "posé")
end
