-- Vue dégagée (audit F310) : lecture des formes du décor et rencontre d'un rayon de la caméra.
local F = require("../src/ReplicatedStorage/Shared/Logic/FormeDecor")
local TEXTE = require("../src/StarterPlayer/StarterPlayerScripts/Client/Controllers/FormesDecor") :: string

return function(T)
	-- un « arbre » de 3 × 3 × 3 : tronc au centre des deux étages du bas, feuillage plein en haut
	local LETTRES = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
	local cases = table.create(27, 0)
	for x = 0, 2 do
		for z = 0, 2 do
			cases[1 + x + 3 * (2 + 3 * z)] = 1
		end
	end
	cases[1 + 1 + 3 * (0 + 3 * 1)] = 1
	cases[1 + 1 + 3 * (1 + 3 * 1)] = 1
	local s = ""
	for i = 1, 27, 6 do
		local v = 0
		for k = 0, 5 do
			v += (cases[i + k] or 0) * 2 ^ k
		end
		s ..= string.sub(LETTRES, v + 1, v + 1)
	end
	local f = F.lire("3 3 3 " .. s)
	T.ok(f ~= nil, "forme lue")
	assert(f)
	T.ok(F.plein(f, 0.5, 0.1, 0.5), "le tronc est plein")
	T.ok(not F.plein(f, 0.1, 0.1, 0.1), "sous le feuillage, l'air est libre")
	T.ok(F.plein(f, 0.1, 0.9, 0.9), "le feuillage est plein")
	T.ok(not F.plein(f, 1, 0.9, 0.9) and not F.plein(f, -0.01, 0.9, 0.9), "rien hors de la boîte")
	-- la caméra passe sous l'arbre : il ne s'efface pas ; à travers le tronc ou le feuillage : si
	T.ok(not F.traverse(f, -0.5, 0.2, 0.1, 1, 0, 0, 2, 0.05), "rayon sous le feuillage, à côté du tronc : libre")
	T.ok(F.traverse(f, -0.5, 0.2, 0.5, 1, 0, 0, 2, 0.05), "rayon dans le tronc : gêné")
	T.ok(F.traverse(f, 0.1, 0.95, 0.1, 0, -1, 0, 0.5, 0.05), "caméra dans le feuillage : gênée")
	T.ok(not F.traverse(f, -0.5, 0.2, 0.5, 1, 0, 0, 0.8, 0.05), "le joueur est devant le tronc : libre")
	T.ok(not F.traverse(f, -0.5, 0.9, 0.5, 0, 1, 0, 5, 0.05), "rayon parallèle, hors de la boîte : libre")
	T.eq(F.lire("3 3 3 " .. s .. "A"), nil, "longueur fausse : refusée")
	T.eq(F.lire("3 3 3 " .. string.sub(s, 1, -2) .. "?"), nil, "lettre inconnue : refusée")

	-- données livrées : chaque ligne se lit, aucun maillage en double, aucune forme vide ni entièrement pleine
	local vus, n = {}, 0
	for ligne in string.gmatch(TEXTE, "[^\n]+") do
		local id, reste = string.match(ligne, "^(%d+) (.+)$")
		local g = id and F.lire(reste)
		T.ok(g ~= nil, `ligne {n + 1} lisible`)
		if g and id then
			T.ok(not vus[id], `maillage {id} une seule fois`)
			vus[id] = true
			n += 1
			local plein = 0
			for _, c in g.cases do
				plein += if c then 1 else 0
			end
			T.ok(plein > 0, `maillage {id} : au moins une case pleine`)
		end
	end
	T.ok(n >= 300, `{n} maillages décrits`)
	-- F325 : la passerelle du marais et ses lanternes, un seul maillage chacune sur tout le chemin
	T.ok(not vus["133335516981195"] and not vus["140094193252163"], "la passerelle ne s'efface jamais")
end
