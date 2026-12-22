--!strict
-- Dragon de départ : variante visuelle PROPOSÉE (blender/dragon_depart_v2, Brindeflamme « Braise malicieuse » v2).
-- Seuls le modèle et les animations changent : statistiques, rareté, élément et famille restent ceux du catalogue.
--
-- Branchement INERTE tant que l'asset manque : ModelFactory n'utilise la variante que si
-- ReplicatedStorage.Assets.DragonsVariantes.<Espece>_<Variante> existe (posé par tools/studio/install_dragon_depart_v2.luau)
-- et porte l'attribut VarianteDepart = Variante. Sinon : modèle actuel, aucune erreur.
-- Les identifiants d'animation à 0 sont ignorés : la variante joue alors la piste de la famille (Dragon_Quadrupede).

export type Config = {
	Variante: string?, -- nil = modèle actuel partout
	Espece: string, -- l'espèce concernée (doit rester égale à GameConfig.StarterDragon)
	JeuAnimations: string, -- clé ajoutée dans Animations.Sets
	Animations: { [string]: number },
	YeuxPeints: boolean?, -- les yeux sont peints sur la texture : à recréer quand une mutation la remplace
	V324: { Espece: string, Variante: string?, JeuAnimations: string, AilesAuSol: boolean? }?, -- V324 : dragon de départ RARE (drapeau `depart`)
	-- audit (F14) : correction des grandes ailes au sol (degrés, convention de CreatureAnim.corps), voir CreatureAnim
	PoseAilesAuSol: { [string]: { x: number, y: number, z: number } }?,
}

local DragonDepart: Config = {
	Variante = "BraiseMalicieuseV2", -- PROVISOIRE : en attente de validation du propriétaire (mettre nil pour couper)
	Espece = "Brindeflamme",
	JeuAnimations = "Dragon_BraiseMalicieuseV2",
	YeuxPeints = true,
	-- PROVISOIRE : identifiants des .rbxmx de blender/dragon_depart_v2/anims/ une fois envoyés (0 = piste de la famille)
	Animations = {
		-- refaites pour v2
		Repos = 136735277469785,
		Vol = 79254068850217,
		Plane = 113835231478785,
		Accueil = 104967938435048, -- piste courte (3 s), jouée à la bienvenue (Controllers/Bienvenue)
		-- pistes de la famille dont seul le repli des ailes est adapté (grandes ailes v2) : facultatives
		Decollage = 81358042615188,
		Atterrissage = 108974046731583,
		Rugissement = 0,
		Presentation = 0,
		Marche = 0,
		Course = 0,
		Collecte = 0,
		Depot = 0,
		Regard = 0,
		Etirement = 0,
		Secoue = 0,
		Toilettage = 0,
		Sommeil = 0,
		Content = 0,
		Baillement = 0,
		Caresse = 109387937371249,
		Salut = 0,
		Gratte = 0,
		Flaire = 0,
	},
}

-- V324 (brief §2) : apparence EXCLUSIVE « Fulguraile » (blender/v324/dragon_fulguraile, bleu électrique et or) portée
-- seulement par le dragon marqué `depart` (Voltrave RARE éclos pendant l'introduction). Installée par
-- tools/studio/install_fulguraile_v324.luau dans Assets.DragonsVariantes.Voltrave_Fulguraile. Squelette identique à la
-- famille quadrupède : les animations de la famille s'appliquent (pistes propres non encore téléversées). PROVISOIRE.
DragonDepart.V324 = {
	Espece = "Voltrave",
	Variante = "Fulguraile", -- nil = modèle du catalogue
	JeuAnimations = "Dragon_Quadrupede",
	AilesAuSol = true,
}

-- Audit avant lancement (F14) : les ailes de Fulguraile sont bien plus grandes que celles pour lesquelles les animations
-- de la famille ont été faites : au repos, elles se croisaient en X au-dessus du dos et devant la caméra du cavalier.
-- Au sol, l'épaule et l'avant-bras de l'aile sont corrigés de ces angles : les ailes tombent de part et d'autre comme une
-- cape. Aucune correction en vol. Trouvée par recherche numérique (ailes écartées, sans contact avec le dos ni le sol)
-- puis vérifiée à l'image dans Studio.
DragonDepart.PoseAilesAuSol = {
	["AileBras.L"] = { x = -4, y = -41, z = -57 },
	["AileBras.R"] = { x = -4, y = 41, z = 57 },
	["AileAvantBras.L"] = { x = 34, y = -2, z = 60 },
	["AileAvantBras.R"] = { x = 34, y = 2, z = -60 },
}

return DragonDepart
