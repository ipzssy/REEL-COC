-- Refonte V2, phase 1 : assistance contextuelle non bloquante (Shared/Logic/Assistance).
local A = require("../src/ReplicatedStorage/Shared/Logic/Assistance")
local Tuto = require("../src/ReplicatedStorage/Shared/Logic/Tutorial")

return function(t)
	local function facts(o)
		local f = {
			placedDragons = 0,
			unplacedDragons = 1,
			orbsSold = 0,
			money = 0,
			lizardUpgrades = 0,
			lizards = 1,
			eggsSecured = 0,
			incubating = 0,
			hatched = 0,
			eggsHeld = 0,
			collector = 0,
			backpack = 0,
			upgradeAffordable = false,
			rollAffordable = false,
		}
		for k, v in o or {} do
			f[k] = v
		end
		return f
	end
	local JOUR = { carryingEgg = false, duel = false, night = false, now = 0 }
	local function ctx(o)
		local c = table.clone(JOUR)
		for k, v in o or {} do
			c[k] = v
		end
		return c
	end

	-- mêmes identifiants, même ordre que l'ancien tutoriel (textes et anciennes sauvegardes réutilisés) ;
	-- V253 : les nouvelles indications viennent APRÈS les anciennes étapes (leurs numéros ne bougent pas)
	t.ok(#A.Hints >= #Tuto.Steps, "au moins autant d'indications que d'anciennes étapes")
	for i, step in Tuto.Steps do
		t.eq(A.Hints[i].id, step.id, "identifiant " .. i)
	end

	-- V253 : dragon de départ posé d'office -> la 1re indication est la caresse, puis la 1re orbe
	do
		local sn = A.new()
		local fn = facts({ placedDragons = 1, unplacedDragons = 0 })
		A.learn(sn, fn)
		t.eq(A.pick(sn, fn, JOUR), "caresser_dragon", "nouveau profil : caresser son dragon d'abord")
		local NUIT = { carryingEgg = false, duel = false, night = true, now = 0 }
		t.ok(A.pick(sn, fn, NUIT) ~= "caresser_dragon", "la nuit, le dragon dort : pas de conseil de caresse")
		A.event(sn, "dragon_caresse", fn)
		t.ok(sn.done.caresser_dragon, "la caresse valide le conseil")
		t.eq(A.pick(sn, fn, JOUR), "premiere_orbe", "puis la première orbe")
		-- un joueur qui a déjà joué ne voit jamais ce conseil
		local sv = A.new()
		local fv = facts({ placedDragons = 3, unplacedDragons = 0, money = 5000, lizards = 2, orbsSold = 40 })
		A.learn(sv, fv)
		t.ok(sv.done.caresser_dragon, "profil existant : conseil de caresse déjà connu")
		-- ancien tutoriel en cours : seules les étapes passées sont connues ; terminé : tout est connu
		t.eq(A.AnciennesEtapes, #Tuto.Steps, "nombre d'étapes de l'ancien tutoriel")
		local st = A.new()
		A.fromTutorial(st, Tuto.Index.incuber)
		t.ok(not st.done.caresser_dragon, "tutoriel en cours : les nouvelles indications restent à découvrir")
	end

	-- nouveau joueur : une seule indication, la première
	local s = A.new()
	t.eq(A.pick(s, facts(), JOUR), "rejoindre_base", "première indication")

	-- désordre : le joueur vole un œuf AVANT de poser son dragon -> rien ne bloque, tout se valide tout seul
	local f = facts({ eggsSecured = 1, eggsHeld = 1 })
	A.event(s, "egg_stolen", f)
	A.event(s, "egg_secured", f)
	t.ok(s.done.voler_oeuf and s.done.zone_sauvage and s.done.oeuf_a_l_abri, "vol fait hors ordre : validé")
	t.ok(s.grimoire.voler_oeuf, "page du grimoire ouverte")

	-- silence pendant un vol / une poursuite et un duel
	t.eq(A.pick(s, f, ctx({ carryingEgg = true })), nil, "silence en portant un œuf")
	t.eq(A.pick(s, f, ctx({ duel = true })), nil, "silence en duel")

	-- jamais une consigne impossible : la nuit, pas d'indication vers la zone sauvage
	local s2 = A.new()
	s2.done.rejoindre_base = true
	local f2 = facts({ placedDragons = 1, unplacedDragons = 0, orbsSold = 1 })
	A.learn(s2, f2)
	local h = A.pick(s2, f2, ctx({ night = true }))
	t.ok(h ~= "zone_sauvage" and h ~= "voler_oeuf", "la nuit : pas d'appel vers l'arche (" .. tostring(h) .. ")")
	t.eq(A.pick(s2, f2, JOUR), "zone_sauvage", "le jour : la zone sauvage")

	-- « Plus tard » : l'indication est repoussée, une autre faisable peut passer, puis elle revient
	local snooze = { zone_sauvage = 100, voler_oeuf = 100 }
	local h2 = A.pick(s2, f2, ctx({ now = 10, snoozed = snooze }))
	t.ok(h2 ~= "zone_sauvage", "repoussée")
	t.eq(A.pick(s2, f2, ctx({ now = 200, snoozed = snooze })), "zone_sauvage", "revient après le report")

	-- niveaux
	s2.level = "aucun"
	t.eq(A.pick(s2, f2, JOUR), nil, "niveau aucun : rien")
	s2.level = "discret"
	t.eq(A.pick(s2, f2, JOUR), "zone_sauvage", "niveau discret : même choix (affichage réduit)")
	t.ok(A.validLevel("complet") and A.validLevel("discret") and A.validLevel("aucun"), "niveaux valides")
	t.ok(not A.validLevel("pause") and not A.validLevel(nil), "niveaux invalides refusés")

	-- conversion de l'ancien tutoriel : étapes passées connues, rien de plus
	local s3 = A.new()
	A.fromTutorial(s3, Tuto.Index.incuber)
	t.ok(s3.done.voler_oeuf and s3.done.rejoindre_base, "étapes passées connues")
	t.ok(not s3.done.incuber and not s3.done.ouvrir_index, "étapes suivantes non marquées")
	local s4 = A.new()
	A.fromTutorial(s4, Tuto.Finished)
	local tout = true
	for _, x in A.Hints do
		tout = tout and s4.done[x.id] == true
	end
	t.ok(tout, "tutoriel terminé : tout est connu")
	t.eq(A.pick(s4, facts(), JOUR), nil, "tutoriel terminé : plus aucune indication de base")

	-- Roll garanti et premier œuf rapide : indépendants de l'aide
	t.ok(A.guaranteedRoll(nil, 1), "premier Roll avec le seul lézard de départ : Commun garanti")
	t.ok(not A.guaranteedRoll(true, 1), "une seule fois par profil")
	t.ok(not A.guaranteedRoll(nil, 2), "pas pour un joueur qui a déjà adopté")
	t.ok(A.firstEggFast(0) and not A.firstEggFast(1), "premier œuf seulement")

	-- JOUEUR QUI IGNORE TOUT : il joue au hasard pendant 2000 actions sans jamais suivre une indication.
	-- À chaque instant : au plus une indication, toujours faisable ; aucune ne reste affichée une fois prouvée par la
	-- sauvegarde ; à la fin, chaque connaissance est apprise par la seule pratique.
	local x = 12345
	local function rnd(n)
		x = (x * 1103515245 + 12345) % 2147483648
		return (x // 65536) % n + 1
	end
	for graine = 1, 20 do
		x = graine * 7919
		local st = A.new()
		local fx = facts({ lizards = 0, habitats = 0, valeurOrbes = 0, lezardsActifs = 0 })
		local impossibles = 0
		for _ = 1, 2000 do
			local action = rnd(15)
			local evt = nil
			if action == 1 then
				evt = "entered_base"
			elseif action == 2 and fx.unplacedDragons > 0 then
				fx.unplacedDragons -= 1
				fx.placedDragons += 1
			elseif action == 3 and fx.placedDragons > 0 then
				fx.collector += 1
				evt = "orb_produced"
			elseif action == 4 and fx.collector > 0 then
				fx.collector -= 1
				fx.backpack += 1
				evt = "orb_picked"
			elseif action == 5 and fx.backpack > 0 then
				fx.orbsSold += fx.backpack
				fx.money += fx.backpack * 10
				fx.backpack = 0
			elseif action == 6 then
				evt = "entered_wild"
			elseif action == 7 then
				fx.eggsSecured += 1
				fx.eggsHeld += 1
				evt = "egg_secured"
			elseif action == 8 and fx.eggsHeld > 0 then
				fx.eggsHeld -= 1
				fx.incubating += 1
			elseif action == 9 and fx.incubating > 0 then
				fx.incubating -= 1
				fx.hatched += 1
				fx.unplacedDragons += 1
			elseif action == 10 and fx.money >= 200 then
				fx.money -= 200
				fx.lizardUpgrades += 1
			elseif action == 11 then
				evt = "rolled" -- V324 : lancement gratuit, puis adoption payante du lézard qui attend
				fx.adoptPending = true
				if fx.money >= 250 and rnd(2) == 1 then
					fx.money -= 250
					fx.lizards += 1
					fx.adoptPending = false
				end
			elseif action == 12 then
				evt = "index_opened"
			elseif action == 13 and fx.money >= 150 then
				fx.money -= 150
				fx.habitats += 1
			elseif action == 14 and fx.money >= 300 then
				fx.money -= 300
				fx.valeurOrbes += 1
			elseif action == 15 and fx.money >= 500 then
				fx.money -= 500
				fx.lezardsActifs += 1
			end
			fx.rollAffordable = fx.adoptPending == true and fx.money >= 250
			fx.upgradeAffordable = fx.money >= 200
			fx.habitatPayable, fx.valeurPayable = fx.money >= 150, fx.money >= 300
			fx.lezardsPayable = fx.money >= 500
			if evt then
				A.event(st, evt, fx)
			else
				A.learn(st, fx)
			end
			local hh = A.pick(st, fx, JOUR)
			if hh then
				local hint = A.Hints[A.Index[hh]]
				if hint.can and not hint.can(fx, JOUR) then
					impossibles += 1
				end
				if hint.known and hint.known(fx) then
					impossibles += 1
				end
			end
		end
		t.eq(impossibles, 0, "graine " .. graine .. " : aucune indication impossible ou déjà prouvée")
		t.eq(A.pick(st, fx, JOUR), nil, "graine " .. graine .. " : tout appris en jouant, sans suivre l'aide")
	end

	-- CQ phase 1 : silence sur une monture
	do
		local st = A.new()
		t.eq(A.pick(st, facts(), ctx({ mounted = true })), nil, "monture : aucun conseil")
		t.eq(A.pick(st, facts(), ctx({ mounted = false })), "rejoindre_base", "à pied : le conseil revient")
	end
	-- CQ phase 1 : un conseil ignoré revient de plus en plus tard (plafonné)
	t.eq(A.ignoreDelay(1), A.IgnoreDelays[1], "1re fois ignoré")
	t.ok(A.ignoreDelay(2) > A.ignoreDelay(1), "2e fois : plus tard")
	t.ok(A.ignoreDelay(3) > A.ignoreDelay(2), "3e fois : encore plus tard")
	t.eq(A.ignoreDelay(9), A.IgnoreDelays[#A.IgnoreDelays], "plafond")
	do
		local st = A.new()
		local snooze = { rejoindre_base = 100 + A.ignoreDelay(1) }
		t.eq(
			A.pick(st, facts(), ctx({ now = 100, snoozed = snooze })),
			"poser_dragon",
			"conseil ignoré retiré : le suivant passe"
		)
		t.eq(
			A.pick(st, facts(), ctx({ now = 100 + A.ignoreDelay(1) + 1, snoozed = snooze })),
			"rejoindre_base",
			"il revient après le délai"
		)
	end
	-- CQ phase 1 : lisibilité sur petits écrans (format téléphone du Kit : 79,6 × 36,8 rem)
	for _, ecran in { { 568, 320 }, { 667, 375 }, { 740, 360 }, { 812, 375 }, { 896, 414 } } do
		local rem = math.min(ecran[1] / 79.6, ecran[2] / 36.8)
		for _, largeur in { 22, 24 } do
			local k = A.bubbleScale(rem, true, ecran[1], largeur)
			t.ok(1.2 * rem * k >= A.MinTextPx - 1e-9, `{ecran[1]}×{ecran[2]} : consigne ≥ {A.MinTextPx} px`)
			t.ok(
				largeur * rem * k <= A.MaxWidthShare * ecran[1] + 1e-9,
				`{ecran[1]}×{ecran[2]} : bulle ≤ moitié de l'écran`
			)
		end
	end
	t.eq(A.bubbleScale(20, false, 1920, 26), 1, "ordinateur : inchangé")
	t.eq(A.bubbleScale(20, true, 1920, 24), 1, "grand téléphone : inchangé")

	-- Audit avant lancement (F20, F51, F53) : la suite après l'introduction. Le joueur a volé son 1er œuf, son dragon
	-- est né et travaille ; il n'a ni lézard ni pièce.
	do
		local st = A.new()
		for _, id in { "rejoindre_base", "premiere_orbe", "monter_dragon", "voler_libre", "bapteme" } do
			st.done[id] = true
		end
		local f = facts({
			placedDragons = 1,
			unplacedDragons = 0,
			lizards = 0,
			eggsSecured = 1,
			hatched = 1,
			habitats = 0,
			valeurOrbes = 0,
			lezardsActifs = 0,
		})
		local function pas(attendu, texte, c)
			A.learn(st, f)
			t.eq(A.pick(st, f, c or JOUR), attendu, texte)
		end
		f.collector = 6
		pas("ramasser_orbes", "d'abord récolter")
		f.collector, f.backpack = 0, 6
		pas("vendre", "puis vendre")
		f.backpack, f.orbsSold, f.money = 0, 6, 230
		pas("roll", "puis le levier, gratuit, même sans assez de pièces pour adopter")
		f.placedDragons = 0
		pas("roll", "le conseil ne dépend plus d'un dragon posé (il porte le joueur)")
		f.placedDragons = 1
		A.event(st, "rolled", f)
		f.adoptPending = true
		pas("deuxieme_oeuf", "lézard trop cher pour l'instant : un deuxième œuf en attendant")
		f.money, f.rollAffordable = 260, true
		pas("adopter_lezard", "assez de pièces : adopter")
		f.lizards, f.adoptPending, f.rollAffordable, f.money = 1, false, false, 10
		pas("deuxieme_oeuf", "puis un deuxième dragon")
		-- introduction passée : le dragon offert ne compte ni comme œuf ni comme éclosion, la base est déjà pleine
		local passe = table.clone(f)
		passe.placedDragons, passe.hatched, passe.eggsSecured = 2, 1, 1
		t.ok(A.pick(st, passe, JOUR) ~= "deuxieme_oeuf", "deux dragons : plus de « ta base a encore de la place »")
		pas("ouvrir_index", "la nuit, l'arche est fermée : pas de conseil impossible", ctx({ night = true }))
		f.hatched, f.eggsSecured, f.unplacedDragons, f.habitatPayable = 3, 3, 1, true
		pas("agrandir_base", "un dragon attend une place : un habitat de plus")
		f.habitats, f.unplacedDragons, f.valeurPayable = 1, 0, true
		pas("valeur_orbes", "puis la valeur des orbes")
		f.valeurOrbes, f.upgradeAffordable = 1, true
		pas("ameliorer_lezards", "puis la vitesse des lézards")
		f.lizardUpgrades, f.lezardsPayable = 1, true
		pas("ouvrir_index", "pas de deuxième place pour un seul lézard")
		f.lizards = 2
		pas("plus_de_lezards", "deux lézards : une place de plus")
		f.lezardsActifs = 1
		A.event(st, "index_opened", f)
		pas(nil, "tout est appris : silence")
	end
	-- achat utile montré par l'objectif de l'écran
	do
		local prix = {
			ProductionSlots = 150,
			OrbSellValue = 300,
			LizardHarvestSpeed = 200,
			LizardSlots = 500,
			RollSlots = 1500,
			RollLuck = 400,
		}
		local function achat(o)
			local a = { sansHabitat = 0, deborde = false, lezards = 1, actifs = 1, prix = prix }
			for k, v in o do
				a[k] = v
			end
			return (A.achat(a))
		end
		t.eq(achat({ sansHabitat = 1 }), "ProductionSlots", "un dragon attend : l'habitat d'abord")
		t.eq(achat({}), "ProductionSlots", "habitats pleins : un de plus est l'achat le plus accessible")
		t.eq(achat({ libres = 1 }), "OrbSellValue", "un habitat est encore vide : jamais en acheter un de plus")
		t.eq(achat({ deborde = true }), "LizardHarvestSpeed", "lézards débordés : leur vitesse")
		t.eq(achat({ deborde = true, lezards = 3 }), "LizardHarvestSpeed", "le moins cher des deux remèdes")
		t.eq(
			achat({ lezards = 0, deborde = true, prix = { LizardHarvestSpeed = 200, OrbSellValue = 300 } }),
			"OrbSellValue",
			"sans lézard, jamais une amélioration de lézards"
		)
		t.eq(achat({ prix = { LizardSlots = 10 } }), nil, "pas de place vide pour un lézard qui n'existe pas")
		t.eq(achat({ prix = {} }), nil, "tout est au maximum : plus d'achat à montrer")
	end

	-- CQ final phase 1 : ordre des conseils d'achat et cohérence après le Roll
	do
		local st = A.new()
		for _, id in
			{
				"rejoindre_base",
				"poser_dragon",
				"premiere_orbe",
				"lezard_transporte",
				"ramasser_orbes",
				"vendre",
				"zone_sauvage",
				"voler_oeuf",
				"oeuf_a_l_abri",
				"incuber",
				"eclosion",
			}
		do
			st.done[id] = true
		end
		local base = { placedDragons = 1, unplacedDragons = 0, orbsSold = 1, hatched = 2, money = 210, lizards = 0 }
		-- 210 pièces : l'amélioration (200) est payable, mais bloquerait l'adoption du lézard à 250
		local f1 = facts(base)
		f1.upgradeAffordable, f1.upgradeBlocksAdopt = true, true
		t.eq(A.pick(st, f1, JOUR), "roll", "le Roll passe avant l'amélioration")
		st.done.roll = true
		-- lézard tiré, pas assez pour l'adopter : ni amélioration, ni « À toi de jouer ! »
		local f2 = facts(base)
		f2.upgradeAffordable, f2.upgradeBlocksAdopt, f2.adoptPending = true, true, true
		t.eq(A.pick(st, f2, JOUR), nil, "lézard en attente : silence plutôt qu'un conseil incohérent")
		-- assez pour adopter : on propose l'adoption
		local f3 = facts(base)
		f3.adoptPending, f3.rollAffordable, f3.money = true, true, 260
		t.eq(A.pick(st, f3, JOUR), "adopter_lezard", "adoption proposée dès qu'elle est payable")
		-- adopté : l'amélioration devient le conseil suivant
		local f4 = facts(base)
		f4.lizards, f4.upgradeAffordable = 1, true
		t.eq(A.pick(st, f4, JOUR), "ameliorer_lezards", "puis l'amélioration")
		-- action importante en cours : silence
		t.eq(A.pick(st, f4, ctx({ busy = true })), nil, "silence pendant une action importante")
		-- l'ordre de proposition contient chaque indication une seule fois
		local vu = {}
		for _, k in A.Ordre do
			t.ok(not vu[k], "pas de doublon dans l'ordre")
			vu[k] = true
		end
		t.eq(#A.Ordre, #A.Hints, "ordre complet")
	end
	-- audit F98 : un habitat vide accueille d'abord un dragon en réserve : jamais de conseil d'en acheter un autre
	do
		for _, c in { { 2, 1, 1, 0, 1 }, { 2, 0, 2, 0, 2 }, { 3, 1, 1, 0, 2 }, { 2, 2, 1, 1, 0 }, { 2, 1, 2, 1, 1 } } do
			local attendent, vides = A.habitats(c[1], c[2], c[3])
			t.eq(attendent, c[4], `{c[1]} places, {c[2]} posés, {c[3]} en réserve : sans habitat`)
			t.eq(vides, c[5], `{c[1]} places, {c[2]} posés, {c[3]} en réserve : habitats vides`)
			local id = A.achat({
				sansHabitat = attendent,
				libres = vides,
				deborde = false,
				lezards = 1,
				actifs = 1,
				prix = { ProductionSlots = 150, OrbSellValue = 300 },
			})
			t.eq(id == "ProductionSlots", c[4] > 0, "un habitat n'est conseillé que s'il manque vraiment")
		end
	end
end
