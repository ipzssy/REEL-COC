--!strict
-- Évolution du vortex à CHAQUE Rebirth (demande validée) : couleur, forme, particules et effets changent.
-- Stades 0 à 11 nommés ; au-delà, le stade Cosmique s'intensifie encore (échelle, vitesse, densité).
-- Valeurs PROVISOIRES (à ajuster après test visuel dans Studio).

export type Stage = {
	index: number,
	name: string,
	core: Color3, -- cœur lumineux / base des filaments
	edge: Color3, -- extrémité des filaments
	spark: Color3, -- étincelles
	strands: number, -- filaments en spirale (Beams)
	sparkRate: number, -- particules par seconde (avant réglages de qualité)
	spin: number, -- tours par seconde
	lightning: boolean, -- éclairs
	orbiters: number, -- orbes en orbite
	halo: boolean, -- couronne de lumière au sommet
	rainbow: boolean, -- filaments multicolores
	scale: number, -- facteur de taille global
	-- V319 (2026-12-19) : orbes lumineuses qui tournent DANS l'entonnoir (traînées = spirales magiques), dès le stade 0
	orbes: number, -- nombre d'orbes internes
	trainee: number, -- secondes de traînée (longueur des spirales)
	eclat: number, -- facteur de lumière (lumière du vortex, éclat des orbes)
}

local VortexStages = {}

local C = Color3.fromRGB
local NAMED: { { any } } = {
	-- nom, cœur, bord, étincelles, filaments, particules, éclairs, orbiteurs, couronne, arc-en-ciel
	{ "Améthyste", C(150, 70, 255), C(95, 55, 225), C(215, 195, 255), 3, 14, false, 0, false, false },
	{ "Azur", C(60, 190, 255), C(140, 110, 255), C(210, 250, 255), 3, 18, false, 0, false, false },
	{ "Solaire", C(255, 190, 40), C(255, 110, 30), C(255, 250, 200), 4, 22, false, 0, false, false },
	{ "Émeraude", C(40, 230, 140), C(20, 170, 230), C(210, 255, 220), 4, 26, true, 0, false, false },
	{ "Écarlate", C(255, 70, 40), C(255, 170, 40), C(255, 230, 160), 5, 30, true, 0, false, false },
	{ "Glacier", C(170, 235, 255), C(80, 150, 255), C(255, 255, 255), 5, 34, true, 3, false, false },
	{ "Abysses", C(90, 60, 255), C(255, 60, 200), C(220, 200, 255), 6, 38, true, 4, false, false },
	{ "Aurore", C(60, 255, 170), C(200, 80, 255), C(230, 255, 240), 6, 42, true, 4, true, false },
	{ "Tempête", C(255, 240, 80), C(60, 140, 255), C(255, 255, 220), 7, 46, true, 4, true, false },
	-- CQ V5 : Céleste n'est plus « blanc » (illisible, masquait les dragons) : or chaud -> rose aurore
	{ "Céleste", C(255, 185, 70), C(255, 115, 170), C(255, 220, 150), 7, 50, true, 6, true, false },
	{ "Néant", C(60, 20, 110), C(170, 60, 255), C(255, 255, 255), 8, 54, true, 6, true, false },
	{ "Cosmique", C(255, 90, 200), C(90, 200, 255), C(255, 255, 255), 8, 60, true, 8, true, true },
}
VortexStages.Count = #NAMED

function VortexStages.forRebirths(rebirths: number): Stage
	local r = math.max(0, math.floor(rebirths))
	local i = math.min(r, #NAMED - 1)
	local d = NAMED[i + 1]
	local extra = math.max(0, r - (#NAMED - 1)) -- au-delà du dernier stade : intensification continue
	return {
		index = r,
		name = d[1],
		core = d[2],
		edge = d[3],
		spark = d[4],
		strands = d[5],
		sparkRate = d[6] + math.min(extra, 20) * 2,
		spin = 0.35 + i * 0.04 + math.min(extra, 20) * 0.01,
		lightning = d[7],
		orbiters = d[8],
		halo = d[9],
		rainbow = d[10],
		scale = 1 + math.min(r, 30) * 0.035,
		-- V319 : chaque Renaissance ajoute des orbes, allonge les spirales et intensifie la lumière (PROVISOIRE)
		orbes = 6 + 2 * i + math.min(extra, 6),
		trainee = 0.9 + 0.06 * i + math.min(extra, 10) * 0.01, -- validé à l'image : 0,9 s au stade 0
		eclat = 1 + 0.08 * i + math.min(extra, 10) * 0.02,
	}
end

return VortexStages
