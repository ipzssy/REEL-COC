--!strict
-- Animations Blender des créatures, uploadées en assets Animation (KeyframeSequence) le 2026-12-10.
-- Chaîne : action Blender -> blender/scripts/export_anims.py (.rbxmx) -> Open Cloud (assetType Animation).
-- Clé = attribut « AnimSet » du modèle (nom du modèle dans ReplicatedStorage.Assets).
-- Les os doivent porter les mêmes noms que dans le .blend (ils survivent à l'import FBX).

export type AnimSet = { [string]: number }

local Sets: { [string]: AnimSet } = {
	-- Dragon_Quadrupede (Braisillon)
	Dragon_Quadrupede = {
		Repos = 90905761986762,
		Decollage = 90930126823004,
		Vol = 81127818439102,
		Plane = 116012404100039,
		Atterrissage = 113601508598620,
		Rugissement = 123198987351771,
		Presentation = 107527969645811,
	},
	-- Dragon_Wyverne (Orageante)
	Dragon_Wyverne = {
		Repos = 80140577789693,
		Decollage = 112184469532425,
		Vol = 126135815788971,
		Plane = 71451766827039,
		Atterrissage = 132390533393991,
		Rugissement = 97071249942567,
		Presentation = 88493030835404,
	},
	-- Dragon_Serpentin (Astreon) : ondule (« Nage ») au lieu de battre des ailes
	Dragon_Serpentin = {
		Repos = 113981221776165,
		Nage = 137322381126229,
		Rugissement = 129106601976913,
		Presentation = 114219286567969,
	},
	-- Lézards v4 : repos (respiration, regard, clignement), marche, course, transport d'orbe, récolte, vente
	Lizard_Gecko = {
		Repos = 120316413910225,
		Marche = 89606259785450,
		Course = 90678242389110,
		Transport = 95452982295533,
		Recolte = 140103020941130,
		Vente = 140257146551145,
	},
	Lizard_Varan = {
		Repos = 99699637888108,
		Marche = 100884487233669,
		Course = 140720610953685,
		Transport = 114626743950676,
		Recolte = 137209335988970,
		Vente = 101203225400236,
	},
	Lizard_Basilic = {
		Repos = 106114487151277,
		Marche = 92054517102870,
		Course = 133005394020034,
		Transport = 106899314314237,
		Recolte = 70694033633260,
		Vente = 134755670026783,
	},
	Lizard_Collerette = {
		Repos = 102030346403954,
		Marche = 138842124747050,
		Course = 114181191574776,
		Transport = 77961227571427,
		Recolte = 77721953099031,
		Vente = 92727006456719,
	},
}

-- Remplacements quand un jeu n'a pas l'animation demandée (ex. le serpentin n'a pas de « Vol »).
local Fallback: { [string]: { string } } = {
	Decollage = { "Vol", "Nage" },
	Vol = { "Nage" },
	Plane = { "Vol", "Nage" },
	Atterrissage = { "Plane", "Vol", "Nage" },
	Course = { "Marche" },
	Transport = { "Marche" },
}

return { Sets = Sets, Fallback = Fallback }
