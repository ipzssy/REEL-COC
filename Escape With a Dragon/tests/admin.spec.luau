-- Phase 9, lot 2 : règles de l'Ultimate Admin Control (ADMIN_TESTS.md, tests 1 à 4, 11, 12 côté logique).
local A = require("../src/ReplicatedStorage/Shared/Logic/AdminRules")
return function(T)
	local CATALOG = {
		dragon = { Braisillon = true },
		lizard = { Lezardeau = true },
		egg = { OeufPrairie = true },
		mutation = { Normal = true, Or = true },
		size = { Petit = true, Gros = true },
		rarity = { Commun = true },
		item = { FioleOr = true },
		saddle = { SelleCuir = true },
		player = { [42] = true },
	}
	local ctx = {
		exists = function(kind, id)
			return CATALOG[kind] ~= nil and CATALOG[kind][id] == true
		end,
	}
	local ok, out

	-- 1. sans rôle : tout est refusé
	for name in A.Commands do
		T.ok(not A.can(nil, name, true), "sans rôle refusé : " .. name)
		T.ok(not A.can("Joueur", name, true), "rôle inventé refusé : " .. name)
	end
	-- 3. rôle insuffisant
	T.ok(not A.can("Moderateur", "spawn.dragon", true), "Modérateur → spawn refusé")
	T.ok(not A.can("Createur", "sanction.exclure", true), "Créateur → sanction refusée")
	T.ok(not A.can("Organisateur", "donner.argent", true), "Organisateur → argent refusé")
	T.ok(not A.can("Administrateur", "sauvegarde.restaurer", true), "Administrateur → restauration refusée")
	T.ok(A.can("Moderateur", "sanction.exclure", false), "Modérateur → exclure autorisé")
	T.ok(A.can("Organisateur", "monde.cycle", false), "Organisateur → jour/nuit autorisé")
	T.ok(A.can("Proprietaire", "sauvegarde.restaurer", false), "Propriétaire → tout")
	-- 4. mode propriétaire hors place de test
	T.ok(not A.can("Proprietaire", "test.vitesse", false), "test.vitesse hors place de test refusé")
	T.ok(not A.can("Administrateur", "spawn.gardien", false), "gardien de test hors place de test refusé")
	T.ok(A.can("Proprietaire", "test.vitesse", true), "test.vitesse en place de test autorisé")
	-- 12. commande inconnue ou code
	T.ok(not A.can("Proprietaire", "loadstring", true), "loadstring n'existe pas")
	ok = A.validate("print('x')", {}, ctx)
	T.ok(not ok, "code refusé")

	-- 2. paramètres forgés
	local good = { espece = "Braisillon", mutation = "Or", taille = "Gros", quantite = 3, cible = 42 }
	ok, out = A.validate("spawn.dragon", good, ctx)
	T.ok(ok, "spawn.dragon valide")
	T.eq(out.quantite, 3, "quantité conservée")
	local function refuse(args, why)
		local r = A.validate("spawn.dragon", args, ctx)
		T.ok(not r, why)
	end
	local function with(k, v)
		local t = table.clone(good)
		t[k] = v
		return t
	end
	refuse(with("quantite", 1e9), "quantité énorme")
	refuse(with("quantite", 0), "quantité nulle")
	refuse(with("quantite", -5), "quantité négative")
	refuse(with("quantite", 2.5), "quantité décimale")
	refuse(with("quantite", 0 / 0), "NaN")
	refuse(with("quantite", math.huge), "infini")
	refuse(with("quantite", "3"), "texte au lieu d'un nombre")
	refuse(with("espece", "DragonInexistant"), "espèce hors catalogue")
	refuse(with("mutation", "Arc-en-ciel-Hack"), "mutation hors catalogue")
	refuse(with("espece", string.rep("a", 500)), "texte trop long")
	refuse(with("cible", 999), "joueur absent")
	refuse(with("argent", 5), "champ inconnu ajouté")
	refuse({ espece = "Braisillon" }, "paramètres manquants")
	T.ok(not A.validate("spawn.dragon", "pas une table", ctx), "arguments non-table")
	T.ok(not A.validate("spawn.dragon", { [1] = "x" }, ctx), "clé numérique")
	ok = A.validate("donner.argent", { montant = 2e12 }, ctx)
	T.ok(not ok, "argent au-delà du plafond")
	ok = A.validate("distribution", { portee = "galaxie", recompense = "argent", valeur = 10 }, ctx)
	T.ok(not ok, "portée inventée")

	-- 11. sanction sans motif
	ok = A.validate("sanction.exclure", { cible = 42 }, ctx)
	T.ok(not ok, "exclusion sans motif refusée")
	ok = A.validate("sanction.exclure", { cible = 42, motif = "" }, ctx)
	T.ok(not ok, "motif vide refusé")
	ok, out = A.validate("sanction.bannir", { cible = 42, motif = "triche", heures = 0 }, ctx)
	T.ok(ok, "bannissement : paramètres valides")
	T.ok(not A.extraCheck("sanction.bannir", out, "Moderateur"), "bannissement permanent refusé au Modérateur")
	T.ok(A.extraCheck("sanction.bannir", out, "Administrateur"), "bannissement permanent : Administrateur")
	ok, out = A.validate("distribution", { portee = "joueur", recompense = "argent", valeur = 10 }, ctx)
	T.ok(ok and not A.extraCheck("distribution", out, "Administrateur"), "distribution à un joueur sans joueur")

	-- confirmations
	T.eq(A.confirmLevel("annonce", { portee = "tous" }), "double", "tous les serveurs : double confirmation")
	T.eq(A.confirmLevel("annonce", { portee = "serveur" }), "simple", "annonce locale : simple")
	T.eq(A.confirmLevel("inconnue", {}), "double", "inconnue : double par prudence")

	-- recherche (sans accents, filtrée par rôle)
	local r = A.search("oeuf", "Administrateur", true)
	T.ok(table.find(r, "spawn.oeuf") ~= nil, "recherche « oeuf » trouve spawn.oeuf")
	r = A.search("Œuf", "Administrateur", true)
	T.ok(table.find(r, "spawn.oeuf") ~= nil, "recherche « Œuf » avec accent")
	r = A.search("dragon", "Moderateur", true)
	T.eq(#r, 0, "le Modérateur ne voit pas le spawn")
	r = A.search("vitesse", "Proprietaire", false)
	T.ok(table.find(r, "test.vitesse") == nil, "commande de test cachée hors place de test")

	-- anti-duplication et limites
	T.eq(A.receiptKey("noel-01"), "ADM_noel-01", "clé de reçu")
	local h = {}
	for i = 1, A.Limits.DistributionPerHour do
		h[i] = 1000 + i
	end
	T.ok(not A.allowDistribution(h, 1100), "limite horaire atteinte")
	T.ok(A.allowDistribution(h, 1000 + 3600 + 10), "fenêtre glissante")
	-- préférences : seulement des commandes existantes et des touches simples
	local pr = A.cleanPrefs({
		favoris = { "spawn.dragon", "loadstring", "spawn.dragon", 42 },
		raccourcis = { ["Alt+1"] = "spawn.oeuf", ["x y"] = "spawn.oeuf", F5 = "os.execute" },
	})
	T.eq(#pr.favoris, 1, "favoris : inconnus et doublons retirés")
	T.eq(pr.raccourcis["Alt+1"], "spawn.oeuf", "raccourci valide gardé")
	T.eq(pr.raccourcis["x y"], nil, "touche invalide retirée")
	T.eq(pr.raccourcis.F5, nil, "commande inexistante retirée")
	T.eq(A.cleanPrefs("x"), nil, "préférences non-table refusées")
	-- commandes prévues : visibles mais refusées par le serveur, avec le lot indiqué
	local okP, whyP = A.can("Proprietaire", "evenement.chute", true)
	T.eq(okP, false, "commande prévue refusée")
	T.ok(string.find(whyP or "", "lot 5", 1, true) ~= nil, "lot indiqué")
	T.eq((A.visible("Proprietaire", "evenement.chute", true)), true, "commande prévue visible")
	T.eq((A.visible("Moderateur", "evenement.chute", true)), false, "pas visible sans le rôle")
	for name, c in A.Commands do
		T.ok(c.planned == nil or string.match(c.planned, "^lot %d") ~= nil, "lot lisible : " .. name)
	end
end
