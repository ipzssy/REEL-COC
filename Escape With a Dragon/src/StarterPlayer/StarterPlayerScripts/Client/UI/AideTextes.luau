--!strict
-- Textes de l'assistance contextuelle (refonte V2) : bulle de conseil (Tutoriel.luau) et pages du grimoire
-- (Réglages > Aide). Même ordre que Shared/Logic/Assistance.Hints.
-- t : titre · x : consigne · q : pourquoi · puce : étiquette à côté du numéro · interface : la cible est un bouton
type Etape = { t: string, x: string, q: string, puce: string?, interface: boolean?, pan: string? }
-- même ordre qu'Assistance.Hints ; ailleurs, toujours ID.<identifiant>, jamais un numéro. Aussi les pages du grimoire.
local AideTextes = {
	{
		t = "Bienvenue !",
		x = "Rejoins ta base : la flèche te montre où elle est.",
		q = "Perdu ? Le bouton Accueil t'y ramène à tout moment.",
		pan = "Ta base",
	},
	{
		t = "Ton premier dragon",
		x = "Pose Brindeflamme sur une dalle vide de ta base.",
		q = "Un dragon posé travaille tout seul, même quand tu es loin.",
	},
	{
		t = "La première orbe",
		x = "Regarde ton dragon voler jusqu'au vortex et rapporter une orbe.",
		q = "Les orbes glissent ensuite dans le bassin de collecte.",
		puce = "Observe",
	},
	{
		t = "Un lézard au travail",
		x = "Ton lézard prend l'orbe et la porte au comptoir VENTE.",
		q = "Plus tes lézards sont rapides, plus tu gagnes vite.",
		puce = "Observe",
	},
	{
		t = "Aide-le !",
		x = "Tu peux ramasser toi-même les orbes du bassin Collecte.",
		q = "Ton sac en transporte 15 au maximum.",
	},
	{
		t = "Vends tes orbes",
		x = "Marche devant le comptoir VENTE pour vider ton sac.",
		q = "La vente est automatique : aucun bouton à toucher.",
	},
	{
		t = "La zone sauvage",
		x = "Passe l'arche et entre dans la Prairie, le premier biome.",
		q = "Le bouton Sauvage t'emmène devant l'arche.",
	},
	{
		t = "Vole un œuf",
		x = "Approche-toi du nid et vole l'œuf. Le gardien va se réveiller !",
		q = "Dès que tu tiens l'œuf, ne t'arrête plus.",
	},
	{
		t = "Cours jusqu'au village !",
		x = "Passe l'arche avant que le gardien ne te rattrape.",
		q = "S'il te touche, l'œuf est perdu : tu pourras réessayer.",
	},
	{
		t = "Fais couver ton œuf",
		x = "Rentre à ta base et pose l'œuf dans un incubateur libre.",
		q = "La nuit, l'incubation va deux fois plus vite.",
	},
	{
		t = "L'éclosion",
		x = "Ton œuf couve : quand il est prêt, fais-le éclore.",
		q = "Chaque dragon découvert rejoint ton Index.",
	},
	{
		t = "Premières économies",
		x = "Vends tes orbes pour gagner des pièces.",
		q = "Tes lézards vendent aussi pour toi, même si tu ne fais rien.",
	},
	{
		t = "Ta première amélioration",
		x = "Ouvre Améliorer, puis achète « Vitesse des lézards ».",
		q = "Chaque niveau rend tous tes lézards 8 % plus rapides.",
		puce = "Menu Améliorer",
		interface = true,
	},
	{
		t = "Un Roll gratuit",
		x = "Ouvre Lézards, puis Roll, et lance les dés.",
		q = "Le Roll est gratuit. Ton premier lancer donne un lézard Commun, adoptable pour 250 pièces.",
		puce = "Menu Lézards",
		interface = true,
	},
	{
		t = "Adopte un lézard",
		x = "Touche Adopter : il rejoint ton équipe et transporte tes orbes.",
		q = "Lancer ne coûte rien ; adopter coûte le prix affiché sous le lézard.",
		puce = "Menu Lézards",
		interface = true,
	},
	{
		t = "À toi de jouer !",
		x = "Ouvre l'Index et choisis ton prochain objectif.",
		q = "Compléter une rareté donne un bonus permanent.",
		interface = true,
	},
} :: { Etape }

return AideTextes
