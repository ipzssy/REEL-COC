--!strict
-- Formules économiques PURES (aucune dépendance Roblox) : testées avec Lune (tests/economy.spec.luau).
-- Le serveur est la seule autorité qui les appelle pour créditer de l'argent.

local Economy = {}

export type DragonInstance = {
	species: string,
	level: number,
	sizeMult: number, -- multiplicateur de puissance lié à la taille de l'œuf
	mutation: string,
	power: number,
}

export type Context = {
	rarityMult: number,
	mutationMult: number,
	baseProduction: number,
	sellUpgradeLevel: number,
	sellPerLevel: number,
	rebirths: number,
	rebirthPerLevel: number,
	friendBonus: number, -- 0..0.15
	boostMult: number, -- boosts actifs (achats, événements), 1 par défaut
	indexBonus: number, -- bonus permanent d'Index, 0 par défaut
}

-- Valeur d'UNE orbe rapportée par un dragon (en pièces), AVEC ses décimales.
-- CQ final phase 1 : plus d'arrondi ici (il écrasait la taille chez les petites raretés : Moyen et Demi-grand
-- valaient tous deux ×1,17 chez un Commun, Gros ×1,67 au lieu de ×1,8). Seul le crédit versé au joueur est arrondi
-- (HarvestService.sellRaw, qui garde le reste pour la vente suivante).
function Economy.orbValue(dragon: DragonInstance, ctx: Context): number
	local powerFactor = 1 + dragon.power / 100
	local levelFactor = 1 + (dragon.level - 1) * 0.12
	local value = ctx.baseProduction
		* ctx.rarityMult
		* ctx.mutationMult
		* dragon.sizeMult
		* powerFactor
		* levelFactor
		* (1 + ctx.sellUpgradeLevel * ctx.sellPerLevel)
		* (1 + ctx.rebirths * ctx.rebirthPerLevel)
		* (1 + ctx.friendBonus)
		* (1 + ctx.indexBonus)
		* ctx.boostMult
	return value
end

-- Durée d'un aller-retour vortex (secondes).
function Economy.tripSeconds(
	baseTrip: number,
	dragonSpeed: number,
	referenceSpeed: number,
	isNight: boolean,
	nightMult: number
): number
	local t = baseTrip * referenceSpeed / math.max(1, dragonSpeed)
	if isNight then
		t /= nightMult
	end
	return math.max(1.5, t)
end

