--!strict
-- Phase 7 : rôles des dragons (logique pure, tests/dragonroles.spec.luau).
-- Un dragon a UN SEUL rôle à la fois : producteur (slot), compagnon (role = "companion") ou monture (role = "mount"),
-- ou aucun (réserve). Aucune duplication possible : changer de rôle libère toujours l'ancien.
local DragonRoles = {}

export type DragonIn = { species: string, slot: number?, role: string?, [string]: any }
export type Saddle = {
	id: string,
	name: string,
	price: number,
	speed: number,
	strength: number,
	glide: boolean,
	archetypes: { string },
}

function DragonRoles.roleOf(d: DragonIn): string
	if d.slot then
		return "producer"
	end
	if d.role == "companion" or d.role == "mount" then
		return d.role :: string
	end
	return "none"
end

-- Change le rôle (companion | mount | none). Renvoie (ok, raison). Les contrôles de selle sont faits par canRide.
function DragonRoles.setRole(
	dragons: { [string]: DragonIn },
	uid: string,
	role: string,
	maxCompanions: number
): (boolean, string?)
	local d = dragons[uid]
	if not d then
		return false, "Dragon introuvable"
	end
	if role == "none" then
		d.role = nil
		return true, nil
	end
	if role == "companion" then
		if d.role == "companion" then
			return true, nil
		end
		local n = 0
		for other, o in dragons do
			if other ~= uid and not o.slot and o.role == "companion" then
				n += 1
				if o.species == d.species then
					return false, "Un compagnon de cette espèce t'accompagne déjà"
				end
			end
		end
		if n >= maxCompanions then
			return false, "Tu as déjà " .. maxCompanions .. " compagnons"
		end
	elseif role == "mount" then
		for _, o in dragons do
			if o.role == "mount" then
				o.role = nil -- une seule monture : l'ancienne retourne en réserve
			end
		end
	else
		return false, "Rôle inconnu"
	end
	d.slot = nil -- quitte la production : jamais deux rôles
	d.role = role
	return true, nil
end

-- Selle compatible avec ce type de corps ?
function DragonRoles.fits(saddle: Saddle, archetype: string): boolean
	for _, a in saddle.archetypes do
		if a == "*" or a == archetype then
			return true
		end
	end
	return false
end

function DragonRoles.canRide(rideable: boolean, archetype: string, saddle: Saddle?): (boolean, string?)
	if not rideable then
		return false, "Ce dragon est trop petit ou trop léger pour être monté"
	end
	if not saddle then
		return false, "Il te faut une selle"
	end
	if not DragonRoles.fits(saddle, archetype) then
		return false, "Cette selle n'est pas compatible avec ce dragon"
	end
	return true, nil
end

-- Vitesse du joueur (hors poids de l'œuf). carrying : le bonus de monture est réduit avec un œuf en main.
-- La vitesse à dos de dragon ne dépasse jamais maxSpeed, mais une monture ne ralentit jamais un joueur rapide.
function DragonRoles.rideSpeed(
	base: number,
	mountSpeed: number,
	carrying: boolean,
	carryFactor: number,
	maxSpeed: number
): number
	local bonus = mountSpeed * (if carrying then carryFactor else 1)
	return math.max(base, math.min(base * (1 + bonus), maxSpeed))
end

-- Bonus d'un compagnon. stat : strength | speed | luck (selon le type de corps) ; valeur selon rareté et mutation.
function DragonRoles.companionValue(
	rarityRank: number,
	mutationRank: number,
	config: { Base: number, PerRarity: number, PerMutation: number }
): number
	return config.Base + config.PerRarity * rarityRank + config.PerMutation * mutationRank
end

-- Total des compagnons, plafonné par statistique. Une même espèce ne compte qu'une fois (meilleure valeur).
function DragonRoles.companionTotals(
	list: { { species: string, stat: string, value: number } },
	cap: number,
	maxCompanions: number
): { strength: number, speed: number, luck: number }
	local best: { [string]: { stat: string, value: number } } = {}
	for i = 1, math.min(#list, maxCompanions) do
		local c = list[i]
		local b = best[c.species]
		if not b or c.value > b.value then
			best[c.species] = { stat = c.stat, value = c.value }
		end
	end
	local t = { strength = 0, speed = 0, luck = 0 } :: { [string]: number }
	for _, c in best do
		if t[c.stat] then
			t[c.stat] = math.min(cap, t[c.stat] + c.value)
		end
	end
	return t :: any
end

-- Hauteur du dos de la monture (studs) selon le type de corps et la taille du dragon (même calcul serveur et client).
function DragonRoles.mountSeat(
	archetype: string,
	size: string,
	config: { DefaultSeat: number, Seat: { [string]: number }, SizeFactor: { [string]: number } }
): number
	return (config.Seat[archetype] or config.DefaultSeat) * (config.SizeFactor[size] or 1)
end

-- Hauteur du centre du personnage au-dessus du sol (un personnage R6 a ses jambes de 2 studs en plus de HipHeight).
function DragonRoles.rootHeight(hip: number, rootSize: number, r6: boolean): number
	return hip + rootSize / 2 + (if r6 then 2 else 0)
end

-- HipHeight d'un cavalier : le bassin repose sur la selle, à la hauteur du dos.
function DragonRoles.riderHip(seat: number, r6: boolean): number
	return seat + 0.35 - (if r6 then 2 else 0)
end

return DragonRoles
