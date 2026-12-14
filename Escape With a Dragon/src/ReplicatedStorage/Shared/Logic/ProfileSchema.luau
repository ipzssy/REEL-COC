--!strict
-- Refonte V2, phase 1 : schéma VERSIONNÉ des sauvegardes joueur (logique pure, testée par tests/profileschema.spec).
--
-- Règles :
-- - une migration par version (1 -> 2, 2 -> 3, ...), appliquées dans l'ordre, jamais sautées ;
-- - une migration AJOUTE ou CONVERTIT, elle ne supprime jamais une donnée du joueur ;
-- - une sauvegarde d'une version FUTURE (serveur plus ancien que la sauvegarde) n'est pas modifiée : le serveur
--   la charge en lecture seule et refuse de l'écrire (évite de perdre des champs inconnus) ;
-- - `check` repère les incohérences (identifiants en double, compteur nextUid en retard, nombres invalides) et ne
--   répare que ce qui est sans perte (nextUid, nombres NaN/négatifs remis à 0 avec trace). Rien n'est effacé.
--
-- Structures ajoutées en v2 (phase 1 de la refonte) : simples conteneurs pour les phases suivantes.
-- Tous les bonus économiques valent 0 % : aucune incidence sur le jeu actuel.

local ProfileSchema = {}

ProfileSchema.CURRENT = 2

export type Report = {
	from: number,
	to: number,
	applied: { string },
	future: boolean,
}

local function deepCopy(v: any): any
	if type(v) ~= "table" then
		return v
	end
	local out = {}
	for k, x in v do
		out[k] = deepCopy(x)
	end
	return out
end
ProfileSchema.deepCopy = deepCopy

