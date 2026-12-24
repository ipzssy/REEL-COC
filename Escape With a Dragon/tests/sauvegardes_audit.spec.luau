-- Audit avant lancement : pannes de sauvegarde rejouées sur les VRAIS services (C1, C2, C4, C6, C7, C10, C11, C13).
local Faux = require("./fauxserveur")
local serde = require("@lune/serde")

local function sauvegarde(stock, id)
	return serde.decode("json", stock.data["P_" .. id])
end

local function libre(stock, id)
	return function()
		return sauvegarde(stock, id).lock == nil
	end
end

return function(T)
	-- C1 : le joueur part pendant que son profil se charge. Le verrou est rendu : il rejoint aussitôt un autre serveur.
	do
		local stock = Faux.stockage(3)
		local A, B = Faux.serveur(stock, "A1"), Faux.serveur(stock, "B1")
		local p = A.rejoindre(1)
		A.attendreProfil(p).money = 777
		A.quitter(p)
		A.jusqua(libre(stock, 1))
		T.eq(sauvegarde(stock, 1).lock, nil, "C1 : verrou rendu après un départ normal")
		stock.latence = 40 -- lecture très lente : le joueur part à coup sûr avant la réponse
		local vite = A.rejoindre(1)
		local ecrites = #stock.ecritures
		A.jusqua(function() -- le verrou vient d'être posé
			return #stock.ecritures > ecrites
		end)
		A.quitter(vite)
		stock.latence = 3
		A.jusqua(libre(stock, 1))
		T.eq(sauvegarde(stock, 1).lock, nil, "C1 : départ pendant le chargement, verrou rendu tout de suite")
		T.eq(sauvegarde(stock, 1).data.money, 777, "C1 : données intactes")
		local t0 = #B.avertissements
		local q = B.rejoindre(1)
		T.ok(B.attendreProfil(q) ~= nil, "C1 : l'autre serveur l'accueille")
		T.eq(B.refus, 0, "C1 : dès sa première demande, sans trouver le verrou pris")
		T.eq(#B.avertissements, t0, "C1 : aucun avertissement")
	end

	-- C2 : sauvegardes Roblox coupées. Jamais de profil vide : refus clair, puis retour normal.
	do
		local stock = Faux.stockage(1)
		local A = Faux.serveur(stock, "A2")
		local p = A.rejoindre(2)
		A.attendreProfil(p).money = 5555
		A.quitter(p)
		A.jusqua(libre(stock, 2))
		stock.coupe = true
		local B = Faux.serveur(stock, "B2")
		local q = B.rejoindre(2)
		B.jusqua(function()
			return q.expulse ~= nil
		end)
		T.eq(B.profil(q), nil, "C2 : aucun profil de remplacement")
		T.ok(type(q.expulse) == "string", "C2 : le joueur est renvoyé avec un message")
		T.eq(sauvegarde(stock, 2).data.money, 5555, "C2 : sauvegarde intacte")
		stock.coupe = nil
		B.quitter(q)
		local r = B.rejoindre(2)
		T.eq((B.attendreProfil(r) or {}).money, 5555, "C2 : progression retrouvée dès que Roblox répond")
	end

	-- C4 : un lézard chargé quand le joueur part ou change d'équipe : aucune orbe perdue, aucune en double
	do
		local stock = Faux.stockage(1)
		local A = Faux.serveur(stock, "A4")
		A.service("LizardService").start()
		local p = A.rejoindre(4)
		local prof = A.attendreProfil(p)
		local cat = A.shared("Catalog")
		local espece = nil
		for id, l in cat.Lizards do
			if l.capacity >= 2 and (not espece or l.moveSpeed < cat.Lizards[espece].moveSpeed) then
				espece = id -- le plus lent : il porte sa charge longtemps
			end
		end
		prof.lizards = { ["900"] = { species = espece } }
		prof.collector, prof.collectorValue = 50, 500
		local function total(pr)
			return pr.collector + pr.orbsSold, pr
		end
		local depart = total(prof)
		local charge = false
		for _ = 1, 400 do
			A.attendre(0.5)
			if total(prof) < depart then
				charge = true
				break
			end
		end
		T.ok(charge, "C4 : le lézard porte des orbes")
		prof.lizards["900"].rest = true
		A.jusqua(function()
			return total(prof) == depart
		end)
		T.eq(total(prof), depart, "C4 : lézard mis au repos, sa charge revient au collecteur")
		prof.lizards["900"].rest = nil
		for _ = 1, 400 do
			A.attendre(0.5)
			if total(prof) < depart then
				break
			end
		end
		T.ok(total(prof) < depart, "C4 : il est reparti chargé")
		A.quitter(p)
		A.jusqua(libre(stock, 4))
		local s = sauvegarde(stock, 4).data
		T.eq(s.collector + s.orbsSold, depart, "C4 : départ du joueur, aucune orbe perdue ni en double")
	end

	-- C6 : état complet une fois, puis seulement ce qui change
	do
		local stock = Faux.stockage(1)
		local A = Faux.serveur(stock, "A6")
		local p = A.rejoindre(6)
		local prof = A.attendreProfil(p)
		local Session = A.service("Session")
		local premier = A.messages[1]
		T.ok(premier and not premier.partiel, "C6 : premier envoi complet")
		T.ok(premier.change.dragons ~= nil and premier.change.money ~= nil, "C6 : tout y est")
		Session.sync(p)
		local n = #A.messages
		Session.sync(p)
		T.eq(#A.messages, n, "C6 : rien de neuf, rien d'envoyé")
		prof.money += 10
		Session.sync(p)
		local m = A.messages[#A.messages]
		T.ok(m.partiel == true and m.change.money == prof.money, "C6 : l'argent seul")
		T.eq(m.change.dragons, nil, "C6 : la collection n'est pas renvoyée")
		local uid = A.service("BaseService").createDragon(prof, "Braisillon", "Moyen", "Normal")
		Session.sync(p)
		m = A.messages[#A.messages]
		T.ok(m.change.dragons and m.change.dragons[uid] ~= nil, "C6 : un nouveau dragon est envoyé")
		prof.dragons[uid].level = 4 -- modification À L'INTÉRIEUR d'une table déjà connue
		Session.sync(p)
		m = A.messages[#A.messages]
		T.eq(m.change.dragons[uid].level, 4, "C6 : changement interne détecté")
		prof.training = { level = 1 }
		Session.sync(p)
		prof.training = nil
		Session.sync(p)
		m = A.messages[#A.messages]
		T.ok(table.find(m.retires, "training") ~= nil, "C6 : une partie retirée est signalée")
		-- recollage côté client : identique à l'état complet
		local etat = {}
		for _, x in A.messages do
			if x.joueur == p then
				etat = if x.partiel then table.clone(etat) else {}
				for k, v in x.change do
					etat[k] = v
				end
				for _, k in x.retires do
					etat[k] = nil
				end
			end
		end
		T.eq(etat.money, prof.money, "C6 : état recollé, argent")
		T.eq(etat.dragons[uid].level, 4, "C6 : état recollé, dragon")
		T.eq(etat.training, nil, "C6 : état recollé, partie retirée")
	end

	-- C7 : le profil abîmé d'un joueur n'arrête pas les autres
	do
		local stock = Faux.stockage(1)
		local A = Faux.serveur(stock, "A7")
		local p, q = A.rejoindre(71), A.rejoindre(72)
		A.attendreProfil(p)
		A.attendreProfil(q)
		local vus = 0
		A.service("Session").forEach(function(joueur)
			if joueur == p then
				error("profil abîmé (essai)")
			end
			vus += 1
		end)
		T.eq(vus, 1, "C7 : l'autre joueur est bien traité")
		T.ok(#A.avertissements > 0, "C7 : l'erreur est signalée")
	end

	-- C10, C13 : habitat acheté, dragon monté
	do
		local stock = Faux.stockage(1)
		local A = Faux.serveur(stock, "A10")
		local Base, Session = A.service("BaseService"), A.service("Session")
		local p = A.rejoindre(10)
		local prof = A.attendreProfil(p)
		prof.money = 1e6
		local faible, fort
		for i = 1, prof.productionSlots do
			Base.createDragon(prof, "Braisillon", "Moyen", "Normal")
		end
		faible = Base.createDragon(prof, "Braisillon", "Petit", "Normal")
		local rare
		for _, sp in A.shared("Catalog").DragonList do
			if sp.rarity == "Mythique" then
				rare = sp.id
				break
			end
		end
		fort = Base.createDragon(prof, rare, "Grand", "Normal")
		T.ok(not prof.dragons[fort].slot and not prof.dragons[faible].slot, "C10 : base pleine, deux dragons attendent")
		A.envoyer("BuyUpgrade", p, "ProductionSlots")
		T.ok(prof.dragons[fort].slot ~= nil, "C10 : panneau : le meilleur dragon en attente s'installe")
		T.eq(prof.dragons[faible].slot, nil, "C10 : un seul dragon par habitat acheté")
		A.envoyer("BuySlot", p)
		T.ok(prof.dragons[faible].slot ~= nil, "C10 : menu : même règle")

		local monte
		for uid, d in prof.dragons do
			if d.slot then
				monte = uid
				break
			end
		end
		local v = Session.Volatile[p]
		prof.dragons[monte].slot = nil
		v.mount = { uid = monte, speed = 0, strength = 0, depart = true }
		local autre
		for uid in prof.dragons do
			if uid ~= monte then
				autre = uid
				break
			end
		end
		A.envoyer("AssignDragon", p, monte, 1)
		T.eq(prof.dragons[monte].slot, nil, "C13 : dragon monté : pas posé dans un habitat")
		A.envoyer("ReleaseDragon", p, monte)
		T.ok(prof.dragons[monte] ~= nil, "C13 : dragon monté : jamais libéré")
		local ok = A.service("FusionService").fuse(p, monte, autre, true)
		T.ok(not ok and prof.dragons[monte] ~= nil, "C13 : dragon monté : jamais fusionné")
		v.mount = nil
		A.envoyer("AssignDragon", p, monte, 1)
		T.eq(prof.dragons[monte].slot, 1, "C13 : descendu : tout redevient possible")
	end

	-- F50 : porter un œuf n'entraîne que si l'on court pour de vrai
	do
		local stock = Faux.stockage(1)
		local A = Faux.serveur(stock, "A50")
		local V3 = (require("@lune/roblox") :: any).Vector3
		local E = (require("@lune/roblox") :: any).Enum
		local p = A.rejoindre(50)
		local prof = A.attendreProfil(p)
		local hum, root =
			{ FloorMaterial = E.Material.Grass }, { Position = V3.new(0, 3, -400), AssemblyLinearVelocity = V3.zero }
		rawset(p, "Character", {
			FindFirstChild = function(_, n)
				return if n == "HumanoidRootPart" then root else nil
			end,
			FindFirstChildOfClass = function(_, c)
				return if c == "Humanoid" then hum else nil
			end,
		})
		local Piste = A.service("PisteService")
		A.service("Session").Volatile[p].carryingEgg = { size = "Moyen" }
		local function mesurer(vitesse, sol)
			root.AssemblyLinearVelocity = V3.new(vitesse, 0, 0)
			hum.FloorMaterial = sol or E.Material.Grass
			local e0 = serde.encode("json", Piste.etat(prof))
			for _ = 1, 40 do
				Piste.tick()
				A.attendre(0.5)
			end
			return serde.encode("json", Piste.etat(prof)) ~= e0
		end
		T.ok(not mesurer(0), "F50 : immobile avec un œuf : aucun entraînement")
		T.ok(not mesurer(20, E.Material.Air), "F50 : en l'air avec un œuf : aucun entraînement")
		T.ok(mesurer(20), "F50 : en courant avec un œuf : entraînement")
	end

	-- F74 : la fusion garde l'apparence du premier dragon
	do
		local stock = Faux.stockage(1)
		local A = Faux.serveur(stock, "A73")
		local Base = A.service("BaseService")
		local p = A.rejoindre(73)
		local prof = A.attendreProfil(p)
		prof.money = 1e9
		local a, b =
			Base.createDragon(prof, "Voltrave", "Moyen", "Normal"),
			Base.createDragon(prof, "Voltrave", "Moyen", "Normal")
		prof.dragons[a].depart = true
		local ok, _, uid = A.service("FusionService").fuse(p, a, b, true)
		T.ok(ok and prof.dragons[uid].depart == true, "fusion : le premier dragon reste reconnaissable et montable")
	end
end
