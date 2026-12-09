--!strict
-- Tirages pondérés (Roll des lézards, œufs, tailles, mutations). PUR, testé avec Lune.
-- Le générateur est injecté (Random.new() côté serveur) : jamais de tirage côté client.

local WeightedRoll = {}

export type Entry = { id: string, weight: number, rank: number? }

-- Applique la chance : chaque rang de rareté au-dessus de 0 voit son poids multiplié par (1 + luck)^rank.
function WeightedRoll.applyLuck(entries: { Entry }, luck: number): { Entry }
	local out = table.create(#entries)
	for _, e in entries do
		local rank = e.rank or 0
		table.insert(out, { id = e.id, weight = e.weight * (1 + luck) ^ rank, rank = rank })
	end
	return out
end

function WeightedRoll.total(entries: { Entry }): number
	local t = 0
	for _, e in entries do
		t += math.max(0, e.weight)
	end
	return t
end

-- Probabilité (0..1) de chaque entrée, pour l'affichage transparent des chances.
function WeightedRoll.probabilities(entries: { Entry }): { [string]: number }
	local total = WeightedRoll.total(entries)
	local p = {}
	for _, e in entries do
		p[e.id] = if total > 0 then math.max(0, e.weight) / total else 0
	end
	return p
end

-- u ∈ [0,1[ fourni par l'appelant (rng:NextNumber()).
function WeightedRoll.pick(entries: { Entry }, u: number): string?
	local total = WeightedRoll.total(entries)
	if total <= 0 then
		return nil
	end
	local target = u * total
	local acc = 0
	for _, e in entries do
		acc += math.max(0, e.weight)
		if target < acc then
			return e.id
		end
	end
	return entries[#entries].id
end

return WeightedRoll
