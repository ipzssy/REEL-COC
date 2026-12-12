--!strict
-- CQ V5 : identité des 12 gardiens (un par biome, dans l'ordre des biomes). Données partagées :
--  * serveur (EggService) : nom affiché ;
--  * client (GuardianFx) : modèle, teinte de peau, couleur d'accent, effet élémentaire, présentation.
-- exclusive : modèle propre du gardien (Assets.Gardiens, phase 9 lot 3, tools/studio/install_gardiens.luau) ;
-- model : repli si le modèle exclusif manque (Dragon_Quadrupede | Dragon_Wyverne | Dragon_Serpentin) ;
-- fx : clé de GuardianFx.FX.
-- Taille et vitesse : GameConfig.Guardian (PROVISOIRE).

export type Guardian = {
	name: string,
	title: string,
	model: string,
	exclusive: string?,
	skin: Color3,
	accent: Color3,
	fx: string,
}

local C = Color3.fromRGB

local Guardians: { Guardian } = {
	{
		name = "Ronce-Pétale",
		title = "Gardienne de la Prairie",
		model = "Dragon_Quadrupede",
		exclusive = "Gardien1",
		skin = C(205, 150, 185),
		accent = C(255, 140, 210),
		fx = "Petales",
	},
	{
		name = "Sylvécorce",
		title = "Gardien de la Forêt",
		model = "Dragon_Wyverne",
		exclusive = "Gardien2",
		skin = C(95, 140, 85),
		accent = C(120, 255, 160),
		fx = "Feuilles",
	},
	{
		name = "Dunacier",
		title = "Gardien du Désert",
		model = "Dragon_Quadrupede",
		exclusive = "Gardien3",
		skin = C(200, 165, 105),
		accent = C(255, 190, 60),
		fx = "Sable",
	},
	{
		name = "Vasombre",
		title = "Gardienne du Marais",
		model = "Dragon_Serpentin",
		exclusive = "Gardien4",
		skin = C(85, 115, 70),
		accent = C(160, 255, 90),
		fx = "Poison",
	},
	{
		name = "Givrecroc",
		title = "Gardien des Glaces",
		model = "Dragon_Wyverne",
		exclusive = "Gardien5",
		skin = C(170, 210, 240),
		accent = C(120, 220, 255),
		fx = "Givre",
	},
	{
		name = "Magmaroc",
		title = "Gardien du Volcan",
		model = "Dragon_Quadrupede",
		exclusive = "Gardien6",
		skin = C(95, 55, 45),
		accent = C(255, 100, 20),
		fx = "Braises",
	},
	{
		name = "Fulgurion",
		title = "Gardien de la Foudre",
		model = "Dragon_Wyverne",
		exclusive = "Gardien7",
		skin = C(70, 80, 140),
		accent = C(255, 240, 80),
		fx = "Etincelles",
	},
	{
		name = "Prismaline",
		title = "Gardienne des Cristaux",
		model = "Dragon_Serpentin",
		exclusive = "Gardien8",
		skin = C(165, 130, 215),
		accent = C(200, 120, 255),
		fx = "Cristaux",
	},
	{
		name = "Auréon",
		title = "Gardien Céleste",
		model = "Dragon_Wyverne",
		exclusive = "Gardien9",
		skin = C(240, 225, 190),
		accent = C(255, 220, 120),
		fx = "Lumiere",
	},
	{
		name = "Nécrospire",
		title = "Gardien Corrompu",
		model = "Dragon_Quadrupede",
		exclusive = "Gardien10",
		skin = C(70, 45, 85),
		accent = C(200, 40, 255),
		fx = "Ombre",
	},
	{
		name = "Abyssal",
		title = "Gardien du Néant",
		model = "Dragon_Serpentin",
		exclusive = "Gardien11",
		skin = C(45, 40, 80),
		accent = C(140, 110, 255),
		fx = "Neant",
	},
	{
		name = "Primordrake",
		title = "Gardien Primordial",
		model = "Dragon_Wyverne",
		exclusive = "Gardien12",
		skin = C(225, 225, 245),
		accent = C(255, 255, 255),
		fx = "Etoiles",
	},
}

return Guardians
