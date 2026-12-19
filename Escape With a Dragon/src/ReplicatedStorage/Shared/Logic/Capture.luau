--!strict
-- V324 (brief §15-16) : règles PURES du nouveau système de capture (aucune API Roblox, nombres seulement).
-- Serveur : Services/EggService (mesures, rayons, œuf au sol, gardien qui le récupère). Client : Controllers/GuardianFx
-- (recul, affichage de la poursuite). Tests : tests/capture.spec.luau. Réglages : Config/Capture.
--
-- Règles :
-- 1. Rattrapé : l'œuf tombe à l'endroit de l'impact, ramené dans le couloir du biome (loin des murs, jamais au
--    village, jamais au-delà du fond) puis sur le premier sol valide parmi : le point ramené, la moitié du chemin
--    vers le centre, le centre du chemin. Aucun sol valide : l'œuf retourne directement à son nid.
-- 2. Un œuf au sol n'a qu'UN état à la fois : "sol" (reprenable), "gardien" (emporté), "fini" (repris ou rendu).
--    Seul l'état "sol" permet une prise (joueur ou gardien) : jamais de double prise ni de duplication.
-- 3. Protection : après un impact, aucun nouvel impact pendant Capture.ProtectionSecondes.
-- 4. Priorité : pendant PrioriteVoleurSecondes, seul le joueur rattrapé peut reprendre l'œuf.
-- 5. Affichage de la poursuite (client) : UN SEUL état serveur, l'attribut joueur « Poursuite » (biome du gardien
--    qui le poursuit). Alerte, jauge, musique et effets ne vivent que si cet état existe ET que le joueur porte un
--    œuf hors de la zone sûre ; dans tous les autres cas, tout est remis à zéro (idempotent, aucun événement à rater).

local Capture = {}

export type Limites = {
	demiLargeur: number, -- demi-largeur du couloir à cet endroit
	zEntree: number, -- entrée de la zone sauvage (au-delà : village)
	zFin: number, -- fond du dernier biome
	margeMurs: number,
	margeVillage: number,
	margeFond: number,
}
export type Point2 = { x: number, z: number }
export type EtatOeuf = "sol" | "gardien" | "fini"
export type OeufSol = { etat: EtatOeuf, voleurId: number, tombeA: number }

-- Point ramené dans les limites jouables (couloir, zone sauvage).
function Capture.ramener(x: number, z: number, lim: Limites): Point2
	local hx = math.max(0, lim.demiLargeur - lim.margeMurs)
	local zMax = lim.zEntree - lim.margeVillage
	local zMin = lim.zFin + lim.margeFond
	return { x = math.clamp(x, -hx, hx), z = math.clamp(z, math.min(zMin, zMax), zMax) }
end

-- Candidats de chute, du plus fidèle à l'impact au plus sûr (centre du chemin).
function Capture.candidats(x: number, z: number, lim: Limites): { Point2 }
	local p = Capture.ramener(x, z, lim)
	local list = { p }
	if math.abs(p.x) > 0.5 then
		table.insert(list, { x = p.x * 0.5, z = p.z })
		table.insert(list, { x = 0, z = p.z })
	end
	return list
end

-- Sol valide pour un œuf : trouvé, au-dessus du seuil de chute, pas sur un décor haut (toit, arche).
function Capture.solValide(ySol: number?, seuil: number, hauteurMax: number): boolean
	return ySol ~= nil and ySol > seuil and ySol <= hauteurMax
end

-- Premier candidat dont le sol est valide (`sols[i]` : hauteur du sol sous candidats[i], nil = vide). nil : aucun.
-- `reference` (facultatif) : hauteur du sol au centre du chemin ; un appui plus de `ecartMax` au-dessus ou au-dessous
-- (sommet d'un rocher, d'un arbre, fond d'un trou) n'est pas accessible.
function Capture.choisir(
	sols: { number? },
	n: number,
	seuil: number,
	hauteurMax: number,
	reference: number?,
	ecartMax: number?
): number?
	for i = 1, n do
		local y = sols[i]
		if Capture.solValide(y, seuil, hauteurMax) then
			if reference == nil or ecartMax == nil or math.abs((y :: number) - reference) <= ecartMax then
				return i
			end
		end
	end
	return nil
end

-- Peut-il être rattrapé maintenant ? (protection après un impact)
function Capture.capturable(maintenant: number, protegeJusqua: number?): boolean
	return protegeJusqua == nil or maintenant >= protegeJusqua
end

-- Reprise d'un œuf au sol par un joueur. Renvoie (autorisé, raison du refus).
function Capture.peutReprendre(
	maintenant: number,
	oeuf: OeufSol,
	joueurId: number,
	porteDeja: boolean,
	etourdiJusqua: number,
	distance: number,
	portee: number,
	priorite: number
): (boolean, string?)
	if oeuf.etat ~= "sol" then
		return false, "plus_au_sol"
	end
	if porteDeja then
		return false, "porte_deja"
	end
	if maintenant < etourdiJusqua then
		return false, "etourdi"
	end
	if distance > portee then
		return false, "trop_loin"
	end
	if joueurId ~= oeuf.voleurId and maintenant - oeuf.tombeA < priorite then
		return false, "priorite"
	end
	return true, nil
end

-- Le gardien ramasse l'œuf : état "sol" et à portée de son corps (distance horizontale au centre).
function Capture.gardienAtteint(oeuf: OeufSol, distance: number, demiLongueur: number, portee: number): boolean
	return oeuf.etat == "sol" and distance <= demiLongueur + portee
end

-- Un œuf resté au sol trop longtemps (gardien occupé ou bloqué) retourne seul à son nid.
function Capture.expire(maintenant: number, oeuf: OeufSol, dureeMax: number): boolean
	return oeuf.etat == "sol" and maintenant - oeuf.tombeA >= dureeMax
end

-- Direction horizontale du recul : du gardien vers le joueur (unitaire). Confondus : vers le village (+Z).
function Capture.directionRecul(gx: number, gz: number, px: number, pz: number): (number, number)
	local dx, dz = px - gx, pz - gz
	local n = math.sqrt(dx * dx + dz * dz)
	if n < 1e-3 then
		return 0, 1
	end
	return dx / n, dz / n
end

-- Affichage de la poursuite côté client (règle 5).
function Capture.poursuiteActive(poursuite: any, porte: boolean, securise: boolean): boolean
	return poursuite ~= nil and poursuite ~= false and porte and not securise
end

-- État serveur de poursuite d'un joueur : biome du gardien qui le cible, nil sinon. `cibles` : liste
-- { joueur, biome } des gardiens en chasse. Le porteur en zone sûre n'est jamais « poursuivi ».
function Capture.etatPoursuite(
	joueur: any,
	cibles: { { joueur: any, biome: number } },
	porte: boolean,
	securise: boolean
): number?
	if not porte or securise then
		return nil
	end
	for _, c in cibles do
		if c.joueur == joueur then
			return c.biome
		end
	end
	return nil
end

return Capture
