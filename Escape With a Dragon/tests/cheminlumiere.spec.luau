-- Audit avant lancement (F2, F66) : chemin de lumière du débutant (points de passage, reste du trajet).
local C = require("../src/ReplicatedStorage/Shared/Logic/CheminLumiere")

return function(T)
	-- mêmes repères que Shared/Config/Layout : base i centrée en (cx, cz), sortie vers le centre du village
	local BASES = { { -118.6, -95 }, { 118.6, -95 }, { -118.6, 5 }, { 118.6, 5 } }
	local function monde(i)
		local cx, cz = BASES[i][1], BASES[i][2]
		local sens = if cx < 0 then 1 else -1
		return function(lx, lz)
			return { x = cx - sens * lz, z = cz + sens * lx }
		end
	end
	local function dist(a, b)
		return math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2)
	end
	for i = 1, 4 do
		local m = monde(i)
		local spawn = m(0, -25.6)
		local nid = { x = -62, z = -260 }
		local l = C.versNid(m, nid)
		-- la première étape est la porte de SA base, la dernière est le nid
		T.ok(dist(l[1], m(0, -30)) < 1e-6, `base {i} : sort par la porte`)
		T.ok(dist(l[#l], nid) < 1e-6, `base {i} : finit au nid`)
		-- passe par le milieu du portail
		local portail = false
		for _, p in l do
			portail = portail or (math.abs(p.x) < 1 and p.z == -196)
		end
		T.ok(portail, `base {i} : passe sous l'arche`)
		-- jamais dans une autre base que la sienne (carrés de 67 studs)
		for k = 1, #l - 1 do
			for s = 0, 1, 0.05 do
				local x, z = l[k].x + (l[k + 1].x - l[k].x) * s, l[k].z + (l[k + 1].z - l[k].z) * s
				for j, b in BASES do
					if j ~= i then
						T.ok(
							math.abs(x - b[1]) > 33.6 or math.abs(z - b[2]) > 33.6,
							`base {i} : ne traverse pas la base {j}`
						)
					end
				end
			end
		end
		-- au départ, on voit toute la suite ; en route, les points passés disparaissent
		local r = C.reste(l, spawn, 6)
		T.ok(#r >= #l - 1, `base {i} : tout le chemin au départ`)
		local milieu = { x = 0, z = -210 }
		local r2 = C.reste(l, milieu, 6)
		T.ok(#r2 < #r, `base {i} : les points passés sont retirés`)
		for _, p in r2 do
			T.ok(p.z <= -196, `base {i} : rien derrière le joueur`)
		end
		T.ok(dist(r2[#r2], nid) < 1e-6, `base {i} : le but reste affiché`)
		-- au fond de la base (derrière le départ) : on passe d'abord par la porte
		local fond = C.reste(l, m(0, 20), 6)
		T.ok(dist(fond[1], m(0, -30)) < 1e-6, `base {i} : du fond de la base, d'abord la porte`)
		-- retour : du nid à la couveuse 1, puis à la piste (sans traverser le collecteur au centre)
		local couveuse = m(-27.2, 4.8)
		local ret = C.versBase(m, couveuse)
		T.ok(
			dist(ret[#ret], couveuse) < 1e-6 and dist(ret[#ret - 1], m(0, -30)) < 1e-6,
			`base {i} : retour par la porte`
		)
		local piste = C.versBase(m, m(0, 9), C.VersPiste)
		for k = 1, #piste - 1 do
			for s = 0, 1, 0.05 do
				local x = piste[k].x + (piste[k + 1].x - piste[k].x) * s
				local z = piste[k].z + (piste[k + 1].z - piste[k].z) * s
				T.ok(dist({ x = x, z = z }, m(0, -6)) > 4.5, `base {i} : contourne le collecteur`)
			end
		end
		-- audit F86 : posé derrière ou à côté de la base, on contourne les murs et on entre par la porte
		for _, d in
			{ { 0, 48 }, { 12, 44 }, { -30, 50 }, { 45, 10 }, { -45, -20 }, { 40, 40 }, { 30, -40 }, { -41, -44 } }
		do
			local pos = m(d[1], d[2])
			local suite = C.reste(piste, pos, 6)
			table.insert(suite, 1, pos)
			for k = 1, #suite - 1 do
				for s = 0, 1, 0.02 do
					local x = suite[k].x + (suite[k + 1].x - suite[k].x) * s
					local z = suite[k].z + (suite[k + 1].z - suite[k].z) * s
					local p = C.versLocal(m, { x = x, z = z })
					local mur = math.abs(math.max(math.abs(p.x), math.abs(p.z)) - 33.6) < 1.5
					T.ok(
						not mur or (math.abs(p.x) < 8 and p.z < 0),
						`base {i} : posé en {d[1]},{d[2]}, jamais à travers un mur`
					)
				end
			end
			T.ok(dist(suite[#suite], m(0, 9)) < 1e-6, `base {i} : le contournement finit à la piste`)
		end
		T.ok(C.dansBase(m, m(20, -20)) and not C.dansBase(m, m(0, 40)), `base {i} : dedans / dehors`)
		T.eq(C.contour(m, m(5, 5)), nil, `base {i} : rien à contourner dans la cour`)
		T.eq(C.contour(m, m(0, -60)), nil, `base {i} : rien à contourner sur l'allée`)
		-- point à une distance donnée : avance régulière, direction unitaire, nil au bout
		local p1, ux, uz = C.point(spawn, r, 10)
		T.ok(p1 ~= nil and math.abs(ux * ux + uz * uz - 1) < 1e-6, "direction unitaire")
		T.eq(C.point(spawn, r, 1e6), nil, "au bout du chemin : rien")
	end
	-- nid éloigné : on suit l'allée centrale avant de tourner
	local loin = C.versNid(monde(1), { x = 62, z = -400 })
	T.eq(loin[#loin - 1].x, 0, "nid éloigné : allée centrale d'abord")
	T.eq(#C.reste({}, { x = 0, z = 0 }, 6), 0, "chemin vide")
end
