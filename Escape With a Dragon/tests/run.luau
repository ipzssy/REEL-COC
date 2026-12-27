-- Lanceur de tests Lune : `lune run tests/run` (tout) ; `lune run tests/run part 2/3` (un paquet, pour les lancer en
-- parallèle : tools/check.sh) ; `lune run tests/run assistance introduction` (seulement ces suites).
local fs = require("@lune/fs")
local process = require("@lune/process")
local T = require("./harness")
local args = process.args
local paquet, paquets = string.match(if args[1] == "part" then args[2] or "" else "", "^(%d+)/(%d+)$")
local connus: { [string]: boolean } = {}
for i, name in
	{
		"economy",
		"daynight",
		"incubation",
		"offline",
		"roll",
		"ratelimit",
		"data",
		"vortex",
		"neon",
		"mutationfx",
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
		"sauvegardes_audit",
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
		"textures_gardiens", -- lot 26 : fond noir des textures des gardiens rempli, vraies faces noires gardées
		"debutant",
		"vortexlod",
		"corpsvivant",
		"bapteme",
		"premiereexperience", -- V253 : le fichier existait, mais n'était jamais lancé (lot 23)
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
		"cheminlumiere", -- audit : chemin de lumière du débutant (jamais à travers un mur)
		"raretes", -- audit F60 : nom des raretés lisible sur fond sombre et sur parchemin
		"falaise", -- audit F65 : la falaise cache la tranche du biome 1 sans mordre sur le couloir de jeu
		"permissions_bases", -- 2026-12-19 : installations réservées au propriétaire
		"arene_regles", -- finalisation : arène (match, rangs, médailles, récompenses, file, migration)
		"arene_serveur", -- audit F108, F109 : départs au mauvais moment, sur le vrai service
		"absence", -- audit F107, F110, F111, F123 : gains de l'absence, version de sauvegarde, « Quitter »
		"depart", -- audit : orbes en route au départ, base libérée, arrivée sans attendre la liste d'amis
		"graphismes", -- audit : la qualité « Auto » ne fait plus le va-et-vient
		"onglets", -- audit F149 : onglets, argent et croix des fenêtres tiennent sur tous les formats
		"appareil", -- audit F168 : téléphone, tablette, PC ou console, clavier ou manette branchés
		"incubateurs", -- audit F160 : trois incubateurs pris, l'œuf porté va en réserve
		"annonces", -- audit C15 : une annonce d'œuf rare au plus toutes les 20 secondes
		"formedecor", -- audit F310 : décor sans collision rendu transparent quand il cache le joueur
		"decorbiomes", -- lot 23 : décors posés sur le relief, pièces ajoutées hors du chemin et des nids
	}
do
	connus[name] = true
	local voulu = if paquet
		then i % (tonumber(paquets) :: number) == (tonumber(paquet) :: number) % (tonumber(paquets) :: number)
		else #args == 0 or table.find(args, name) ~= nil
	if voulu then
		T.suite(name, require(`./{name}.spec`))
	end
end
-- lot 23 : un fichier de test oublié dans la liste, ou un nom demandé qui n'existe pas, est une erreur et non un silence
T.suite("liste", function(t)
	for _, f in fs.readDir("tests") do
		local nom = string.match(f, "^(.+)%.spec%.luau$")
		t.ok(not nom or connus[nom], `tests/{f} n'est jamais lancé : ajouter « {nom} » à tests/run.luau`)
	end
	for _, a in if paquet then {} else args do
		t.ok(connus[a], `suite inconnue : « {a} »`)
	end
end)
T.finish()
