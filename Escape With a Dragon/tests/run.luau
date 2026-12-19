-- Lanceur de tests Lune : `lune run tests/run`
local T = require("./harness")
for _, name in
	{
		"economy",
		"daynight",
		"incubation",
		"offline",
		"roll",
		"ratelimit",
		"data",
		"vortex",
		"eggfamilies",
		"guardianhit",
		"capture", -- V324 §15-16 : œuf au sol, reprise, gardien qui récupère, état de poursuite unique
		"guardianchase",
		"indexbonus",
		"mutationstats",
		"fusion",
		"dragonroles",
		"tutorial",
		"transactions",
		"progression",
		"admin",
		"comportement",
		"inclinaison",
		"guardianpose",
		"biomelight",
		"speedbonus",
		"transport",
		"progressioninfo",
		"balancef4",
		"profileschema",
		"migration_emplacements",
		"movecheck",
		"assistance",
		"securite_reseau",
		"meilleursdragons",
		"economievariante",
		"recuperation",
		"volmonture",
		"entrainementforce",
		"volsgroupes",
		"trajectoirevol",
		"outils_studio",
		"debutant",
		"vortexlod",
		"corpsvivant",
		"bapteme",
		"sensations",
		"sensationsvol",
		"monturedepart",
		"productionmonture",
		"basereference",
		"arene_combat", -- finalisation : arène (formule du duel, fichier d'or de la simulation)
		"pistedraconique", -- 2026-12-18 : Piste draconique (entraînement unique Force + vitesse)
		"rollsocles", -- 2026-12-18 nuit : Roll sur socles (prix, chance, doublons, migration)
		"cadeaux", -- V324 §9 : cadeaux quotidiens (jamais deux fois par jour, aucune perte)
		"introduction", -- V324 §1 : introduction (étapes, dragon de départ unique, passer)
		"permissions_bases", -- 2026-12-19 : installations réservées au propriétaire
		"arene_regles", -- finalisation : arène (match, rangs, médailles, récompenses, file, migration)
	}
do
	T.suite(name, require(`./{name}.spec`))
end
T.finish()
