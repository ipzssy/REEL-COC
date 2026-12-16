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
		-- Phase 3, famille prototype (2026-12-16, blender/scripts/phase3_braisillon.py) : vie au perchoir, collecte
		-- et dépôt de l'orbe, déplacements au sol. PROVISOIRE jusqu'à validation de la famille prototype.
		Marche = 78985790415401,
		Course = 121699527094408,
		Collecte = 106631629737170,
		Depot = 127158009905658,
		Regard = 99689354560449,
		Etirement = 119661207471318,
		Secoue = 97138633542494,
		Toilettage = 107847989594036,
		Sommeil = 81068175233042,
		Content = 126558228288891,
		Baillement = 87748886377031,
		-- phase 3, lot 2 (PROVISOIRE)
		Caresse = 78454131304042,
		Salut = 81668177725693,
		Gratte = 89851229898804,
		Flaire = 73585643948315,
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
	-- Familles au squelette propre (phase 7, dragon_especes.py)
	Dragon_Hydre = {
		Repos = 82251107011897,
		Decollage = 116534138604296,
		Vol = 106218543928903,
		Plane = 124306039341790,
		Atterrissage = 132183404376434,
		Rugissement = 95465521134004,
		Presentation = 114210450952800,
	},
	Dragon_Amphiptere = {
		Repos = 73310133903932,
		Decollage = 93442424721872,
		Vol = 111807744101075,
		Plane = 129347588998757,
		Atterrissage = 130635916351867,
		Rugissement = 91434663554659,
		Presentation = 92741468335331,
	},
	Dragon_Raie = {
		Repos = 119947461452873,
		Decollage = 127891286846696,
		Vol = 85623543579682,
		Plane = 127234277188024,
		Atterrissage = 71198037575304,
		Rugissement = 97500510744457,
		Presentation = 136075280380770,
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

-- Phase 3 (grande livraison) : personnalité de mouvement par FAMILLE (archétype du catalogue), sur un jeu partagé.
-- vitesse : multiplie la cadence de toutes les animations ; gestes : multiplie le poids d'un geste au perchoir.
-- PROVISOIRE, à régler en regardant les dragons en jeu.
local Profils: { [string]: { vitesse: number, gestes: { [string]: number } } } = {
	Draconet = { vitesse = 1.2, gestes = { Content = 3, Secoue = 2, Gratte = 1.5 } }, -- petit, vif, joueur
	Behemoth = { vitesse = 0.78, gestes = { Baillement = 2, Etirement = 2, Gratte = 2, Content = 0.5 } }, -- lourd
	Plume = { vitesse = 1.05, gestes = { Toilettage = 3, Regard = 1.5, Secoue = 1.5 } }, -- lisse ses plumes
	Cristallin = { vitesse = 0.9, gestes = { Regard = 2, Etirement = 1.5, Flaire = 0.5 } }, -- posé, minéral
	Astral = { vitesse = 0.85, gestes = { Regard = 2, Content = 0.5, Flaire = 0.5, Gratte = 0.3 } }, -- majestueux
	Quadrupede = { vitesse = 1, gestes = {} },
	Wyverne = { vitesse = 1, gestes = {} },
	Spectral = { vitesse = 0.85, gestes = { Regard = 2, Content = 0.3 } }, -- flotte, lent, inquiétant
	Serpentin = { vitesse = 1, gestes = { Regard = 1.5 } },
	Hydre = { vitesse = 0.9, gestes = { Regard = 2 } }, -- têtes qui surveillent
	Amphiptere = { vitesse = 1.1, gestes = { Secoue = 1.5 } },
	Raie = { vitesse = 0.9, gestes = { Etirement = 2 } }, -- ondulation ample
}

return { Sets = Sets, Fallback = Fallback, Profils = Profils }
