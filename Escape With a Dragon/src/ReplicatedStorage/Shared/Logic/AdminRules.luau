--!strict
-- Ultimate Admin Control (phase 9, lot 2) : règles PURES, sans API Roblox (testées par Lune, tests/admin.spec.luau).
-- Le client s'en sert seulement pour afficher les commandes ; le SERVEUR (AdminService) refait toutes les vérifications :
-- rôle lu côté serveur par UserId, paramètres revalidés, existence dans le catalogue, place de test. Aucune commande
-- n'exécute de code arbitraire : seule la table `Commands` ci-dessous existe.
local AdminRules = {}

export type Role = "Proprietaire" | "Administrateur" | "Organisateur" | "Moderateur" | "Createur"
export type Param = {
	name: string,
	label: string,
	kind: string, -- "string" | "number" | "boolean"
	min: number?,
	max: number?,
	maxLen: number?,
	oneOf: { any }?,
	optional: boolean?,
	integer: boolean?,
	-- identifiant à vérifier dans le catalogue du jeu (le serveur fournit ctx.exists)
	catalog: string?, -- "dragon" | "lizard" | "egg" | "mutation" | "size" | "rarity" | "item" | "saddle" | "player"
}
export type Command = {
	label: string,
	category: string,
	roles: { Role }, -- rôles autorisés (le Propriétaire l'est toujours)
	params: { Param },
	confirm: string, -- "none" | "simple" | "double"
	testOnly: boolean?, -- uniquement dans une place de test (liste serveur)
	reversible: boolean?,
	keywords: string?,
	-- Déclarée mais branchée dans un lot suivant : visible et identifiée dans le panneau, refusée par le serveur.
	planned: string?,
}

AdminRules.RoleList = { "Proprietaire", "Administrateur", "Organisateur", "Moderateur", "Createur" } :: { Role }
AdminRules.RoleNames = {
	Proprietaire = "Propriétaire",
	Administrateur = "Administrateur",
	Organisateur = "Organisateur d'événements",
	Moderateur = "Modérateur",
	Createur = "Créateur de contenu",
} :: { [string]: string }

-- Plafonds PROVISOIRES (ADMIN_SECURITY.md §7) : quantités par commande.
AdminRules.Limits = {
	MaxCreatures = 21,
	MaxEggs = 10,
	MaxItems = 50,
	MaxMoney = 1e12,
	MaxBanHours = 24 * 30,
	DistributionPerHour = 6, -- distributions par administrateur et par heure
	ConfirmSeconds = 30, -- délai de validité d'une demande de confirmation
}

local ADMIN: { Role } = { "Administrateur" }
local MODO: { Role } = { "Administrateur", "Moderateur" }
local ORGA: { Role } = { "Administrateur", "Organisateur" }
local OWNER: { Role } = {}

local cible: Param = { name = "cible", label = "Joueur", kind = "number", catalog = "player", integer = true, min = 1 }
local cibleOpt: Param =
	{ name = "cible", label = "Joueur", kind = "number", catalog = "player", integer = true, min = 1, optional = true }
local persistant: Param = { name = "persistant", label = "Persistant", kind = "boolean", optional = true }
local motif: Param = { name = "motif", label = "Motif", kind = "string", maxLen = 140 }

AdminRules.Commands = {
	-- ===== Spawn universel =====
	["spawn.dragon"] = {
		label = "Faire apparaître un dragon",
		category = "Spawn",
		roles = ADMIN,
		keywords = "creature dragon espece rarete mutation taille niveau",
		params = {
			cibleOpt,
			{ name = "espece", label = "Espèce", kind = "string", catalog = "dragon", maxLen = 48 },
			{ name = "mutation", label = "Mutation", kind = "string", catalog = "mutation", maxLen = 32 },
			{ name = "taille", label = "Taille", kind = "string", catalog = "size", maxLen = 16 },
			{ name = "niveau", label = "Niveau", kind = "number", min = 1, max = 100, integer = true, optional = true },
			{ name = "quantite", label = "Quantité", kind = "number", min = 1, max = 21, integer = true },
			persistant,
		},
		confirm = "simple",
		reversible = true,
	},
	["spawn.lezard"] = {
		label = "Faire apparaître un lézard",
		category = "Spawn",
		roles = ADMIN,
		keywords = "lezard creature espece",
		params = {
			cibleOpt,
			{ name = "espece", label = "Espèce", kind = "string", catalog = "lizard", maxLen = 48 },
			{ name = "quantite", label = "Quantité", kind = "number", min = 1, max = 21, integer = true },
			persistant,
		},
		confirm = "simple",
		reversible = true,
	},
	["spawn.oeuf"] = {
		label = "Faire apparaître un œuf",
		category = "Spawn",
		roles = ADMIN,
		keywords = "oeuf egg rarete taille mutation",
		params = {
			cibleOpt,
			{ name = "oeuf", label = "Œuf", kind = "string", catalog = "egg", maxLen = 48 },
			{ name = "rarete", label = "Rareté", kind = "string", catalog = "rarity", maxLen = 24 },
			{ name = "taille", label = "Taille", kind = "string", catalog = "size", maxLen = 16 },
			{ name = "mutation", label = "Mutation", kind = "string", catalog = "mutation", maxLen = 32 },
			{ name = "quantite", label = "Quantité", kind = "number", min = 1, max = 10, integer = true },
			persistant,
		},
		confirm = "simple",
		reversible = true,
	},
	["spawn.gardien"] = {
		label = "Faire apparaître un gardien (test)",
		planned = "lot 3 (gardiens animés)",
		category = "Spawn",
		roles = ADMIN,
		testOnly = true,
		keywords = "gardien boss biome poursuite",
		params = {
			{ name = "biome", label = "Biome", kind = "number", min = 1, max = 12, integer = true },
			{
				name = "animation",
				label = "Animation",
				kind = "string",
				optional = true,
				oneOf = {
					"sommeil",
					"reveil",
					"rugissement",
					"deplacement",
					"poursuite",
					"capture",
					"abandon",
					"retour",
				},
			},
		},
		confirm = "simple",
	},
	-- ===== Récompenses =====
	["donner.argent"] = {
		label = "Donner de l'argent du jeu",
		category = "Distribution",
		roles = ADMIN,
		keywords = "argent pieces monnaie money",
		params = {
			cibleOpt,
			{ name = "montant", label = "Montant", kind = "number", min = 1, max = 1e12, integer = true },
			persistant,
		},
		confirm = "simple",
		reversible = true,
	},
	["donner.fiole"] = {
		label = "Donner des fioles",
		category = "Distribution",
		roles = ADMIN,
		keywords = "fiole mutation objet",
		params = {
			cibleOpt,
			{ name = "objet", label = "Fiole", kind = "string", catalog = "item", maxLen = 48 },
			{ name = "quantite", label = "Quantité", kind = "number", min = 1, max = 50, integer = true },
			persistant,
		},
		confirm = "simple",
		reversible = true,
	},
	["donner.selle"] = {
		label = "Donner une selle",
		category = "Distribution",
		roles = ADMIN,
		keywords = "selle monture",
		params = {
			cibleOpt,
			{ name = "selle", label = "Selle", kind = "string", catalog = "saddle", maxLen = 48 },
			persistant,
		},
		confirm = "simple",
		reversible = true,
	},
	["distribution"] = {
		label = "Distribution de récompense",
		category = "Distribution",
		roles = ADMIN,
		keywords = "distribution cadeau recompense tous serveur global",
		params = {
			{ name = "portee", label = "Portée", kind = "string", oneOf = { "joueur", "serveur", "tous" } },
			cibleOpt,
			{ name = "recompense", label = "Récompense", kind = "string", oneOf = { "argent", "fiole" } },
			{ name = "objet", label = "Fiole", kind = "string", catalog = "item", maxLen = 48, optional = true },
			{ name = "valeur", label = "Valeur", kind = "number", min = 1, max = 1e9, integer = true },
			{ name = "message", label = "Message", kind = "string", maxLen = 120, optional = true },
		},
		confirm = "double",
	},
	-- ===== Monde et événements =====
	["annonce"] = {
		label = "Envoyer une annonce",
		category = "Événements",
		roles = ORGA,
		keywords = "annonce message",
		params = {
			{ name = "texte", label = "Texte", kind = "string", maxLen = 140 },
			{ name = "portee", label = "Portée", kind = "string", oneOf = { "serveur", "tous" } },
		},
		confirm = "simple",
	},
	["monde.cycle"] = {
		label = "Jour ou nuit",
		category = "Monde",
		roles = ORGA,
		keywords = "jour nuit cycle heure",
		params = { { name = "phase", label = "Phase", kind = "string", oneOf = { "jour", "nuit", "auto" } } },
		confirm = "none",
		reversible = true,
	},
	["monde.meteo"] = {
		label = "Météo",
		category = "Monde",
		roles = ORGA,
		keywords = "meteo neige pluie brouillard vent",
		params = {
			{
				name = "meteo",
				label = "Météo",
				kind = "string",
				oneOf = { "normale", "neige", "pluie", "brouillard" },
			},
		},
		confirm = "none",
		reversible = true,
	},
	["monde.normal"] = {
		label = "Rétablir le monde normal",
		category = "Monde",
		roles = ORGA,
		keywords = "normal reinitialiser",
		params = {},
		confirm = "simple",
	},
	-- ===== Joueurs et modération =====
	["joueurs.liste"] = {
		label = "Joueurs du serveur",
		category = "Joueurs",
		roles = MODO,
		keywords = "joueurs liste",
		params = {},
		confirm = "none",
	},
	["joueur.inspecter"] = {
		label = "Inspecter un joueur",
		category = "Joueurs",
		roles = MODO,
		keywords = "inspecter progression assistance",
		params = { cible },
		confirm = "none",
	},
	["joueur.teleporter"] = {
		label = "Se téléporter vers un joueur",
		category = "Joueurs",
		roles = MODO,
		keywords = "tp teleporter aller",
		params = { cible },
		confirm = "none",
	},
	["joueur.retour"] = {
		label = "Renvoyer un joueur à sa base",
		category = "Joueurs",
		roles = MODO,
		keywords = "retour base aide bloque",
		params = { cible },
		confirm = "simple",
	},
	["sanction.avertir"] = {
		label = "Avertir",
		category = "Joueurs",
		roles = MODO,
		keywords = "avertir sanction",
		params = { cible, motif },
		confirm = "simple",
	},
	["sanction.exclure"] = {
		label = "Exclure du serveur",
		category = "Joueurs",
		roles = MODO,
		keywords = "exclure kick sanction",
		params = { cible, motif },
		confirm = "simple",
	},
	["sanction.bannir"] = {
		label = "Bannir",
		category = "Joueurs",
		roles = MODO,
		keywords = "bannir ban sanction",
		params = {
			cible,
			motif,
			-- 0 = permanent (Administrateur minimum, vérifié par AdminRules.extraCheck)
			{ name = "heures", label = "Durée (h)", kind = "number", min = 0, max = 24 * 30, integer = true },
		},
		confirm = "double",
		reversible = true,
	},
	["sanction.annuler"] = {
		label = "Annuler une sanction",
		category = "Joueurs",
		roles = ADMIN,
		keywords = "annuler debannir",
		params = { { name = "userId", label = "UserId", kind = "number", min = 1, integer = true }, motif },
		confirm = "double",
	},
	-- ===== Système =====
	["journal.lire"] = {
		label = "Historique des actions",
		category = "Système",
		roles = MODO,
		keywords = "journal historique audit",
		params = {
			{ name = "nombre", label = "Nombre", kind = "number", min = 1, max = 200, integer = true, optional = true },
		},
		confirm = "none",
	},
	["serveur.etat"] = {
		label = "État du serveur",
		category = "Système",
		roles = ADMIN,
		keywords = "serveur etat performance memoire",
		params = {},
		confirm = "none",
	},
	["stats.jeu"] = {
		label = "Statistiques du jeu",
		category = "Système",
		roles = ADMIN,
		keywords = "statistiques stats",
		params = {},
		confirm = "none",
	},
	["sauvegarde.inspecter"] = {
		label = "Inspecter une sauvegarde",
		category = "Système",
		roles = ADMIN,
		keywords = "sauvegarde inspecter copie",
		params = { cible },
		confirm = "none",
	},
	["sauvegarde.restaurer"] = {
		label = "Restaurer une copie de sauvegarde",
		category = "Système",
		roles = OWNER,
		keywords = "sauvegarde restaurer copie",
		params = { cible, { name = "copie", label = "Copie", kind = "string", maxLen = 40 } },
		confirm = "double",
	},
	["roles.lister"] = {
		label = "Rôles de l'équipe",
		category = "Système",
		roles = ADMIN,
		keywords = "roles permissions equipe",
		params = {},
		confirm = "none",
	},
	-- ===== Mode propriétaire (places de test uniquement) =====
	["test.vitesse"] = {
		label = "Vitesse de test",
		category = "Propriétaire",
		roles = OWNER,
		testOnly = true,
		keywords = "vitesse test",
		params = { { name = "valeur", label = "Vitesse", kind = "number", min = 8, max = 200 } },
		confirm = "none",
		reversible = true,
	},
	["test.immunite"] = {
		label = "Immunité aux gardiens",
		category = "Propriétaire",
		roles = OWNER,
		testOnly = true,
		keywords = "immunite gardien test",
		params = { { name = "actif", label = "Actif", kind = "boolean" } },
		confirm = "none",
		reversible = true,
	},
	["test.profil"] = {
		label = "Profil de test",
		category = "Propriétaire",
		roles = OWNER,
		testOnly = true,
		keywords = "profil debutant intermediaire avance test",
		params = {
			{ name = "profil", label = "Profil", kind = "string", oneOf = { "debutant", "intermediaire", "avance" } },
		},
		confirm = "double",
	},
	-- ===== Événements et saisons (lots 4 et 5 de la phase 9) =====
	["evenement.chute"] = {
		label = "Déclencher la Chute Céleste",
		category = "Événements",
		roles = { "Administrateur", "Organisateur" },
		planned = "lot 5 (Chute Céleste)",
		keywords = "chute celeste etoile evenement oeuf ciel",
		params = {
			{ name = "rarete", label = "Rareté de l'œuf", kind = "string", catalog = "rarity", optional = true },
		},
		confirm = "simple",
	},
	["evenement.programmer"] = {
		label = "Programmer un événement",
		category = "Événements",
		roles = { "Administrateur", "Organisateur" },
		planned = "lot 5 (événements programmés)",
		keywords = "programmer planifier evenement horaire",
		params = {
			{ name = "evenement", label = "Événement", kind = "string", oneOf = { "chute", "annonce" } },
			{ name = "minutes", label = "Dans (minutes)", kind = "number", min = 1, max = 10080, integer = true },
		},
		confirm = "double",
	},
	["saison.activer"] = {
		label = "Thème saisonnier",
		category = "Événements",
		roles = { "Administrateur", "Organisateur" },
		planned = "lot 4 (saisons et Noël)",
		keywords = "saison noel halloween paques ete theme decor neige",
		params = { { name = "saison", label = "Saison", kind = "string", oneOf = { "aucune", "noel" } } },
		confirm = "simple",
	},
	-- ===== Préférences (favoris et raccourcis), propres à chaque membre de l'équipe =====
	["prefs.enregistrer"] = {
		label = "Enregistrer mes favoris et raccourcis",
		category = "Raccourcis",
		roles = { "Administrateur", "Organisateur", "Moderateur", "Createur" },
		keywords = "favoris raccourcis clavier preferences",
		params = { { name = "donnees", label = "Données", kind = "string", maxLen = 1500 } },
		confirm = "none",
	},
	-- ===== Tournage =====
	["tournage.hud"] = {
		label = "Mode tournage (sans HUD)",
		category = "Tournage",
		roles = { "Administrateur", "Createur" },
		keywords = "tournage camera hud publicite film",
		params = { { name = "actif", label = "Actif", kind = "boolean" } },
		confirm = "none",
		reversible = true,
	},
} :: { [string]: Command }

local function isRole(r: any): boolean
	return typeof(r) == "string" and table.find(AdminRules.RoleList, r) ~= nil
end

-- Rôle autorisé pour cette commande ? (le Propriétaire l'est toujours ; les commandes de test seulement en place de test)
function AdminRules.can(role: any, name: string, isTestPlace: boolean): (boolean, string?)
	local cmd = AdminRules.Commands[name]
	if not cmd then
		return false, "commande inconnue"
	end
	if not isRole(role) then
		return false, "aucun rôle"
	end
	if cmd.planned then
		return false, `prévue au {cmd.planned}`
	end
	return AdminRules.visible(role, name, isTestPlace)
end

-- Visible dans le panneau pour ce rôle (y compris les commandes prévues, affichées comme telles).
function AdminRules.visible(role: any, name: string, isTestPlace: boolean): (boolean, string?)
	local cmd = AdminRules.Commands[name]
	if not cmd or not isRole(role) then
		return false, if cmd then "aucun rôle" else "commande inconnue"
	end
	if cmd.testOnly and not isTestPlace then
		return false, "réservée aux places de test"
	end
	if role == "Proprietaire" or table.find(cmd.roles, role) then
		return true, nil
	end
	return false, "rôle insuffisant"
end

export type Ctx = { exists: (kind: string, id: any) -> boolean }

-- Valide et nettoie les arguments (table nom -> valeur). Refuse tout champ inconnu.
function AdminRules.validate(name: string, args: any, ctx: Ctx): (boolean, any)
	local cmd = AdminRules.Commands[name]
	if not cmd then
		return false, "commande inconnue"
	end
	if typeof(args) ~= "table" then
		return false, "paramètres invalides"
	end
	local known = {}
	for _, p in cmd.params do
		known[p.name] = true
	end
	for k in args do
		if typeof(k) ~= "string" or not known[k] then
			return false, "paramètre inconnu"
		end
	end
	local out = {}
	for _, p in cmd.params do
		local v = args[p.name]
		if v == nil then
			if not p.optional then
				return false, `{p.label} manquant`
			end
		else
			if typeof(v) ~= p.kind then
				return false, `{p.label} : type invalide`
			end
			if p.kind == "number" then
				if v ~= v or v == math.huge or v == -math.huge then
					return false, `{p.label} : nombre invalide`
				end
				if p.integer and v ~= math.floor(v) then
					return false, `{p.label} : entier attendu`
				end
				if (p.min and v < p.min) or (p.max and v > p.max) then
					return false, `{p.label} : hors limites`
				end
			elseif p.kind == "string" then
				if #v == 0 or #v > (p.maxLen or 64) then
					return false, `{p.label} : longueur invalide`
				end
			end
			if p.oneOf and not table.find(p.oneOf, v) then
				return false, `{p.label} : valeur non autorisée`
			end
			if p.catalog and not ctx.exists(p.catalog, v) then
				return false, `{p.label} : introuvable`
			end
			out[p.name] = v
		end
	end
	return true, out
end

-- Règles qui dépendent de plusieurs paramètres ou du rôle (appelées après validate).
function AdminRules.extraCheck(name: string, args: { [string]: any }, role: string): (boolean, string?)
	if name == "sanction.bannir" and args.heures == 0 and role ~= "Proprietaire" and role ~= "Administrateur" then
		return false, "bannissement permanent : Administrateur minimum"
	end
	if name == "distribution" then
		if args.portee == "joueur" and args.cible == nil then
			return false, "Joueur manquant"
		end
		if args.recompense == "fiole" and args.objet == nil then
			return false, "Fiole manquante"
		end
	end
	return true, nil
end

-- Niveau de confirmation demandé (la portée « tous les serveurs » en exige toujours une double).
function AdminRules.confirmLevel(name: string, args: { [string]: any }): string
	local cmd = AdminRules.Commands[name]
	if not cmd then
		return "double"
	end
	if args.portee == "tous" then
		return "double"
	end
	return cmd.confirm
end

-- Normalise un texte pour la recherche (minuscules, sans accents courants).
local ACCENTS: { [string]: string } = {
	["à"] = "a",
	["â"] = "a",
	["ä"] = "a",
	["é"] = "e",
	["è"] = "e",
	["ê"] = "e",
	["ë"] = "e",
	["î"] = "i",
	["ï"] = "i",
	["ô"] = "o",
	["ö"] = "o",
	["ù"] = "u",
	["û"] = "u",
	["ü"] = "u",
	["ç"] = "c",
	["œ"] = "oe",
	["É"] = "e",
	["È"] = "e",
	["Œ"] = "oe",
}
function AdminRules.normalize(s: string): string
	local out = string.lower(s)
	for a, b in ACCENTS do
		out = string.gsub(out, a, b)
	end
	return out
end

-- Recherche rapide : commandes visibles pour ce rôle dont le nom, le libellé ou les mots-clés contiennent tous les mots.
function AdminRules.search(query: string, role: string, isTestPlace: boolean): { string }
	local words = {}
	for w in string.gmatch(AdminRules.normalize(query), "%S+") do
		table.insert(words, w)
	end
	local found = {}
	for name, cmd in AdminRules.Commands do
		if AdminRules.visible(role, name, isTestPlace) then
			local hay = AdminRules.normalize(`{name} {cmd.label} {cmd.category} {cmd.keywords or ""}`)
			local ok = true
			for _, w in words do
				if not string.find(hay, w, 1, true) then
					ok = false
					break
				end
			end
			if ok then
				table.insert(found, name)
			end
		end
	end
	table.sort(found)
	return found
end

-- Préférences reçues du client (déjà décodées) : seulement des noms de commandes existantes et des touches simples.
AdminRules.MaxFavorites = 12
function AdminRules.cleanPrefs(raw: any): { favoris: { string }, raccourcis: { [string]: string } }?
	if typeof(raw) ~= "table" then
		return nil
	end
	local out = { favoris = {}, raccourcis = {} }
	if typeof(raw.favoris) == "table" then
		for _, n in raw.favoris do
			if typeof(n) == "string" and AdminRules.Commands[n] and #out.favoris < AdminRules.MaxFavorites then
				if not table.find(out.favoris, n) then
					table.insert(out.favoris, n)
				end
			end
		end
	end
	if typeof(raw.raccourcis) == "table" then
		local n = 0
		for key, cmd in raw.raccourcis do
			if
				typeof(key) == "string"
				and #key <= 24
				and string.match(key, "^[%w%+]+$")
				and typeof(cmd) == "string"
				and AdminRules.Commands[cmd]
				and n < AdminRules.MaxFavorites
			then
				out.raccourcis[key] = cmd
				n += 1
			end
		end
	end
	return out
end

-- Anti-duplication : une distribution n'est appliquée qu'une fois par joueur (clé de reçu dans sa sauvegarde).
function AdminRules.receiptKey(distributionId: string): string
	return "ADM_" .. distributionId
end

-- Limite de distributions par fenêtre glissante (horodatages précédents de cet administrateur).
function AdminRules.allowDistribution(history: { number }, now: number): boolean
	local n = 0
	for _, t in history do
		if now - t < 3600 then
			n += 1
		end
	end
	return n < AdminRules.Limits.DistributionPerHour
end

return AdminRules
