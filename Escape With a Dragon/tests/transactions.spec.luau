-- Déconnexions, sauvegardes et transactions simultanées, sur les vrais services serveur (CQ phase 7, point 1).
local Faux = require("./fauxserveur")
local serde = require("@lune/serde")
local task = require("@lune/task")
local Vector3 = (require("@lune/roblox") :: any).Vector3

local function compter(t, garder)
	local n = 0
	for _, v in t do
		n += if not garder or garder(v) then 1 else 0
	end
	return n
end
local function sauvegarde(stock, id)
	return serde.decode("json", stock.data["P_" .. id])
end

return function(T)
	local stock = Faux.stockage(1)
	local A = Faux.serveur(stock, "serveur-A")
	local B = Faux.serveur(stock, "serveur-B")
	local Base = A.service("BaseService")
	local function creer(p, espece, mutation)
		local uid = Base.createDragon(A.profil(p), espece, "Moyen", mutation or "Normal")
		T.ok(uid ~= nil, "espèce connue : " .. espece)
		return uid
	end

	-- 1. Deux demandes de fusion identiques, puis une troisième avec le dragon obtenu : une seule fusion
	local j = A.rejoindre(1)
	local p = A.attendreProfil(j)
	T.ok(p ~= nil, "profil chargé")
	p.money = 1e6
	local a, b, c = creer(j, "Braisillon"), creer(j, "Braisillon"), creer(j, "Braisillon")
	local avant = compter(p.dragons)
	local argent = p.money
	A.envoyer("FuseDragons", j, a, b, true)
	A.envoyer("FuseDragons", j, a, b, true)
	A.envoyer("FuseDragons", j, b, c, true)
	A.envoyer("FuseDragons", j, c, c, true)
	T.eq(compter(p.dragons), avant - 1, "double clic : une seule fusion (2 dragons en moins, 1 en plus)")
	T.ok(p.dragons[c] ~= nil, "le 3e dragon est intact")
	T.eq(
		compter(p.dragons, function(d)
			return d.mutation == "Or"
		end),
		1,
		"un seul dragon Or"
	)
	local cout = argent - p.money
	T.ok(cout > 0 and cout == A.service("FusionService").costFor("Braisillon", "Or"), "payé une seule fois")

	-- 2. Déconnexion dans la même image que la fusion, retour sur un AUTRE serveur
	local d1, d2 = creer(j, "Bourdrake", "Diamant"), creer(j, "Bourdrake", "Diamant")
	A.envoyer("FuseDragons", j, d1, d2, true)
	A.quitter(j)
	local jb = B.rejoindre(1)
	local pb = B.attendreProfil(jb)
	T.ok(pb ~= nil, "revenu sur un autre serveur")
	T.ok(pb.dragons[d1] == nil and pb.dragons[d2] == nil, "les deux dragons consommés ne reviennent pas")
	T.eq(
		compter(pb.dragons, function(d)
			return d.species == "Bourdrake" and d.mutation == "ArcEnCiel"
		end),
		1,
		"le dragon obtenu est sauvegardé"
	)

	-- 3. Monture, selle, compagnons, mutations, niveaux, fioles et cadenas conservés
	local BaseB, MountB = B.service("BaseService"), B.service("MountService")
	local cat = B.shared("Catalog")
	local especes = {}
	for _, sp in cat.DragonList do
		if sp.saddleCompatible then
			table.insert(especes, sp.id)
		end
	end
	local function creerB(espece, mutation)
		return BaseB.createDragon(pb, espece, "Grand", mutation)
	end
	pb.money = 1e9
	pb.productionSlots = 8 -- assez d'habitats pour tous les dragons de ce test
	local selle = B.shared("Config/GameConfig").Saddles[1].id
	T.ok(MountB.buySaddle(jb, selle), "selle achetée")
	T.ok(not MountB.buySaddle(jb, selle), "même selle : deuxième achat refusé")
	local m = creerB(especes[1], "Galactique")
	local comp = { creerB(especes[2], "Astral"), creerB(especes[3], "Radioactif"), creerB(especes[4], "ArcEnCiel") }
	T.ok(MountB.setRole(jb, m, "mount") and pb.dragons[m].slot == nil, "monture choisie : elle quitte son habitat")
	T.ok(MountB.setRole(jb, m, "none") and pb.dragons[m].slot ~= nil, "plus monture : elle retrouve un habitat libre")
	T.ok(MountB.setRole(jb, comp[1], "mount") and MountB.setRole(jb, m, "mount"), "monture remplacée")
	T.ok(pb.dragons[comp[1]].slot ~= nil, "ancienne monture : elle prend l'habitat laissé libre")
	for _, u in comp do
		T.ok(MountB.setRole(jb, u, "companion"), "compagnon choisi")
	end
	T.ok(not MountB.setRole(jb, creerB(especes[5], "Or"), "companion"), "4e compagnon refusé")
	B.envoyer("UpgradeDragon", jb, m, "Level")
	B.envoyer("UpgradeDragon", jb, m, "Speed")
	B.envoyer("ToggleDragonLock", jb, m)
	B.service("MutationService").grantItem(pb, "FioleOr", 2)
	local photo = serde.encode("json", pb.dragons)
	local attendu = serde.decode("json", photo)
	B.quitter(jb)
	local ja = A.rejoindre(1)
	local pa = A.attendreProfil(ja)
	for uid, d in attendu do
		local r = pa.dragons[uid]
		T.ok(r ~= nil, "dragon " .. uid .. " retrouvé")
		for k, v in d do
			if type(v) ~= "table" then
				T.eq(r[k], v, `dragon {uid}.{k}`)
			end
		end
	end
	T.eq(compter(pa.dragons), compter(attendu), "aucun dragon en plus")
	T.eq(pa.dragons[m].role, "mount", "monture conservée")
	T.eq(pa.dragons[m].level, 2, "niveau conservé")
	T.eq(pa.dragons[m].speedLevel, 1, "vitesse de vol conservée")
	T.ok(pa.dragons[m].locked, "cadenas conservé")
	T.eq(pa.saddle, selle, "selle équipée conservée")
	T.eq(pa.items.FioleOr, 2, "fioles conservées")

	-- 4. Déconnexion puis retour IMMÉDIAT sur le même serveur : jamais l'ancienne sauvegarde
	local e1, e2 = creer(ja, "Braisillon", "Spectral"), creer(ja, "Braisillon", "Spectral")
	A.envoyer("FuseDragons", ja, e1, e2, true)
	stock.latence = 8 -- la sauvegarde de départ est lente, la relecture rapide
	A.quitter(ja)
	stock.latence = 1
	local j2 = A.rejoindre(1)
	local p2 = A.attendreProfil(j2)
	T.ok(p2.dragons[e1] == nil and p2.dragons[e2] == nil, "retour immédiat : fusion non annulée")
	T.eq(
		compter(p2.dragons, function(d)
			return d.species == "Braisillon" and d.mutation == "Astral"
		end),
		1,
		"retour immédiat : dragon Astral présent une fois"
	)

	-- même cas, stockage neuf : départ lent (8 s), retour immédiat, relecture rapide
	local lent = Faux.stockage(1)
	local D = Faux.serveur(lent, "serveur-D")
	local k = D.rejoindre(1)
	D.attendreProfil(k).money = 4242
	lent.latence = 8
	D.quitter(k)
	lent.latence = 1
	T.eq(D.attendreProfil(D.rejoindre(1)).money, 4242, "retour immédiat : dernières actions conservées")

	-- 5. Objet rangé au tout dernier moment (œuf en sécurité au village) : présent dans la sauvegarde finale
	A.service("DataService").Releasing.Event:Connect(function(_, profil)
		profil.eggs.dernier = { eggId = "OeufPrairie", state = "inventory" }
	end)
	-- 6. Sauvegarde périodique lancée juste avant le départ : elle ne repose pas le verrou
	stock.latence = 8
	task.spawn(A.service("DataService").save, j2, false)
	stock.latence = 1
	A.quitter(j2)
	A.attendre(30)
	local s = sauvegarde(stock, 1)
	T.ok(s.data.eggs.dernier ~= nil, "œuf en sécurité présent dans la sauvegarde finale")
	T.eq(s.lock, nil, "verrou libéré malgré la sauvegarde périodique en retard")

	-- 7. Toutes les sauvegardes écrites sont cohérentes : jamais les ingrédients ET le résultat
	for _, brut in stock.ecritures do
		local dr = serde.decode("json", brut).data.dragons
		local ingredients = (if dr[e1] then 1 else 0) + (if dr[e2] then 1 else 0)
		local astral = compter(dr, function(d)
			return d.species == "Braisillon" and d.mutation == "Astral"
		end)
		T.ok(ingredients == 0 or (ingredients == 2 and astral == 0), "aucun état intermédiaire sauvegardé")
	end

	-- 8. Fermeture du serveur pendant le départ d'un joueur : les deux sauvegardes aboutissent
	local x, y = B.rejoindre(2), B.rejoindre(3)
	B.attendreProfil(x).money = 222
	B.attendreProfil(y).money = 333
	B.quitter(x)
	B.fermer()
	T.eq(sauvegarde(stock, 2).data.money, 222, "joueur parti : sauvegardé")
	T.eq(sauvegarde(stock, 3).data.money, 333, "joueur présent à la fermeture : sauvegardé")
	T.eq(sauvegarde(stock, 2).lock, nil, "verrou 2 libéré")
	T.eq(sauvegarde(stock, 3).lock, nil, "verrou 3 libéré")

	-- 9. Deux joueurs, 4 000 actions au hasard : rien n'est dupliqué, aucun solde négatif
	local C = Faux.serveur(stock, "serveur-C")
	local joueurs = { C.rejoindre(10), C.rejoindre(11) }
	local BaseC, FusC = C.service("BaseService"), C.service("FusionService")
	local MountC, MutC = C.service("MountService"), C.service("MutationService")
	math.randomseed(7)
	local crees, fusions, reussies = {}, {}, 0
	for _, q in joueurs do
		C.attendreProfil(q).money = 1e7
		crees[q] = compter(C.profil(q).dragons)
		fusions[q] = 0
		MutC.grantItem(C.profil(q), "FioleOr", 40)
	end
	local muts = { "Normal", "Or", "Diamant" }
	for _ = 1, 4000 do
		local q = joueurs[math.random(2)]
		local autre = if q == joueurs[1] then joueurs[2] else joueurs[1]
		local prof = C.profil(q)
		local ids = {}
		for uid in prof.dragons do
			table.insert(ids, uid)
		end
		local function tirer()
			if #ids == 0 then -- V324 : un profil neuf commence sans dragon
				return "0"
			end
			return ids[math.random(#ids)] or "0"
		end
		local action = math.random(7)
		if action <= 2 and #ids < 40 then
			BaseC.createDragon(prof, "Braisillon", "Moyen", muts[math.random(3)])
			crees[q] += 1
		elseif action == 3 or action == 4 then
			local u1, u2 = tirer(), tirer()
			local argent0 = prof.money
			local ok = FusC.fuse(q, u1, u2, true)
			if ok then
				fusions[q] += 1
				reussies += 1
				T.ok(prof.money < argent0, "fusion payée")
				T.ok(not FusC.fuse(q, u1, u2, true), "rejouer la même fusion : refusé")
			end
		elseif action == 5 then
			MountC.setRole(q, tirer(), ({ "mount", "companion", "none" })[math.random(3)])
		elseif action == 6 then
			MutC.apply(q, "FioleOr", "dragon", tirer())
		else
			-- identifiant d'un dragon de l'AUTRE joueur : le serveur ne regarde que le profil de l'appelant
			local uid = next(C.profil(autre).dragons)
			local n = compter(C.profil(autre).dragons)
			if uid then
				FusC.fuse(q, uid, uid, true)
			end
			T.eq(compter(C.profil(autre).dragons), n, "les dragons de l'autre joueur ne bougent pas")
		end
		local places, montures, compagnons = {}, 0, 0
		for uid, d in prof.dragons do
			if d.slot then
				T.ok(not places[d.slot], "un emplacement = un dragon " .. uid)
				places[d.slot] = true
			end
			montures += if d.role == "mount" then 1 else 0
			compagnons += if d.role == "companion" then 1 else 0
		end
		T.ok(montures <= 1 and compagnons <= 3, "1 monture et 3 compagnons au maximum")
		T.ok(prof.money >= 0, "jamais de solde négatif")
	end
	for _, q in joueurs do
		T.eq(compter(C.profil(q).dragons), crees[q] - fusions[q], "dragons = créés − fusions")
	end
	T.ok(reussies > 100, "assez de fusions testées : " .. reussies)

	-- 10. Deux lancements de Roll dans la même image (2026-12-18 nuit : Roll sur socles) : un seul est joué et payé
	local q = joueurs[1]
	local prof = C.profil(q)
	prof.money = 1e9
	local rolls = prof.stats.rolls or 0
	-- V312 : le serveur exige que le joueur soit dans SA base ; d'abord hors de la base (refusé), puis dedans
	local Layout = C.shared("Config/Layout")
	local origine = Layout.Bases[C.service("Session").Volatile[q].baseIndex]
	local pos = origine.Position + Vector3.new(0, 3, 0)
	local racine = {}
	rawset(q, "Character", {
		FindFirstChild = function(_, n)
			return if n == "HumanoidRootPart" then racine else nil
		end,
		FindFirstChildOfClass = function()
			return nil
		end,
	})
	racine.Position = pos + Vector3.new(400, 0, 0)
	C.envoyer("LancerRoll", q)
	T.eq(prof.stats.rolls or 0, rolls, "Roll refusé hors de sa base (contrôle serveur)")
	C.attendre(3) -- limite de fréquence des achats (Guard) entre les deux essais
	racine.Position = pos
	C.figer(function()
		C.envoyer("LancerRoll", q)
		C.envoyer("LancerRoll", q)
	end)
	T.eq(prof.stats.rolls or 0, rolls + 1, "double lancement : un seul Roll joué")
	-- V324 : le tirage est GRATUIT ; le lézard s'ADOPTE ensuite contre des pièces, une seule fois
	local r1 = prof.rollSlots["1"]
	T.ok(r1 ~= nil and r1.v == 2 and r1.adopte == false, "le socle 1 porte son tirage (à adopter)")
	local avant, argent = 0, prof.money
	for _ in prof.lizards do
		avant += 1
	end
	C.attendre(3)
	C.envoyer("AdopterLezard", q, 1)
	C.attendre(3)
	C.envoyer("AdopterLezard", q, 1)
	local apres = 0
	for _ in prof.lizards do
		apres += 1
	end
	T.eq(apres, avant + 1, "adoption : un seul lézard ajouté malgré la double demande")
	T.ok(prof.money < argent and r1.adopte == true, "adoption payée en pièces et marquée")
	C.fermer()

	-- 11. Base pleine (F316, F317) : l'habitat du dragon de départ l'attend pendant la balade, et un compagnon remplacé
	-- prend l'habitat que le nouveau vient de quitter
	do
		local E = Faux.serveur(Faux.stockage(1), "serveur-E")
		local BaseE, MountE, FusE = E.service("BaseService"), E.service("MountService"), E.service("FusionService")
		local x = E.rejoindre(1)
		local px = E.attendreProfil(x)
		px.productionSlots, px.money = 3, 1e9
		local dits = {}
		E.shared("Net").event("Notify").FireClient = function(_, _, _, texte)
			table.insert(dits, texte)
		end
		local function dit(motif)
			for _, t in dits do
				if string.find(t, motif, 1, true) then
					return true
				end
			end
			return false
		end
		local function habitatsVides()
			local pris = 0
			for _, d in px.dragons do
				pris += if d.slot then 1 else 0
			end
			return px.productionSlots - pris
		end
		local dep = BaseE.createDragon(px, "Voltrave", "Moyen", "Normal")
		px.dragons[dep].depart = true
		local t2, t3 = BaseE.createDragon(px, especes[1], "Moyen", "Normal"), nil
		t3 = BaseE.createDragon(px, especes[2], "Moyen", "Normal")
		local k = {}
		for i = 1, 3 do
			k[i] = BaseE.createDragon(px, especes[2 + i], "Moyen", "Normal")
			T.ok(MountE.setRole(x, k[i], "companion"), "base pleine : compagnon choisi")
		end
		T.eq(habitatsVides(), 0, "base pleine au départ")
		T.eq(px.dragons[dep].slot, 1, "le dragon de départ travaille à l'habitat 1")

		-- en balade sur le dragon de départ (même état que MountService.mount) : on rappelle un compagnon
		local vol = E.service("Session").Volatile[x]
		local function partir()
			vol.mount = { uid = dep, speed = 0, strength = 0, depart = true, perchoir = px.dragons[dep].slot }
			px.dragons[dep].slot = nil
		end
		partir()
		MountE.setRole(x, k[1], "none")
		T.eq(px.dragons[k[1]].slot, nil, "balade : le compagnon rappelé ne prend pas l'habitat du dragon de départ")
		T.ok(dit("Aucun habitat libre"), "balade : le joueur sait que son compagnon attend")
		-- fusion pendant la balade : le résultat attend lui aussi
		local f1 = BaseE.createDragon(px, "Braisillon", "Moyen", "Normal", BaseE.perchoirReserve(x))
		local f2 = BaseE.createDragon(px, "Braisillon", "Moyen", "Normal", BaseE.perchoirReserve(x))
		T.ok(px.dragons[f1].slot == nil and px.dragons[f2].slot == nil, "balade : un dragon éclos attend une place")
		local ok, _, f3 = FusE.fuse(x, f1, f2, true)
		T.ok(ok and px.dragons[f3].slot == nil, "balade : le dragon fusionné attend une place")
		MountE.dismount(x)
		T.eq(px.dragons[dep].slot, 1, "à la descente, le dragon de départ retrouve son habitat")
		T.ok(MountE.setRole(x, k[1], "companion"), "le compagnon repart avec le joueur")
		px.dragons[f3] = nil

		-- remplacer un compagnon par un dragon au travail : un seul geste, aucun habitat vide, aucun faux message
		table.clear(dits)
		E.attendre(3)
		E.envoyer("SetDragonRole", x, t2, "companion", k[1])
		T.eq(px.dragons[t2].role, "companion", "remplacement : le nouveau compagnon suit le joueur")
		T.eq(px.dragons[k[1]].role, nil, "remplacement : l'ancien ne suit plus")
		T.eq(px.dragons[k[1]].slot, 2, "remplacement : l'ancien prend l'habitat laissé libre")
		T.ok(
			not dit("Aucun habitat libre"),
			"remplacement : pas de « Aucun habitat libre » à côté d'un habitat vide"
		)
		T.ok(dit("s'installe dans un habitat libre"), "remplacement : le joueur sait où est l'ancien")
		T.eq(habitatsVides(), 0, "remplacement : aucun habitat vide")
		-- remplacement refusé (même espèce qu'un autre compagnon) : rien ne change
		local jumeau = BaseE.createDragon(px, especes[4], "Moyen", "Normal")
		E.attendre(3)
		E.envoyer("SetDragonRole", x, jumeau, "companion", t2)
		T.eq(px.dragons[jumeau].role, nil, "même espèce qu'un autre compagnon : refusé")
		T.eq(px.dragons[t2].role, "companion", "remplacement refusé : personne n'est renvoyé")
		-- un dragon au travail devient compagnon sans remplacer personne : le meilleur dragon en attente prend sa place
		MountE.setRole(x, k[2], "none")
		T.eq(px.dragons[k[2]].slot, nil, "base pleine : il attend")
		T.ok(MountE.setRole(x, t3, "companion"), "un dragon au travail devient compagnon")
		T.eq(habitatsVides(), 0, "son habitat ne reste pas vide")
		E.fermer()
	end
end