-- Prix du n-ième emplacement de production (n = numéro de l'emplacement, 1-based).
function Economy.slotPrice(
	n: number,
	startingSlots: number,
	base: number,
	growth: number,
	rebirths: number,
	rebirthIncrease: number
): number
	if n <= startingSlots then
		return 0
	end
	local raw = base * growth ^ (n - startingSlots - 1)
	return math.floor(raw * (1 + rebirths * rebirthIncrease))
end

function Economy.upgradeCost(base: number, growth: number, level: number): number
	return math.floor(base * growth ^ level)
end

-- Phase 6 : amélioration individuelle d'un dragon. index = niveaux déjà achetés (Level : niveau − 1).
function Economy.dragonUpgradeCost(
	base: number,
	growth: number,
	index: number,
	rarityMult: number,
	sizeMult: number
): number
	return math.floor(base * rarityMult * sizeMult * growth ^ index + 0.5)
end

-- Vitesse de vol effective d'un dragon (nourrit tripSeconds).
function Economy.dragonSpeed(baseSpeed: number, speedLevel: number, perLevel: number): number
	return baseSpeed * (1 + speedLevel * perLevel)
end

-- Emplacements de production débloqués exigés pour la prochaine Renaissance.
function Economy.rebirthRequiredSlots(rebirths: number, base: number, per: number, maxSlots: number): number
	return math.min(maxSlots, base + rebirths * per)
end

-- Coût de la Renaissance r (r = Renaissances déjà faites). Le multiplicateur d'un palier au suivant décroît de
-- `growth` vers `minGrowth` (facteur `decay` par palier) : début rapide, pas de mur exponentiel au-delà de R10.
-- Sans minGrowth/decay : croissance constante (ancienne formule).
function Economy.rebirthCost(rebirths: number, base: number, growth: number, minGrowth: number?, decay: number?): number
	local g0, gMin, k = growth, minGrowth or growth, decay or 1
	local cost = base
	for i = 0, math.min(rebirths, 100_000) - 1 do
		cost *= gMin + (g0 - gMin) * k ^ i
	end
	return math.floor(cost)
end

-- Bonus d'amis : +5 % par ami présent, plafonné.
function Economy.friendBonus(friendCount: number, perFriend: number, maxBonus: number): number
	return math.min(maxBonus, math.max(0, friendCount) * perFriend)
end

-- Vitesse de marche en portant un œuf : la force compense le poids.
function Economy.carrySpeedFactor(
	eggWeightKg: number,
	strength: number,
	penaltyPerKg: number,
	minFactor: number
): number
	local excess = math.max(0, eggWeightKg - strength * 0.5)
	return math.max(minFactor, 1 - excess * penaltyPerKg)
end

-- CQ V5 (F4) : ralentissement minimal d'un œuf selon sa taille, réduit par la force (niveau 0..maxLevel) sans
-- jamais descendre sous (1 − relief) × sa valeur. Le facteur final ne dépasse jamais 1 − ce minimum.
function Economy.carryFloor(floor: number, strengthLevel: number, maxLevel: number, relief: number): number
	local f = math.clamp(strengthLevel / math.max(1, maxLevel), 0, 1)
	return floor * (1 - relief * f)
end

function Economy.carrySpeedFactorF(
	eggWeightKg: number,
	strength: number,
	penaltyPerKg: number,
	minFactor: number,
	floor: number,
	strengthLevel: number,
	maxLevel: number,
	relief: number
): number
	local base = Economy.carrySpeedFactor(eggWeightKg, strength, penaltyPerKg, minFactor)
	return math.min(base, 1 - Economy.carryFloor(floor, strengthLevel, maxLevel, relief))
end

-- Vitesse d'un gardien dans son biome, selon le profil d'équilibrage actif.
function Economy.guardianSpeed(baseSpeed: number, perBiome: number, biome: number): number
	return baseSpeed + perBiome * (biome - 1)
end

local SUFFIXES = {
	"",
	"K",
	"M",
	"B",
	"T",
	"Qa",
	"Qi",
	"Sx",
	"Sp",
	"Oc",
	"No",
	"Dc",
	"Ud",
	"Dd",
	"Td",
	"Qad",
	"Qid",
	"Sxd",
	"Spd",
	"Ocd",
	"Nod",
	"Vg",
}

-- Affichage compact : 1234 -> "1.23K".
-- « 53,5 K » : même valeur que Economy.format, écrite à la française (écrans, messages du serveur, panneaux du village)
function Economy.texte(n: number): string
	local s = Economy.format(n)
	local nombre, suffixe = string.match(s, "^([%-%d%.]+)(%u.*)$") -- majuscule : « 1,23e70 » reste collé
	return (string.gsub(if nombre and suffixe then nombre .. " " .. suffixe else s, "%.", ","))
end

function Economy.format(n: number): string
	if n ~= n then
		return "0"
	end
	local neg = n < 0
	n = math.abs(n)
	if n == math.huge then
		return if neg then "-∞" else "∞"
	end
	if n >= 1e66 then -- au-delà de Vg : notation scientifique (jamais de %d sur un très grand nombre)
		local e = math.floor(math.log10(n))
		local m = n / 10 ^ e
		if m >= 9.995 then
			m, e = 1, e + 1
		end
		return string.format("%s%.2fe%d", if neg then "-" else "", m, e)
	end
	-- palier calculé d'un coup (des divisions répétées par 1000 accumulent l'erreur : 1e33 -> « 999No »)
	local i = 1
	if n >= 1000 then
		i = math.min(#SUFFIXES, math.floor(math.log10(n) / 3 + 1e-9) + 1)
		n /= 10 ^ (3 * (i - 1))
	end
	local s
	if i == 1 then
		s = tostring(math.floor(n))
	elseif n >= 100 then
		s = string.format("%d%s", math.floor(n), SUFFIXES[i])
	elseif n >= 10 then
		s = string.format("%.1f%s", math.floor(n * 10) / 10, SUFFIXES[i])
	else
		s = string.format("%.2f%s", math.floor(n * 100) / 100, SUFFIXES[i])
	end
	return if neg then "-" .. s else s
end

return Economy
