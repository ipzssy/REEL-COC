--!nocheck
-- Lot 23 : essaie hors de Studio l'allègement des sculptures (tools/studio/install_sculptures_legeres.luau) et écrit
-- l'avant et l'après côte à côte pour Blender. Usage : lune run tools/apercu/sculptures <mailles.json> <sortie.json>
-- mailles.json : { "Modele.Piece" = { v = { x, y, z, ... }, f = { a, b, c, ... } } }, tiré de blender/sculptures/*.fbx
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")
local serde = require("@lune/serde")

_G.ESSAI_SCULPTURES = true
local outil = luau.load(fs.readFile("tools/studio/install_sculptures_legeres.luau"))()
local sortie = {}
for nom, m in serde.decode("json", fs.readFile(process.args[1])) do
	local X, Y, Z, F = {}, {}, {}, {}
	for i = 1, #m.v, 3 do
		table.insert(X, m.v[i])
		table.insert(Y, m.v[i + 1])
		table.insert(Z, m.v[i + 2])
	end
	for i = 1, #m.f, 3 do
		table.insert(F, { m.f[i], m.f[i + 1], m.f[i + 2] })
	end
	local modele, piece = nom:match("^(.-)%.(.+)$")
	local cible
	for _, c in outil.CIBLES do
		if c.nom == modele then
			cible = c.pieces[piece]
		end
	end
	local t = os.clock()
	local x, y, z, f, n, morceaux = outil.alleger(X, Y, Z, F, cible)
	print(string.format("%s : %d -> %d faces, %d morceaux, %.1f s", nom, #F, #f, morceaux, os.clock() - t))
	local v, g, c = {}, {}, {}
	for i = 1, #x do
		table.insert(v, x[i])
		table.insert(v, y[i])
		table.insert(v, z[i])
	end
	for i, q in f do
		for k = 1, 3 do
			table.insert(g, q[k])
			for j = 1, 3 do
				table.insert(c, n[i][k][j])
			end
		end
	end
	sortie[nom] = { avant = m, apres = { v = v, f = g, n = c } }
end
fs.writeFile(process.args[2], serde.encode("json", sortie))
