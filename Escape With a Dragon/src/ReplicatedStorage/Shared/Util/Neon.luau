--!strict
-- Lot 24 (F441) : la couleur à donner au néon pour qu'il S'AFFICHE comme on le veut.
-- Le néon de Roblox ne montre pas la couleur demandée. Mesuré sur les images de la séance du 24/12/2026 (douze couleurs
-- connues, écart de quelques unités) : il affiche environ 19 fois le CARRÉ de la couleur, en valeurs linéaires, puis passe
-- par le réglage « Couleurs » du jeu (contraste et saturation +0,1 : World/WorldAmbience). Un or (255, 196, 60) sortait
-- donc en jaune citron (255, 255, 4), et un ambre (240, 150, 62) aussi.
-- Lot 25 (F486) : l'air de la scène (Atmosphere) retire une part de cette lumière, 4 % à 10 studs, 10 % à 30, 25 % à 80. Le
-- canal le plus fort a de la marge et reste plein ; les autres baissent. Un jaune pâle tirait donc sur le saumon (auréoles,
-- plumes et crêtes d'une vingtaine d'espèces). `reste` = la part de lumière qui arrive à l'œil.
local Neon = {}

local GAIN, REGLAGE = 19, 1.1
-- canal le plus fort, poussé au-delà de ce qu'il faut pour saturer (0,52) : le surplus fait la lueur autour de la pièce
local PLEIN = 0.86
-- même chose avec peu de halo : veines, cristaux et yeux des créatures (à passer en second à Neon.pour)
Neon.DOUX = 0.7
-- lumière restante des petites lueurs d'une créature, réglée sur les images entre 10 et 80 studs
Neon.LOIN = 0.85

local function lineaire(v: number): number
	return if v <= 0.04045 then v / 12.92 else ((v + 0.055) / 1.055) ^ 2.4
end
local function ecran(l: number): number
	return if l <= 0.0031308 then l * 12.92 else 1.055 * l ^ (1 / 2.4) - 0.055
end
local function lum(r: number, g: number, b: number): number
	return 0.3 * r + 0.59 * g + 0.11 * b
end
local function borne(v: number): number
	return math.clamp(v, 0, 1)
end

-- ce que le joueur voit quand une pièce au néon reçoit la couleur `c`
function Neon.affiche(c: Color3, reste: number?): Color3
	local gain = GAIN * (reste or 1)
	local function canal(v: number): number
		return borne((ecran(math.min(1, gain * lineaire(v) ^ 2)) - 0.5) * REGLAGE + 0.5)
	end
	local r, g, b = canal(c.R), canal(c.G), canal(c.B)
	local l = lum(r, g, b)
	return Color3.new(borne(l + (r - l) * REGLAGE), borne(l + (g - l) * REGLAGE), borne(l + (b - l) * REGLAGE))
end

-- la couleur à donner à une pièce au néon pour que le joueur voie `vue` ; plein = canal le plus fort (halo). Vérifié aussi sur
-- les portraits des fenêtres (ViewportFrame) : même loi, gain à peine plus faible.
function Neon.pour(vue: Color3, plein: number?, reste: number?): Color3
	local gain = GAIN * (reste or 1)
	local l, fort = lum(vue.R, vue.G, vue.B), math.max(vue.R, vue.G, vue.B)
	local function canal(v: number): number
		if v >= 0.9 and v >= fort - 0.004 then
			return plein or PLEIN
		end
		local sansReglage = borne(((l + (v - l) / REGLAGE) - 0.5) / REGLAGE + 0.5)
		return ecran(math.sqrt(lineaire(sansReglage) / gain))
	end
	return Color3.new(canal(vue.R), canal(vue.G), canal(vue.B))
end

-- veines, cristaux, auréoles et yeux d'un dragon ou d'un lézard : peu de halo, teinte juste à la distance où on le regarde
function Neon.creature(vue: Color3): Color3
	return Neon.pour(vue, Neon.DOUX, Neon.LOIN)
end

-- même chose pour un maillage qui porte déjà ses couleurs par sommet (`sommet`) : Roblox multiplie les deux
function Neon.pourSommets(vue: Color3, sommet: Color3): Color3
	local c = Neon.pour(vue)
	local function canal(v: number, s: number): number
		return if s <= 0.001 then 1 else math.min(1, v / s)
	end
	return Color3.new(canal(c.R, sommet.R), canal(c.G, sommet.G), canal(c.B, sommet.B))
end

-- couleurs communes des lumières du jeu (telles que le joueur les voit entre parenthèses)
Neon.OR = Neon.pour(Color3.fromRGB(255, 196, 62)) -- runes, anneaux, orbes, emblèmes
Neon.LAMPE = Neon.pour(Color3.fromRGB(255, 212, 122)) -- verre des lanternes, lampes
Neon.BRAISE = Neon.pour(Color3.fromRGB(255, 140, 44)) -- braises, flammes, yeux ardents

return Neon
