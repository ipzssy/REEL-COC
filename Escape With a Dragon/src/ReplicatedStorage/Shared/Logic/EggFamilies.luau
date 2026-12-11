--!strict
-- CQ V5 : 8 familles visuelles d'œufs de collection (modèles Blender : blender/scripts/eggs_v5.py,
-- assets dans ReplicatedStorage.Assets.Oeufs.<Famille>). Logique pure, testée par tests/egg_families.spec.luau.

local EggFamilies = {}

EggFamilies.List = { "Feu", "Glace", "Nature", "Electricite", "Cristal", "Lumiere", "Tenebres", "Cosmique" }

-- élément de jeu -> famille d'œuf
local BY_ELEMENT: { [string]: string } = {
	Feu = "Feu",
	Glace = "Glace",
	Eau = "Glace",
	Nature = "Nature",
	Terre = "Nature",
	Poison = "Nature",
	Foudre = "Electricite",
	Metal = "Electricite",
	Cristal = "Cristal",
	Lumiere = "Lumiere",
	Vent = "Lumiere",
	Tenebres = "Tenebres",
	Neant = "Tenebres",
	Cosmos = "Cosmique",
}

-- biome -> famille (choix d'identité par biome : le premier élément ne suffit pas toujours)
local BY_BIOME: { [string]: string } = {
	Prairie = "Nature",
	Foret = "Nature",
	Desert = "Feu",
	Marais = "Nature",
	Glace = "Glace",
	Volcan = "Feu",
	Electrique = "Electricite",
	Cristal = "Cristal",
	Celeste = "Lumiere",
	Corrompu = "Tenebres",
	Neant = "Tenebres",
	Primordial = "Cosmique",
}

function EggFamilies.ofElement(element: string?): string
	return element and BY_ELEMENT[element] or "Nature"
end

function EggFamilies.ofBiome(biomeId: string?): string
	return biomeId and BY_BIOME[biomeId] or "Nature"
end

-- hauteur visuelle (studs) d'un œuf selon sa taille : petit -> gros (incubationT 0..1)
function EggFamilies.height(incubationT: number): number
	return 2.6 + incubationT * 3.4
end

-- hauteur sous la cloche d'un incubateur (rayon 2,88 studs) : l'écart entre les tailles reste visible sans dépasser
function EggFamilies.incubatorHeight(incubationT: number): number
	return 1.8 + incubationT * 0.8
end

return EggFamilies
