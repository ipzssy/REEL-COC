--!strict
-- Corrections du propriétaire §0.4 et §0.5 (2026-12-16 nuit) : vrai vol en monture et poursuites aériennes.
-- Toutes les valeurs sont PROVISOIRES (écrites, non testées en jeu). Module sans dépendance : lisible par le serveur,
-- le client, les tests Lune et le simulateur (tools/sim_poursuite_aerienne.py reprend les mêmes nombres).
-- Logique pure : Shared/Logic/VolMonture (vol du joueur) et Shared/Logic/GuardianChase (gardien volant).

export type SelleVol = {
	vol: number, -- vitesse de croisière SANS œuf = vitesse montée au sol × vol
	elan: number, -- vitesse d'élan (Maj / gâchette / bouton Élan) = croisière × elan
	montee: number, -- studs/s de montée
	virage: number, -- degrés/s de virage maximal (agilité)
	acceleration: number, -- studs/s² (inertie : plus c'est bas, plus la monture est lourde)
}

local Vol = {}

-- Vol permis pour toute monture équipée d'une selle. Ces statistiques remplacent l'ancien « plané » (glide) des selles
-- Voltige et Royale. PROVISOIRE.
Vol.Selles = {
	-- V324 (point 14, « vol trop lent ») : élans relevés et accélérations plus franches (voir VOL_V324.md). PROVISOIRE.
	Cuir = { vol = 1.15, elan = 1.35, montee = 16, virage = 95, acceleration = 24 }, -- montures lourdes
	Voltige = { vol = 1.35, elan = 1.45, montee = 22, virage = 150, acceleration = 36 }, -- agile
	Ondine = { vol = 1.25, elan = 1.40, montee = 19, virage = 125, acceleration = 30 }, -- serpentins : ondulent
	Course = { vol = 1.25, elan = 1.50, montee = 18, virage = 110, acceleration = 34 },
	Royale = { vol = 1.40, elan = 1.45, montee = 24, virage = 140, acceleration = 40 },
} :: { [string]: SelleVol }
Vol.SelleParDefaut = "Cuir"

-- V324 (point 14) : SANS œuf, croisière = (vitesse montée + BonusAir) × vol de la selle, plafonnée à CroisiereMax ;
-- élan = croisière × elan de la selle, plafonné à VitesseMax. Avant V324 : croisière = vitesse montée × vol (dragon de
-- départ : 20,7 studs/s, à peine plus que la course à 18). Justification chiffrée : VOL_V324.md. PROVISOIRE.
Vol.BonusAir = 14 -- studs/s ajoutés à la vitesse montée en vol SANS œuf (l'air n'a pas d'obstacles)
Vol.CroisiereMax = 68 -- studs/s, plafond de la croisière sans œuf
Vol.VitesseMax = 90 -- studs/s, plafond absolu (élan compris ; avant V324 : 80)
Vol.AccelElan = 1.7 -- l'élan accélère 1,7 × plus fort que la poussée normale (réponse immédiate à la touche)
Vol.ElanDecollage = 0.35 -- au décollage, la monture part déjà à 35 % de sa croisière (bond vers l'avant)
Vol.DescenteMax = 34 -- studs/s en piqué (descente maintenue)
Vol.DescenteDouce = 10 -- studs/s : descente demandée en vol battu
-- V324 corrections (retour du propriétaire : « le dragon doit conserver naturellement son altitude lorsqu'il avance ») :
-- le plané tient l'altitude (avant : 4,5 studs/s de perte, il fallait tenir Espace). Descendre = Ctrl / C / B.
Vol.ChutePlane = 0 -- studs/s : perte d'altitude en vol plané (aucune montée demandée)
Vol.DelaiPlane = 1.2 -- s de vol stable sans montée ni élan avant de passer en plané
Vol.SeuilPlane = 0.55 -- fraction de la croisière au-dessus de laquelle le plané est possible
Vol.Freinage = 0.35 -- fraction de l'accélération appliquée en ralentissement sans commande (inertie)
-- audit F161 : bouton « Atterrir » et stick relâché, la monture glissait encore de 66 studs (toute la largeur d'une base)
Vol.FreinageAtterrissage = 2 -- fraction de l'accélération : elle se pose presque sous elle
Vol.DureeDecollage = 0.7 -- s : bond et premiers battements
Vol.ImpulsionDecollage = 30 -- studs/s vers le haut pendant le décollage
Vol.DureeAtterrissage = 0.45 -- s : réception, freinage
Vol.HauteurPose = 3.5 -- studs au-dessus du sol : en dessous, en descendant, la monture se pose
Vol.HauteurMinDecollage = 0 -- on peut décoller depuis le sol
Vol.RoulisMax = math.rad(34) -- inclinaison maximale dans les virages
Vol.GainRoulis = 0.55 -- radians de roulis par radian/seconde de virage
Vol.TangageMax = math.rad(18) -- museau relevé en montée, baissé en piqué
Vol.MargePlafond = 4 -- studs sous le plafond (Config/Espace) où la montée s'annule

-- Vol avec un œuf (§0.5) : permis, mais le poids coûte plus cher en l'air qu'au sol.
-- vitesse = vitesse montée AVEC l'œuf (serveur) × CoefOeuf × facteur de portage ^ ExposantPoids.
-- Le facteur de portage dépend de la Force (Economy.carrySpeedFactorF) : l'entraînement de Force réduit la pénalité.
-- Simulation (VOL_MONTURE.md, règle R5) : avec un petit œuf, voler est un peu plus sûr que courir ; avec un gros œuf,
-- la course au sol reste nettement meilleure. PROVISOIRE.
Vol.Oeuf = {
	Permis = true,
	CoefOeuf = 1.15,
	ExposantPoids = 2,
	-- V324 : petit élan avec un œuf (sensation de commande), toujours sous la règle des gardiens : hors de leur biome
	-- ils volent jusqu'à PorteAir (1,25) × la CROISIÈRE du porteur, donc plus vite que cet élan (1,05). PROVISOIRE.
	ElanAvecOeuf = 1.05, -- 1,10 laissait un porteur de petit œuf (milieu de partie) semer le gardien du biome 12
	-- V324 : valeurs du vol SANS œuf recopiées ici, car EggService.refreshFlight passe Vol.Oeuf à VolMonture.vitesses
	-- (interface serveur inchangée). Modifier Vol.BonusAir / Vol.CroisiereMax plus haut, pas ces lignes.
	BonusAir = Vol.BonusAir,
	CroisiereMax = Vol.CroisiereMax,
}

-- Gardiens volants (règle R5 retenue après simulation ; PROVISOIRE, à confirmer en jeu).
Vol.Gardien = {
	Actif = true,
	DelaiDecollage = 0.8, -- s : la cible vole depuis au moins ce délai…
	HauteurDecollage = 6, -- …et se trouve à plus de 6 studs au-dessus du sol (sinon il l'attrape au sol)
	DureeDecollage = 1.2, -- s : bond et déploiement des ailes (presque sur place)
	FacteurAir = 1.10, -- vitesse en l'air = 1,10 × sa vitesse au sol (pas d'obstacles en l'air)
	PorteAir = 1.25, -- hors de son biome, en l'air : min(sa vitesse ; 1,25 × vitesse de vol réelle du porteur)
	Montee = 22, -- studs/s verticaux
	DelaiAtterrissage = 1.0, -- s : la cible est posée (ou basse) depuis ce délai : il se pose
	DureeAtterrissage = 0.8,
	PorteeRayons = 34, -- studs : lancers de rayons d'évitement devant lui
	MargePlafond = 6, -- studs sous le plafond de l'espace aérien
}

-- Chute contrôlée après une capture en vol : jamais de chute libre ni de vide.
Vol.Chute = {
	VitesseMax = 22, -- studs/s de descente maximale
	RetourCouloir = 30, -- studs/s horizontaux vers le chemin si aucun sol n'est sous le joueur
}

-- Contrôle serveur des déplacements en vol (MoveCheck) : aucune sanction automatique.
Vol.Controle = {
	VerticaleTolerance = 1.5,
	VerticaleMarge = 14, -- studs/s (chute libre de quelques secondes, rebonds)
}

-- Boutons tactiles (VolFx) : { distance au bord DROIT, distance au bord BAS, taille }, en pixels, dans la zone sûre.
-- Calés sur le bouton de saut de Roblox (petit écran : 70 px ; sinon 120 px), sur la colonne de droite du HUD et sur la
-- barre du bas : aucun ne se touche (tests/volmonture, écrans mesurés au simulateur d'appareils de Studio).
Vol.Tactile = {
	Seuil = 500, -- petit côté de la zone, en pixels : même limite que le bouton de saut de Roblox
	Petit = {
		voler = { 60, 128, 60 }, -- juste au-dessus du saut
		monter = { 40, 104, 58 },
		descendre = { 40, 38, 58 },
		elan = { 108, 60, 66 },
		atterrir = { 108, 128, 52 },
	} :: { [string]: { number } },
	Grand = {
		voler = { 110, 258, 78 },
		monter = { 62, 215, 84 },
		descendre = { 62, 118, 84 },
		elan = { 162, 150, 92 },
		atterrir = { 162, 250, 72 },
	} :: { [string]: { number } },
}

-- Caméra de vol
Vol.Camera = {
	Recul = 22, -- studs de recul minimal en vol
	ReculElan = 32, -- recul supplémentaire à pleine vitesse (effet de vitesse)
	ChampBase = 70,
	ChampElan = 82, -- champ de vision élargi en élan
	Lissage = 3.5, -- 1/s : amortissement (aucun tremblement)
}

return Vol
