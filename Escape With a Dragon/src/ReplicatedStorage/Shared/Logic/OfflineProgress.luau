--!strict
-- Progression hors connexion. PUR, testé avec Lune.
-- Aucun serveur ne tourne pour un joueur absent : on rejoue mathématiquement l'absence
-- à partir de l'horodatage SERVEUR de la dernière sauvegarde (jamais d'heure client).

local OfflineProgress = {}

export type Input = {
	lastSeen: number, -- os.time() serveur à la dernière sauvegarde
	now: number, -- os.time() serveur actuel
	maxSeconds: number,
	efficiency: number,
	orbsPerSecond: number, -- production cumulée des dragons (de jour)
	avgOrbValue: number,
	lizardOrbsPerSecond: number, -- capacité de transport cumulée des lézards
	collectorCapacity: number,
	collectorStart: number, -- orbes déjà en attente au départ
	effectiveSeconds: (number, number) -> number, -- prend en compte la nuit (x2)
}

export type Result = {
	elapsed: number, -- durée d'absence comptabilisée (après plafond)
	realElapsed: number, -- durée réelle (affichage)
	orbsProduced: number,
	orbsSold: number,
	moneyEarned: number,
	collectorEnd: number,
}

function OfflineProgress.compute(i: Input): Result
	local real = math.max(0, i.now - i.lastSeen) -- horloge reculée => 0, jamais négatif
	local elapsed = math.min(real, i.maxSeconds)
	local from = i.now - elapsed
	local eff = i.effectiveSeconds(from, i.now) * i.efficiency
	local produced = math.floor(i.orbsPerSecond * eff)
	-- les lézards ne sont pas accélérés par la nuit
	local transportable = math.floor(i.lizardOrbsPerSecond * elapsed * i.efficiency)
	local available = produced + i.collectorStart
	local sold = math.min(available, transportable)
	-- le plafond borne la production de l'absence, jamais les orbes déjà là : au départ, celles des habitats et en vol
	-- rejoignent le collecteur (100 ou 250 orbes) et une simple reconnexion les ramenait à 60, sans un mot
	local leftover = math.min(math.max(i.collectorCapacity, i.collectorStart - sold), available - sold)
	return {
		elapsed = elapsed,
		realElapsed = real,
		orbsProduced = produced,
		orbsSold = sold,
		moneyEarned = math.floor(sold * i.avgOrbValue),
		collectorEnd = leftover,
	}
end

return OfflineProgress
