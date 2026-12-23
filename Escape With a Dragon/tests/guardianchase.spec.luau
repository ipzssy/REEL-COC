-- Phase 7 : poursuite jusqu'à l'entrée du village, vitesse plafonnée hors du biome du gardien.
local G = require("../src/ReplicatedStorage/Shared/Logic/GuardianChase")
return function(T)
	T.eq(G.speed(31.6, 12, 12, 18, 0.9), 31.6, "dans son biome : vitesse pleine")
	T.ok(math.abs(G.speed(31.6, 12, 5, 18, 0.9) - 16.2) < 1e-9, "hors biome : 0,9 × 18 = 16,2")
	T.eq(G.speed(14, 1, 0, 18, 0.9), 14, "plafond jamais au-dessus de sa vitesse")
	T.ok(G.speed(31.6, 12, 3, 30, 0.9) < 30, "joueur rapide sans charge : le gardien reste plus lent")
	T.ok(G.keepsTarget(true, 7), "biome 7 : poursuite continue")
	T.ok(G.keepsTarget(true, 1), "biome 1 : poursuite continue")
	T.ok(not G.keepsTarget(true, 0), "entrée du village : abandon")
	T.ok(not G.keepsTarget(false, 5), "œuf lâché : abandon")
	T.ok(G.canAcquire(4, 4, 4), "œuf de son biome : il poursuit")
	T.ok(G.canAcquire(4, 4, 2), "porteur déjà sorti du biome : il poursuit quand même")
	T.ok(not G.canAcquire(4, 4, 0), "village : abandon")
	-- un seul gardien par joueur : porteur d'un œuf du biome 12 à travers tous les biomes
	for traverse = 1, 12 do
		local n = 0
		for gardien = 1, 12 do
			n += if G.canAcquire(gardien, 12, traverse) then 1 else 0
		end
		T.eq(n, 1, "biome " .. traverse .. " : un seul gardien")
	end
	-- poursuite depuis le biome 12 : un porteur non ralenti (facteur 1) distance le gardien hors du biome 12
	local playerCarry = 18 * 1.0
	T.ok(G.speed(31.6, 12, 11, 18, 0.9) < playerCarry, "porteur non ralenti : distance le gardien")
	-- porteur très chargé (facteur 0,45) : rattrapé
	T.ok(G.speed(31.6, 12, 11, 18, 0.9) > 18 * 0.45, "porteur trop chargé : rattrapé")
	-- équité : chaque voleur d'un même biome a son gardien
	local cibles, attente = G.assign({ false }, { "A", "B" })
	T.eq(cibles[1], "A", "le gardien du biome prend le 1er voleur")
	T.eq(#attente, 1, "le 2e voleur attend un renfort")
	T.eq(attente[1], "B", "renfort pour B")
	cibles, attente = G.assign({ "A", "B" }, { "B", "A" })
	T.ok(cibles[1] == "A" and cibles[2] == "B" and #attente == 0, "les poursuites en cours ne changent pas de cible")
	cibles, attente = G.assign({ "A", "B" }, { "B" })
	T.ok(cibles[1] == false and cibles[2] == "B" and #attente == 0, "A au village : B reste poursuivi par le sien")
	cibles, attente = G.assign({ false, "B" }, { "B", "C" })
	T.ok(cibles[1] == "C" and #attente == 0, "un gardien libre est réutilisé avant d'appeler un renfort")
	cibles, attente = G.assign({ false }, { "A", "B", "C", "D" })
	T.eq(#attente, 3, "4 voleurs : 3 renforts")
	-- un seul corps par biome (CQ gardiens V3)
	T.eq(G.pickSingle(nil, {}, {}), nil, "aucun voleur : au repos")
	T.eq(G.pickSingle(nil, { "A", "B" }, { 30, 12 }), "B", "le plus proche d'abord")
	T.eq(G.pickSingle("A", { "A", "B" }, { 30, 12 }), "A", "ne change jamais de cible en cours de poursuite")
	T.eq(G.pickSingle("A", { "B", "C" }, { 50, 20 }), "C", "cible perdue (capturée, village) : voleur suivant")
	T.eq(G.pickSingle("A", {}, {}), nil, "plus de voleur : retour au repaire")

	-- audit F206 : voleur enfui vers le fond, plus loin que le gardien ne peut aller (biome 1 : fond à -460)
	T.ok(G.aPortee(-400, -460, true, 60), "dans le biome : poursuite")
	T.ok(G.aPortee(-519, -460, true, 60), "juste derrière la frontière : la poursuite continue")
	T.ok(not G.aPortee(-521, -460, true, 60), "loin derrière la frontière : il abandonne")
	T.ok(not G.aPortee(-500, -460, false, 60), "abandonné : il ne repart pas tant que le voleur reste derrière")
	T.ok(G.aPortee(-459, -460, false, 60), "le voleur rentre dans le biome : il repart")
	T.ok(G.aPortee(-190, -460, false, 60), "voleur déjà côté village : poursuivi comme avant")
	do -- le complice qui fuit au loin ne garde plus le gardien pour lui tout seul
		local z = { A = -1000, B = -330 }
		local voleurs, dist = {}, {}
		for _, nom in { "A", "B" } do
			if G.aPortee(z[nom], -460, nom == "A", 60) then
				table.insert(voleurs, nom)
				table.insert(dist, math.abs(z[nom] + 456))
			end
		end
		T.eq(G.pickSingle("A", voleurs, dist), "B", "le voleur resté dans le biome est poursuivi")
	end

	-- F318 : aucune bande où un voleur arrêté, hors d'atteinte, garde le gardien pour lui (46 studs avant)
	local CG = require("../src/ReplicatedStorage/Shared/Config/GameConfig").Guardian
	for biome = 1, 12 do
		local corps = CG.BodyLength + (biome - 1) * CG.BodyLengthPerBiome
		local atteinte = corps / 2 + CG.CatchDistance - 4 -- son centre s'arrête 4 studs avant le fond (EggService)
		local abandon = G.abandonFond(corps, CG.CatchDistance, CG.AbandonFond)
		T.ok(abandon > atteinte, `biome {biome} : il n'abandonne pas un voleur qu'il peut encore attraper`)
		T.ok(
			abandon - atteinte <= 10,
			`biome {biome} : hors d'atteinte de {abandon - atteinte} studs au plus, puis il abandonne`
		)
		T.ok(
			not G.aPortee(-460 - 30 - corps / 2, -460, true, abandon),
			`biome {biome} : arrêté derrière la frontière, il est laissé`
		)
	end

	-- Audit F3 : pression du gardien distancé
	local PR = require("../src/ReplicatedStorage/Shared/Config/GameConfig").Guardian.Pression
	T.eq(G.pression(14, 200, 9, PR), 14, "gardien déjà plus rapide : vitesse inchangée")
	T.eq(G.pression(14, 5, 20, PR), 14, "tout près : vitesse normale, jamais de sprint dans le dos")
	T.ok(G.pression(14, 200, 20, PR) > 20, "loin derrière : il revient")
	T.ok(
		G.pression(14, 200, 40, PR) <= 14 * PR.SprintMax + 1e-9,
		"sprint plafonné : un joueur très rapide sème encore"
	)
	for v = 14, 31 do -- sur chaque vitesse de gardien : l'équilibre reste hors de portée de capture
		for porteur = v + 1, v * 1.8, 0.5 do
			local ecart = 300
			for _ = 1, 4000 do
				ecart += (porteur - G.pression(v, ecart, porteur, PR)) * 0.05
			end
			T.ok(ecart > 4 + 0.8 * v, `gardien {v}, porteur {porteur} : un trajet propre reste gagnant ({ecart})`)
			T.ok(ecart < 300, `gardien {v}, porteur {porteur} : il talonne`)
		end
	end

	-- Refonte V2 : variantes hors biome (aucune appliquée par défaut)
	local function o(rule, extra)
		local t = {
			rule = rule,
			freeSpeed = 18,
			carrySpeed = 17.55,
			outsideFactor = 0.9,
			carryFactor = 1.2,
			enduranceSeconds = 40,
			secondsOutside = 0,
			speedOfBiome = function(k)
				return 14 + 1.5 * (k - 1)
			end,
		}
		for k, v in extra or {} do
			t[k] = v
		end
		return t
	end
	T.eq(G.outsideSpeed(27.5, 10, 10, o("porte")), 27.5, "dans son biome : pleine vitesse, toutes règles")
	T.eq(G.outsideSpeed(27.5, 10, 5, o("actuelle")), 16.2, "actuelle : 0,9 × vitesse sans œuf")
	T.eq(G.outsideSpeed(27.5, 10, 5, o("actuelle")), G.speed(27.5, 10, 5, 18, 0.9), "actuelle = ancienne fonction")
	T.near(G.outsideSpeed(27.5, 10, 5, o("porte")), 21.06, 1e-9, "porte : 1,2 × vitesse avec l'œuf")
	T.eq(G.outsideSpeed(27.5, 10, 5, o("degressif")), 20, "dégressif : vitesse du gardien du biome 5")
	T.eq(G.outsideSpeed(27.5, 10, 5, o("endurance", { secondsOutside = 10 })), 27.5, "endurance : pleine vitesse")
	T.eq(G.outsideSpeed(27.5, 10, 5, o("endurance", { secondsOutside = 41 })), 0, "endurance : abandon après 40 s")
	T.eq(G.outsideSpeed(27.5, 10, 5, o("inconnue")), 16.2, "règle inconnue : règle actuelle")

	-- §0.5 : gardien volant (règle R5)
	local A = { DelaiDecollage = 0.8, HauteurDecollage = 6, DelaiAtterrissage = 1, FacteurAir = 1.1, PorteAir = 1.25 }
	T.ok(not G.doitDecoller(nil, 30, A), "cible au sol : reste au sol")
	T.ok(not G.doitDecoller(0.5, 30, A), "cible qui vient de décoller : délai de réaction")
	T.ok(G.doitDecoller(1, 30, A), "cible en vol depuis 1 s, haute : décolle")
	T.ok(not G.doitDecoller(5, 4, A), "vol à ras du sol : rattrapable au sol, il ne décolle pas")
	T.ok(not G.doitAtterrir(nil, A), "cible en l'air : reste en vol")
	T.ok(not G.doitAtterrir(0.4, A), "posée depuis peu : attend")
	T.ok(G.doitAtterrir(1.2, A), "cible posée : il se pose et court")
	T.near(G.airSpeed(20, 5, 5, 30, A), 22, 1e-9, "dans son biome : 1,1 × vitesse au sol")
	T.near(G.airSpeed(20, 5, 3, 10, A), 12.5, 1e-9, "hors biome : 1,25 × vitesse de vol du porteur")
	T.near(G.airSpeed(20, 5, 3, 40, A), 22, 1e-9, "hors biome : jamais au-dessus de sa vitesse")
	T.eq(G.altitudeVisee(200, 0, 120, 6, 5), 109, "plafond respecté")
	T.eq(G.altitudeVisee(-10, 0, 120, 6, 5), 5, "jamais sous le sol")
	T.eq(G.altitudeVisee(50, 0, 120, 6, 5), 50, "altitude de la cible")
	local cands = {
		{ x = 0, y = 0, z = -1, libre = 34 },
		{ x = 0, y = 0.7, z = -0.7, libre = 34 },
		{ x = -0.7, y = 0, z = -0.7, libre = 34 },
	}
	T.eq(G.choisirDirection(cands, 0, 0, -1, 34), 1, "rien ne gêne : tout droit")
	cands[1].libre = 5
	T.eq(G.choisirDirection(cands, 0, 0, -1, 34), 2, "mur devant : passe au-dessus (premier dégagé)")
	cands[2].libre = 3
	T.eq(G.choisirDirection(cands, 0, 0, -1, 34), 3, "mur et plafond : contourne par le côté")
	T.eq(G.choisirDirection(cands, 0, 0, 0, 34), 1, "aucune direction voulue : tout droit")
end
