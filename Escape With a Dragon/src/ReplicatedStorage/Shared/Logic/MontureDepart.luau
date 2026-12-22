--!strict
-- V253 suite (2026-12-18) : monture RAPIDE du dragon de départ. Logique pure (aucune API Roblox), testée par
-- tests/monturedepart.spec.luau ; utilisée par MountService (serveur), Donnees et l'écran Montures (client).
-- Valeurs PROVISOIRES : Config/Sensations.Monture.Depart. ÉCRIT, NON TESTÉ EN JEU.
--
-- Règles :
--  * Un joueur qui n'a choisi AUCUNE monture peut monter son dragon de départ (espèce GameConfig.StarterDragon) avec
--    le harnais d'apprenti gratuit : aucun bonus (vitesse 0, Force 0), vol à la vitesse de la selle la plus lente.
--  * Un joueur qui a une monture (rôle « mount ») la monte comme avant ; si cette monture EST le dragon de départ et
--    qu'aucune selle possédée ne lui va, le harnais d'apprenti la remplace.
--  * Le dragon de départ qui porte son joueur QUITTE son habitat (il ne produit pas) et y RETOURNE quand le joueur
--    descend : même habitat s'il est libre, sinon le premier habitat libre, sinon il attend dans « Mes dragons ».
--  * Rien n'est enregistré : le harnais n'existe pas dans la sauvegarde (aucune migration, rien de retiré).

local MontureDepart = {}

export type Dragon = { species: string, slot: number?, role: string?, [string]: any }
export type Selle = {
	id: string,
	name: string,
	price: number,
	speed: number,
	strength: number,
	glide: boolean,
	archetypes: { string },
}

local function avant(a: string, b: string?): boolean
	if not b then
		return true
	end
	local na, nb = tonumber(a), tonumber(b)
	if na and nb then
		return na < nb
	end
	return a < b
end

-- Le dragon de départ du joueur (espèce `depart`, plus petit numéro), nil s'il n'en a plus.
function MontureDepart.dragonDepart(dragons: { [string]: Dragon }, depart: string): string?
	local choix: string? = nil
	for uid, d in dragons do
		-- V324 : le dragon de départ porte le drapeau `depart` (Voltrave RARE éclos pendant l'introduction, ou
		-- Brindeflamme des anciens profils, marqué à l'arrivée) ; l'espèce seule reste acceptée (ancien comportement)
		if (d.depart == true or d.species == depart) and avant(uid, choix) then
			choix = uid
		end
	end
	return choix
end

-- Monture choisie (rôle « mount »), nil sinon.
function MontureDepart.monture(dragons: { [string]: Dragon }): string?
	for uid, d in dragons do
		if d.role == "mount" and not d.slot then
			return uid
		end
	end
	return nil
end

-- Le harnais d'apprenti ne va qu'au dragon de départ.
function MontureDepart.harnaisPour(espece: string, depart: string, actif: boolean): boolean
	return actif and espece == depart
end

export type Plan = {
	uid: string,
	harnais: boolean, -- vrai : harnais d'apprenti (aucun bonus), faux : selle équipée
	depart: boolean, -- vrai : monture de départ sans rôle (le dragon quitte son habitat le temps de la balade)
}

-- Quel dragon monter, avec quelle selle. selleVa(espece) : la selle équipée et possédée va-t-elle à cette espèce
-- (rideable + fits, calculé par l'appelant avec DragonRoles.canRide) ; raison(espece) : message de refus.
function MontureDepart.plan(
	dragons: { [string]: Dragon },
	depart: string,
	actif: boolean,
	selleVa: (string) -> boolean,
	raison: (string) -> string?
): (Plan?, string?)
	local uid = MontureDepart.monture(dragons)
	if uid then
		local d = dragons[uid]
		if selleVa(d.species) then
			return { uid = uid, harnais = false, depart = false }, nil
		elseif actif and d.depart == true or MontureDepart.harnaisPour(d.species, depart, actif) then
			return { uid = uid, harnais = true, depart = false }, nil
		end
		return nil, raison(d.species)
	end
	if not actif then
		return nil, "Choisis d'abord une monture : menu Dragons, onglet Montures"
	end
	local du = MontureDepart.dragonDepart(dragons, depart)
	if not du then
		return nil, "Choisis d'abord une monture : menu Dragons, onglet Montures"
	end
	-- dragon de départ : selle équipée si elle lui va (ex. Selle Royale), sinon harnais d'apprenti
	return { uid = du, harnais = not selleVa(dragons[du].species), depart = true }, nil
end

-- Habitat où revient le dragon de départ quand son joueur descend : le sien s'il est libre et ouvert, sinon le
-- premier libre, sinon nil (il attend dans « Mes dragons », rien n'est perdu).
function MontureDepart.retour(dragons: { [string]: Dragon }, uid: string, perchoir: number?, ouverts: number): number?
	local pris: { [number]: boolean } = {}
	for autre, d in dragons do
		if autre ~= uid and d.slot then
			pris[d.slot] = true
		end
	end
	if perchoir and perchoir <= ouverts and not pris[perchoir] then
		return perchoir
	end
	for i = 1, ouverts do
		if not pris[i] then
			return i
		end
	end
	return nil
end

return MontureDepart
