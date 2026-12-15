-- Phase 2 (intégration) : « Équiper les meilleurs » — critères, favoris, rôles, 200 dragons, aucune suppression.
local M = require("../src/ReplicatedStorage/Shared/Logic/MeilleursDragons")
return function(T)
	local function e(uid, p, v, f, slot, locked, role)
		return { uid = uid, production = p, vitesse = v, puissance = f, slot = slot, locked = locked, role = role }
	end
	local l = {
		e("a", 10, 1, 1),
		e("b", 50, 1, 1),
		e("c", 5, 9, 1),
		e("d", 5, 1, 9),
		e("e", 1, 1, 1, 1, true), -- favori posé, mauvais : reste
		e("f", 99, 9, 9, nil, false, "mount"), -- monture : jamais déplacée
	}
	local r, n = M.choisir(l, 3, "production")
	T.eq(r.e, 1, "le favori posé garde sa dalle")
	T.ok(r.f == nil, "la monture n'est jamais posée")
	T.ok(r.b ~= nil and r.a ~= nil and r.c == nil, "production : les deux meilleurs prennent les dalles libres")
	T.eq(n, 2, "deux dragons changent de place")
	r = M.choisir(l, 3, "vitesse")
	T.ok(r.c ~= nil, "vitesse : le plus rapide est posé")
	r = M.choisir(l, 3, "puissance")
	T.ok(r.d ~= nil, "puissance : le plus puissant est posé")
	r = M.choisir(l, 2, "general")
	T.ok(r.e == 1 and (r.b or r.c or r.d) ~= nil, "général : favori + meilleur dragon polyvalent")
	local dalles = {}
	for _, d in r do
		T.ok(not dalles[d], "jamais deux dragons sur la même dalle")
		dalles[d] = true
		T.ok(d >= 1 and d <= 2, "dalle dans les limites")
	end
	T.ok(not pcall(M.choisir, l, 3, "triche"), "critère inconnu : refusé")

	-- un élu déjà posé ne change pas de dalle (moins de mouvements dans la base)
	local l2 = { e("x", 9, 1, 1, 3), e("y", 8, 1, 1, 2), e("z", 1, 1, 1, 1) }
	local r2, n2 = M.choisir(l2, 3, "production")
	T.eq(r2.x, 3, "élu déjà posé : même dalle")
	T.eq(n2, 0, "rien ne bouge si les meilleurs sont déjà posés")

	-- 200 dragons, 21 dalles, 5 favoris posés : 21 dalles occupées, aucune perte
	local grand = {}
	for i = 1, 200 do
		local slot = if i <= 5 then i else nil
		table.insert(
			grand,
			e(string.format("u%03d", i), (i * 37) % 101, (i * 13) % 17 + 1, (i * 7) % 23 + 1, slot, i <= 5)
		)
	end
	local rg = M.choisir(grand, 21, "general")
	local k = 0
	for _ in rg do
		k += 1
	end
	T.eq(k, 21, "200 dragons : exactement 21 posés")
	for i = 1, 5 do
		T.eq(rg[string.format("u%03d", i)], i, "favori " .. i .. " conservé")
	end
	T.eq(#grand, 200, "aucune créature supprimée")
	-- moins de dragons que de dalles
	local r3 = M.choisir({ e("s", 1, 1, 1) }, 21, "production")
	T.eq(r3.s, 1, "un seul dragon : posé en dalle 1")
	-- favori posé au-delà des dalles disponibles (après une baisse) : n'est pas gardé sur une dalle inexistante
	local r4 = M.choisir({ e("h", 1, 1, 1, 9, true) }, 3, "production")
	T.ok(r4.h ~= nil and r4.h <= 3, "favori hors limites : replacé dans les limites")
end
