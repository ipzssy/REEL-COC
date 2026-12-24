-- Couleur du néon (Lot 24, F441) : la loi reproduit les couleurs relevées sur les images de la séance du 24/12/2026, et
-- `pour` en est bien l'inverse.
local roblox = require("@lune/roblox")
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local serde = require("@lune/serde")
local src = fs.readFile("src/ReplicatedStorage/Shared/Util/Neon.luau")
local C = roblox.Color3.fromRGB
local ok, Neon = pcall(function()
	return luau.load(src, { debugName = "Neon", environment = { Color3 = roblox.Color3, math = math } })()
end)
return function(T)
	T.ok(ok, "module chargé : " .. tostring(Neon))
	if not ok then
		return
	end
	local function ecart(a, b): number
		return math.max(math.abs(a.R - b.R), math.abs(a.G - b.G), math.abs(a.B - b.B)) * 255
	end
	-- { couleur donnée à la pièce, couleur relevée sur l'image }
	for _, m in
		{
			{ C(240, 150, 62), C(253, 249, 37), "verre des lanternes" },
			{ C(255, 196, 46), C(254, 254, 4), "arche du Colisée" },
			{ C(255, 176, 70), C(250, 248, 55), "ambre des socles" },
			{ C(255, 188, 104), C(254, 254, 156), "lampe d'entrée" },
			{ C(255, 122, 26), C(254, 231, 0), "braises" },
			{ C(79, 230, 255), C(94, 251, 250), "anneau de l'arène" },
			-- Lot 25 (F486) : galerie des dragons, à 79 studs ; il reste les trois quarts de la lumière
			{ C(178, 123, 104), C(254, 194, 152), "plumes du Gardien des Étoiles", 0.75 },
			{ C(178, 112, 84), C(254, 174, 97), "Comète Rugissante", 0.75 },
			{ C(72, 178, 120), C(50, 253, 193), "Glitch", 0.75 },
			{ C(119, 123, 178), C(185, 198, 254), "Constellation Vivante", 0.75 },
			{ C(108, 85, 178), C(164, 100, 253), "Voidling Ancien", 0.75 },
			{ C(178, 66, 78), C(255, 39, 82), "Omega Draconis", 0.75 },
		}
	do
		T.ok(ecart(Neon.affiche(m[1], m[4]), m[2]) <= 16, `{m[3]} : couleur affichée prévue à 16 près`)
	end
	for _, v in { C(255, 196, 62), C(255, 212, 122), C(255, 140, 44), C(255, 239, 159), C(120, 200, 90) } do
		T.ok(ecart(Neon.affiche(Neon.pour(v)), v) <= 4, "pour() donne la couleur voulue à l'écran")
		local s = C(255, 223, 91)
		local p = Neon.pourSommets(v, s)
		local e = Neon.affiche(roblox.Color3.new(p.R * s.R, p.G * s.G, p.B * s.B))
		-- rouge et vert toujours justes ; un sommet trop sombre dans un canal ne peut pas être éclairci (jaune plus franc)
		T.ok(math.abs(e.R - v.R) * 255 <= 4 and math.abs(e.G - v.G) * 255 <= 4, "pourSommets() : couleurs du maillage")
		T.ok((e.B - v.B) * 255 <= 4, "pourSommets() : jamais plus bleu que voulu")
	end
	-- stade « Émeraude » de la tornade : la rune passait au cyan ; elle reste verte et garde son éclat
	local e = Neon.affiche(Neon.pour(C(40, 230, 140)))
	T.ok(e.G > 0.98 and e.R < 0.3 and e.B < 0.65, "émeraude : ni cyan ni terne")
	T.ok(Neon.affiche(C(40, 230, 140)).B > 0.95, "sans correction, l'émeraude vire bien au cyan")
	-- F463 : cristaux, veines et yeux des 93 dragons et 60 lézards : la couleur du catalogue, ni blanche ni d'une autre teinte
	for _, base in { { "DRAGON_DATABASE.json", "dragons" }, { "LIZARD_DATABASE.json", "lizards" } } do
		local brut = serde.decode("json", fs.readFile(base[1])) :: any
		local n, pire, qui = 0, 0, ""
		for _, sp in brut[base[2]] or brut do
			if type(sp) == "table" and sp.neonColor then
				local c = roblox.Color3.fromHex(sp.neonColor)
				local lueur = Neon.creature(c)
				local e = ecart(Neon.affiche(lueur, Neon.LOIN), c)
				n += 1
				if e > pire then
					pire, qui = e, sp.id
				end
			end
		end
		T.ok(n >= 60, `{base[2]} : {n} couleurs lues`)
		T.ok(pire <= 27, `{base[2]} : pire écart {math.floor(pire)} ({qui})`)
	end
	-- F486 : une lueur jaune pâle ne tire plus sur le saumon, de près comme au fond de la base
	for _, c in { C(255, 233, 160), C(255, 239, 192), C(255, 246, 176) } do
		for _, reste in { 0.96, 0.9, 0.75 } do
			local e = Neon.affiche(Neon.creature(c), reste)
			T.ok(e.G * 255 >= c.G * 255 - 20, `jaune pâle vu avec {reste} de lumière : vert {math.floor(e.G * 255)}`)
		end
	end
	for _, nom in { "OR", "LAMPE", "BRAISE" } do
		local e = Neon.affiche(Neon[nom])
		T.ok(e.R > 0.98 and e.G > 0.5 and e.G < 0.88, nom .. " : ni citron ni rouge à l'écran")
	end
end
