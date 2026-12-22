--!strict
-- Index en mémoire des catalogues JSON (synchronisés par Rojo en ModuleScripts sous Shared/Data).

local Data = script.Parent:WaitForChild("Data")
local CouleursRarete = require(script.Parent.Config.CouleursRarete)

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
	size: number,
	neonColor: string,
	description: string,
	model: string,
}
export type Rarity = { id: string, name: string, productionMult: number, color: string, order: number }
export type Mutation = {
	id: string,
	name: string,
	mult: number,
	naturalChancePercent: number?,
	visual: string,
	speedMult: number?,
	powerBonus: number?,
}
export type MutationItem = { id: string, name: string, applies: string }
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
	MutationItems = {} :: { [string]: MutationItem },
	MutationItemList = mutationsDb.mutationItems :: { MutationItem },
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
for _, it in Catalog.MutationItemList do
	Catalog.MutationItems[it.id] = it
end
for _, s in Catalog.SizeList do
	Catalog.Sizes[s.id] = s
end
for _, e in Catalog.EggList do
	Catalog.Eggs[e.id] = e
end

-- Identifiant stable d'une recette de fusion (catégorie « fusions » de l'Index).
function Catalog.fusionId(i: number): string
	return "F" .. i
end

-- Données des catégories de l'Index (bonus permanents, Shared/Logic/IndexBonus).
local indexCatalog: any = nil
function Catalog.indexCatalog(): any
	if indexCatalog then
		return indexCatalog
	end
	local order, lizards, mutations, sizes, fusions = {}, {}, {}, {}, {}
	for _, r in Catalog.RarityList do
		table.insert(order, r.id)
	end
	for _, l in Catalog.LizardList do
		table.insert(lizards, l.id)
	end
	for _, m in Catalog.MutationList do
		table.insert(mutations, m.id)
	end
	for _, s in Catalog.SizeList do
		table.insert(sizes, s.id)
	end
	for i = 1, #(Catalog.FusionRecipes or {}) do
		table.insert(fusions, Catalog.fusionId(i))
	end
	indexCatalog = {
		rarityOrder = order,
		dragons = Catalog.DragonList,
		lizards = lizards,
		mutations = mutations,
		sizes = sizes,
		fusions = fusions,
	}
	return indexCatalog
end

-- Couleur d'interface d'une mutation (inventaire, éclosion, nids) — même palette partout.
local MUTATION_COLORS: { [string]: Color3 } = {
	Normal = Color3.fromRGB(190, 190, 210),
	Or = Color3.fromRGB(255, 200, 60),
	Diamant = Color3.fromRGB(130, 230, 255),
	ArcEnCiel = Color3.fromRGB(255, 120, 200),
	Radioactif = Color3.fromRGB(120, 255, 90),
	Galactique = Color3.fromRGB(160, 110, 255),
	Spectral = Color3.fromRGB(200, 225, 255),
	Astral = Color3.fromRGB(255, 240, 190),
}
function Catalog.mutationColor(id: string?): Color3
	return (id and MUTATION_COLORS[id]) or MUTATION_COLORS.Normal
end

function Catalog.rarityRank(rarityId: string): number
	local r = Catalog.Rarities[rarityId]
	return if r then r.order - 1 else 0
end

function Catalog.mutationRank(mutationId: string): number
	for i, m in Catalog.MutationList do
		if m.id == mutationId then
			return i - 1
		end
	end
	return 0
end

function Catalog.rarityColor(rarityId: string): Color3
	local r = Catalog.Rarities[rarityId]
	return if r then Color3.fromHex(r.color) else Color3.new(1, 1, 1)
end

-- Couleur d'un TEXTE ou d'une LUEUR de rareté, sur fond sombre ou sur parchemin (surClair) : voir CouleursRarete.
function Catalog.rarityTexte(rarityId: string, surClair: boolean?): Color3
	local c = (if surClair then CouleursRarete.SurClair else CouleursRarete.SurSombre)[rarityId]
	return if c then Color3.fromHex(c) else Catalog.rarityColor(rarityId)
end

return Catalog
