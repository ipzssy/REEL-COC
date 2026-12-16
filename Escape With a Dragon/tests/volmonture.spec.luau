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
	T.ok(altPlane < 60 and altPlane > 60 - 2 * C.ChutePlane - 3, "plané : descente douce")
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
	T.near(sans.croisiere, 30 * 1.35, 1e-9, "croisière = vitesse montée × vol de la selle")
	T.near(sans.elan, 30 * 1.35 * 1.4, 1e-9, "élan")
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
end
