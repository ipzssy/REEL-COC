--!strict
-- Phase 9, lot 3 (CQ V2 : « éclaircir les biomes 2, 4, 10 et 11 ») : compensation d'exposition propre à chaque biome,
-- appliquée localement par le client (Controllers/BiomeLightFx). Fondu sur `Blend` studs de part et d'autre de chaque
-- frontière, comme le décor des transitions : aucune coupure, aucune téléportation. Logique pure, testée.
-- Valeurs PROVISOIRES (à confirmer au contrôle qualité en jeu).

local BiomeLight = {}

-- index 0 = village ; 1..12 = biomes. Exposition en EV (Lighting.ExposureCompensation).
BiomeLight.Exposure = {
	[0] = 0,
	0, -- 1 Prairie
	0.25, -- 2 Forêt (canopée dense)
	0, -- 3 Désert
	0.35, -- 4 Marais
	0, -- 5 Glaces (déjà très clair)
	0.1, -- 6 Volcan
	0.1, -- 7 Foudre
	0.1, -- 8 Cristaux
	-0.18, -- 9 Céleste (lot 23 : sol, nuages et colonnes blancs, brûlés en plein jour)
	0.55, -- 10 Terres corrompues (lot 24 : à 0,35, sol presque noir la nuit)
	0.45, -- 11 Néant
	0.15, -- 12 Primordial
}
BiomeLight.Blend = 60 -- studs : moitié de la zone de transition de chaque côté de la frontière

-- Exposition à la profondeur `d` (studs au-delà de l'entrée de la zone sauvage, négatif = village).
function BiomeLight.at(d: number, biomeLength: number, count: number): number
	local E = BiomeLight.Exposure
	if d <= -BiomeLight.Blend then
		return E[0]
	end
	-- frontière la plus proche (0 = entrée, k = entre les biomes k et k+1)
	local k = math.clamp(math.floor(d / biomeLength + 0.5), 0, count)
	local edge = k * biomeLength
	local before = E[k] or E[count]
	local after = E[math.min(k + 1, count)] or E[count]
	if k == count then
		after = before
	end
	local u = math.clamp((d - edge) / (2 * BiomeLight.Blend) + 0.5, 0, 1)
	u = u * u * (3 - 2 * u) -- lissage
	return before + (after - before) * u
end

return BiomeLight
