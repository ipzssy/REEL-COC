-- Audit avant lancement : le VRAI ArenaService, avec de vrais départs au mauvais moment (F108, F109, F112).
local Faux = require("./fauxserveur")
local serde = require("@lune/serde")
local task = require("@lune/task")
local V3 = (require("@lune/roblox") :: any).Vector3

local function ouvrir(id)
	local stock = Faux.stockage(1)
	local A = Faux.serveur(stock, id, { accel = 20, arene = true })
	A.service("ArenaService").start()
	return stock, A
end

-- un joueur avec un dragon et un personnage ; `flux` = secondes d'attente du décor à chaque téléportation
local function joueur(A, i, flux)
	local p = A.rejoindre(i)
	local prof = A.attendreProfil(p)
	A.service("BaseService").createDragon(prof, "Braisillon", "Moyen", "Normal")
	local racine = { Name = "HumanoidRootPart", Position = V3.zero, Anchored = false }
	rawset(p, "Character", {
		FindFirstChild = function(_, n)
			return if n == "HumanoidRootPart" then racine else nil
		end,
		FindFirstChildOfClass = function()
			return nil
		end,
		PivotTo = function() end,
	})
	rawset(p, "RequestStreamAroundAsync", function()
		A.attendre(flux)
	end)
	return p, prof, racine
end

local function jusque(A, max, fn)
	for _ = 1, max * 5 do
		if fn() then
			return true
		end
		A.attendre(0.2)
	end
	return fn() == true
end

