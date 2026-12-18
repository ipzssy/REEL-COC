-- Arène : formule du duel (portage de la simulation), affinités, actions humaines, égalité.
local fs = require("@lune/fs")
local serde = require("@lune/serde")
local C = require("../src/ReplicatedStorage/Shared/Logic/AreneCombat")
local cfg = require("../src/ReplicatedStorage/Shared/Config/Arene")

-- générateur reproductible (Lune n'a pas Random) : congruentiel, valeurs dans [0, 1[
local function alea(graine)
	local x = graine
	return function()
		x = (x * 1103515245 + 12345) % 2147483648
		return x / 2147483648
	end
end

return function(T)
	local db = serde.decode("json", fs.readFile("DRAGON_DATABASE.json"))
	local especes = {}
	for _, d in db.dragons do
		especes[d.id] = d
	end
	local function fiche(id)
		local d = especes[id]
		return assert(C.fiche(d.archetype, d.element, cfg), id)
	end

	-- 1. Fichier d'or de la simulation v2 (mode classé, compétence 1 des deux côtés : aucun tirage décisif)
	local csv = fs.readFile("PREPARATION/ARENE/resultats/v2/reference_duels_deterministes_v2_classe.csv")
	local n = 0
	for ligne in string.gmatch(csv, "[^\r\n]+") do
		local a, b, s, t, pa, pb =
			string.match(ligne, "^([^;]+);([^;]+);([%d%.%-]+);([%d%.%-]+);([%d%.%-]+);([%d%.%-]+)$")
		if a then
			n += 1
			local score, duree, pvA, pvB = C.simuler(fiche(a), fiche(b), 1, 1, alea(n), cfg)
			T.eq(score, tonumber(s), `duel {a}/{b} : vainqueur`)
			T.near(duree, tonumber(t), 0.11, `duel {a}/{b} : durée`)
			T.near(pvA, tonumber(pa), 0.5, `duel {a}/{b} : PV A`)
			T.near(pvB, tonumber(pb), 0.5, `duel {a}/{b} : PV B`)
		end
	end
	T.eq(n, 20, "20 duels de référence relus")

	-- 2. Roue : une force et une faiblesse par élément, élément inconnu neutre
	for _, e in cfg.Roue do
		local fortes, faibles = 0, 0
		for _, x in cfg.Roue do
			local v = C.affinite(e, x, cfg)
			if v > 1 then
				fortes += 1
				T.eq(C.affinite(x, e, cfg), cfg.Combat.AffiniteFaible, "symétrie " .. e)
			elseif v < 1 then
				faibles += 1
			end
		end
		T.eq(fortes, 1, "une force pour " .. e)
		T.eq(faibles, 1, "une faiblesse pour " .. e)
	end
	T.eq(C.affinite("Inconnu", "Feu", cfg), 1, "élément inconnu neutre")
	local bat, faible = C.forceFaiblesse("Glace", cfg)
	T.eq(bat, "Terre", "la Glace bat la Terre")
	T.eq(faible, "Feu", "la Glace craint le Feu")
	T.ok(C.fiche("Inconnue", "Feu", cfg) == nil, "famille inconnue refusée")

	-- 3. Statistiques normalisées : même kit = même fiche quelle que soit la rareté (aucun avantage payant)
	local commun, primordial
	for _, d in db.dragons do
		if d.archetype == "Draconet" and d.rarity == "Commun" then
			commun = commun or d
		end
	end
	for _, d in db.dragons do
		if d.archetype == commun.archetype and d.element == commun.element and d.rarity ~= "Commun" then
			primordial = primordial or d
		end
	end
	if primordial then
		local f1, f2 = fiche(commun.id), fiche(primordial.id)
		T.eq(f1.pv, f2.pv, "PV identiques à kit égal")
		T.eq(f1.atq, f2.atq, "ATQ identique à kit égal")
	end

	-- 4. Deux humains passifs, même dragon : égalité stricte (manche nulle) au temps écoulé ou KO simultané
	local f = C.fiche("Behemoth", "Terre", cfg)
	local m = C.nouvelleManche(f, f, { ia = false, competence = 0 }, { ia = false, competence = 0 }, cfg)
	while not m.fini do
		C.pas(m)
	end
	T.eq(m.score, 0.5, "miroir parfait : manche nulle")

	-- 5. Humain : capacité refusée avant la recharge, acceptée après ; esquive humaine évite le télégraphe
	local fa, fb = C.fiche("Wyverne", "Feu", cfg), C.fiche("Hydre", "Glace", cfg)
	local h = C.nouvelleManche(fa, fb, { ia = false, competence = 0 }, { ia = false, competence = 0 }, cfg)
	C.intention(h, "A", "capacite")
	C.pas(h)
	T.ok(h.A.prep == nil, "capacité refusée pendant la recharge de départ (3 s)")
	for _ = 1, 30 do
		C.pas(h)
	end
	C.intention(h, "A", "capacite")
	local ev = C.pas(h)
	T.eq(h.A.prep, "capacite", "capacité lancée après la recharge")
	local vu = false
	for _, e in ev do
		vu = vu or (e.type == "telegraphe" and e.cote == "A")
	end
	T.ok(vu, "télégraphe émis")
	for _ = 1, 3 do
		C.pas(h)
	end
	C.intention(h, "B", "esquive")
	local esquive, pvAvant = false, h.B.pv
	for _ = 1, 6 do
		for _, e in C.pas(h) do
			esquive = esquive or (e.type == "esquive" and e.cote == "B" and e.kind == "capacite")
		end
	end
	T.ok(esquive, "esquive humaine au bon moment : capacité évitée")
	T.ok(h.B.pv >= pvAvant - fa.atq * 1.2, "aucun dégât de capacité subi")
	C.intention(h, "A", "ultime")
	C.pas(h)
	T.ok(h.A.prep ~= "ultime", "ultime refusé sans jauge pleine")
	-- une IA ignore les intentions humaines
	local ia = C.nouvelleManche(fa, fb, {
		ia = true,
		competence = 1,
		rng = function()
			return 0.5
		end,
	}, { ia = false, competence = 0 }, cfg)
	C.intention(ia, "A", "esquive")
	T.ok(ia.A.intention == nil, "intention ignorée pour un côté IA")

	-- 6. Compétence : un expert bat un débutant au même kit (graines fixes)
	local gagne = 0
	for g = 1, 20 do
		local s = C.simuler(f, f, 0.95, 0.05, alea(g), cfg)
		gagne += s
	end
	T.ok(gagne >= 14, `l'expert gagne la plupart des manches ({gagne}/20)`)
end
