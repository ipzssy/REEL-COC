--!strict
-- Audit avant lancement (F2, F66) : chemin de lumière en plusieurs tronçons, qui ne traverse ni mur ni arbre.
-- Logique PURE (aucune API Roblox), testée par tests/cheminlumiere.spec.luau ; affichée par Controllers/IntroFx et
-- UI/Tutoriel. Les points de passage ont été vérifiés par lancers de rayons dans les quatre bases (2026-12-22).

local CheminLumiere = {}

export type P = { x: number, z: number }
-- (x local, z local) d'une base -> position du monde
export type Monde = (number, number) -> P

-- Points d'une base, en local (sortie sur -Z)
CheminLumiere.Porte = { x = 0, z = -30 }
CheminLumiere.Dehors = { x = 0, z = -46 }
-- contournement du collecteur, au milieu de la cour, pour rejoindre la piste d'entraînement
CheminLumiere.VersPiste = { { x = -8, z = -8 }, { x = -8, z = -4 } }
-- Village (coordonnées du monde ; x est multiplié par le côté de la base : -1 à gauche, +1 à droite)
CheminLumiere.AlleeNord = { x = 52, z = -102 } -- bases 3 et 4 : évite l'arbre de la place
CheminLumiere.Route = { x = 24, z = -150 }
CheminLumiere.Portail = { x = 0, z = -196 }
CheminLumiere.Prairie = { x = 0, z = -232 }

local function d2(a: P, b: P): number
	return (a.x - b.x) ^ 2 + (a.z - b.z) ^ 2
end

-- Sortie de la base jusqu'à la prairie (biome 1)
function CheminLumiere.sortie(monde: Monde): { P }
	local dehors = monde(CheminLumiere.Dehors.x, CheminLumiere.Dehors.z)
	local cote = if dehors.x < 0 then -1 else 1
	local l = { monde(CheminLumiere.Porte.x, CheminLumiere.Porte.z), dehors }
	if dehors.z > -45 then -- bases du nord : elles longent d'abord la place
		table.insert(l, { x = cote * CheminLumiere.AlleeNord.x, z = CheminLumiere.AlleeNord.z })
	end
	table.insert(l, { x = cote * CheminLumiere.Route.x, z = CheminLumiere.Route.z })
	table.insert(l, table.clone(CheminLumiere.Portail))
	table.insert(l, table.clone(CheminLumiere.Prairie))
	return l
end

-- De la base au nid : l'allée centrale jusqu'à hauteur du nid, puis droit dessus
function CheminLumiere.versNid(monde: Monde, nid: P): { P }
	local l = CheminLumiere.sortie(monde)
	if nid.z < CheminLumiere.Prairie.z - 60 then
		table.insert(l, { x = 0, z = nid.z + 24 })
	end
	table.insert(l, nid)
	return l
end

-- Du monde sauvage à un point de la base (couveuse, piste…) ; `dedans` : points de passage dans la cour
function CheminLumiere.versBase(monde: Monde, cible: P, dedans: { P }?): { P }
	local aller = CheminLumiere.sortie(monde)
	local l: { P } = {}
	for i = #aller, 1, -1 do
		table.insert(l, aller[i])
	end
	if dedans then
		for _, p in dedans do
			table.insert(l, monde(p.x, p.z))
		end
	end
	table.insert(l, cible)
	return l
end

-- Le reste du chemin depuis la position du joueur : tronçon le plus proche, puis les points suivants. Les points déjà
-- atteints (à moins de `rayon`) sont retirés : rien ne brille derrière le joueur.
function CheminLumiere.reste(chemin: { P }, pos: P, rayon: number): { P }
	local n = #chemin
	if n == 0 then
		return {}
	end
	local suivant, mieux = n, math.huge
	for i = 1, n - 1 do
		local a, b = chemin[i], chemin[i + 1]
		local dx, dz = b.x - a.x, b.z - a.z
		local l2 = dx * dx + dz * dz
		local t = if l2 > 0 then math.clamp(((pos.x - a.x) * dx + (pos.z - a.z) * dz) / l2, 0, 1) else 0
		local d = d2(pos, { x = a.x + dx * t, z = a.z + dz * t })
		if d <= mieux + 1e-6 then
			mieux, suivant = d, i + 1
		end
	end
	-- avant le début du chemin (au fond de la base) : on passe d'abord par le premier point
	if n >= 2 and suivant == 2 and d2(pos, chemin[1]) > rayon * rayon then
		local a, b = chemin[1], chemin[2]
		if (pos.x - a.x) * (b.x - a.x) + (pos.z - a.z) * (b.z - a.z) < 0 then
			suivant = 1
		end
	end
	local out: { P } = {}
	for i = suivant, n do
		if i == n or #out > 0 or d2(pos, chemin[i]) > rayon * rayon then
			table.insert(out, chemin[i])
		end
	end
	return out
end

-- Point à la distance `s` le long d'une suite de points qui commence au joueur ; renvoie aussi la direction.
function CheminLumiere.point(pos: P, reste: { P }, s: number): (P?, number, number)
	local a = pos
	for _, b in reste do
		local dx, dz = b.x - a.x, b.z - a.z
		local l = math.sqrt(dx * dx + dz * dz)
		if s <= l and l > 1e-6 then
			local t = s / l
			return { x = a.x + dx * t, z = a.z + dz * t }, dx / l, dz / l
		end
		s -= l
		a = b
	end
	return nil, 0, 0
end

return CheminLumiere
