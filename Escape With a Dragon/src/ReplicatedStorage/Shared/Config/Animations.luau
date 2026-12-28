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
		-- Phase 3, grande livraison (2026-12-16, blender/dragons_v3/phase3_familles/Wyverne) : gestes propres à la morphologie. PROVISOIRE.
		Baillement = 97952552767991,
		Caresse = 104157430412319,
		Collecte = 86647845287522,
		Content = 89363946929586,
		Course = 80225614336081,
		Depot = 83965150689754,
		Etirement = 127545649064062,
		Flaire = 91391207598253,
		Gratte = 113481456751492,
		Marche = 126805890783662,
		Regard = 76840380270117,
		Salut = 132145471112193,
		Secoue = 114023124399640,
		Sommeil = 106979344264854,
		Toilettage = 116490504728802,
	},
	-- Dragon_Serpentin (Astreon) : ondule (« Nage ») au lieu de battre des ailes
	Dragon_Serpentin = {
		Repos = 113981221776165,
		Nage = 137322381126229,
		Rugissement = 129106601976913,
		Presentation = 114219286567969,
		-- Phase 3, grande livraison (2026-12-16, blender/dragons_v3/phase3_familles/Serpentin) : gestes propres à la morphologie. PROVISOIRE.
		Baillement = 88643753738716,
		Caresse = 91300813076362,
		Collecte = 134259181011057,
		Content = 133427828918032,
		Depot = 103301139577275,
		Etirement = 96156277077275,
		Flaire = 132573148967231,
		Gratte = 131938216306893,
		Regard = 92640228766569,
		Salut = 84555436905816,
		Secoue = 116244723428254,
		Sommeil = 92372818644751,
		Toilettage = 138707599769534,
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
		-- Phase 3, grande livraison (2026-12-16, blender/dragons_v3/phase3_familles/Hydre) : gestes propres à la morphologie. PROVISOIRE.
		Baillement = 138432617382333,
		Caresse = 138636166477728,
		Collecte = 83939986232141,
		Content = 88591000235041,
		Course = 125503728890557,
		Depot = 88436967162464,
		Etirement = 101528101032871,
		Flaire = 138305909920933,
		Gratte = 72518823574587,
		Marche = 113832375655794,
		Regard = 134139976950153,
		Salut = 88542393465024,
		Secoue = 95409817292816,
		Sommeil = 120409503564681,
		Toilettage = 92677012240744,
	},
	Dragon_Amphiptere = {
		Repos = 73310133903932,
		Decollage = 93442424721872,
		Vol = 111807744101075,
		Plane = 129347588998757,
		Atterrissage = 130635916351867,
		Rugissement = 91434663554659,
		Presentation = 92741468335331,
		-- Phase 3, grande livraison (2026-12-16, blender/dragons_v3/phase3_familles/Amphiptere) : gestes propres à la morphologie. PROVISOIRE.
		Baillement = 81122126446749,
		Caresse = 105192171308834,
		Collecte = 94345159726827,
		Content = 103551421392684,
		Depot = 72768813481723,
		Etirement = 133126493871653,
		Flaire = 102742964675004,
		Gratte = 116926328478552,
		Regard = 90607607788900,
		Salut = 128631466007000,
		Secoue = 101358185013874,
		Sommeil = 104182925613314,
		Toilettage = 95942973182214,
	},
	Dragon_Raie = {
		Repos = 119947461452873,
		Decollage = 127891286846696,
		Vol = 85623543579682,
		Plane = 127234277188024,
		Atterrissage = 71198037575304,
		Rugissement = 97500510744457,
		Presentation = 136075280380770,
		-- Phase 3, grande livraison (2026-12-16, blender/dragons_v3/phase3_familles/Raie) : gestes propres à la morphologie. PROVISOIRE.
		Baillement = 71212845022735,
		Caresse = 107387735256132,
		Collecte = 130655751465044,
		Content = 108138177745255,
		Depot = 132051423023801,
		Etirement = 93968347247994,
		Flaire = 98892107672773,
		Gratte = 131913085566886,
		Regard = 104288621556440,
		Salut = 132079313935772,
		Secoue = 123831883400803,
		Sommeil = 139776960057525,
		Toilettage = 91056493809034,
	},
	-- Lézards v4 : repos (respiration, regard, clignement), marche, course, transport d'orbe, récolte, vente
	Lizard_Gecko = {
		Repos = 120316413910225,
		Marche = 89606259785450,
		Course = 90678242389110,
		Transport = 95452982295533,
		Recolte = 140103020941130,
		Vente = 140257146551145,
		-- Lézards v8 (2026-12-16, blender/lezards_v8/anims/Lizard_Gecko) : gestes d'humeur. PROVISOIRE.
		Regard = 83668004874528,
		Content = 92935510213982,
		Toilettage = 77091203833642,
		Sommeil = 105709189839560,
		Salut = 118752371879415,
		Lechage = 118473784405565,
	},
	Lizard_Varan = {
		Repos = 99699637888108,
		Marche = 100884487233669,
		Course = 140720610953685,
		Transport = 114626743950676,
		Recolte = 137209335988970,
		Vente = 101203225400236,
		-- Lézards v8 (2026-12-16, blender/lezards_v8/anims/Lizard_Varan) : gestes d'humeur. PROVISOIRE.
		Regard = 134846032677284,
		Content = 80809639254598,
		Toilettage = 132696263241613,
		Sommeil = 121922851281447,
		Salut = 95963877507228,
		GouteAir = 78450399873011,
	},
	Lizard_Basilic = {
		Repos = 106114487151277,
		Marche = 92054517102870,
		Course = 133005394020034,
		Transport = 106899314314237,
		Recolte = 70694033633260,
		Vente = 134755670026783,
		-- Lézards v8 (2026-12-16, blender/lezards_v8/anims/Lizard_Basilic) : gestes d'humeur. PROVISOIRE.
		Regard = 79204549876158,
		Content = 116953668775433,
		Toilettage = 114767549129360,
		Sommeil = 76580096436140,
		Salut = 105310789036356,
		Dresse = 139883495215338,
	},
	Lizard_Collerette = {
		Repos = 102030346403954,
		Marche = 138842124747050,
		Course = 114181191574776,
		Transport = 77961227571427,
		Recolte = 77721953099031,
		Vente = 92727006456719,
		-- Lézards v8 (2026-12-16, blender/lezards_v8/anims/Lizard_Collerette) : gestes d'humeur. PROVISOIRE.
		Regard = 77430132648904,
		Content = 115348572222448,
		Toilettage = 138553888005173,
		Sommeil = 88157408355980,
		Salut = 117053898925884,
		Deploiement = 99834808319450,
	},
}

