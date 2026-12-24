--!strict
-- Effet d'une mutation sur les statistiques d'un dragon (phase 7) : production (mult), vitesse de vol (speedMult),
-- puissance (powerBonus). Logique pure, testée par tests/mutationstats.spec.luau. Valeurs dans MUTATIONS.json.
local MutationStats = {}

export type Mutation = { mult: number?, speedMult: number?, powerBonus: number? }

function MutationStats.productionMult(m: Mutation?): number
	return if m and m.mult then m.mult else 1
end

function MutationStats.speed(baseSpeed: number, m: Mutation?): number
	return baseSpeed * (if m and m.speedMult then m.speedMult else 1)
end

function MutationStats.power(basePower: number, m: Mutation?): number
	return basePower + (if m and m.powerBonus then m.powerBonus else 0)
end

-- Une fiole peut-elle être appliquée ? Audit F373 : seulement si sa mutation est plus forte. Avant, une fiole d'Or
-- remplaçait une mutation Astral sans prévenir. rang : place d'une mutation, de la plus faible à la plus forte.
function MutationStats.canApply(current: string?, applies: string, rang: (string) -> number): (boolean, string?)
	local mien = current or "Normal"
	if mien == applies then
		return false, "Ce dragon a déjà cette mutation"
	elseif rang(mien) >= rang(applies) then
		return false, "Ce dragon a déjà une mutation plus forte : garde ta fiole"
	end
	return true, nil
end

return MutationStats
