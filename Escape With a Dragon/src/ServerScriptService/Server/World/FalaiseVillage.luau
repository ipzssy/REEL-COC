--!strict
-- Audit avant lancement (F65). Le relief sculpté du biome 1 s'arrête net sur la limite du village (z = -200) : vu du
-- village, on voyait sa tranche vide, en rubans verts dans le ciel. Une falaise naturelle la recouvre, côté village, de
-- part et d'autre de l'entrée sauvage (rien dans le couloir de jeu, |x| < 97).
-- Module PUR (aucun service Roblox) : tests/falaise.spec.luau ; WorldAmbience.falaise() l'écrit dans le Terrain.

local Falaise = {}

-- hauteur (studs) de la tranche du relief du biome 1 (remis à l'endroit), mesurée tous les 15 studs, |x| de 60 à 420 ;
-- à l'est, le creux de 100 à 160 est la clairière du sanctuaire : on l'aperçoit depuis le village
local DEBUT, PAS = 60, 15
Falaise.Tranche = {
	est = { 0, 0, 0, 1, 2, 4, 18, 39, 59, 52, 51, 50, 50, 50, 51, 51, 52, 59, 60, 61, 61, 60, 60, 60, 60 },
	ouest = { 0, 0, 0, 4, 14, 46, 60, 60, 60, 60, 61, 61, 62, 61, 61, 69, 69, 70, 70, 70, 69, 69, 68, 64, 61 },
}
Falaise.Interieur = 97 -- le couloir de jeu et l'arche restent libres
Falaise.Exterieur = 480 -- la falaise redescend au-delà du relief (|x| > 420)
Falaise.Avancee = 28 -- avancée maximale de la falaise vers le village (studs)
-- Lot 24 : la falaise entrait de 8 studs dans le biome 1 ; vue de là, sa butte d'herbe réaliste passait devant la pelouse et
-- les rochers à facettes. Son dos s'arrête maintenant 2 studs après la limite, derrière les rochers de Monde9Complements.
Falaise.Recul = 2

local function doux(t: number): number
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

-- hauteur mesurée de la tranche à cacher, en x (signé : est > 0)
function Falaise.tranche(x: number): number
	local l = if x > 0 then Falaise.Tranche.est else Falaise.Tranche.ouest
	local u = (math.abs(x) - DEBUT) / PAS + 1
	if u <= 1 then
		return l[1]
	elseif u >= #l then
		return l[#l]
	end
	local i = math.floor(u)
	return l[i] + (l[i + 1] - l[i]) * (u - i)
end

-- hauteur de la falaise en x : toujours un peu plus haute que la tranche, crête irrégulière
function Falaise.hauteur(x: number): number
	local a = math.abs(x)
	if a <= Falaise.Interieur or a >= Falaise.Exterieur then
		return 0
	end
	local t = Falaise.tranche(x)
	local h = if t > 0 then t + 2 + 3.5 * math.max(0, 0.5 + math.noise(x / 19, 4.2)) else 0
	-- butte herbeuse au pied : elle ferme la fente par laquelle on voyait la mer, au bord du couloir
	h = math.max(h, 6 * doux((a - Falaise.Interieur) / 8))
	return h * doux((Falaise.Exterieur - a) / 55)
end

-- avancée de la paroi vers le village, à la hauteur y : ressauts, contreforts, éboulis au pied, arête arrondie
function Falaise.epaisseur(x: number, y: number, h: number): number
	local a = math.abs(x)
	local f = math.clamp(y / math.max(h, 1), 0, 1)
	local u = f * 4 + 0.9 * math.noise(x / 47, 1.7)
	local marche = math.floor(u) + math.clamp((u - math.floor(u) - 0.65) / 0.35, 0, 1)
	local e = 17 - 2.7 * marche + 9 * math.noise(x / 31, y / 37, 3.3) + 4 * math.noise(x / 11, y / 13, 8.1)
	e += 5 * math.clamp(1 - y / 10, 0, 1) ^ 2
	e -= 5 * math.clamp((y - (h - 8)) / 8, 0, 1) ^ 2
	return math.clamp(e, 4, Falaise.Avancee - 4) * (0.35 + 0.65 * doux((a - Falaise.Interieur) / 22))
end

-- part de roche (0 à 1) au point (x, y) à d studs devant la limite (d < 0 : côté biome). Résolution de 4 studs.
function Falaise.occupation(x: number, y: number, d: number): number
	local h = Falaise.hauteur(x)
	if h <= 0 then
		return 0
	end
	return math.clamp((Falaise.epaisseur(x, y, h) - d) / 4 + 0.5, 0, 1)
		* math.clamp((d + Falaise.Recul) / 4 + 0.5, 0, 1)
		* math.clamp((h - y) / 4 + 0.5, 0, 1)
end

function Falaise.matiere(x: number, y: number): string
	local h = Falaise.hauteur(x)
	if y > h - 5 or y < 3 then
		return "Grass"
	elseif math.noise(x / 40, y / 9, 5.5) > 0.18 then
		return "Slate"
	end
	return "Rock"
end

return Falaise
