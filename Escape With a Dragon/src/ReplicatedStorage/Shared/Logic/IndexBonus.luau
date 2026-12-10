--!strict
-- Bonus permanents de l'Index (phase 7) : une catégorie TERMINÉE (tout découvert) donne un bonus permanent.
-- Logique pure (aucune API Roblox) : testée par tests/indexbonus.spec.luau. Valeurs dans GameConfig.IndexBonus.
local IndexBonus = {}

export type Stat = "money" | "speed" | "luck" | "strength" | "incubation" | "harvest" | "production"
export type Reward = { stat: string, value: number }
export type Category = { id: string, label: string, kind: string, ids: { string }, reward: Reward }
export type Progress = { id: string, label: string, found: number, total: number, done: boolean, reward: Reward }
export type Totals = {
	money: number,
	speed: number,
	luck: number,
	strength: number,
	incubation: number,
	harvest: number,
	production: number,
}

-- Construit la liste des catégories : une par rareté de dragon + lézards, mutations, tailles, fusions.
-- catalog = { dragons = {{id, rarity}}, rarityOrder = {ids}, lizards = {ids}, mutations = {ids}, sizes = {ids},
--             fusions = {ids} } ; config = GameConfig.IndexBonus
function IndexBonus.categories(catalog: any, config: any): { Category }
	local out: { Category } = {}
	for _, rarity in catalog.rarityOrder do
		local reward = config.Rarities[rarity]
		if reward then
			local ids = {}
			for _, d in catalog.dragons do
				if d.rarity == rarity then
					table.insert(ids, d.id)
				end
			end
			if #ids > 0 then
				table.insert(
					out,
					{ id = "Dragons_" .. rarity, label = rarity, kind = "dragons", ids = ids, reward = reward }
				)
			end
		end
	end
	for _, extra in { "lizards", "mutations", "sizes", "fusions" } do
		local reward = config.Extra[extra]
		local ids = catalog[extra]
		if reward and ids and #ids > 0 then
			table.insert(out, { id = extra, label = extra, kind = extra, ids = ids, reward = reward })
		end
	end
	return out
end

-- index = { dragons = {[id]=true}, lizards = ..., mutations = ..., sizes = ..., fusions = ... }
function IndexBonus.evaluate(index: any, categories: { Category }): ({ Progress }, Totals)
	local totals: Totals = { money = 0, speed = 0, luck = 0, strength = 0, incubation = 0, harvest = 0, production = 0 }
	local progress: { Progress } = {}
	for _, c in categories do
		local seen = index[c.kind] or {}
		local found = 0
		for _, id in c.ids do
			if seen[id] then
				found += 1
			end
		end
		local done = found == #c.ids
		if done and (totals :: any)[c.reward.stat] ~= nil then
			(totals :: any)[c.reward.stat] += c.reward.value
		end
		table.insert(
			progress,
			{ id = c.id, label = c.label, found = found, total = #c.ids, done = done, reward = c.reward }
		)
	end
	return progress, totals
end

return IndexBonus
