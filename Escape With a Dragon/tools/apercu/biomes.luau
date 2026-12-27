--!nocheck
-- Lot 23 : exporte des biomes posés par le VRAI Monde9.apply, avec les maillages des maquettes retouchés par les VRAIS
-- scripts de tools/studio, pour les regarder dans Blender (tools/apercu/rendre.py). Ce n'est PAS une capture du jeu.
-- Usage : lune run tools/apercu/biomes 1 4 10 [avant | lot23 | lot24 | lot25] [coutures]   -> build/apercu_biomes.json
-- (avant : sans les retouches des lots 23 à 26 ; lot23, lot24, lot25 : sans celles des lots suivants ; coutures : avec les parois
-- qui ferment les jours entre deux biomes, il faut alors les neuf maquettes. Recherche des trous : tools/apercu/trous.py)
local fs = require("@lune/fs")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local serde = require("@lune/serde")
local Banc = require("./studio")
local Monde = require("../../tests/construire_monde")

local RETOUCHES = "tools/studio/install_monde9_retouches.luau"
local LOT23 = "tools/studio/install_monde9_lot23.luau"
local LOT24 = "tools/studio/install_monde9_lot24.luau"
local LOT25 = {
	"tools/studio/install_monde9_lot25.luau",
	"tools/studio/install_monde9_lot25_b58.luau",
	"tools/studio/install_monde9_lot25_chutes.luau",
}
local LOT26 = "tools/studio/install_monde9_lot26.luau" -- compare les reliefs voisins : les neuf maquettes, donc « coutures »
local SOURCE = { 1, 2, 3, 4, 5, 6, 7, 8, 9, 4, 8, 9 }
local voulus, sources, vus, avant, sans24, sans25, sans26, coutures = {}, {}, {}, false, false, false, false, false
for _, a in process.args do
	local n = tonumber(a)
	if n then
		table.insert(voulus, n)
		if not vus[SOURCE[n]] then
			vus[SOURCE[n]] = true
			table.insert(sources, SOURCE[n])
		end
	elseif a == "avant" then
		avant = true
	elseif a == "lot23" then
		sans24 = true
	elseif a == "lot24" then
		sans25 = true
	elseif a == "lot25" then
		sans26 = true
	elseif a == "coutures" then
		coutures = true
	end
end
if coutures then
	sources = { 1, 2, 3, 4, 5, 6, 7, 8, 9 }
