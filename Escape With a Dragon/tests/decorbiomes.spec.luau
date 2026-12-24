-- Lot 23 : pieds des décors reposés sur le relief (World/PiedsBiomes, généré) et pièces ajoutées (World/Monde9Complements).
--   * chaque correction vise une pièce existante d'un décor répété, et la version légère reçoit la même que la complète ;
--   * aucune pièce ajoutée ne touche le chemin, un nid, le gardien, le nid perché ou un autre biome.
-- Lot 24 : décors accrochés aux parois retirés (sans vider les parois), oasis sous sa rive, pont relié au kiosque.
-- Lot 24 : biomes posés par le vrai Monde9.apply, avec des gabarits à la place des maillages (couleurs, places, numéros).
local roblox = require("@lune/roblox")
local Monde = require("./construire_monde")
local Pieds = require("../src/ServerScriptService/Server/World/PiedsBiomes")

local SOURCE = { 1, 2, 3, 4, 5, 6, 7, 8, 9, 4, 8, 9 }

-- rangs (Monde9Data) des décors qui pendaient sur les images du jeu
local ACCROCHES: { [number]: { number } } = {
	[1] = { 45, 59, 77, 121 },
	[2] = { 107, 111, 121 },
	[3] = { 5, 29, 121, 195 },
	[5] = { 74, 76 },
	[6] = { 91, 107, 368, 472 },
}

