--!strict
-- Phase 3 (famille prototype « Quadrupède ») : gestes de vie d'un dragon posé sur son perchoir.
-- Logique pure : les tirages aléatoires sont passés en paramètres (tests déterministes).
-- Un dragon ne joue que les gestes que son jeu d'animations possède ; la nuit, il peut s'endormir.

local ComportementDragon = {}

-- poids relatifs (PROVISOIRE, à régler en jeu) : surtout des gestes calmes, la joie reste rare
ComportementDragon.GESTES = {
	{ "Regard", 5 },
	{ "Baillement", 2 },
	{ "Secoue", 2 },
	{ "Toilettage", 3 },
	{ "Etirement", 2 },
	{ "Content", 1 },
	{ "Flaire", 3 }, -- lot 2
	{ "Gratte", 2 }, -- lot 2
} :: { { any } }
ComportementDragon.DELAI_MIN, ComportementDragon.DELAI_MAX = 7, 16 -- secondes entre deux gestes (PROVISOIRE)
ComportementDragon.CHANCE_SOMMEIL = 0.35 -- la nuit, part des dragons posés qui dorment (PROVISOIRE)

-- Lot 2 : le dragon salue son propriétaire qui s'approche (une fois par passage, pas en dormant)
ComportementDragon.RAYON_SALUT = 14 -- studs (PROVISOIRE)
ComportementDragon.PAUSE_SALUT = 25 -- secondes entre deux saluts d'un même dragon (PROVISOIRE)

-- Vrai si le dragon doit saluer : le propriétaire vient d'entrer dans le rayon (il était dehors au dernier contrôle),
-- le dragon est éveillé et n'a pas salué récemment.
function ComportementDragon.salue(
	dist: number,
	etaitLoin: boolean,
	dernier: number,
	maintenant: number,
	dort: boolean
): boolean
	return not dort
		and etaitLoin
		and dist <= ComportementDragon.RAYON_SALUT
		and maintenant - dernier >= ComportementDragon.PAUSE_SALUT
end

-- Geste suivant parmi ceux disponibles (nil si aucun) ; r dans [0, 1[. profil : multiplicateurs de poids propres
-- à la famille (Animations.Profils), facultatif.
function ComportementDragon.geste(dispo: { [string]: any }, r: number, profil: { [string]: number }?): string?
	local function poids(g: { any }): number
		return g[2] * (if profil then profil[g[1]] or 1 else 1)
	end
	local total = 0
	for _, g in ComportementDragon.GESTES do
		if dispo[g[1]] then
			total += poids(g)
		end
	end
	if total <= 0 then
		return nil
	end
	local x = r * total
	for _, g in ComportementDragon.GESTES do
		if dispo[g[1]] then
			x -= poids(g)
			if x < 0 then
				return g[1]
			end
		end
	end
	return nil
end

-- Délai avant le prochain geste ; r dans [0, 1[.
function ComportementDragon.delai(r: number): number
	return ComportementDragon.DELAI_MIN + r * (ComportementDragon.DELAI_MAX - ComportementDragon.DELAI_MIN)
end

-- Boucle de repos : « Sommeil » la nuit pour une partie des dragons (graine stable par dragon), sinon « Repos ».
function ComportementDragon.boucle(dispo: { [string]: any }, nuit: boolean, graine: number): string
	if nuit and dispo.Sommeil and (graine % 1) < ComportementDragon.CHANCE_SOMMEIL then
		return "Sommeil"
	end
	return "Repos"
end

return ComportementDragon
