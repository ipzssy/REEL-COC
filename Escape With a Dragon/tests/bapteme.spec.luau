-- V253 : baptême de l'air (Shared/Logic/Bapteme) et son conseil (Shared/Logic/Assistance, identifiant « bapteme »).
local B = require("../src/ReplicatedStorage/Shared/Logic/Bapteme")
local A = require("../src/ReplicatedStorage/Shared/Logic/Assistance")
local GC = require("../src/ReplicatedStorage/Shared/Config/GameConfig")
local Vol = require("../src/ReplicatedStorage/Shared/Config/Vol")

return function(t)
	local cfg = GC.PremiereExperience.Bapteme
	local function infos(o)
		local i = { fait = false, revenu = 20, ameliorations = 0, secondesJeu = 30, dragons = 1 }
		for k, v in o or {} do
			i[k] = v
		end
		return i
	end

	-- proposition : après la 1re amélioration, ou au plus tard DelaiSecours s de jeu (revenu déjà gagné)
	t.ok(not B.proposable(infos(), cfg), "début de partie : pas encore proposé")
	t.ok(B.proposable(infos({ ameliorations = 1 }), cfg), "1re amélioration achetée : proposé")
	t.ok(B.proposable(infos({ secondesJeu = cfg.DelaiSecours }), cfg), "amélioration tardive : proposé à 3 min")
	t.ok(not B.proposable(infos({ ameliorations = 1, revenu = 0 }), cfg), "jamais avant le 1er revenu")
	t.ok(not B.proposable(infos({ ameliorations = 1, fait = true }), cfg), "une seule fois par profil")
	t.ok(not B.proposable(infos({ ameliorations = 1, dragons = 0 }), cfg), "il faut un dragon")

	-- joueurs expérimentés : connu d'office, jamais imposé
	t.ok(not B.connu({ eclosions = 1, selles = 0, rebirths = 0, monture = false }), "débutant : à découvrir")
	t.ok(B.connu({ eclosions = 0, selles = 1, rebirths = 0, monture = false }), "selle achetée : connu")
	t.ok(B.connu({ eclosions = 0, selles = 0, rebirths = 1, monture = false }), "Rebirth : connu")
	t.ok(B.connu({ eclosions = 0, selles = 0, rebirths = 0, monture = true }), "monture choisie : connu")
	t.ok(B.connu({ eclosions = 4, selles = 0, rebirths = 0, monture = false }), "4 éclosions : connu")

	-- refus au départ (serveur autoritaire)
	local ok = {
		propose = true,
		enCours = false,
		monte = false,
		porteOeuf = false,
		etourdi = false,
		occupe = false,
		dragon = "1",
		dansZone = true,
	}
	t.eq(B.refus(ok), nil, "toutes les conditions : départ accepté")
	for _, k in { "enCours", "monte", "porteOeuf", "etourdi", "occupe" } do
		local d = table.clone(ok)
		d[k] = true
		t.ok(B.refus(d) ~= nil, "refusé : " .. k)
	end
	for _, k in { "propose", "dansZone" } do
		local d = table.clone(ok)
		d[k] = false
		t.ok(B.refus(d) ~= nil, "refusé sans : " .. k)
	end
	local sansDragon = table.clone(ok)
	sansDragon.dragon = nil
	t.ok(B.refus(sansDragon) ~= nil, "refusé sans dragon")

	-- dragon monté : le dragon de départ de plus petit numéro, sinon le premier dragon possédé
	local dragons = {
		["12"] = { species = "Autre" },
		["9"] = { species = "Brindeflamme" },
		["3"] = { species = "Autre" },
		["20"] = { species = "Brindeflamme" },
	}
	t.eq(B.choisirDragon(dragons, "Brindeflamme"), "9", "dragon de départ prioritaire")
	t.eq(
		B.choisirDragon({ ["12"] = { species = "X" }, ["3"] = { species = "Y" } }, "Brindeflamme"),
		"3",
		"sinon le 1er"
	)
	t.eq(B.choisirDragon({}, "Brindeflamme"), nil, "aucun dragon")

	-- zone : le village et les 4 bases, jamais la zone sauvage
	-- Config/Layout ne se charge pas sous Lune (script.Parent) : ses valeurs sont recopiées ici (village compact)
	local VILLAGE_X, ARCHE_Z, NORD_Z = 420, -200, 80
	local BASES = { { -140, -105 }, { 140, -105 }, { -140, 15 }, { 140, 15 } } -- centres, parcelles de 110 × 110
	local zone = B.zone({ demiLargeur = VILLAGE_X / 2, zSud = ARCHE_Z, zNord = NORD_Z, plafond = 150 }, cfg)
	for i, b in BASES do
		t.ok(B.dansZone(b[1], 20, b[2], zone), "base " .. i .. " dans la zone")
		for _, c in { { -55, -55 }, { 55, 55 }, { -55, 55 }, { 55, -55 } } do
			t.ok(B.dansZone(b[1] + c[1], 20, b[2] + c[2], zone), "coin de la base " .. i .. " dans la zone")
		end
	end
	t.ok(B.dansZone(0, 40, -45, zone), "place centrale")
	t.ok(not B.dansZone(0, 20, ARCHE_Z - 1, zone), "au-delà de l'arche : hors zone")
	t.ok(not B.dansZone(0, 20, ARCHE_Z - 130, zone), "biome 1 : hors zone")
	t.ok(not B.dansZone(0, 400, 0, zone), "trop haut : hors zone")

	-- déroulé : vol, sortie de zone (avertir puis ramener), retour dans la zone, fin
	local e = B.nouveau("9", 100, cfg)
	t.eq(B.restant(e, 100), cfg.Duree, "durée complète au départ")
	t.eq(B.suivre(e, 101, true, cfg), "vol", "dans la zone")
	t.eq(B.suivre(e, 102, false, cfg), "hors_zone", "sortie : avertissement")
	t.eq(B.suivre(e, 102 + cfg.GraceHorsZone - 0.1, false, cfg), "hors_zone", "encore le temps de revenir")
	t.eq(B.suivre(e, 103, true, cfg), "vol", "revenu à temps : le compteur de sortie repart de zéro")
	t.eq(B.suivre(e, 104, false, cfg), "hors_zone", "nouvelle sortie")
	t.eq(B.suivre(e, 104 + cfg.GraceHorsZone, false, cfg), "ramener", "trop longtemps dehors : retour doux")
	t.eq(B.suivre(e, 100 + cfg.Duree, true, cfg), "fin", "fin du temps : atterrissage automatique")
	t.eq(B.restant(e, 1000), 0, "jamais de temps négatif")
	t.eq(B.compteur(45), "0:45", "compteur")
	t.eq(B.compteur(4.2), "0:05", "compteur arrondi au-dessus")
	t.eq(B.compteur(-3), "0:00", "compteur jamais négatif")

	-- réglages PROVISOIRES cohérents : selle la plus lente, durée courte, retour rapide
	local selle = Vol.Selles[cfg.Selle]
	t.ok(selle ~= nil, "selle du baptême connue de Config/Vol")
	for id, s in Vol.Selles do
		t.ok(s.vol >= selle.vol, "selle " .. id .. " jamais plus lente que celle du baptême")
	end
	t.ok(cfg.Duree > 0 and cfg.Duree <= 60, "baptême court")
	t.ok(cfg.GraceHorsZone > 0 and cfg.GraceHorsZone < cfg.Duree, "retour doux rapide")

	-- conseil : nouvelle indication en FIN de liste (les anciens numéros ne bougent pas), proposée avant la zone sauvage
	-- (V253 suite : « monter_dragon » et « voler_libre » sont ajoutés après lui)
	t.ok(A.Index.bapteme > A.AnciennesEtapes, "ajouté après les anciennes étapes")
	local posB, posZ
	for k, i in A.Ordre do
		if A.Hints[i].id == "bapteme" then
			posB = k
		elseif A.Hints[i].id == "zone_sauvage" then
			posZ = k
		end
	end
	t.ok(posB and posZ and posB < posZ, "proposé avant la zone sauvage")
	local f = {
		placedDragons = 1,
		unplacedDragons = 0,
		orbsSold = 5,
		money = 150,
		lizardUpgrades = 1,
		lizards = 2,
		eggsSecured = 0,
		incubating = 0,
		hatched = 0,
		eggsHeld = 0,
		collector = 0,
		backpack = 0,
		upgradeAffordable = false,
		rollAffordable = false,
		baptemeDispo = true,
	}
	local jour = { carryingEgg = false, duel = false, night = false, now = 0 }
	local s = A.new()
	A.learn(s, f)
	t.eq(A.pick(s, f, jour), "bapteme", "proposé dès qu'il est disponible")
	t.eq(
		A.pick(s, f, { carryingEgg = false, duel = false, night = false, now = 0, mounted = true }),
		nil,
		"silence en vol"
	)
	A.event(s, "bapteme_fait", f)
	t.ok(s.done.bapteme, "décollage : conseil validé (une seule fois par profil)")
	t.ok(A.pick(s, f, jour) ~= "bapteme", "plus jamais proposé ensuite")
	local sv = A.new()
	local fv = table.clone(f)
	fv.baptemeConnu = true
	A.learn(sv, fv)
	t.ok(sv.done.bapteme, "joueur expérimenté : connu d'office")
	local st = A.new()
	A.fromTutorial(st, 17)
	t.ok(st.done.bapteme, "ancien tutoriel terminé : connu d'office")
end