return function(T)
	-- F108 : l'un des deux joueurs part pendant que le Colisée se charge
	do
		local _, A = ouvrir("ar1")
		local p1, _, r1 = joueur(A, 1, 2)
		local p2, _, r2 = joueur(A, 2, 2)
		A.envoyer("ArenaQueue", p1, "classe")
		A.envoyer("ArenaQueue", p2, "classe")
		T.ok(
			jusque(A, 40, function()
				return p1:GetAttribute("EnDuel") == true and p2:GetAttribute("EnDuel") == true
			end),
			"F108 : les deux joueurs sont inscrits au duel"
		)
		A.quitter(p1)
		rawset(p1, "Character", nil)
		T.ok(
			jusque(A, 30, function()
				return p2:GetAttribute("EnDuel") == nil
			end),
			"F108 : l'adversaire resté est libéré du duel"
		)
		T.ok(not r2.Anchored, "F108 : et il peut de nouveau marcher")
		T.ok(r1 ~= nil and #A.avertissements == 0, "F108 : aucune erreur du serveur")
		-- le Colisée est libre pour les autres
		local p3 = joueur(A, 3, 0)
		A.envoyer("ArenaQueue", p3, "entrainement", "facile")
		T.ok(
			jusque(A, 10, function()
				return p3:GetAttribute("EnDuel") == true
			end),
			"F108 : un troisième joueur peut se battre tout de suite"
		)
	end

	-- F109 : le serveur se ferme (mise à jour du jeu) pendant un duel classé : personne n'a perdu
	do
		local stock, A = ouvrir("ar2")
		local p1 = joueur(A, 1, 0)
		local p2 = joueur(A, 2, 0)
		A.envoyer("ArenaQueue", p1, "classe")
		A.envoyer("ArenaQueue", p2, "classe")
		jusque(A, 40, function()
			return p1:GetAttribute("EnDuel") == true and p2:GetAttribute("EnDuel") == true
		end)
		A.attendre(3)
		A.fermer()
		for i = 1, 2 do
			local a = serde.decode("json", stock.data["P_" .. i]).data.arena or {}
			T.eq(a.defaites or 0, 0, `F109 : joueur {i}, aucune défaite`)
			T.eq(a.abandons or 0, 0, `F109 : joueur {i}, aucun abandon`)
			T.eq(a.duels or 0, 0, `F109 : joueur {i}, duel non compté`)
		end
	end

	-- un vrai départ en plein duel classé reste une défaite, enregistrée avant la sauvegarde finale
	do
		local stock, A = ouvrir("ar3")
		local p1 = joueur(A, 1, 0)
		local p2 = joueur(A, 2, 0)
		A.envoyer("ArenaQueue", p1, "classe")
		A.envoyer("ArenaQueue", p2, "classe")
		jusque(A, 40, function()
			return p1:GetAttribute("EnDuel") == true and p2:GetAttribute("EnDuel") == true
		end)
		A.attendre(3)
		A.quitter(p1)
		jusque(A, 120, function() -- ordinateur chargé : on attend le fait, pas une durée
			return serde.decode("json", stock.data.P_1).lock == nil and (A.profil(p2).arena or {}).victoires == 1
		end)
		local a = serde.decode("json", stock.data.P_1).data.arena or {}
		T.eq(a.defaites, 1, "départ en plein duel : défaite enregistrée")
		T.eq((A.profil(p2).arena or {}).victoires, 1, "départ en plein duel : victoire pour l'autre")
	end

	-- F191 : partir, ou fermeture du serveur, dans les 2,5 s qui suivent la dernière manche : le résultat reste acquis
	for _, cas in { "perdant", "gagnant", "fermeture" } do
		local stock, A = ouvrir("ar7" .. cas)
		local ps = { (joueur(A, 1, 0)), (joueur(A, 2, 0)) }
		A.shared("Logic/AreneCombat").pas = function(m)
			m.fini, m.score = true, 1 -- le côté A gagne chaque manche
			return {}
		end
		local cote, sorti = {}, false
		A.shared("Net").event("ArenaEvent").FireClient = function(_, p, genre, d)
			if genre == "debut" then
				cote[d.toi] = p
			elseif genre == "finManche" and d.victoires.A == 2 and not sorti then
				sorti = true
				task.defer(function()
					if cas == "fermeture" then
						A.fermer()
					else
						A.quitter(cote[if cas == "gagnant" then "A" else "B"])
					end
				end)
			end
		end
		A.envoyer("ArenaQueue", ps[1], "classe")
		A.envoyer("ArenaQueue", ps[2], "classe")
		T.ok(
			jusque(A, 120, function()
				A.battre(0.1)
				return sorti
			end),
			`F191 ({cas}) : la dernière manche est jouée`
		)
		local function bilan(c)
			return serde.decode("json", stock.data["P_" .. cote[c].UserId]).data.arena or {}
		end
		local partants = if cas == "gagnant" then { "A" } elseif cas == "perdant" then { "B" } else { "A", "B" }
		jusque(A, 60, function()
			for _, c in partants do
				if bilan(c).duels ~= 1 then
					return false
				end
			end
			return true
		end)
		for _, c in partants do
			local a = bilan(c)
			T.eq(a.duels, 1, `F191 ({cas}) : duel compté dans la sauvegarde`)
			T.eq(if c == "A" then a.victoires else a.defaites, 1, `F191 ({cas}) : résultat du côté {c} gardé`)
		end
	end

	-- F319 : abandon pendant la pause entre deux manches. « Choisis ton dragon » recouvrait l'écran de résultat
	do
		local _, A = ouvrir("ar8")
		local ps = { (joueur(A, 1, 0)), (joueur(A, 2, 0)) }
		A.shared("Logic/AreneCombat").pas = function(m)
			m.fini, m.score = true, 1 -- le côté A gagne la première manche
			return {}
		end
		local cote, suite, sorti = {}, {}, false
		A.shared("Net").event("ArenaEvent").FireClient = function(_, p, genre, d)
			if genre == "debut" then
				cote[d.toi] = p
			elseif genre == "finManche" and not sorti then
				sorti = true
				task.defer(function()
					A.envoyer("ArenaForfeit", cote.B)
				end)
			end
			if p == cote.A then
				table.insert(suite, genre)
			end
		end
		A.envoyer("ArenaQueue", ps[1], "classe")
		A.envoyer("ArenaQueue", ps[2], "classe")
		T.ok(
			jusque(A, 120, function()
				A.battre(0.1)
				return table.find(suite, "fin") ~= nil
			end),
			"F319 : le duel se termine"
		)
		local i = table.find(suite, "resultat")
		T.ok(i ~= nil, "F319 : le résultat est envoyé dès l'abandon")
		T.ok(i ~= nil and table.find(suite, "choix", i) == nil, "F319 : aucune nouvelle manche après le résultat")
	end

	-- l'état du combat part 10 fois par seconde (Net), même quand le serveur tourne à 60 images par seconde
	do
		local _, A = ouvrir("ar5")
		local p = joueur(A, 1, 0)
		local envois, combat = 0, false
		A.shared("Net").event("ArenaState").FireClient = function()
			envois += 1
		end
		A.shared("Net").event("ArenaEvent").FireClient = function(_, _, genre)
			combat = combat or genre == "combat"
		end
		A.envoyer("ArenaQueue", p, "entrainement", "facile")
		T.ok(
			jusque(A, 60, function()
				return combat
			end),
			"entraînement : le combat commence"
		)
		A.attendre(0.5)
		for _ = 1, 180 do -- trois secondes à 60 images par seconde
			A.battre(1 / 60)
		end
		A.attendre(0.5)
		T.ok(envois >= 27 and envois <= 31, `état du combat : {envois} envois en 3 s (30 attendus)`)
	end

	-- la semaine finie ne s'affiche plus : « 600 / 600 cette semaine » avant même d'avoir joué
	do
		local _, A = ouvrir("ar6")
		local p, prof = joueur(A, 1, 0)
		local vue
		A.shared("Net").event("ArenaProfile").FireClient = function(_, _, d)
			vue = d
		end
		local S = A.shared("Logic/AreneProgression").semaine(os.time())
		local service = A.service("ArenaService")
		service.envoyerProfil(p)
		prof.arena.medaillesSemaine, prof.arena.semaine = 600, S - 1
		service.envoyerProfil(p)
		T.eq(vue.medaillesSemaine, 0, "médailles : la semaine passée ne compte plus")
		prof.arena.medaillesSemaine, prof.arena.semaine = 120, S
		service.envoyerProfil(p)
		T.eq(vue.medaillesSemaine, 120, "médailles : semaine en cours")
	end

	-- audit F209 : introduction passée, puis dragon libéré : l'écran Arène suit aussitôt la collection
	do
		local _, A = ouvrir("ar5")
		A.service("IntroService").start()
		local vue
		A.shared("Net").event("ArenaProfile").FireClient = function(_, _, d)
			vue = d
		end
		local p = A.rejoindre(1)
		local prof = A.attendreProfil(p)
		A.envoyer("Intro", p, "passer")
		T.ok(
			jusque(A, 20, function()
				return vue ~= nil and #vue.candidats == 1 and #vue.equipe == 1
			end),
			"F209 : le dragon donné par « Passer » est proposé pour l'arène"
		)
		local uid = A.service("BaseService").createDragon(prof, "Braisillon", "Moyen", "Normal")
		vue = nil
		A.envoyer("ReleaseDragon", p, uid)
		T.ok(
			jusque(A, 20, function()
				return prof.dragons[uid] == nil and vue ~= nil and #vue.candidats == 1
			end),
			"F209 : un dragon libéré quitte la liste de l'arène"
		)
	end

	-- annuler sa recherche pendant qu'un autre duel se prépare : on ne revient jamais dans la file
	do
		local _, A = ouvrir("ar4")
		local ps, vue = {}, {}
		A.shared("Net").event("ArenaProfile").FireClient = function(_, p, d)
			vue[p.UserId] = d
		end
		for i = 1, 3 do
			local p, prof = joueur(A, i, 3)
			ps[i] = p
			prof.arena = prof.arena or {}
			prof.arena.cote = i * 1000 -- trop éloignés pour s'affronter : chacun attend un Reflet
		end
		for i = 1, 3 do
			A.envoyer("ArenaQueue", ps[i], "classe")
		end
		local x
		jusque(A, 60, function()
			for i = 1, 3 do
				if ps[i]:GetAttribute("EnDuel") then
					x = i
				end
			end
			return x ~= nil
		end)
		T.ok(x ~= nil, "un premier duel se prépare")
		local y = if x == 1 then 2 else 1
		A.envoyer("ArenaCancel", ps[y])
		A.attendre(6)
		A.service("ArenaService").envoyerProfil(ps[y])
		T.ok(vue[y] ~= nil and vue[y].enFile == false, "recherche annulée : hors de la file")
		A.envoyer("ArenaForfeit", ps[x])
		T.ok(not jusque(A, 20, function()
			return ps[y]:GetAttribute("EnDuel") == true
		end), "recherche annulée : aucun duel ne démarre plus tard")
	end
end
