-- CQ final phase 1 : taille d'une sauvegarde selon le nombre de dragons (étude de l'inventaire à 200, PROVISOIRE).
-- Profil « joueur avancé » réaliste : toutes les catégories pleines, dragons avec tous leurs champs possibles
-- (niveau, vitesse, emplacement, favori, cadenas, date). Encodage JSON, comme les DataStores Roblox (limite 4 Mo).
local serde = require("@lune/serde")
local fs = require("@lune/fs")
local D = serde.decode("json", fs.readFile("DRAGON_DATABASE.json"))
local L = serde.decode("json", fs.readFile("LIZARD_DATABASE.json"))
local MU = serde.decode("json", fs.readFile("MUTATIONS.json"))

local function profil(nDragons)
	local p = {
		schema = 9,
		money = 1.234e15,
		totalEarned = 9.87e15,
		orbsSold = 12345678,
		orbsHarvested = 12345678,
		rebirths = 24,
		productionSlots = 21,
		upgrades = {},
		items = {},
		saddles = {},
		saddle = "Selle_Royale",
		dragons = {},
		lizards = {},
		explorerSlots = 3,
		training = { level = 40, progress = 0.5, unlocked = 3 },
		eggs = {},
		nextUid = 99999,
		rollSlots = {},
		tutoRollGaranti = true,
		backpack = 15,
		backpackValue = 1.2e12,
		collector = 300,
		collectorValue = 3.3e13,
		index = { dragons = {}, lizards = {}, mutations = {}, sizes = {}, eggs = {}, fusions = {} },
		lastSeen = 1797264369,
		createdAt = 1797000000,
		playtimeSeconds = 900000,
		playtimeClaimed = {},
		daily = { streakIndex = 6, lastClaimDay = 20800 },
		settings = { musique = 0.5, sons = 0.8, aide = "discret" },
		receipts = {},
		receiptOrder = {},
		stats = { eggsStolen = 4000, guardianEscapes = 3500, eggsHatched = 3900 },
		seasonXp = 123456,
		assistance = { level = "discret", path = false, done = {}, grimoire = {} },
	}
	for _, id in
		{
			"OrbSellValue",
			"LizardHarvestSpeed",
			"LizardSlots",
			"ProductionSlots",
			"Strength",
			"Speed",
			"RollLuck",
			"RollSlots",
		}
	do
		p.upgrades[id] = 25
	end
	for i, d in D.dragons do
		p.index.dragons[d.id] = true
	end
	for _, l in L.lizards do
		p.index.lizards[l.id] = true
	end
	for _, m in MU.mutations do
		p.index.mutations[m.id] = true
		p.index.fusions[m.id] = true
	end
	for i = 1, 50 do -- reçus d'achats (protection anti-doublon)
		local k = "r" .. (1000000000 + i)
		p.receipts[k] = 1797264369
		table.insert(p.receiptOrder, k)
	end
	for i = 1, 40 do
		local l = L.lizards[(i % #L.lizards) + 1]
		p.lizards[tostring(50000 + i)] = { species = l.id, level = 10, role = if i <= 3 then "explorer" else nil }
	end
	for i = 1, nDragons do
		local d = D.dragons[(i % #D.dragons) + 1]
		local m = MU.mutations[(i % #MU.mutations) + 1]
		p.dragons[tostring(i)] = {
			species = d.id,
			level = 30,
			speedLevel = 12,
			size = "DemiGrand",
			mutation = m.id,
			power = 123456,
			slot = if i <= 21 then i else nil,
			obtainedAt = 1797264369,
			favori = i % 7 == 0,
			locked = i % 5 == 0,
		}
	end
	return p
end

local lignes = { "dragons,octets,ko,part_de_4_Mo" }
for _, n in { 24, 50, 100, 150, 200, 300, 500, 1000 } do
	local o = #serde.encode("json", profil(n))
	table.insert(lignes, string.format("%d,%d,%.1f,%.2f%%", n, o, o / 1024, 100 * o / (4 * 1024 * 1024)))
end
local txt = table.concat(lignes, "\n") .. "\n"
fs.writeFile("CAPTURES/refonte_v2_phase1_final/inventaire/taille_sauvegarde.csv", txt)
print(txt)
