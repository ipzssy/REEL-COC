-- Niveaux de détail du vortex (refonte V253) : budget de Beam/particules, hystérésis, champ de la caméra.
local L = require("../src/ReplicatedStorage/Shared/Logic/VortexLod")

-- filaments et éclairs des 12 stades nommés (Shared/Config/VortexStages) + un stade au-delà
local STADES = {
	{ 3, false },
	{ 3, false },
	{ 4, false },
	{ 4, true },
	{ 5, true },
	{ 5, true },
	{ 6, true },
	{ 6, true },
	{ 7, true },
	{ 7, true },
	{ 8, true },
	{ 8, true },
}

return function(T)
	-- 1. Budget (demande du propriétaire : 4 vortex au détail maximal <= 60 Beam, <= 12 émetteurs, <= 1 lumière chacun)
	local prev = 0
	for i, s in STADES do
		local p = L.plan(L.COMPLET, s[1], s[2])
		local b = L.beams(p)
		T.ok(b * 4 <= 60, `stade {i - 1} : {b} Beam par vortex, 4 vortex <= 60`)
		T.ok(p.particules * 4 <= 12, `stade {i - 1} : particules <= 3 par vortex`)
		T.ok(p.lumiere <= 1, `stade {i - 1} : une lumière au plus`)
		T.ok(b >= prev, `stade {i - 1} : le vortex ne s'appauvrit pas en montant de stade`)
		prev = b
		-- niveaux plus légers : strictement moins de Beam, « quelques » au loin, quasi rien très loin
		local a, l, m = L.plan(L.ALLEGE, s[1], s[2]), L.plan(L.LEGER, s[1], s[2]), L.plan(L.MINIMAL, s[1], s[2])
		T.ok(
			L.beams(a) < b and L.beams(l) < L.beams(a) and L.beams(m) < L.beams(l),
			`stade {i - 1} : niveaux décroissants`
		)
		T.ok(L.beams(l) <= 6, `stade {i - 1} : version légère <= 6 Beam`)
		T.ok(L.beams(m) <= 1, `stade {i - 1} : minimal <= 1 Beam`)
		T.eq(
			l.particules + m.particules + l.lumiere + m.lumiere,
			0,
			`stade {i - 1} : ni particules ni lumière au loin`
		)
	end
	T.ok(L.plan(L.COMPLET, 8, true).eclair == 1 and L.plan(L.COMPLET, 3, false).eclair == 0, "éclair selon le stade")
	-- même stade -> même plan (vortex identiques pour un même stade)
	local p1, p2 = L.plan(L.COMPLET, 6, true), L.plan(L.COMPLET, 6, true)
	for k, v in p1 do
		T.eq(p2[k], v, `plan identique : {k}`)
	end

	-- 2. Seuils
	local s = L.seuils(200, 250, 900)
	T.ok(s[1] == 200 and s[2] == 250 and s[3] == 900, "seuils dans l'ordre")
	local s2 = L.seuils(320, 250, 900)
	T.ok(s2[2] >= s2[1], "seuils jamais décroissants (profil ultra)")
	local sf = L.seuils(0, 250, 900)
	T.eq(L.choisir(nil, 10, sf, 25, 0), L.ALLEGE, "profil sans vortex complet : jamais COMPLET même de près")

	-- 3. Choix sans état
	T.eq(L.choisir(nil, 50, s, 25, 0), L.COMPLET, "de près : complet")
	T.eq(L.choisir(nil, 220, s, 25, 0), L.ALLEGE, "distance moyenne : allégé")
	T.eq(L.choisir(nil, 400, s, 25, 0), L.LEGER, "au loin : léger")
	T.eq(L.choisir(nil, 2000, s, 25, 0), L.MINIMAL, "très loin : minimal")

	-- 4. Hystérésis : pas de changement autour d'un seuil tant que la marge n'est pas franchie
	T.eq(L.choisir(L.COMPLET, 210, s, 25, 0), L.COMPLET, "juste au-delà du seuil : reste complet")
	T.eq(L.choisir(L.COMPLET, 226, s, 25, 0), L.ALLEGE, "seuil + marge franchi : allégé")
	T.eq(L.choisir(L.ALLEGE, 190, s, 25, 0), L.ALLEGE, "juste en deçà du seuil : reste allégé")
	T.eq(L.choisir(L.ALLEGE, 174, s, 25, 0), L.COMPLET, "seuil - marge franchi : complet")
	-- oscillation autour du seuil : aucun changement
	local n = L.COMPLET
	local changements = 0
	for k = 0, 200 do
		local d = 200 + math.sin(k * 0.7) * 20
		local m = L.choisir(n, d, s, 25, 0)
		if m ~= n then
			changements += 1
		end
		n = m
	end
	T.eq(changements, 0, "oscillation de ±20 studs autour du seuil : aucun clignotement")
	-- saut lointain : on passe directement au bon niveau
	T.eq(L.choisir(L.COMPLET, 2000, s, 25, 0), L.MINIMAL, "téléportation au loin : minimal directement")
	T.eq(L.choisir(L.MINIMAL, 20, s, 25, 0), L.COMPLET, "retour tout près : complet directement")

	-- 5. Plancher (profil faible -> léger seulement ; effets réduits -> allégé au mieux)
	T.eq(L.choisir(nil, 10, s, 25, L.LEGER), L.LEGER, "plancher léger")
	T.eq(L.choisir(L.COMPLET, 10, s, 25, L.ALLEGE), L.ALLEGE, "plancher allégé")
	T.eq(L.choisir(L.LEGER, 10, s, 25, 0), L.COMPLET, "plancher levé : retour au complet")
	T.ok(L.choisir(nil, 1e9, s, 25, 0) <= L.MINIMAL, "borné")

	-- 6. Champ de la caméra
	T.ok(L.dansChamp(1, 100, 30, math.rad(50)), "droit devant : visible")
	T.ok(not L.dansChamp(-1, 300, 30, math.rad(50)), "derrière, loin : hors champ")
	T.ok(L.dansChamp(-1, 20, 30, math.rad(50)), "caméra dans le vortex : visible")
	-- juste hors du champ, mais assez gros pour déborder dans l'image
	local a = math.rad(60)
	T.ok(L.dansChamp(math.cos(a), 100, 30, math.rad(50)), "bord du champ : la taille du vortex compte")
	T.ok(not L.dansChamp(math.cos(a), 1000, 30, math.rad(50)), "même angle, très loin : hors champ")

	-- 7. Poignées de Bézier : demi-cercle exact (4/3), petit angle ≈ angle/3 (Hermite)
	T.near(L.poignee(math.pi), 4 / 3, 1e-9, "demi-cercle")
	T.near(L.poignee(0.01) / 0.01, 1 / 3, 1e-4, "petit angle")
	-- milieu d'un quart de cercle de rayon 1 tracé avec ces poignées : sur le cercle à 0,1 % près
	local h = L.poignee(math.pi / 2)
	local x = 0.125 * 1 + 0.375 * 1 + 0.375 * h + 0.125 * 0
	local y = 0.125 * 0 + 0.375 * h + 0.375 * 1 + 0.125 * 1
	T.near(math.sqrt(x * x + y * y), 1, 1e-3, "quart de cercle lisse")
end
