-- Audit avant lancement : gains de l'absence et version de la sauvegarde, sur les VRAIS services (F107, F110, F111).
local Faux = require("./fauxserveur")
local serde = require("@lune/serde")

-- une sauvegarde de joueur absent depuis deux heures ; `plus` = champs remplacés
local function graine(stock, id, plus)
	local data = {
		schema = 3,
		money = 0,
		totalEarned = 0,
		orbsSold = 0,
		orbsHarvested = 0,
		rebirths = 0,
		seasonXp = 0,
		productionSlots = 2,
		upgrades = {},
		dragons = {
			["1"] = { species = "Braisillon", level = 5, size = "Moyen", mutation = "Normal", power = 50, slot = 1 },
		},
		lizards = { ["2"] = { species = "Lezardeau" } },
		eggs = {},
		nextUid = 10,
		collector = 0,
		collectorValue = 0,
		backpack = 0,
		backpackValue = 0,
		lastSeen = os.time() - 7200,
	}
	for k, v in plus or {} do
		data[k] = v
	end
	stock.data["P_" .. id] = serde.encode("json", { data = data })
end

local function lire(stock, id)
	return serde.decode("json", stock.data["P_" .. id])
end

local function ouvrir(id, stock)
	local A = Faux.serveur(stock, id, { accel = 20 })
	A.service("OfflineService").start()
	return A
end

local function des(A, p) -- dès que le profil est chargé (dans la première seconde)
	for _ = 1, 2000 do
		if A.profil(p) then
			return A.profil(p)
		end
		A.attendre(0.05)
	end
	return nil
end

return function(T)
	-- référence : une absence de deux heures rapporte
	local gain
	do
		local stock = Faux.stockage(1)
		graine(stock, 1)
		local A = ouvrir("ab0", stock)
		local p = A.rejoindre(1)
		des(A, p)
		A.attendre(4)
		gain = A.profil(p).money
		T.ok(gain > 0, "absence : des pièces au retour")
		T.ok(os.time() - A.profil(p).lastSeen < 60, "absence créditée une seule fois")
	end

	-- ouvre un serveur et rend la main PENDANT la seconde d'attente (ordinateur chargé : on recommence)
	local function pendant(id)
		for essai = 1, 10 do
			local stock = Faux.stockage(1)
			graine(stock, 1)
			local A = ouvrir(id .. essai, stock)
			local p = A.rejoindre(1)
			des(A, p)
			if A.service("DataService").absenceATraiter[p] then
				return stock, A, p
			end
		end
		error("jamais dans la première seconde")
	end

	-- F107 : une sauvegarde périodique tombe dans la première seconde
	do
		local _, A, p = pendant("ab1")
		A.service("DataService").save(p, false) -- même appel que la boucle de sauvegarde
		A.attendre(4)
		T.ok(A.profil(p).money >= gain * 0.9, "F107 : la sauvegarde périodique n'efface pas l'absence")
	end

	-- F107 : reparti aussitôt arrivé ; l'absence est créditée au retour suivant, une seule fois
	do
		local stock, A, p = pendant("ab2")
		A.quitter(p)
		A.jusqua(function()
			return lire(stock, 1).lock == nil
		end)
		local s = lire(stock, 1)
		T.ok(os.time() - s.data.lastSeen >= 7200, "F107 : heure du dernier départ conservée")
		T.eq(s.data.money, 0, "F107 : rien n'est crédité à moitié")
		T.eq(s.lock, nil, "F107 : verrou rendu")
		local q = A.rejoindre(1)
		des(A, q)
		A.attendre(4)
		T.ok(A.profil(q).money >= gain * 0.9, "F107 : absence créditée au retour")
	end

	-- F111 : tous les dragons retirés : les orbes du collecteur gardent leur valeur
	do
		local stock = Faux.stockage(1)
		graine(stock, 1, {
			dragons = {
				["1"] = { species = "Braisillon", level = 1, size = "Moyen", mutation = "Normal", power = 5 },
			},
			collector = 50,
			collectorValue = 1000000,
		})
		local A = ouvrir("ab3", stock)
		local p = A.rejoindre(1)
		des(A, p)
		A.attendre(4)
		local pr = A.profil(p)
		T.eq(pr.collector, 0, "F111 : les lézards ont tout vendu")
		T.ok(pr.money >= 1000000, `F111 : au juste prix ({pr.money} pièces)`)
	end

	-- F192 : sans lézard, le collecteur plein garde sa valeur même si les dragons restés en place sont faibles
	do
		local stock = Faux.stockage(1)
		graine(stock, 1, {
			dragons = {
				["1"] = { species = "Braisillon", level = 1, size = "Moyen", mutation = "Normal", power = 5, slot = 1 },
			},
			lizards = {},
			collector = 60,
			collectorValue = 60000,
		})
		local A = ouvrir("ab5", stock)
		local p = A.rejoindre(1)
		des(A, p)
		A.attendre(4)
		local pr = A.profil(p)
		T.eq(pr.collector, 60, "F192 : collecteur toujours plein")
		T.ok(math.abs(pr.collectorValue - 60000) < 1, `F192 : sa valeur ne change pas ({pr.collectorValue})`)
	end

	-- F110 : sauvegarde écrite par une version plus récente du jeu
	do
		local stock = Faux.stockage(1)
		graine(stock, 1, { schema = 99, money = 1234 })
		local avant = stock.data.P_1
		local A = ouvrir("ab4", stock)
		local p = A.rejoindre(1)
		A.jusqua(function()
			return p.expulse ~= nil
		end)
		T.ok(
			type(p.expulse) == "string" and p.expulse:find("ancienne version") ~= nil,
			"F110 : le joueur sait pourquoi il est refusé"
		)
		T.eq(A.profil(p), nil, "F110 : aucune partie sans sauvegarde")
		T.eq(stock.data.P_1, avant, "F110 : sauvegarde intacte, sans verrou")
	end

	-- F123 : « Quitter » tient tant que le joueur reste dans le cercle de sa piste, même s'il s'y arrête
	do
		local A = Faux.serveur(Faux.stockage(1), "pi1")
		local V3 = (require("@lune/roblox") :: any).Vector3
		local E = (require("@lune/roblox") :: any).Enum
		local p = A.rejoindre(1)
		A.attendreProfil(p)
		local hum = { FloorMaterial = E.Material.Grass }
		local root = { Position = V3.zero, AssemblyLinearVelocity = V3.zero }
		rawset(p, "Character", {
			FindFirstChild = function(_, n)
				return if n == "HumanoidRootPart" then root else nil
			end,
			FindFirstChildOfClass = function(_, c)
				return if c == "Humanoid" then hum else nil
			end,
		})
		local Piste = A.service("PisteService")
		local centre = Piste.centre(A.service("Session").Volatile[p].baseIndex).Position
		local function courir(x, vitesse)
			root.Position = centre + V3.new(x, 2, 0)
			root.AssemblyLinearVelocity = V3.new(vitesse, 0, 0)
			for _ = 1, 3 do
				Piste.tick()
				A.attendre(0.5)
			end
			return p:GetAttribute("Entrainement")
		end
		T.eq(courir(4.6, 18), "piste", "piste : courir dans le cercle entraîne")
		Piste.quitter(p)
		T.eq(courir(4.6, 0), nil, "F123 : « Quitter », puis arrêt sur place")
		T.eq(courir(4.6, 18), nil, "F123 : la course ne reprend pas toute seule")
		T.eq(courir(30, 18), nil, "F123 : sorti du cercle")
		T.eq(courir(4.6, 18), "piste", "F123 : revenu : l'entraînement reprend")
	end
end
