--!strict
-- Index en mémoire des catalogues JSON (synchronisés par Rojo en ModuleScripts sous Shared/Data).

local Data = script.Parent:WaitForChild("Data")

export type Dragon = {
	id: string,
	name: string,
	rarity: string,
	element: string,
	orbType: string,
	homeBiome: string,
	archetype: string,
	silhouette: { horns: string, wings: string, tail: string, scales: string },
	baseStats: { power: number, speed: number, strength: number, baseProduction: number, tripSeconds: number },
	baseSize: number,
	baseWeightKg: number,
	saddleCompatible: boolean,
	model: string,
}
export type Lizard = {
	id: string,
	name: string,
	rarity: string,
	archetype: string,
	moveSpeed: number,
	capacity: number,
	price: number,
	rollWeight: number,
	model: string,
}
export type Rarity = { id: string, name: string, productionMult: number, color: string, order: number }
export type Mutation = { id: string, name: string, mult: number, naturalChancePercent: number?, visual: string }
export type Size = {
	id: string,
	name: string,
	spawnPercent: number,
	powerMult: number,
	weightKg: number,
	incubationT: number,
}
export type Egg = { id: string, name: string, biome: string?, biomeIndex: number?, rarityWeights: { [string]: number } }
export type Biome = { id: string, name: string, index: number, elements: { string } }

local dragonsDb = require(Data:WaitForChild("Dragons") :: ModuleScript) :: any
local lizardsDb = require(Data:WaitForChild("Lizards") :: ModuleScript) :: any
local eggsDb = require(Data:WaitForChild("Eggs") :: ModuleScript) :: any
local mutationsDb = require(Data:WaitForChild("Mutations") :: ModuleScript) :: any

local Catalog = {
	Dragons = {} :: { [string]: Dragon },
	DragonList = dragonsDb.dragons :: { Dragon },
	Lizards = {} :: { [string]: Lizard },
	LizardList = lizardsDb.lizards :: { Lizard },
	Rarities = {} :: { [string]: Rarity },
	RarityList = dragonsDb.rarities :: { Rarity },
	Mutations = {} :: { [string]: Mutation },
	MutationList = mutationsDb.mutations :: { Mutation },
	FusionRecipes = mutationsDb.fusionRecipes :: { any },
	Sizes = {} :: { [string]: Size },
	SizeList = eggsDb.sizes :: { Size },
	Eggs = {} :: { [string]: Egg },
	EggList = eggsDb.eggs :: { Egg },
	Biomes = dragonsDb.biomes :: { Biome },
	Incubation = eggsDb.incubationSeconds :: { [string]: { small: number, big: number } },
}

for _, d in Catalog.DragonList do
	Catalog.Dragons[d.id] = d
end
for _, l in Catalog.LizardList do
	Catalog.Lizards[l.id] = l
end
for _, r in Catalog.RarityList do
	Catalog.Rarities[r.id] = r
end
for _, m in Catalog.MutationList do
	Catalog.Mutations[m.id] = m
end
for _, s in Catalog.SizeList do
	Catalog.Sizes[s.id] = s
end
for _, e in Catalog.EggList do
	Catalog.Eggs[e.id] = e
end

function Catalog.rarityRank(rarityId: string): number
	local r = Catalog.Rarities[rarityId]
	return if r then r.order - 1 else 0
end

function Catalog.rarityColor(rarityId: string): Color3
	local r = Catalog.Rarities[rarityId]
	return if r then Color3.fromHex(r.color) else Color3.new(1, 1, 1)
end

return Catalog