end
assert(#voulus > 0, "donner au moins un numéro de biome")

local t0 = os.clock()
local game, _, _, _, exiger = Monde.construire()
print(string.format("monde construit en %.1f s", os.clock() - t0))
-- la place a déjà un dossier Monde9Meshes de gabarits (tests/construire_monde.luau) : les maquettes s'y ajoutent
Banc.charger(game, sources)
local serveur = game:GetService("ServerScriptService"):FindFirstChild("Server", true)
local function lancer(chemin, etape)
	local t = os.clock()
	local r = Banc.lancer(
		game,
		chemin,
		etape and { { 'local ETAPE = "monuments"', 'local ETAPE = "' .. etape .. '"' } },
		exiger
	)
	local lignes, absents = {}, 0
	for l in tostring(r):gmatch("[^\n]+") do
		if l:find("absent", 1, true) then
			absents += 1
		else
			table.insert(lignes, l)
		end
	end
	print(
		string.format(
			"-- %s %s : %.1f s, %d absents (biomes non chargés)",
			chemin:match("[^/]+$"),
			etape or "",
			os.clock() - t,
			absents
		)
	)
	if process.env.DETAIL then
		print(table.concat(lignes, "\n"))
	end
end
for _, dossier in { 1, 2, 3, 4, 5, 6, 7, 8, 9 } do
	local nom = string.format("Biome%02d", dossier)
	local racine = game:GetService("ServerStorage"):FindFirstChild("Monde9Meshes")
	if not racine:FindFirstChild(nom) then -- dossier vide : les scripts y cherchent leurs pièces
		local f = roblox.Instance.new("Folder")
		f.Name, f.Parent = nom, racine
	end
end
if not avant then
	lancer("tools/studio/install_formes.luau")
end
lancer(RETOUCHES, "monuments")
lancer(RETOUCHES, "nids")
lancer(RETOUCHES, "teintes")
if coutures then
	lancer(RETOUCHES, "coutures")
end
if not avant and fs.isFile(LOT23) then
	lancer(LOT23)
	if not sans24 and fs.isFile(LOT24) then
		lancer(LOT24)
		for _, chemin in if sans25 then {} else LOT25 do
			if fs.isFile(chemin) then
				lancer(chemin)
			end
		end
		if coutures and not sans25 and not sans26 then
			lancer(LOT26)
		end
	end
end

local Monde9 = exiger(serveur:FindFirstChild("Monde9", true))
local pieces, utiles = {}, {}
for _, i in voulus do
	local zone = game.Workspace:FindFirstChild("Monde"):FindFirstChild("ZoneSauvage")
	local nom = string.format("Biome%02d", i)
	local model = zone:FindFirstChild(nom)
	if not (model and model:FindFirstChild("PitonNidPerche")) then
		-- l'émulateur s'arrête avant ce biome (WorldBuilder) : support vide, avec le piton du nid perché
		if model then
			model:Destroy()
		end
		model = roblox.Instance.new("Model")
		model.Name, model.Parent = nom, zone
		local piton = roblox.Instance.new("Model")
		piton.Name, piton.Parent = "PitonNidPerche", model
		local np = exiger(game:GetService("ReplicatedStorage"):FindFirstChild("Layout", true)).NidPercheLocal
		local centre = exiger(game:GetService("ReplicatedStorage"):FindFirstChild("Layout", true)).biomeCenter(i)
		local p = roblox.Instance.new("Part")
		p.Name, p.Shape, p.Size = "Plateforme", roblox.Enum.PartType.Cylinder, roblox.Vector3.new(2, 24, 24)
		p.CFrame = roblox.CFrame.new(centre.X + np.X, np.Y - 1, centre.Z + np.Z)
			* roblox.CFrame.Angles(0, 0, math.pi / 2)
		p.Parent = piton
	end
	local pose = Monde9.apply(model, i)
	Monde9.piton(model, i)
	if process.env.FORMES then -- les formes taillées par code, en rang dans le ciel (y = 500), pour les juger de près
		local Build = exiger(game:GetService("ReplicatedStorage"):FindFirstChild("Build", true))
		local rang = {
			{ "Cone", 10, "8a3b32" },
			{ "Disque", 8, "9a9aa5" },
			{ "Tige", 12, "ffffff" },
			{ "Corolle", 12, "e86aa6" },
			{ "Coupe", 10, "e0b24a" },
			{ "Piton", 34, "6d6c55" },
		}
		local x = -28
		for _, q in rang do
			if q[1] ~= "Corolle" then
				x += q[2] / 2 + 3
			end
			Build.forme(
				model,
				"Forme",
				q[1],
				if q[1] == "Disque" then roblox.Vector3.new(12, 2, 8) else roblox.Vector3.one * q[2],
				roblox.CFrame.new(x, 500, 0),
				roblox.Color3.fromHex(q[3])
			)
			if q[1] ~= "Tige" then
				x += q[2] / 2
			end
		end
	end
	local n = 0
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 0.97 and d:GetAttribute("M9Lod") ~= 2 then
			local id = d:GetAttribute("Maille")
			if id then
				utiles[id] = true
			end
			n += 1
			table.insert(pieces, {
				g = "Biome" .. i,
				n = d.Name,
				k = d.ClassName,
				f = if d.ClassName == "Part" then d.Shape.Name else "",
				maille = id,
				s = { d.Size.X, d.Size.Y, d.Size.Z },
				cf = { d.CFrame:GetComponents() },
				c = { d.Color.R, d.Color.G, d.Color.B },
				m = d.Material.Name,
				t = d.Transparency,
				o = d.CastShadow,
			})
		end
	end
	print(string.format("biome %d : posé %s, %d pièces visibles", i, tostring(pose), n))
end
local mailles = {}
for id in utiles do
	local em = Banc.mailles[id]
	local mn, mx = em:bornes()
	local c, t = (mn + mx) / 2, mx - mn
	local v, ids, f, col, pal, vuPal = {}, {}, {}, {}, {}, {}
	for _, q in em.faces do
		for k = 1, 3 do
			local s = q[k]
			if not ids[s] then
				ids[s] = #v / 3
				local p = em.pos[s] - c
				table.insert(v, math.round(p.X / math.max(t.X, 1e-6) * 1e5) / 1e5)
				table.insert(v, math.round(p.Y / math.max(t.Y, 1e-6) * 1e5) / 1e5)
				table.insert(v, math.round(p.Z / math.max(t.Z, 1e-6) * 1e5) / 1e5)
			end
			table.insert(f, ids[s])
			local w = em.cols[q.c[k]]
			local cle = string.format("%.3f %.3f %.3f", w.R, w.G, w.B)
			if not vuPal[cle] then
				table.insert(pal, { w.R, w.G, w.B })
				vuPal[cle] = #pal - 1
			end
			table.insert(col, vuPal[cle])
		end
	end
	mailles[id] = { v = v, f = f, p = pal, c = col }
end
fs.writeFile(
	process.env.SORTIE or "build/apercu_biomes.json",
	serde.encode("json", { pieces = pieces, formes = {}, mailles = mailles })
)
print(string.format("%d pièces, %.1f s en tout", #pieces, os.clock() - t0))
