-- Audit F65 : la falaise du village cache toute la tranche du relief du biome 1, sans jamais mordre sur le couloir de jeu
-- ni avancer jusqu'aux bases (mur de la base 1 à environ 51 studs de la limite).
local F = require("../src/ServerScriptService/Server/World/FalaiseVillage")

return function(T)
	local trous, bosse, saut, avance = 0, 0, 0, 0
	for _, sens in { -1, 1 } do
		local avant: number? = nil
		for a = 60, 500, 2 do
			local x = sens * a
			local h = F.hauteur(x)
			if a <= 97 then
				if h > 0 then
					bosse += 1
				end
			elseif a <= 420 then
				if h < F.tranche(x) + 1.5 then
					trous += 1
				end
				if avant and math.abs(h - avant) > 14 then
					saut += 1
				end
			end
			avant = h
			for y = 0, h, 4 do
				local e = F.epaisseur(x, y, h)
				avance = math.max(avance, e)
				if a <= 97 and F.occupation(x, y, 0) > 0 then
					bosse += 1
				end
			end
		end
	end
	T.eq(trous, 0, "la falaise dépasse partout la tranche du relief")
	T.eq(bosse, 0, "couloir de jeu libre (|x| < 97)")
	T.eq(saut, 0, "crête sans marche verticale anormale")
	T.ok(avance <= F.Avancee, "avancée vers le village limitée : " .. avance)
	T.ok(F.occupation(200, 40, 0) == 1, "roche pleine sur la limite")
	T.ok(F.occupation(200, 40, F.Avancee + 4) == 0, "plus rien devant la falaise")
	-- lot 24 : la butte d'herbe réaliste ne passe plus devant la pelouse à facettes du biome 1
	T.ok(F.occupation(200, 40, -F.Recul) == 0.5, "dos de la falaise au ras de la limite")
	T.ok(F.occupation(200, 40, -F.Recul - 2) == 0 and F.occupation(104, 0, -F.Recul - 2) == 0, "rien dans le biome 1")
	T.ok(F.occupation(104, 0, 0) > 0.5 and F.occupation(-104, 0, 0) > 0.5, "fente au bord du couloir fermée")
	T.ok(F.hauteur(490) == 0 and F.hauteur(-490) == 0, "la falaise redescend au-delà du relief")
	T.eq(F.matiere(200, 1), "Grass", "herbe au pied")
	T.eq(F.matiere(200, F.hauteur(200) - 1), "Grass", "herbe sur la crête")
end
