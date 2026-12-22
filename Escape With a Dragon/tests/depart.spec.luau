-- Audit avant lancement : départs et retours, sur les VRAIS services. Rien ne se perd, rien ne reste du joueur parti.
local Faux = require("./fauxserveur")
local serde = require("@lune/serde")

local function graine(stock, plus)
	local function dragon(slot)
		return { species = "Braisillon", level = 5, size = "Moyen", mutation = "Normal", power = 50, slot = slot }
	end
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
		dragons = { ["1"] = dragon(1), ["2"] = dragon(2) },
		lizards = {},
		eggs = {},
		nextUid = 10,
		collector = 0,
		collectorValue = 0,
		backpack = 0,
		backpackValue = 0,
		lastSeen = os.time(),
	}
	for k, v in plus or {} do
		data[k] = v
	end
	stock.data.P_1 = serde.encode("json", { data = data })
end

-- ordinateur chargé : on attend le fait, pas une durée
local function jusque(A, fn)
	for _ = 1, 600 do
		if fn() then
			return
		end
		A.attendre(1)
	end
end

return function(T)
	-- orbes à l'habitat ou en vol au moment du départ : comptées, quel que soit l'ordre des écouteurs
	for _, inverse in { false, true } do
		local nom = if inverse then "ordre inverse" else "ordre de connexion"
		local stock = Faux.stockage(0.2)
		graine(stock)
		local A = Faux.serveur(stock, "dep" .. tostring(inverse), {
			accel = 20,
			inverse = inverse,
			avant = function(S)
				S.service("ProductionService").start()
			end,
		})
		local p = A.rejoindre(1)
		local profil = A.attendreProfil(p)
		local base = A.service("BaseService").baseOf(p)
		for i = 1, 2 do
			base.slots[i] = Faux.conteneur("Part")
		end
		local route = 0
		for _ = 1, 40 do -- les dragons produisent, jusqu'à avoir plusieurs orbes en route
			A.attendre(5)
			route = 0
			for i = 1, 2 do
				route += (base.slots[i]:GetAttribute("OrbesHabitat") or 0) + (base.slots[i]:GetAttribute("OrbesPortees") or 0)
			end
			if route >= 4 then
				break
			end
		end
		T.ok(route >= 4, nom .. " : des orbes sont en route")
		local avant = profil.collector
		A.quitter(p)
		jusque(A, function() -- verrou rendu : sauvegarde finale écrite
			return serde.decode("json", stock.data.P_1).lock == nil
		end)
		local d = serde.decode("json", stock.data.P_1).data
		T.ok(
			d.collector >= avant + route,
			`{nom} : {avant} au collecteur + {route} en route, {d.collector} sauvegardées`
		)
	end

	-- la base libérée perd le décor de Renaissance du joueur parti
	do
		local stock = Faux.stockage(0.2)
		graine(stock, { rebirths = 6 })
		local A = Faux.serveur(stock, "depR", { accel = 20 })
		local p = A.rejoindre(1)
		A.attendreProfil(p)
		local base = A.service("BaseService").baseOf(p)
		T.eq(base.model:GetAttribute("Rebirths"), 6, "base : Renaissances du propriétaire")
		A.quitter(p)
		jusque(A, function()
			return base.model:GetAttribute("OwnerUserId") == nil
		end)
		T.eq(base.model:GetAttribute("OwnerUserId"), nil, "base libérée")
		T.eq(base.model:GetAttribute("Rebirths"), 0, "base libérée : plus de Renaissances")
	end

	-- un ami lent à vérifier ne retarde plus l'arrivée à la base
	do
		local stock = Faux.stockage(0.2)
		graine(stock)
		local A = Faux.serveur(stock, "depA", { accel = 20 })
		local lent = A.rejoindre(2)
		A.attendreProfil(lent)
		rawset(lent, "IsFriendsWith", function()
			A.attendre(30)
			return true
		end)
		local p = A.rejoindre(1)
		rawset(p, "IsFriendsWith", function()
			A.attendre(30)
			return true
		end)
		local pose = false
		rawset(p, "Character", {
			PivotTo = function()
				pose = true
			end,
			FindFirstChildOfClass = function()
				return nil
			end,
			FindFirstChild = function()
				return nil
			end,
		})
		A.attendreProfil(p)
		A.attendre(2)
		T.ok(pose, "arrivée à la base sans attendre la liste d'amis")
	end
end