-- Audit (F516) : dans les pistes de tous les dragons, l'os « Machoire » tourne à l'envers (signe inversé dans les scripts
-- Blender) : il monte de 24 à 44 degrés dans le crâne au lieu d'ouvrir la gueule. CreatureAnim remet la rotation à l'endroit
-- pendant la lecture. Un jeu de pistes refait avec le bon sens ne doit pas être inscrit ici.
local MachoireInversee: { [string]: boolean } = {
	Dragon_Quadrupede = true,
	Dragon_Wyverne = true,
	Dragon_Serpentin = true,
	Dragon_Hydre = true,
	Dragon_Amphiptere = true,
	Dragon_Raie = true,
}

-- Dragon de départ, variante v2 PROPOSÉE (Config/DragonDepart) : copie de Dragon_Quadrupede, surchargée par les
-- identifiants non nuls de DragonDepart.Animations. Tant qu'ils valent 0, ce jeu est identique à celui de la famille.
do
	local DragonDepart = require(script.Parent.DragonDepart)
	local jeu: AnimSet = table.clone(Sets.Dragon_Quadrupede)
	for nom, id in DragonDepart.Animations do
		if id ~= 0 then
			jeu[nom] = id
		end
	end
	Sets[DragonDepart.JeuAnimations] = jeu
	MachoireInversee[DragonDepart.JeuAnimations] = true
end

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

return { Sets = Sets, Fallback = Fallback, Profils = Profils, MachoireInversee = MachoireInversee }