-- Valeurs par défaut des structures v2 (copie neuve à chaque appel).
function ProfileSchema.defaultsV2(): { [string]: any }
	return {
		-- Combat (arène : phases suivantes). Équipe de 3 dragons maximum, aucune règle encore active.
		combat = { team = {}, wins = 0, losses = 0, rating = 0, lastFightAt = 0 },
		-- Équipement automatique : préférences du joueur (le serveur choisira les meilleurs si activé).
		autoEquip = { dragons = false, lizards = false },
		-- Favoris : uid -> true. Un favori ne pourra pas être vendu ni fusionné par erreur.
		favorites = { dragons = {}, lizards = {} },
		-- Apparences de base : catalogue possédé et apparence portée par créature (uid -> id d'apparence).
		appearances = { owned = { base = true }, dragons = {}, lizards = {} },
		-- Bonus économiques en POURCENTAGE, tous à 0 tant qu'aucune source n'est validée.
		econBonuses = { production = 0, sale = 0, roll = 0, speed = 0, offline = 0 },
		-- Médailles (id -> horodatage), secrets trouvés (id -> horodatage), collections terminées (id -> horodatage).
		medals = {},
		secrets = {},
		collections = {},
		-- Assistance contextuelle (remplace le tutoriel linéaire) : niveau "complet" | "discret" | "aucun",
		-- chemin lumineux facultatif, indications déjà validées (id -> true), pages du grimoire ouvertes.
		assistance = { level = "complet", path = false, done = {}, grimoire = {} },
	}
end

-- Étape « terminé » de l'ancien tutoriel (Tutorial.Finished = 16 étapes + 1 ; vérifié par le test).
ProfileSchema.TUTO_FINISHED = 17

local NIVEAUX = { complet = true, discret = true, aucun = true }
ProfileSchema.AssistanceLevels = NIVEAUX

-- Migrations : MIGRATIONS[n] fait passer une sauvegarde de la version n à n + 1.
local MIGRATIONS: { [number]: (data: any) -> string } = {}

MIGRATIONS[1] = function(data: any): string
	local added = {}
	for k, v in ProfileSchema.defaultsV2() do
		if data[k] == nil then
			data[k] = v
			table.insert(added, k)
		end
	end
	-- Un joueur qui avait terminé l'ancien tutoriel linéaire passe en assistance « discret » : il ne revoit pas
	-- les explications de base, mais garde le grimoire et les indications des nouveautés.
	local tuto = data.tutorial
	if
		type(tuto) == "table" and (tuto.skipped == true or (tonumber(tuto.step) or 0) >= ProfileSchema.TUTO_FINISHED)
	then
		data.assistance.level = "discret"
	end
	table.sort(added)
	return "v1->v2 : ajout " .. (if #added > 0 then table.concat(added, ", ") else "(rien, déjà présent)")
end

-- Version d'une sauvegarde : absente = 1 (toutes les sauvegardes d'avant la refonte portaient schema = 1).
function ProfileSchema.versionOf(data: any): number
	local v = data and data.schema
	if type(v) ~= "number" or v ~= v or v < 1 then
		return 1
	end
	return math.floor(v)
end

-- Migre en place jusqu'à CURRENT. Ne touche à rien si la version est future.
function ProfileSchema.migrate(data: any): Report
	local from = ProfileSchema.versionOf(data)
	local report: Report = { from = from, to = from, applied = {}, future = false }
	if from > ProfileSchema.CURRENT then
		report.future = true
		return report
	end
	local v = from
	while v < ProfileSchema.CURRENT do
		local step = MIGRATIONS[v]
		assert(step, "migration manquante depuis la version " .. v)
		table.insert(report.applied, step(data))
		v += 1
		data.schema = v
	end
	data.schema = ProfileSchema.CURRENT
	report.to = ProfileSchema.CURRENT
	return report
end

local COLLECTIONS = { "dragons", "lizards", "eggs" }

-- Empreinte d'inventaire : sert aux tests (« la migration ne perd rien ») et au journal de chargement.
function ProfileSchema.fingerprint(data: any): { [string]: number }
	local fp = { money = tonumber(data.money) or 0, rebirths = tonumber(data.rebirths) or 0 }
	for _, c in COLLECTIONS do
		local n = 0
		for _ in (data[c] or {}) :: any do
			n += 1
		end
		fp[c] = n
	end
	return fp
end

-- Contrôle de cohérence. Renvoie la liste des problèmes trouvés (texte) ; `repair` corrige ce qui est sans perte.
function ProfileSchema.check(data: any, repair: boolean): { string }
	local issues = {}
	-- 1. un même identifiant ne peut appartenir qu'à une seule créature ou un seul œuf
	local owner: { [string]: string } = {}
	local maxUid = 0
	for _, c in COLLECTIONS do
		for uid in (data[c] or {}) :: any do
			local key = tostring(uid)
			if owner[key] then
				table.insert(issues, `uid {key} en double ({owner[key]} et {c})`)
			else
				owner[key] = c
			end
			local n = tonumber(key)
			if n and n > maxUid then
				maxUid = n
			end
		end
	end
	-- 2. le compteur doit dépasser tous les identifiants existants (sinon la prochaine créature en écraserait une)
	local nextUid = tonumber(data.nextUid) or 0
	if nextUid <= maxUid then
		table.insert(issues, `nextUid {nextUid} <= plus grand uid {maxUid}`)
		if repair then
			data.nextUid = maxUid + 1
		end
	end
	-- 3. nombres de l'économie : jamais NaN, infini ni négatifs
	for _, k in { "money", "totalEarned", "backpackValue", "collectorValue", "rebirths" } do
		local x = data[k]
		if type(x) == "number" and (x ~= x or x == math.huge or x == -math.huge or x < 0) then
			table.insert(issues, `{k} invalide ({x})`)
			if repair then
				data[k] = 0
			end
		end
	end
	-- 4. bonus économiques : 0 tant qu'aucune source n'est validée (phase 1) ; on signale sans corriger
	if type(data.econBonuses) == "table" then
		for k, x in data.econBonuses do
			if x ~= 0 then
				table.insert(issues, `bonus économique {k} = {x} (attendu 0 en phase 1)`)
			end
		end
	end
	if type(data.assistance) == "table" and not NIVEAUX[data.assistance.level] then
		table.insert(issues, `niveau d'assistance inconnu ({data.assistance.level})`)
		if repair then
			data.assistance.level = "complet"
		end
	end
	return issues
end

return ProfileSchema
