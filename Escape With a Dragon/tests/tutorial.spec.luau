-- Phase 8 : progression du tutoriel (logique pure).
local U = require("../src/ReplicatedStorage/Shared/Logic/Tutorial")
return function(T)
	local function facts(o)
		local f = { placedDragons = 0, orbsSold = 0, money = 0, lizardUpgrades = 0, lizards = 1, eggsSecured = 0 }
		f.incubating, f.hatched = 0, 0
		for k, v in o or {} do
			f[k] = v
		end
		return f
	end
	T.eq(#U.Steps, 16, "16 étapes")
	local seen = {}
	for _, s in U.Steps do
		T.ok(not seen[s.id], "identifiant unique " .. s.id)
		seen[s.id] = true
	end
	-- ordre PROVISOIRE : l'œuf avant les achats ; l'index identifiant -> numéro suit toujours l'ordre
	for i, st in U.Steps do
		T.eq(U.Index[st.id], i, "index " .. st.id)
	end
	T.eq(U.Steps[7].id, "zone_sauvage", "la zone sauvage juste après la première vente")
	T.eq(U.Steps[12].id, "economies", "les économies après l'éclosion")
	T.eq(U.Steps[16].id, "ouvrir_index", "l'Index en dernier")

	-- parcours normal complet, un fait à la fois
	local f, s = facts(), U.new()
	local function go(event, amount, changes)
		for k, v in changes or {} do
			f[k] = v
		end
		local done
		s, done = U.advance(s, event, amount, f)
		return done
	end
	T.ok(not go("egg_stolen", 1), "un fait hors sujet n'avance pas")
	T.ok(go("entered_base", 1), "base")
	T.ok(go("dragon_placed", 1, { placedDragons = 1 }), "dragon posé")
	T.ok(go("orb_produced", 1), "orbe")
	T.ok(go("lizard_delivered", 1), "lézard")
	T.ok(not go("orb_picked", 2), "2 orbes sur 3")
	T.eq(s.count, 2, "compteur visible")
	T.ok(go("orb_picked", 1), "3 orbes")
	T.ok(go("orbs_sold", 3, { orbsSold = 3, money = 12 }), "vente")
	T.ok(not go("money_changed", 1, { money = 199 }), "l'argent n'avance pas la zone sauvage")
	T.ok(go("entered_wild", 1), "zone sauvage")
	T.ok(go("egg_stolen", 1), "œuf volé")
	T.eq(s.step, U.Index.oeuf_a_l_abri, "à mettre à l'abri")
	T.ok(not go("egg_lost", 1), "repris par le gardien")
	T.eq(s.step, U.Index.voler_oeuf, "retour au vol d'œuf")
	go("egg_stolen", 1)
	T.ok(go("egg_secured", 1, { eggsSecured = 1 }), "à l'abri")
	T.ok(not go("egg_lost", 1, { eggsHeld = 1 }), "perte sans effet une fois à l'abri si un œuf reste")
	T.eq(s.step, U.Index.incuber, "incubation")
	-- CQ V10 final : un ancien œuf à l'abri ne saute pas l'étape tant que l'œuf volé est exposé
	local e9 = U.advance(U.new(U.Index.voler_oeuf), "egg_stolen", 1, facts({ eggsSecured = 1, eggExposed = 1 }))
	T.eq(e9.step, U.Index.oeuf_a_l_abri, "œuf exposé : on reste à « mets-le à l'abri »")
	T.eq(
		U.advance(e9, "egg_secured", 1, facts({ eggsSecured = 2 })).step,
		U.Index.incuber,
		"à l'abri : étape suivante"
	)
	-- CQ V10 final : plus aucun œuf à l'étape « pose l'œuf » -> retour au vol
	local sv = U.sansOeuf(s, facts())
	T.eq(sv.step, U.Index.voler_oeuf, "sans aucun œuf : retour au vol")
	T.eq(U.sansOeuf(s, facts({ incubating = 1 })).step, U.Index.incuber, "un œuf en incubation : on reste")
	T.eq(U.sansOeuf(U.new(12), facts()).step, 12, "ailleurs : aucun effet")
	go("egg_incubated", 1, { incubating = 1 })
	T.ok(go("egg_hatched", 1, { incubating = 0, hatched = 1, money = 150 }), "éclosion")
	T.eq(s.step, U.Index.economies, "économies")
	T.ok(not go("money_changed", 1, { money = 199 }), "199 pièces : pas encore")
	T.ok(go("money_changed", 1, { money = 200 }), "200 pièces")
	T.eq(s.step, U.Index.ameliorer_lezards, "amélioration")
	T.ok(go("lizard_upgrade", 1, { lizardUpgrades = 1, money = 0 }), "amélioration achetée")
	T.ok(go("rolled", 1), "roll")
	T.ok(go("lizard_bought", 1, { lizards = 2 }), "lézard adopté")
	T.eq(s.step, 16, "dernière étape")
	T.ok(go("index_opened", 1), "fin")
	T.ok(U.isFinished(s) and not s.skipped and U.current(s) == nil, "terminé normalement")
	T.ok(not go("entered_base", 1), "plus rien après la fin")

	-- rattrapage : étapes déjà faites sautées, mais jamais celles qu'on n'a pas vues
	local r = U.catchUp(U.new(6), facts({ orbsSold = 5, money = 500, lizardUpgrades = 1 }))
	T.eq(r.step, U.Index.zone_sauvage, "rattrapage : la zone sauvage n'est jamais sautée")
	local r2 = U.catchUp(U.new(U.Index.eclosion), facts({ hatched = 1, money = 500, lizardUpgrades = 1 }))
	T.eq(r2.step, U.Index.roll, "rattrapage jusqu'au roll : économies et amélioration déjà faites")
	T.eq(U.catchUp(U.new(1), facts({ hatched = 9, money = 1e9 })).step, 1, "l'accueil n'est jamais sauté")

	-- pause : rien d'affiché, progression conservée ; passer : étape gardée pour reprendre
	local p = U.pause(U.new(1), true)
	T.ok(U.current(p) == nil, "pause : rien à l'écran")
	p = U.advance(p, "entered_base", 1, facts())
	T.eq(p.step, 2, "progression pendant la pause")
	T.ok(U.current(U.pause(p, false)) ~= nil, "reprise")
	local k = U.skip(p)
	T.ok(k.skipped and U.current(k) == nil, "passé : rien à l'écran")
	T.eq(k.step, p.step, "passé : étape gardée")
	T.ok(U.current(U.pause(k, false)) ~= nil, "reprise après avoir passé")
	T.ok(not U.skip(s).skipped, "passer après la fin ne change rien")
	-- pureté et valeurs anormales d'une sauvegarde
	local before = U.new(1)
	U.advance(before, "entered_base", 1, facts())
	T.eq(before.step, 1, "l'état d'origine n'est pas modifié")
	T.eq(U.new(99).step, 17, "étape trop grande")
	T.eq(U.new(-3).step, 1, "étape négative")
	T.eq(U.advance(U.new(5), "orb_picked", -4, facts()).count, 0, "quantité négative ignorée")
	-- CQ V10 : premier Roll du tutoriel garanti Commun, une seule fois
	local roll = U.Index.roll
	T.ok(U.guaranteedRoll(U.new(roll), false), "Roll garanti à l'étape Roll")
	T.ok(not U.guaranteedRoll(U.new(roll), true), "une seule fois par profil")
	T.ok(not U.guaranteedRoll(U.new(roll - 1), false), "pas avant l'étape Roll")
	T.ok(not U.guaranteedRoll(U.new(roll + 1), false), "pas après (relances normales)")
	T.ok(not U.guaranteedRoll(U.pause(U.new(roll), true), false), "pas en pause")
	T.ok(not U.guaranteedRoll(U.skip(U.new(roll)), false), "pas si le tutoriel est passé")
	T.ok(not U.guaranteedRoll(nil, false), "pas sans tutoriel")
	T.eq(U.pickCommon({ "B", "A", "C" }, 0), "A", "choix trié, début")
	T.eq(U.pickCommon({ "B", "A", "C" }, 0.999), "C", "choix trié, fin")
	T.eq(U.pickCommon({}, 0.5), nil, "liste vide")
end