return function(T)
	local corrections, retires, decors = 0, 0, 0
	for b = 1, 9 do
		local d = require(`../src/ServerScriptService/Server/World/Monde9Data/Biome0{b}`)
		local parts = {}
		for ligne in d.parts:gmatch("[^\n]+") do
			local q = {}
			for n in ligne:gmatch("%S+") do
				table.insert(q, tonumber(n))
			end
			if #q >= 4 then
				table.insert(parts, { nom = d.names[q[1]][1], x = q[2], z = q[4] })
			end
		end
		local faites, erreurs, seules = {}, {}, {}
		for rang, action, valeur in Pieds[b]:gmatch("(%d+)(%a)([%d%.]*)") do
			local p, v = parts[tonumber(rang)], tonumber(valeur)
			corrections += 1
			if
				not p
				or not p.nom:find("^[ML]_")
				or not (action == "x" or action == "d" or action == "e")
				or (action == "e") ~= (p.nom:find("strate", 1, true) ~= nil and action ~= "x" and action ~= "d")
				or (action == "x") ~= (v == nil)
				or (v and (v <= 0 or v > 40))
			then
				table.insert(erreurs, rang .. action .. valeur)
			else
				faites[tonumber(rang)] = action .. valeur
			end
		end
		for rang, faite in faites do
			local p = parts[rang]
			for autre, q in parts do
				if q.nom:sub(3) == p.nom:sub(3) and q.x == p.x and q.z == p.z and faites[autre] ~= faite then
					table.insert(seules, p.nom .. " " .. rang)
				end
			end
		end
		for rang, p in parts do
			if p.nom:sub(1, 2) == "M_" and p.nom:find("_vc$") then
				decors += 1
				retires += if faites[rang] == "x" then 1 else 0
			end
		end
		for _, rang in ACCROCHES[b] or {} do
			T.eq(faites[rang], "x", `biome {b} : décor {rang} accroché à la paroi, retiré`)
		end
		T.eq(table.concat(erreurs, " "), "", `biome {b} : corrections de pied valides`)
		T.eq(table.concat(seules, " "), "", `biome {b} : versions légère et complète corrigées ensemble`)
	end
	T.ok(corrections > 200, "corrections de pied : " .. corrections)
	T.ok(retires < 0.08 * decors, `décors retirés : {retires} sur {decors}, les parois restent habillées`)

	local game, _, Layout, _, exiger = Monde.construire()
	pcall(roblox.implementMethod, "CollectionService", "AddTag", function(_, p, etiquette)
		p:AddTag(etiquette)
	end)
	local monde = game:GetService("ServerScriptService"):FindFirstChild("Server", true).World
	local Complements = exiger(monde.Monde9Complements)
	local modeles = roblox.Instance.new("Folder")
	for nom in monde.Monde9Complements.Source:gmatch('"([ML]_[%w_]+)"') do
		if not modeles:FindFirstChild(nom) then
			local m = roblox.Instance.new("MeshPart")
			m.Name = nom
			m.Parent = modeles
		end
	end
	local perche = Layout.NidPercheLocal
	for index = 1, 12 do
		local source = SOURCE[index]
		local zc = -200 - (index - 0.5) * Layout.BiomeLength
		local dossier = roblox.Instance.new("Folder")
		local teinte = if index > 9 then { 0.5, 0.5, 0.9 } else nil
		local n = Complements.poser(
			dossier,
			modeles,
			index,
			source,
			roblox.Vector3.new(0, 0, zc),
			function() end,
			teinte
		)
		T.eq(#dossier:GetChildren(), n, `biome {index} : pièces ajoutées comptées`)
		local genantes = {}
		for _, p in dossier:GetChildren() do
			local pos = p.CFrame.Position
			local x, y, z = pos.X, pos.Y, pos.Z - zc
			local rayon = math.max(p.Size.X, p.Size.Z) / 2
			local bloc = p.ClassName == "Part" -- socles droits : rectangle ; le reste : cercle autour de la pièce
			if bloc and p.Shape == roblox.Enum.PartType.Cylinder then
				rayon, bloc = p.Size.Y / 2, false
			end
			local haut = y + p.Size.Y / 2
			local plat = p.ClassName == "Part" and not bloc -- disques d'eau et de sable, à ras du sol
			local function pres(cx, cz, r)
				if plat then
					return false
				elseif bloc then
					local dx = math.max(0, math.abs(x - cx) - p.Size.X / 2)
					local dz = math.max(0, math.abs(z - cz) - p.Size.Z / 2)
					return math.sqrt(dx * dx + dz * dz) < r
				end
				return math.sqrt((x - cx) ^ 2 + (z - cz) ^ 2) < r + rayon
			end
			local bout = index == 12 and pos.Z + rayon < Layout.EndZ + 32
			if
				not bout
				and (
					math.abs(x) - rayon < Layout.PathWidth / 2 - 2
					or pres(-62, 70, 8)
					or pres(62, 0, 8)
					or pres(-62, -70, 8)
					or pres(61, -17, 10)
					or (haut > perche.Y - 8 and pres(perche.X, perche.Z, 10))
					or math.abs(z) > Layout.BiomeLength / 2 + 12
				)
			then
				table.insert(genantes, string.format("%s (%.0f, %.0f, r %.0f)", p.Name, x, z, rayon))
			end
		end
		T.eq(table.concat(genantes, " ; "), "", `biome {index} : chemin, nids et gardien dégagés`)
		if index == 1 then
			-- du tablier (7,4) à l'îlot (3,2) : un escalier régulier, sans vide
			local hauts = { 7.4, 3.2 }
			for _, p in dossier:GetChildren() do
				if p.Name == "PontMarche" then
					table.insert(hauts, p.CFrame.Position.Y + p.Size.Y / 2)
				end
			end
			table.sort(hauts)
			local pire = 0
			for i = 2, #hauts do
				pire = math.max(pire, hauts[i] - hauts[i - 1])
			end
			T.ok(#hauts == 5 and pire < 1.3, "pont du sanctuaire relié à l'îlot, marche la plus haute : " .. pire)
		elseif index == 3 then
			local eau = dossier:FindFirstChild("OasisEau")
			local niveau, sous, rochers = eau.CFrame.Position.Y + eau.Size.X / 2, 0, 0
			for _, p in dossier:GetChildren() do
				local ecart = p.CFrame.Position - eau.CFrame.Position
				if p.Name == "M_rocher_rouge_vc" and math.sqrt(ecart.X ^ 2 + ecart.Z ^ 2) < 19 then
					rochers += 1
					sous += if p.CFrame.Position.Y + p.Size.Y / 2 < niveau + 0.3 then 1 else 0
				end
			end
			T.ok(
				niveau < 0.4 and rochers >= 14 and sous == 0,
				`oasis : eau à {niveau}, {rochers} rochers plus hauts qu'elle`
			)
		end
	end

	-- ------------------------------------------------------------------ lot 24
	pcall(roblox.implementMethod, "PVInstance", "GetPivot", function()
		return roblox.CFrame.new()
	end)
	local Monde9 = exiger(monde.Monde9)
	local Neon = exiger(game:GetService("ReplicatedStorage"):FindFirstChild("Neon", true))
	local maquettes = game:GetService("ServerStorage"):FindFirstChild("Monde9Meshes")
	for b = 1, 9 do
		local f = roblox.Instance.new("Folder")
		f.Name = "Biome0" .. b
		for _, n in require(`../src/ServerScriptService/Server/World/Monde9Data/Biome0{b}`).names do
			local m = roblox.Instance.new("MeshPart")
			m.Name = n[1]
			m.Parent = f
		end
		f.Parent = maquettes
	end
	local Neon_ = roblox.Enum.Material.Neon
	local function lin(x)
		return if x <= 0.04045 then x / 12.92 else ((x + 0.055) / 1.055) ^ 2.4
	end
	-- dessous de l'arche au-dessus des coins du panneau, mesuré sur les maillages ; demi-largeur libre
	local ARCHE = { [4] = { 33.8, 24.1 }, [5] = { 31.6, 24.1 }, [8] = { 32.6, 21.6 } }
	-- lot 25 : portes 7 et 8 (et 11) accrochées aussi ; la vallée électrique a deux tiges et leur poutre
	local TIGES = { [6] = 2, [7] = 3, [8] = 2, [9] = 2 }
	for index = 1, 12 do
		local source = SOURCE[index]
		local zc = -200 - (index - 0.5) * Layout.BiomeLength
		local porte = zc + Layout.BiomeLength / 2
		local model = roblox.Instance.new("Model")
		T.ok(Monde9.apply(model, index), `biome {index} posé`)
		local dossier = model:FindFirstChild("Monde9")
		local citrons, neonsChutes, ensembles, erreurs, chutes = {}, 0, {}, {}, 0
		local suspentes, pieds, panneau = 0, -math.huge, -math.huge
		for _, p in dossier:GetChildren() do
			local nom, pos = p.Name, p.CFrame.Position
			local hex = nom:match("_glow_(%x+)$")
			if hex and p.Material == Neon_ then
				local s = roblox.Color3.fromHex(hex)
				local vu =
					Neon.affiche(roblox.Color3.new(p.Color.R * lin(s.R), p.Color.G * lin(s.G), p.Color.B * lin(s.B)))
				local h, sat = vu:ToHSV()
				local h0, sat0 = s:ToHSV()
				local dore = h0 >= 25 / 360 and h0 <= 60 / 360 and sat0 > 0.2
				if dore and sat > 0.2 and h > 46 / 360 and h < 75 / 360 then
					table.insert(citrons, string.format("%s %.0f°", nom, h * 360))
				end
			end
			if nom:find("_ile.*_glow_") then
				chutes += 1
				neonsChutes += if p.Material == Neon_ then 1 else 0
				T.ok(pos.Y - p.Size.Y / 2 >= -0.1 and p.Size.Y > 15, `biome {index} : chute bien posée`)
			elseif nom:find("nuage", 1, true) or nom == "NuageChute" then
				T.eq(p.Transparency, 0, `biome {index} : nuage plein`)
			elseif nom:find("roseliere", 1, true) and source == 4 then
				T.ok(pos.Y - p.Size.Y / 2 > -0.9, `biome {index} : roseaux hors de l'eau`)
			elseif nom == "SuspentePanneau" then
				suspentes += 1
				if math.abs(pos.X) > 5 then -- pas la poutre
					pieds = math.max(pieds, pos.Y - math.max(p.Size.X, p.Size.Y) / 2)
				end
			end
			-- panneau de porte : cadre, plaque et lettres ensemble, sous l'arche
			local lim = ARCHE[source]
			if nom:find("^U_Panneau") or nom:find("^U_Txt") or nom:find("^Panneau") then
				local haut, large = pos.Y + p.Size.Y / 2, math.abs(pos.X) + p.Size.X / 2
				T.ok(math.abs(pos.Z - porte) < 3 and haut > 28, `biome {index} : {nom} à la porte`)
				T.ok(not lim or (haut <= lim[1] and large <= lim[2]), `biome {index} : {nom} sous l'arche`)
				panneau = math.max(panneau, haut)
			end
			local e = p:GetAttribute("Ensemble")
			if e then
				local l = ensembles[e] or { corps = 0, lueurs = 0, nom = nom:gsub("_glow_%x+$", ""):gsub("_vc$", "") }
				ensembles[e] = l
				if hex then
					l.lueurs += 1
				else
					l.corps += 1
				end
				if nom:gsub("_glow_%x+$", ""):gsub("_vc$", "") ~= l.nom or math.abs(e) // 10000 ~= index then
					table.insert(erreurs, nom .. " " .. e)
				end
				if (e < 0) ~= (p:GetAttribute("Perche") == true) then
					table.insert(erreurs, nom .. " perché " .. e)
				end
			end
		end
		T.eq(table.concat(citrons, " ; "), "", `biome {index} : aucun or en jaune citron`)
		local n = 0
		for e, l in ensembles do
			n += 1
			if l.corps ~= 1 or l.lueurs < 1 then
				table.insert(erreurs, `{l.nom} {e} : {l.corps} corps, {l.lueurs} lueurs`)
			end
		end
		T.eq(table.concat(erreurs, " ; "), "", `biome {index} : chaque lueur liée à son seul décor`)
		T.ok(n >= 3, `biome {index} : {n} décors liés à leurs lueurs`)
		T.eq(suspentes, TIGES[source] or 0, `biome {index} : tiges du panneau`)
		T.ok(pieds < panneau, `biome {index} : tiges plantées dans le panneau ({pieds} < {panneau})`)
		-- lot 25 : une seule écriture sur les douze portes (le nom gravé), plus de lettres sculptées
		local titre =
			dossier:FindFirstChild("PanneauNom"):FindFirstChildWhichIsA("SurfaceGui"):FindFirstChild("TextLabel")
		T.ok(titre.Text:find(`^{index}%. %u[^%l]+$`) ~= nil, `biome {index} : porte « {titre.Text} »`)
		T.ok(dossier:FindFirstChild("U_Txt_glow_fffbf3") == nil, `biome {index} : pas de lettres sculptées en plus`)
		if source == 9 then
			T.eq(chutes, 15, `biome {index} : chutes des îles`)
			T.eq(neonsChutes, 0, `biome {index} : chutes sans néon`)
			-- gardien au repos (relevé sur ses maillages) : x de 38 à 122, ailes jusqu'à 33 studs de part et d'autre
			local t, coeur = dossier:FindFirstChild("U_Temple_vc"), dossier:FindFirstChild("U_Temple_glow_ffe69f")
			local c, r = t.CFrame.Position, t.Size.X / 2
			local z = c.Z - zc
			T.ok(z - r > -17 + 33, `biome {index} : temple hors des ailes du gardien`)
			T.ok(math.sqrt((c.X - 62) ^ 2 + z ^ 2) > r + 12, `biome {index} : temple loin du nid`)
			T.ok(
				math.sqrt((c.X - perche.X) ^ 2 + (z - perche.Z) ^ 2) > r + 12,
				`biome {index} : temple loin du nid perché`
			)
			T.ok(math.abs(c.Y - t.Size.Y / 2) < 0.3, `biome {index} : temple au sol`)
			local d = coeur.CFrame.Position - c
			T.ok(math.abs(d.X) < 1 and math.abs(d.Z) < 1, `biome {index} : lueur au milieu du temple`)
		end
	end
end
