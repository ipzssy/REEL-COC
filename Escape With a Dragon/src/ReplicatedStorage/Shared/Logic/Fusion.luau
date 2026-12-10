--!strict
-- Phase 7 : fusion de deux dragons. Logique pure (tests/fusion.spec.luau) ; le serveur la rejoue entièrement.
-- Recettes (MUTATIONS.json) : deux dragons de la MÊME espèce et de la même mutation donnent un dragon de la mutation
-- supérieure (Normal+Normal → Or ... Spectral+Spectral → Astral). Résultat déterministe, affiché avant confirmation.
local Fusion = {}

export type DragonIn = {
	species: string,
	mutation: string,
	size: string,
	level: number?,
	speedLevel: number?,
	power: number?,
	locked: boolean?,
	slot: number?,
}
export type Recipe = { inputs: { string }, result: string, sameSpecies: boolean? }

-- Index de la recette applicable à deux mutations (ordre indifférent), ou nil.
function Fusion.findRecipe(recipes: { Recipe }, mutA: string, mutB: string): (number?, Recipe?)
	for i, r in recipes do
		local a, b = r.inputs[1], r.inputs[2]
		if (a == mutA and b == mutB) or (a == mutB and b == mutA) then
			return i, r
		end
	end
	return nil, nil
end

-- Vérifie la compatibilité. Renvoie (ok, raison, indexRecette).
function Fusion.check(a: DragonIn?, b: DragonIn?, sameUid: boolean, recipes: { Recipe }): (boolean, string?, number?)
	if not a or not b then
		return false, "Choisis deux dragons", nil
	end
	if sameUid then
		return false, "Choisis deux dragons différents", nil
	end
	if a.locked or b.locked then
		return false, "Un dragon protégé (cadenas) ne peut pas être fusionné", nil
	end
	local i, r = Fusion.findRecipe(recipes, a.mutation, b.mutation)
	if not r or not i then
		if a.mutation ~= b.mutation then
			return false, "Les deux dragons doivent avoir la même mutation", nil
		end
		return false, "Mutation maximale : aucune fusion possible", nil
	end
	if r.sameSpecies ~= false and a.species ~= b.species then
		return false, "Les deux dragons doivent être de la même espèce", nil
	end
	return true, nil, i
end

-- Dragon obtenu : mutation supérieure, meilleure taille, meilleurs niveaux et puissance des deux.
-- sizeRank : id de taille -> rang (plus grand = mieux) ; sizePower : id -> multiplicateur de puissance.
function Fusion.result(a: DragonIn, b: DragonIn, recipe: Recipe, sizeRank: { [string]: number }): DragonIn
	local size = if (sizeRank[a.size] or 0) >= (sizeRank[b.size] or 0) then a.size else b.size
	return {
		species = a.species,
		mutation = recipe.result,
		size = size,
		level = math.max(a.level or 1, b.level or 1),
		speedLevel = math.max(a.speedLevel or 0, b.speedLevel or 0),
		power = math.max(a.power or 0, b.power or 0),
		locked = false,
		slot = a.slot or b.slot,
	}
end

-- Coût optionnel (PROVISOIRE) : base × multiplicateur de rareté × multiplicateur de la mutation obtenue.
function Fusion.cost(config: { Enabled: boolean, Base: number }, rarityMult: number, resultMutMult: number): number
	if not config.Enabled then
		return 0
	end
	return math.floor(config.Base * rarityMult * resultMutMult + 0.5)
end

-- Un dragon « important » demande une confirmation renforcée (rareté haute ou mutation déjà rare).
function Fusion.isImportant(
	rarityRank: number,
	mutationRank: number,
	config: { ImportantRarityRank: number, ImportantMutationRank: number }
): boolean
	return rarityRank >= config.ImportantRarityRank or mutationRank >= config.ImportantMutationRank
end

return Fusion
