-- Corrections du propriétaire §0.4 : vrai vol en monture (logique pure).
local V = require("../src/ReplicatedStorage/Shared/Logic/VolMonture")
local C = require("../src/ReplicatedStorage/Shared/Config/Vol")
local E = require("../src/ReplicatedStorage/Shared/Logic/Economy")

return function(T)
	local selle = C.Selles.Voltige
	local function params(alt, sol, plafond)
		return {
			croisiere = 40,
			elan = 56,
			montee = selle.montee,
			virage = math.rad(selle.virage),
			acceleration = selle.acceleration,
			altitude = alt,
			sol = sol or 0,
			plafond = plafond or 120,
		}
	end
	local function entree(dx, dz, axe, elan, basculer)
		return { dirX = dx or 0, dirZ = dz or 0, axe = axe or 0, elan = elan == true, basculer = basculer == true }
	end
	-- simulateur : intègre l'altitude et la position
	local function vole(v, secondes, e, alt, plafond)
		local x, z = 0, 0
		local dt = 1 / 60
		local first = true
		for _ = 1, math.floor(secondes / dt) do
			local ent = e
			if first and e.basculer then
				first = false
			elseif e.basculer then
				ent = entree(e.dirX, e.dirZ, e.axe, e.elan, false)
			end
			local vx, vy, vz = V.pas(v, ent, params(alt, 0, plafond), C, dt)
			x += vx * dt
			z += vz * dt
			alt = math.max(0, alt + vy * dt)
		end
		return alt, x, z
	end

	-- Sol : rien ne bouge sans demande de décollage
	local v = V.nouveau(0)
	local alt = vole(v, 1, entree(0, -1), 0)
	T.eq(v.etat, "Sol", "au sol sans décollage")
	T.eq(alt, 0, "aucune altitude")

	-- Décollage puis vol
	alt = vole(v, 0.3, entree(0, 0, 0, false, true), 0)
	T.eq(v.etat, "Decollage", "bascule : décollage")
	T.ok(alt > 3, "le bond du décollage soulève la monture")
	alt = vole(v, 0.6, entree(), alt)
	T.eq(v.etat, "Vol", "après le décollage : vol battu")
	-- Vol stationnaire : altitude tenue sans commande
	local avant = alt
	alt = vole(v, 2, entree(), alt)
	T.ok(math.abs(alt - avant) < 4, "vol stationnaire : altitude tenue")
	T.eq(v.etat, "Vol", "stationnaire : pas de plané (trop lent)")

	-- Montée et descente
	local a0 = alt
	alt = vole(v, 2, entree(0, 0, 1), alt)
	T.ok(alt > a0 + selle.montee * 1.4, "montée : environ montee × durée")
	a0 = alt
	alt = vole(v, 1.5, entree(0, 0, -1), alt)
	T.ok(alt < a0 - 15, "descente rapide (piqué)")

	-- Accélération avec inertie
	alt = vole(v, 0.8, entree(0, 0, 1), alt) -- reprend de la hauteur
	local w = V.nouveau(0)
	w.etat = "Vol"
	vole(w, 0.5, entree(0, -1), 50)
	T.ok(w.vitesse > 5 and w.vitesse < 40, "accélération progressive (inertie)")
	vole(w, 3, entree(0, -1), 50)
	T.near(w.vitesse, 40, 0.01, "croisière atteinte")
	vole(w, 3, entree(0, -1, 0, true), 50)
	T.near(w.vitesse, 56, 0.01, "élan : vitesse supérieure")
	T.eq(w.etat, "Vol", "élan : battements (pas de plané)")
	-- Plané : vol stable sans élan ni montée
	vole(w, C.DelaiPlane + 0.2, entree(0, -1), 60)
	T.eq(w.etat, "Plane", "vol stable : plané")
	local altPlane = vole(w, 2, entree(0, -1), 60)
	T.ok(altPlane <= 60.01 and altPlane > 60 - 2 * C.ChutePlane - 3, "plané : altitude tenue (V324 corrections)")
	vole(w, 0.1, entree(0, -1, 1), 60)
	T.eq(w.etat, "Vol", "monter relance les battements")
	-- Inertie : sans commande, la vitesse décroît lentement
	local v0 = w.vitesse
	vole(w, 1, entree(), 60)
	T.ok(w.vitesse < v0 and w.vitesse > v0 - 15, "inertie : ralentit sans s'arrêter net")

	-- Virages naturels : vitesse de rotation limitée, roulis du bon côté
	local r = V.nouveau(0)
	r.etat, r.vitesse = "Vol", 40
	vole(r, 0.25, entree(-1, 0), 50) -- vers -X = à gauche quand on regarde -Z
	T.ok(r.cap > 0 and r.cap <= math.rad(selle.virage) * 0.25 + 1e-6, "virage limité par l'agilité")
	T.ok(r.roulis > 0.05, "virage à gauche : roulis positif")
	T.ok(r.roulis <= C.RoulisMax + 1e-9, "roulis plafonné")
	vole(r, 3, entree(-1, 0), 50)
	T.near(r.cap, math.pi / 2, 0.01, "cap atteint")
	vole(r, 1.5, entree(-1, 0), 50)
	T.ok(math.abs(r.roulis) < 0.05, "ligne droite : roulis revenu à plat")
	-- demi-tour : freinage pendant la rotation
	local u = V.nouveau(0)
	u.etat, u.vitesse = "Vol", 40
	vole(u, 0.3, entree(0, 1), 50)
	T.ok(u.vitesse < 40, "demi-tour : la monture freine")
	-- selle lourde : virage plus lent
	local lourd = V.nouveau(0)
	lourd.etat, lourd.vitesse = "Vol", 30
	local pl = params(50)
	pl.virage = math.rad(C.Selles.Cuir.virage)
	V.pas(lourd, entree(-1, 0), pl, C, 0.1)
	T.ok(lourd.cap < math.rad(C.Selles.Voltige.virage) * 0.1, "Cuir tourne moins vite que Voltige")

	-- Plafond : la montée s'annule sous le plafond, on est repoussé au-dessus
	local h = V.nouveau(0)
	h.etat = "Vol"
	local altH = vole(h, 10, entree(0, 0, 1), 90, 100)
	T.ok(altH <= 100 and altH >= 100 - C.MargePlafond - 1, "montée bloquée sous le plafond")
	local hh = V.nouveau(0)
	hh.etat = "Vol"
	V.pas(hh, entree(0, 0, 1), params(110, 0, 100), C, 1 / 60)
	T.ok(hh.vy < 0, "au-dessus du plafond : redescend")

	-- Atterrissage : descente jusqu'au sol puis état Sol
	local l = V.nouveau(0)
	l.etat = "Vol"
	local altL = vole(l, 6, entree(0, 0, -1), 30)
	T.ok(l.etat == "Atterrissage" or l.etat == "Sol", "descente jusqu'au sol : atterrissage")
	vole(l, 1, entree(), altL)
	T.eq(l.etat, "Sol", "posé")
	-- atterrissage demandé (bouton) : descend seul
	local d = V.nouveau(0)
	d.etat = "Vol"
	vole(d, 12, entree(0, 0, 0, false, true), 40)
	T.eq(d.etat, "Sol", "bouton atterrir : descend et se pose")

	-- audit F161 : « Atterrir » sans toucher au stick. Le dragon de départ à sa croisière, 37 studs de haut : il glissait de
	-- 66 studs, toute la largeur d'une base
	local cuir = V.vitesses(C.Selles.Cuir, 18, nil, C.Oeuf, C.VitesseMax)
	local function pose(altitude, dz)
		local a = V.nouveau(0)
		a.etat, a.vitesse = "Vol", cuir.croisiere
		local h, chemin, t = altitude, 0, 0
		while a.etat ~= "Sol" and t < 10 do
			local p = params(h)
			p.croisiere, p.elan, p.acceleration = cuir.croisiere, cuir.elan, C.Selles.Cuir.acceleration
			local _, vy, vz = V.pas(a, entree(0, dz, 0, false, t == 0), p, C, 1 / 60)
			h, chemin, t = h + vy / 60, chemin - vz / 60, t + 1 / 60
		end
		return chemin, t
	end
	local chemin, duree = pose(37, 0)
	T.ok(chemin < 18, string.format("bouton atterrir : se pose presque sous soi (%.0f studs)", chemin))
	T.ok(duree < 3.2, "bouton atterrir : posé en moins de 3,2 s")
	T.ok(pose(37, -1) > 40, "stick tenu : le joueur choisit encore où il se pose")
	-- audit F162 : en plané, passer à moins de 3,5 studs au-dessus d'un toit ou de la statue du village ne pose plus
	local function survol(vitesse, sommet)
		local a = V.nouveau(0)
		a.etat, a.vitesse = "Plane", vitesse
		local h, z = 40, 0
		for _ = 1, 180 do
			local _, vy, vz = V.pas(a, entree(0, -1), params(h, if z < -20 and z > -45 then sommet else 0), C, 1 / 60)
			h, z = h + vy / 60, z + vz / 60
			if a.etat == "Atterrissage" or a.etat == "Sol" then
				return "posé"
			end
		end
		return if h >= 39 then "vole" else "descend"
	end
	T.eq(survol(40, 38), "vole", "relief à 2 studs dessous : le vol continue")
	T.eq(survol(40, 39.5), "vole", "relief à un demi-stud, à pleine vitesse : le vol continue")
	T.eq(survol(40, 0), "vole", "sans relief : altitude tenue")
	local lent = V.nouveau(0)
	lent.etat, lent.t, lent.vitesse = "Vol", 1, 3
	V.pas(lent, entree(), params(0.6), C, 1 / 60)
	T.eq(lent.etat, "Atterrissage", "lente et au ras du sol : elle se pose toujours seule")

	-- Animations synchronisées : battements plus rapides en montée et en élan
	local q = V.nouveau(0)
	q.etat, q.vitesse, q.vy = "Vol", 40, 0
	local _, cad0 = V.animation(q, params(50))
	q.vy = 20
	local _, cadM = V.animation(q, params(50))
	q.vy, q.vitesse = 0, 56
	local _, cadE = V.animation(q, params(50))
	T.ok(cadM > cad0 and cadE > cad0, "battements accélérés en montée et en élan")
	q.etat = "Plane"
	T.eq((V.animation(q, params(50))), "Plane", "plané : animation Plane")
	q.etat = "Sol"
	T.eq((V.animation(q, params(50))), "Repos", "au sol : repos")

	-- Vitesses de vol par selle, et poids de l'œuf atténué par la Force
	local sans = V.vitesses(C.Selles.Voltige, 30, nil, C.Oeuf, C.VitesseMax)
	local v = C.Selles.Voltige
	T.near(sans.croisiere, (30 + C.BonusAir) * v.vol, 1e-9, "V324 : croisière = (vitesse montée + BonusAir) × vol")
	T.near(sans.elan, (30 + C.BonusAir) * v.vol * v.elan, 1e-9, "élan")
	local royal = V.vitesses(C.Selles.Royale, 60, nil, C.Oeuf, C.VitesseMax)
	T.eq(royal.elan, C.VitesseMax, "plafond absolu")
	local faible = E.carrySpeedFactor(16, 5, 0.035, 0.45) -- gros œuf, force de départ
	local fort = E.carrySpeedFactor(16, 5 + 2 * 25, 0.035, 0.45) -- Force entraînée
	local avecFaible = V.vitesses(C.Selles.Voltige, 20, faible, C.Oeuf, C.VitesseMax)
	local avecFort = V.vitesses(C.Selles.Voltige, 20, fort, C.Oeuf, C.VitesseMax)
	T.ok(avecFort.croisiere > avecFaible.croisiere, "la Force atténue la pénalité de poids en vol")
	T.ok(avecFaible.croisiere < 20 * faible, "gros œuf, faible Force : voler est plus lent que courir")
	T.ok(avecFaible.montee < C.Selles.Voltige.montee, "le poids réduit aussi la montée")
	local petit = V.vitesses(C.Selles.Voltige, 20, 1, C.Oeuf, C.VitesseMax)
	T.ok(petit.croisiere > 20, "petit œuf porté sans peine : voler reste un peu plus rapide")
	T.ok(petit.croisiere < sans.croisiere, "toujours plus lent qu'à vide")

	-- ===== V324 (point 14) : vol plus rapide et plus nerveux, gardiens toujours utiles =====
	local course = 18 -- GameConfig.Player.BaseWalkSpeed
	local depart = V.vitesses(C.Selles.Cuir, course, nil, C.Oeuf, C.VitesseMax) -- dragon de départ, harnais = Cuir
	T.ok(depart.croisiere >= 1.8 * course, "dragon de départ : croisière ≥ 1,8 × la course")
	T.ok(depart.elan >= 2.5 * course, "dragon de départ : élan ≥ 2,5 × la course")
	local fin = V.vitesses(C.Selles.Royale, 60, nil, C.Oeuf, C.VitesseMax)
	T.eq(fin.croisiere, C.CroisiereMax, "croisière plafonnée (fin de progression)")
	T.ok(fin.elan <= C.VitesseMax, "élan plafonné")
	T.ok(
		V.vitesses(C.Selles.Cuir, 30, nil, C.Oeuf, C.VitesseMax).croisiere > depart.croisiere,
		"la progression (piste, dragon plus rapide) accélère aussi le vol"
	)
	-- avec un œuf : un petit élan, mais toujours sous la vitesse d'un gardien hors de son biome (PorteAir × croisière)
	for _, f in { 1, 0.85, 0.6 } do
		local o = V.vitesses(C.Selles.Royale, 40, f, C.Oeuf, C.VitesseMax)
		T.ok(o.elan > o.croisiere, "élan avec œuf disponible")
		T.ok(o.elan < C.Gardien.PorteAir * o.croisiere, "le gardien volant reste plus rapide que l'élan avec œuf")
	end
	local lourd = V.vitesses(C.Selles.Royale, 20, 0.6, C.Oeuf, C.VitesseMax)
	T.ok(lourd.elan < 20 * 0.6, "gros œuf : même en élan, voler reste plus lent que courir")
	-- élan nerveux : on atteint plus vite une vitesse donnée en tenant l'élan
	local function tempsPour(cible, avecElan)
		local q = V.nouveau(0)
		q.etat, q.vitesse = "Vol", 0
		local dt, t = 1 / 60, 0
		while q.vitesse < cible and t < 10 do
			V.pas(q, entree(0, -1, 0, avecElan, false), params(50), C, dt)
			t += dt
		end
		return t
	end
	T.ok(tempsPour(38, true) < tempsPour(38, false) * 0.8, "l'élan accélère nettement plus fort")
	-- décollage : bond vers l'avant
	local d = V.nouveau(0)
	V.pas(d, entree(0, -1, 0, false, true), params(0), C, 1 / 60)
	T.eq(d.etat, "Decollage", "décollage")
	T.ok(d.vitesse >= 40 * C.ElanDecollage, "le décollage part déjà à une fraction de la croisière")

	-- ===== audit F148 : boutons tactiles, écrans mesurés au simulateur d'appareils =====
	-- largeur et hauteur de la zone sûre (sous la barre Roblox), bouton de saut { x, y, taille }, boutons du HUD
	-- voisins { x, y, taille } : Réglages (bas de la colonne de droite) et Améliorer (bout de la barre du bas)
	local ecrans = {
		A06 = { 705, 280, { 645, 247, 70 }, { { 669, 19, 48 }, { 669, 78, 48 }, { 462, 249, 48 } } },
		Iphone16Pro = { 750, 343, { 690, 289, 70 }, { { 712, 23, 49 }, { 712, 84, 49 }, { 489, 310, 49 } } },
		RedmiPadSE = { 959, 541, { 849, 391, 120 }, { { 917, 46, 62 }, { 917, 124, 62 }, { 640, 505, 62 } } },
		Ipad10 = { 1179, 761, { 1069, 611, 120 }, { { 1103, 101, 109 }, { 1103, 237, 109 }, { 831, 691, 109 } } },
	}
	local function touche(a, b) -- deux disques se recouvrent
		local dx, dy = a[1] - b[1], a[2] - b[2]
		return math.sqrt(dx * dx + dy * dy) < (a[3] + b[3]) / 2
	end
	for nom, e in ecrans do
		local l, h = e[1], e[2]
		local places = if math.min(l, h) <= C.Tactile.Seuil then C.Tactile.Petit else C.Tactile.Grand
		local b = {}
		for cle, p in places do
			b[cle] = { l - p[1], h - p[2], p[3] }
			T.ok(p[3] >= 48, nom .. " : bouton assez grand pour le doigt (" .. cle .. ")")
			T.ok(
				b[cle][1] + p[3] / 2 <= l and b[cle][2] + p[3] / 2 <= h and b[cle][2] - p[3] / 2 >= 0,
				nom .. " : bouton entier à l'écran (" .. cle .. ")"
			)
			for i, v in e[4] do
				T.ok(not touche(b[cle], v), nom .. " : " .. cle .. " ne recouvre pas le bouton " .. i .. " du HUD")
			end
		end
		T.ok(not touche(b.voler, e[3]), nom .. " : « Voler » laisse le bouton de saut libre")
		local vol = { "monter", "descendre", "elan", "atterrir" } -- affichés ensemble, en vol
		for i, x in vol do
			for j = i + 1, #vol do
				T.ok(not touche(b[x], b[vol[j]]), nom .. " : " .. x .. " et " .. vol[j] .. " séparés")
			end
		end
	end
end
