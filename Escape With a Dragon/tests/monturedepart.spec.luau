-- V253 suite : monture rapide du dragon de départ (logique pure Shared/Logic/MontureDepart, Config/Sensations).
local M = require("../src/ReplicatedStorage/Shared/Logic/MontureDepart")
local R = require("../src/ReplicatedStorage/Shared/Logic/DragonRoles")
local C = require("../src/ReplicatedStorage/Shared/Config/Sensations")
local B = require("../src/ReplicatedStorage/Shared/Logic/Bapteme")
local A = require("../src/ReplicatedStorage/Shared/Logic/Assistance")

return function(T)
	local DEPART = "Brindeflamme"
	local harnais = C.Monture.Depart.Selle
	T.eq(harnais.price, 0, "harnais gratuit")
	T.eq(harnais.speed, 0, "aucun bonus de vitesse (statistiques de débutant)")
	T.eq(harnais.strength, 0, "aucun bonus de Force")

	local function aucuneSelle(_e)
		return false
	end
	local function raison(_e)
		return "Il te faut une selle"
	end

	-- nouveau joueur : son dragon de départ, posé dans l'habitat 1, sans selle
	do
		local dragons = { ["1"] = { species = DEPART, slot = 1 } }
		local plan, why = M.plan(dragons, DEPART, true, aucuneSelle, raison)
		T.ok(plan ~= nil and why == nil, "nouveau joueur : peut monter son dragon de départ")
		T.eq(plan and plan.uid, "1", "le dragon de départ")
		T.ok(plan and plan.harnais and plan.depart, "harnais d'apprenti, monture de départ")
		local _, off = M.plan(dragons, DEPART, false, aucuneSelle, raison)
		T.ok(off ~= nil, "réglage désactivé : comportement d'origine (refus)")
	end
	-- plusieurs dragons de départ : le plus petit numéro ; aucun : refus
	do
		local d = { ["12"] = { species = DEPART }, ["3"] = { species = DEPART }, ["2"] = { species = "Autre" } }
		T.eq(M.dragonDepart(d, DEPART), "3", "plus petit numéro")
		local _, why = M.plan({ ["2"] = { species = "Autre", slot = 1 } }, DEPART, true, aucuneSelle, raison)
		T.ok(why ~= nil, "plus de dragon de départ : refus clair")
	end
	-- une monture choisie a toujours la priorité
	do
		local dragons = {
			["1"] = { species = DEPART, slot = 1 },
			["2"] = { species = "Voltrave", role = "mount" },
		}
		local plan = M.plan(dragons, DEPART, true, function(e)
			return e == "Voltrave"
		end, raison)
		T.ok(plan and plan.uid == "2" and not plan.harnais and not plan.depart, "monture choisie montée avec sa selle")
		local _, why = M.plan(dragons, DEPART, true, aucuneSelle, raison)
		T.eq(why, "Il te faut une selle", "monture choisie sans selle : même refus qu'avant")
	end
	-- le dragon de départ choisi comme monture : selle si elle lui va, sinon harnais
	do
		local dragons = { ["1"] = { species = DEPART, role = "mount" } }
		local p1 = M.plan(dragons, DEPART, true, aucuneSelle, raison)
		T.ok(p1 and p1.harnais and not p1.depart, "monture de départ choisie : harnais d'apprenti")
		local p2 = M.plan(dragons, DEPART, true, function()
			return true
		end, raison)
		T.ok(p2 and not p2.harnais, "selle Royale (compatible) : la vraie selle")
	end
	T.ok(M.harnaisPour(DEPART, DEPART, true), "harnais : dragon de départ")
	T.ok(not M.harnaisPour("Voltrave", DEPART, true), "harnais : jamais un autre dragon")

	-- retour au perchoir après la balade
	do
		local d = { ["1"] = { species = DEPART }, ["2"] = { species = "X", slot = 2 } }
		T.eq(M.retour(d, "1", 1, 2), 1, "son habitat s'il est libre")
		d["3"] = { species = "Y", slot = 1 }
		T.eq(M.retour(d, "1", 1, 3), 3, "occupé : premier habitat libre")
		T.eq(M.retour(d, "1", 1, 2), nil, "aucun habitat libre : attend dans « Mes dragons »")
		T.eq(M.retour(d, "1", 5, 2), nil, "habitat fermé et aucun libre")
		T.eq(
			M.retour({ ["1"] = { species = DEPART } }, "1", nil, 2),
			1,
			"monté depuis la réserve : 1er habitat libre"
		)
	end

	-- canRide accepte le harnais pour le dragon de départ (archétype quelconque)
	T.ok(R.canRide(true, "Draconet", harnais :: any), "Draconet + harnais : monte")

	-- le baptême de l'air reste facultatif et n'est plus proposé une fois le vol libre appris
	T.ok(B.connu({ eclosions = 0, selles = 0, rebirths = 0, monture = false, volLibre = true }), "vol libre appris")
	T.ok(not B.connu({ eclosions = 0, selles = 0, rebirths = 0, monture = false }), "sinon inchangé")
	-- assistance : « Monte sur ton dragon » après le 1er revenu, AVANT le baptême ; « Apprends à voler » en selle
	do
		local f = {
			placedDragons = 1,
			unplacedDragons = 0,
			orbsSold = 5,
			money = 150,
			lizardUpgrades = 1,
			lizards = 2,
			eggsSecured = 0,
			incubating = 0,
			hatched = 0,
			eggsHeld = 0,
			collector = 0,
			backpack = 0,
			upgradeAffordable = false,
			rollAffordable = false,
			baptemeDispo = true,
			revenu = 0,
			montureDispo = true,
		}
		local jour = { carryingEgg = false, duel = false, night = false, now = 0 }
		local enSelle = { carryingEgg = false, duel = false, night = false, now = 0, mounted = true }
		local st = A.new()
		A.learn(st, f)
		T.eq(A.pick(st, f, jour), "bapteme", "sans revenu : pas encore de monture proposée")
		f.revenu = 40
		T.eq(A.pick(st, f, jour), "monter_dragon", "1er revenu : monter son dragon, avant le baptême")
		T.eq(A.pick(st, f, enSelle), "voler_libre", "en selle : apprendre à voler (seul conseil permis)")
		A.event(st, "monte_dragon", f)
		T.ok(st.done.monter_dragon, "monter valide le conseil")
		T.eq(A.pick(st, f, jour), "voler_libre", "descendu sans avoir volé : le conseil de vol reste")
		A.event(st, "vol_libre", f)
		T.ok(st.done.voler_libre, "le premier décollage valide « Apprends à voler »")
		T.eq(A.pick(st, f, enSelle), nil, "ensuite : silence en vol")
		T.eq(A.pick(st, f, jour), "bapteme", "« Plus tard » / ignoré : le baptême reste proposable (facultatif)")
		-- joueur qui sait déjà monter : jamais ces conseils
		local sv = A.new()
		local fv = table.clone(f)
		fv.montureConnue = true
		A.learn(sv, fv)
		T.ok(sv.done.monter_dragon and sv.done.voler_libre, "profil existant : connus d'office")
		-- pas de dragon de départ ni de monture : jamais proposé
		local sn = A.new()
		local fn = table.clone(f)
		fn.montureDispo = false
		A.learn(sn, fn)
		T.eq(A.pick(sn, fn, jour), "bapteme", "aucune monture possible : rien sur la monture")
	end
end
