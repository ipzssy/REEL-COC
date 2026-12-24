-- Lot 23 : pieds des décors reposés sur le relief (World/PiedsBiomes, généré) et pièces ajoutées (World/Monde9Complements).
--   * chaque correction vise une pièce existante d'un décor répété, et la version légère reçoit la même que la complète ;
--   * aucune pièce ajoutée ne touche le chemin, un nid, le gardien, le nid perché ou un autre biome.
local roblox = require("@lune/roblox")
local Monde = require("./construire_monde")
local Pieds = require("../src/ServerScriptService/Server/World/PiedsBiomes")

local SOURCE = { 1, 2, 3, 4, 5, 6, 7, 8, 9, 4, 8, 9 }

return function(T)
	local corrections = 0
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
		T.eq(table.concat(erreurs, " "), "", `biome {b} : corrections de pied valides`)
		T.eq(table.concat(seules, " "), "", `biome {b} : versions légère et complète corrigées ensemble`)
	end
	T.ok(corrections > 200, "corrections de pied : " .. corrections)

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
	end
end
