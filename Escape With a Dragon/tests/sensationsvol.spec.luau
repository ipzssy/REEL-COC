-- V253 suite : sensations du vol en monture (logique pure Shared/Logic/SensationsVol, valeurs Config/Sensations).
local S = require("../src/ReplicatedStorage/Shared/Logic/SensationsVol")
local C = require("../src/ReplicatedStorage/Shared/Config/Sensations")
local Vol = require("../src/ReplicatedStorage/Shared/Config/Vol")

return function(T)
	local cv, cc = C.Vol, C.Camera
	local CROIS, ELAN = 30, 39

	-- lissage : 0 sans temps, borné à 1, indépendant du découpage des images
	T.eq(S.lissage(3, 0), 0, "lissage nul sans temps")
	T.ok(S.lissage(3, 100) <= 1, "lissage borné")
	do
		local a = 1 - (1 - S.lissage(3, 1 / 30)) ^ 30
		T.near(a, S.lissage(3, 1), 1e-9, "même lissage à 30 et 1 image/s")
	end

	-- énergie : le piqué accélère, la montée ralentit, l'excédent se dissipe à plat
	do
		local e = 0
		for _ = 1, 60 do
			e = S.energie(e, CROIS, -25, 1 / 30, CROIS, ELAN, Vol.VitesseMax, cv)
		end
		T.ok(e > 4, "2 s de piqué : nettement plus vite (" .. e .. ")")
		T.ok(CROIS + e <= ELAN * cv.BonusPiqueMax + 1e-9, "jamais au-delà de élan × bonus")
		local avant = e
		for _ = 1, 90 do
			e = S.energie(e, CROIS, 0, 1 / 30, CROIS, ELAN, Vol.VitesseMax, cv)
		end
		T.ok(e < avant * 0.25 and e >= 0, "à plat, l'excédent se dissipe en douceur")
		local m = 0
		for _ = 1, 60 do
			m = S.energie(m, CROIS, 14, 1 / 30, CROIS, ELAN, Vol.VitesseMax, cv)
		end
		T.ok(m < -2, "montée : ralentit")
		T.ok(CROIS + m >= CROIS * cv.PlancherMontee - 1e-9, "jamais sous le plancher (pas de décrochage)")
		-- piqué interminable : plafond respecté, aucune valeur absurde
		local p = 0
		for _ = 1, 3000 do
			p = S.energie(p, CROIS, -34, 1 / 60, CROIS, ELAN, Vol.VitesseMax, cv)
		end
		T.ok(CROIS + p <= math.min(Vol.VitesseMax, ELAN * cv.BonusPiqueMax) + 1e-9, "piqué long : plafond")
		-- contrôle serveur (MoveCheck : élan × 1,5 + 6) jamais dépassé par le bonus de piqué
		T.ok(ELAN * cv.BonusPiqueMax < ELAN * 1.5 + 6, "bonus de piqué sous le contrôle des déplacements")
		T.eq(S.energie(3, CROIS, -10, 0, CROIS, ELAN, 80, cv), 3, "dt nul : inchangé")
	end

	-- ailes : relances régulières en plané, piqué ailes repliées, cadences selon l'effort
	do
		local relances, total = 0, 0
		for i = 0, 999 do
			local h = i * 0.01
			local a = S.ailes("Plane", 1, h, -4, 35, false, 14, cv)
			total += 1
			if a == "Vol" then
				relances += 1
			end
		end
		T.ok(relances > 0 and relances < total, "plané : quelques battements de relance, pas tout le temps")
		local a2 = S.ailes("Plane", 1, 0.1, -20, 45, false, 14, cv)
		T.eq(a2, "Plane", "piqué : pas de relance")
		local _, cElan = S.ailes("Vol", 1, 0, 0, 38, true, 14, cv)
		T.ok(cElan >= cv.CadenceElan, "élan : battements rapides")
		local _, cMontee = S.ailes("Vol", 1, 0, 12, 20, false, 14, cv)
		T.ok(cMontee >= cv.CadenceMontee, "montée : battements rapides")
		local _, cSurPlace = S.ailes("Vol", 1, 0, 0, 2, false, 14, cv)
		T.ok(cSurPlace >= cv.CadenceStationnaire, "sur place : battements appuyés")
		local _, cMax = S.ailes("Vol", 9, 0, 0, 30, true, 14, cv)
		T.ok(cMax <= 2.2, "cadence bornée")
		local a3, c3 = S.ailes("Decollage", 1.2, 0, 10, 0, false, 14, cv)
		T.ok(a3 == "Decollage" and c3 == 1.2, "décollage inchangé")
	end

	-- son des battements : plus fort en effort
	T.ok(S.forceBattement("Vol", 2, cv) > S.forceBattement("Vol", 1, cv), "battement plus fort en effort")
	T.eq(S.forceBattement("Decollage", 1, cv), cv.ForceBattementMax, "décollage : battement puissant")

	-- traînées : élan ou grande vitesse, jamais en mouvements réduits ni en profil pauvre
	T.ok(S.trainees(38, ELAN, true, false, 1, cv), "élan : traînées")
	T.ok(not S.trainees(20, ELAN, false, false, 1, cv), "croisière lente : pas de traînées")
	T.ok(not S.trainees(45, ELAN, true, true, 1, cv), "réduire les animations : aucune traînée")
	T.ok(not S.trainees(45, ELAN, true, false, 0.35, cv), "profil Faible : aucune traînée")

	-- champ de vision : plus large avec la vitesse, atténué en mouvements réduits
	do
		local lent = S.champ(10, CROIS, ELAN, 0, false, cc)
		local vite = S.champ(ELAN, CROIS, ELAN, 0, false, cc)
		local pique = S.champ(ELAN, CROIS, ELAN, -30, false, cc)
		T.near(lent, cc.ChampBase, 1e-9, "lent : champ de base")
		T.ok(vite > lent + 8, "vite : champ élargi (vent)")
		T.ok(pique > vite, "piqué rapide : encore un peu plus")
		local r = S.champ(ELAN, CROIS, ELAN, 0, true, cc)
		T.ok(r > lent and r < vite, "réduire les animations : effet atténué")
		T.ok(pique < 100, "jamais d'effet fish-eye")
	end

	-- regard : derrière, plongeant, anticipe le virage (roulis > 0 = virage à gauche = cap croissant)
	do
		local yaw, pitch = S.regard(1, 0, 0, false, cc)
		T.near(yaw, 1, 1e-9, "tout droit : regard dans l'axe")
		T.ok(pitch < 0, "caméra légèrement au-dessus (regard plongeant)")
		local yG = S.regard(1, 0.4, 0, false, cc)
		T.ok(yG > 1, "virage à gauche : on regarde vers la gauche")
		local yMax = S.regard(1, 10, 0, false, cc)
		T.near(yMax - 1, cc.AnticipationMax, 1e-9, "anticipation bornée")
		local yR = S.regard(1, 0.4, 0, true, cc)
		T.ok(yR - 1 < yG - 1, "mouvements réduits : anticipation atténuée")
		local _, pPique = S.regard(0, 0, -0.3, false, cc)
		T.ok(pPique < pitch, "piqué : la caméra plonge aussi")
	end

	-- suivi : suspendu après un mouvement manuel, puis repris progressivement
	T.eq(S.poidsSuivi(0, cc), 0, "juste après la souris : aucun suivi")
	T.eq(S.poidsSuivi(cc.RepriseApresControle + cc.RepriseDuree + 1, cc), 1, "puis suivi complet")
	do
		local mi = S.poidsSuivi(cc.RepriseApresControle + cc.RepriseDuree / 2, cc)
		T.ok(mi > 0 and mi < 1, "reprise progressive")
		T.ok(S.tauxSuivi(ELAN, CROIS, ELAN, cc) > S.tauxSuivi(CROIS, CROIS, ELAN, cc), "suivi plus franc en élan")
	end
	-- suivre : chemin le plus court, sans dépasser, convergence sans oscillation
	do
		local y, p = 3.0, 0
		local cible = -3.0 -- à 0,28 rad de l'autre côté du demi-tour
		local ecartPrec = math.abs(S.ecart(y, cible))
		for _ = 1, 200 do
			y, p = S.suivre(y, p, cible, -0.2, S.lissage(2.4, 1 / 60))
			local e = math.abs(S.ecart(y, cible))
			T.ok(e <= ecartPrec + 1e-9, "écart qui ne fait que diminuer")
			ecartPrec = e
		end
		T.ok(ecartPrec < 0.01, "converge vers la cible")
		T.ok(y > 3, "passe par le chemin le plus court (au-delà de pi)")
		T.near(p, -0.2, 0.01, "tangage atteint")
	end
	-- roulis de caméra : opposé et borné
	T.ok(S.roulisCamera(0.4, false, cc) < 0, "roulis de caméra opposé au roulis de la monture")
	T.near(math.abs(S.roulisCamera(5, false, cc)), cc.RoulisCameraMax, 1e-9, "roulis de caméra borné")
	T.ok(math.abs(S.roulisCamera(0.4, true, cc)) < math.abs(S.roulisCamera(0.4, false, cc)), "réduit atténué")
	-- angles <-> direction
	for _, a in { { 0, 0 }, { 1.2, -0.3 }, { -2.5, 0.4 } } do
		local x, y, z = S.direction(a[1], a[2])
		local yaw, pitch = S.angles(x, y, z)
		T.near(S.ecart(yaw, a[1]), 0, 1e-9, "lacet retrouvé")
		T.near(pitch, a[2], 1e-9, "tangage retrouvé")
	end
	do
		local x, _, z = S.direction(0, 0)
		T.near(x, 0, 1e-9, "cap 0 : vers -Z (x)")
		T.near(z, -1, 1e-9, "cap 0 : vers -Z (z)")
	end

	-- ===== V324 (point 14) : spectacle du vol =====
	local sp = C.Spectacle
	T.eq(S.niveauEffets("complets", false, 1, sp), 1, "effets complets")
	T.eq(S.niveauEffets("aucun", false, 1, sp), 0, "effets désactivés")
	T.ok(S.niveauEffets("legers", false, 1, sp) < 1, "effets légers réduits")
	T.ok(S.niveauEffets(nil, true, 1, sp) < 1, "« Réduire les animations » réduit aussi")
	T.ok(S.niveauEffets("complets", false, 0.35, sp) <= 0.35, "profil graphique faible : moins de particules")
	local v0, h0 = S.vent(10, 60, true, sp)
	local v1, h1 = S.vent(60, 60, true, sp)
	T.ok(v1 > v0 and h1 > h0, "le vent forcit et monte dans l'aigu avec la vitesse")
	T.eq((S.vent(60, 60, false, sp)), 0, "pas de vent au sol")
	local l0 = S.tauxEffets(20, 60, true, 1, sp)
	local l1, e1 = S.tauxEffets(60, 60, true, 1, sp)
	T.eq(l0, 0, "pas de lignes de vitesse en vol lent")
	T.ok(l1 > 0 and e1 > 0, "lignes et sillage élémentaire à pleine vitesse")
	T.eq((S.tauxEffets(60, 60, true, 0, sp)), 0, "effets à 0 : aucune particule")
	-- passage : un seul déclenchement, réarmé seulement après un vrai ralentissement
	local arme, dec = true, false
	local n = 0
	for _, vit in { 50, 56, 57, 55, 56.5, 40, 56 } do
		arme, dec = S.passage(arme, vit, 60, sp)
		if dec then
			n += 1
		end
	end
	T.eq(n, 2, "effet de passage : pas de répétition au seuil, réarmé après ralentissement")
	-- pattes : repliées en vol, dépliées au sol, progressivement
	local r = 0
	for _ = 1, 10 do
		r = S.repliPattes(r, "Vol", 0.05, sp)
	end
	T.ok(r > 0.5 and r < 1, "repli progressif")
	for _ = 1, 60 do
		r = S.repliPattes(r, "Vol", 0.05, sp)
	end
	T.eq(r, 1, "pattes repliées en vol")
	for _ = 1, 60 do
		r = S.repliPattes(r, "Atterrissage", 0.05, sp)
	end
	T.eq(r, 0, "pattes dépliées pour se poser")
	local lacet, tang = S.tete(0.4, 0.2, sp)
	T.ok(lacet > 0 and tang < 0, "tête vers l'intérieur du virage, horizon gardé")
	T.ok(math.abs((S.tete(10, 0, sp))) <= sp.TeteMax, "tête bornée")
	local calme, fort = 0, 0
	for k = 0, 100 do
		calme = math.max(calme, math.abs(S.queue(k / 50, 3, 0, 0, sp)))
		fort = math.max(fort, math.abs(S.queue(k / 50, 3, 0, 1, sp)))
	end
	T.ok(fort > calme, "la queue ondule plus fort avec l'effort")
end
