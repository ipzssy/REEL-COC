-- Trajectoire des vols groupés (2026-12-17) : continuité (aucune téléportation), passages obligés, ailes.
local TV = require("../src/ReplicatedStorage/Shared/Logic/TrajectoireVol")
local HV = require("../src/ReplicatedStorage/Shared/Config/HabitatsVol")

local CFG = HV.Vol
local E = require("../src/ReplicatedStorage/Shared/Config/EchelleBase")
local COLLECTEUR = TV.v(0, 1 * E, -10 * E) -- Layout.Local.Collector (bases compactes)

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

	-- V248 : places de dépôt étalées et étagées (deux dépôts simultanés ne se superposent pas)
	local places = TV.placesDepot(HV.Habitats, COLLECTEUR, HV.Depots)
	T.eq(#places, #HV.Habitats, "une place par habitat")
	local stats = {}
	for i, h in HV.Habitats do
		local perchoir = TV.v(h.x, h.sol + 1, h.z)
		stats[i] = TV.stationnaire(COLLECTEUR, perchoir, CFG, places[i])
		T.ok(stats[i].y >= COLLECTEUR.y + CFG.HauteurStationnaire - 1e-9, `place {i} : au-dessus du bassin`)
		-- même trajectoire continue avec la place : aucun saut, passages obligés
		local aller = TV.chemin(TV.pointsAller(perchoir, stats[i], h.sortie, CFG))
		local total, arrivee = TV.duree(TV.dureeAller(aller.longueur, 16, CFG), CFG)
		local vol = TV.vol(perchoir, COLLECTEUR, h.sortie, total, arrivee, CFG, places[i])
		T.ok(dist(TV.position(vol, arrivee, CFG), stats[i]) < 1e-6, `place {i} : dépôt à sa place`)
		T.ok(dist(TV.position(vol, total, CFG), perchoir) < 1e-6, `place {i} : retour sur le lit`)
		local t, p = -0.5, TV.position(vol, -0.5, CFG)
		while t < total + 1 do
			t += 0.01
			local q = TV.position(vol, t, CFG)
			T.ok(dist(p, q) < 1.2, `place {i} : saut à t = {t}`)
			p = q
		end
	end
	-- deux places quelconques : écart d'au moins 3 studs (étage ou côté)
	for i = 1, #stats do
		for j = i + 1, #stats do
			T.ok(dist(stats[i], stats[j]) >= 3, `places {i} et {j} trop proches ({dist(stats[i], stats[j])})`)
		end
	end
	-- sans place : comportement d'avant (serveur)
	local h1 = HV.Habitats[1]
	local p1 = TV.v(h1.x, h1.sol + 1, h1.z)
	local avant = TV.stationnaire(COLLECTEUR, p1, CFG)
	T.ok(math.abs(avant.y - (COLLECTEUR.y + CFG.HauteurStationnaire)) < 1e-9, "sans place : hauteur d'origine")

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

	-- V253 : sortie HORIZONTALE des habitats couverts (Grotte, Écurie, Donjon, Voûte, Balcon) avant la montée, et
	-- entrée horizontale à l'atterrissage. Vérifié sur la trajectoire réellement dessinée (avec la place de dépôt).
	local couverts = 0
	for i, h in HV.Habitats do
		local sortie = h.sortie
		if not sortie or sortie.avant <= 0 then
			continue
		end
		couverts += 1
		local perchoir = TV.v(h.x, h.sol + 1, h.z)
		local aller = TV.chemin(TV.pointsAller(perchoir, stats[i], sortie, CFG))
		local total, arrivee = TV.duree(TV.dureeAller(aller.longueur, 16, CFG), CFG)
		local vol = TV.vol(perchoir, COLLECTEUR, sortie, total, arrivee, CFG, places[i])
		-- l'habitat regarde le collecteur : avancée et écart latéral mesurés dans CE repère
		local avantH = TV.dirH(perchoir, COLLECTEUR)
		local lateralH = TV.v(-avantH.z, 0, avantH.x)
		local function mesure(q)
			local d = TV.sub(q, perchoir)
			return d.x * avantH.x + d.z * avantH.z, d.x * lateralH.x + d.z * lateralH.z, d.y
		end
		local maxLat = 0
		local function verifie(q, quand)
			local av, lat, dy = mesure(q)
			if av < sortie.avant - 0.5 and av > -1 then
				T.ok(dy <= sortie.hauteur + 0.6, `habitat {i} ({quand}) : trop haut sous l'abri ({dy} studs à {av})`)
				T.ok(dy >= -CFG.Accroupissement - 0.6, `habitat {i} ({quand}) : sous le lit ({dy})`)
				maxLat = math.max(maxLat, math.abs(lat))
			end
		end
		local t = 0
		while t < arrivee do
			verifie(TV.position(vol, t, CFG), "sortie")
			t += 0.01
		end
		t = vol.phases.finDepot
		while t <= total do
			verifie(TV.position(vol, t, CFG), "entrée")
			t += 0.01
		end
		T.ok(maxLat < 2.5, `habitat {i} : sortie de biais ({maxLat} studs)`)
		-- le dragon a bien quitté l'abri avant de monter haut
		local av, _, dy = mesure(TV.surChemin(vol.aller, 0.5))
		T.ok(av > sortie.avant or dy > sortie.hauteur, `habitat {i} : la montée commence dehors`)
	end
	-- V312 (2026-12-19) : nids ouverts en double arc, tous à décollage vertical (aucun abri couvert)
	T.eq(couverts, 0, "V312 : aucun habitat couvert")
	-- habitat ouvert : trajectoire d'origine (montée directe)
	local ouvert = HV.Habitats[2]
	T.eq(ouvert.sortie, nil, "habitat 2 (chêne) ouvert")
	local po = TV.v(ouvert.x, ouvert.sol + 1, ouvert.z)
	T.eq(#TV.pointsAller(po, TV.stationnaire(COLLECTEUR, po, CFG), nil, CFG), 5, "ouvert : 5 points (inchangé)")
end
