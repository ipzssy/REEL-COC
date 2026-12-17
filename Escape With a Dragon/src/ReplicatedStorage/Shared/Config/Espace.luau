--!strict
-- Corrections du propriétaire (2026-12-16 nuit) : limites de l'espace aérien et récupération des chutes.
-- Partagé serveur / client. PROPRIÉTAIRE DU FICHIER : chantier « Village et carte » (valeurs) ; le vol et les
-- poursuites aériennes ne font que LIRE ce module (API stable : SeuilChute, plafond(pos), demiLargeur(pos)).
-- PROVISOIRE : valeurs à mesurer en jeu. Les murs invisibles (WorldBuilder.buildLimits) montent jusqu'à
-- Espace.HauteurMurs, bien au-dessus des plafonds : le plafond est une consigne du vol, les murs une garantie.
local Layout = require(script.Parent.Layout)

local Espace = {}

-- Altitude (Y) au-dessous de laquelle un joueur est considéré comme tombé dans le vide. Le sol le plus bas du jeu
-- est à -2,2 (creux du marais, biome 4) ; les décors posés le plus bas restent au-dessus de -6.
Espace.SeuilChute = -40 -- PROVISOIRE

-- Plafonds de vol (Y absolu). Village : le vortex des bases culmine vers 78 + 40 (futur Calice du Rebirth compris).
Espace.PlafondVillage = 150 -- PROVISOIRE
-- Biomes : falaises de collision à 60, îles célestes du biome 9 vers 43-60, nuages d'orage du biome 7 vers 140-170
-- (décor sans collision, traversable).
Espace.PlafondBiomes = 120 -- PROVISOIRE

-- Hauteur des murs invisibles (village, flancs des 12 biomes, fond du biome 12).
Espace.HauteurMurs = 400

-- Bords de la carte en Z (nord du village, fond du biome 12).
Espace.ZNord = Layout.VillageNorthZ
Espace.ZFin = Layout.EndZ

-- Plafond de vol (Y absolu) à une position donnée. Au-dessus, le vol est ramené vers le bas.
function Espace.plafond(pos: Vector3): number
	if Layout.biomeAt(pos) == 0 then
		return Espace.PlafondVillage
	end
	return Espace.PlafondBiomes
end

-- Demi-largeur (X) praticable à une position donnée (au-delà : mur invisible).
-- Village : 210 (mur à x = ±210) ; biomes : 100 (face intérieure des falaises).
function Espace.demiLargeur(pos: Vector3): number
	if Layout.biomeAt(pos) == 0 then
		return Layout.VillageSize.X / 2
	end
	return Layout.BiomeWidth / 2
end

-- Vrai si la position est dans le volume jouable (marge en studs vers l'intérieur), sol ou air, sous le plafond
-- des murs. Utilisé par la récupération (joueur coincé hors des limites).
function Espace.dedans(pos: Vector3, marge: number): boolean
	if pos.Y < Espace.SeuilChute or pos.Y > Espace.HauteurMurs then
		return false
	end
	if pos.Z > Espace.ZNord - marge or pos.Z < Espace.ZFin + marge then
		return false
	end
	return math.abs(pos.X) <= Espace.demiLargeur(pos) - marge
end

return Espace
