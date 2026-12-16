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
	Cuir = { vol = 1.15, elan = 1.30, montee = 14, virage = 85, acceleration = 16 }, -- montures lourdes
	Voltige = { vol = 1.35, elan = 1.40, montee = 20, virage = 140, acceleration = 26 }, -- agile
	Ondine = { vol = 1.25, elan = 1.35, montee = 17, virage = 115, acceleration = 22 }, -- serpentins : ondulent
	Course = { vol = 1.25, elan = 1.40, montee = 16, virage = 100, acceleration = 24 },
	Royale = { vol = 1.40, elan = 1.45, montee = 22, virage = 130, acceleration = 30 },
} :: { [string]: SelleVol }
Vol.SelleParDefaut = "Cuir"

Vol.VitesseMax = 80 -- studs/s, plafond absolu (élan compris)
Vol.DescenteMax = 34 -- studs/s en piqué (descente maintenue)
Vol.DescenteDouce = 10 -- studs/s : descente demandée en vol battu
Vol.ChutePlane = 4.5 -- studs/s : perte d'altitude en vol plané (aucune montée demandée)
Vol.DelaiPlane = 1.2 -- s de vol stable sans montée ni élan avant de passer en plané
Vol.SeuilPlane = 0.55 -- fraction de la croisière au-dessus de laquelle le plané est possible
Vol.Freinage = 0.35 -- fraction de l'accélération appliquée en ralentissement sans commande (inertie)
Vol.DureeDecollage = 0.7 -- s : bond et premiers battements
Vol.ImpulsionDecollage = 26 -- studs/s vers le haut pendant le décollage
Vol.DureeAtterrissage = 0.45 -- s : réception, freinage
Vol.HauteurPose = 3.5 -- studs au-dessus du sol : en dessous, en descendant, la monture se pose
Vol.HauteurMinDecollage = 0 -- on peut décoller depuis le sol
Vol.RoulisMax = math.rad(28) -- inclinaison maximale dans les virages
Vol.GainRoulis = 0.45 -- radians de roulis par radian/seconde de virage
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
	ElanAvecOeuf = 1.0, -- pas d'élan supplémentaire avec un œuf (déjà compris dans CoefOeuf)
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

-- Caméra de vol
Vol.Camera = {
	Recul = 22, -- studs de recul minimal en vol
	ReculElan = 30, -- recul supplémentaire à pleine vitesse (effet de vitesse)
	ChampBase = 70,
	ChampElan = 82, -- champ de vision élargi en élan
	Lissage = 3.5, -- 1/s : amortissement (aucun tremblement)
}

return Vol
