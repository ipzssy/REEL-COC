--!strict
-- Textes de l'assistance contextuelle (refonte V2) : bulle de conseil (Tutoriel.luau) et pages du grimoire
-- (Réglages > Aide). Même ordre que Shared/Logic/Assistance.Hints.
-- t : titre · x : consigne · q : pourquoi · puce : étiquette à côté du numéro · interface : la cible est un bouton
type Etape = { t: string, x: string, q: string, puce: string?, interface: boolean?, pan: string? }
-- même ordre qu'Assistance.Hints ; ailleurs, toujours ID.<identifiant>, jamais un numéro. Aussi les pages du grimoire.
local AideTextes = {
	{
		t = "Bienvenue !",
		x = "Suis la flèche jusqu'à ta base.",
		q = "Perdu ? Le bouton Accueil te ramène chez toi.",
		pan = "Ta base",
	},
	{
		t = "Ton premier dragon",
		x = "Pose ton dragon dans un habitat libre de ta base (invite Poser).",
		q = "Un dragon posé travaille seul, même quand tu es loin.",
	},
	{
		t = "La première orbe",
		x = "Ton dragon emporte ses orbes jusqu'au bassin de collecte.",
		q = "Il repart dès que son habitat en a produit assez.",
		puce = "Observe",
	},
	{
		t = "Un lézard au travail",
		x = "Ton lézard porte l'orbe jusqu'au comptoir VENTE.",
		q = "Des lézards plus rapides, c'est plus de pièces.",
		puce = "Observe",
	},
	{
		t = "Aide-le !",
		x = "Ramasse toi-même les orbes du bassin Collecte.",
		q = "Ton sac en contient 15 au maximum.",
	},
	{
		t = "Vends tes orbes",
		x = "Passe devant le comptoir VENTE pour vider ton sac.",
		q = "La vente se fait toute seule.",
	},
	{
		t = "La zone sauvage",
		x = "Passe l'arche pour entrer dans la Prairie.",
		q = "Le bouton Sauvage t'amène devant l'arche.",
	},
	{
		t = "Vole un œuf",
		x = "Prends l'œuf dans un nid. Attention, le gardien se réveille !",
		q = "Une fois l'œuf en main, ne t'arrête plus.",
	},
	{
		t = "Cours jusqu'au village !",
		x = "Passe l'arche avant que le gardien ne te rattrape.",
		q = "S'il t'attrape, l'œuf retourne au nid. Tu pourras réessayer.",
	},
	{
		t = "Fais couver ton œuf",
		x = "Pose l'œuf dans un incubateur libre de ta base.",
		q = "La nuit, l'œuf couve deux fois plus vite.",
	},
	{
		t = "L'éclosion",
		x = "Quand ton œuf est prêt, fais-le éclore.",
		q = "Chaque nouveau dragon rejoint ton Index.",
	},
	{
		t = "Premières économies",
		x = "Vends tes orbes pour gagner des pièces.",
		q = "Tes lézards vendent aussi pour toi.",
	},
	{
		t = "Ta première amélioration",
		x = "Ouvre Améliorer et achète « Vitesse des lézards ».",
		q = "Chaque niveau rend tes lézards 8 % plus rapides.",
		puce = "Menu Améliorer",
		interface = true,
	},
	{
		t = "Un Roll gratuit",
		x = "Ouvre Lézards, puis Roll, et lance les dés.",
		q = "Lancer est gratuit. Ton premier lancer donne un lézard Commun à 250 pièces.",
		puce = "Menu Lézards",
		interface = true,
	},
	{
		t = "Adopte un lézard",
		x = "Touche Adopter : il rejoint ton équipe et porte tes orbes.",
		q = "Lancer ne coûte rien. Adopter coûte le prix affiché.",
		puce = "Menu Lézards",
		interface = true,
	},
	{
		t = "À toi de jouer !",
		x = "Ouvre l'Index et choisis ton prochain objectif.",
		q = "Compléter une rareté donne un bonus permanent.",
		interface = true,
	},
	-- V253 : ajouts après les 16 étapes de l'ancien tutoriel (même ordre qu'Assistance.Hints)
	{
		t = "Dis bonjour !",
		x = "Approche-toi de Brindeflamme et caresse-le.",
		q = "Content, il part aussitôt chercher ses premières orbes. Ordinateur : touche F.",
		puce = "Ton dragon",
	},
	{ -- V253 : baptême de l'air (bouton « Voler ! » dans la bulle, ou invite « Voler » sur le dragon)
		t = "Baptême de l'air",
		x = "Ton dragon t'invite à voler 45 secondes au-dessus du village. Touche « Voler ! ».",
		q = "Monter : Espace · Descendre : Ctrl · Élan : Maj. Il te ramène à ta base à la fin.",
		puce = "Ton dragon",
	},
	-- V253 suite : monture rapide du dragon de départ et vrai vol libre (même ordre qu'Assistance.Hints)
	{
		t = "Monte sur ton dragon",
		x = "Touche le bouton Monture (ou « Monter ! ») : Brindeflamme te prend sur son dos.",
		q = "Son harnais d'apprenti est gratuit. Pendant la balade, il ne produit pas ; il rentre à son habitat quand tu descends.",
		puce = "Bouton Monture",
		interface = true,
	},
	{
		t = "Apprends à voler",
		x = "Décolle : touche F, bouton « Voler » ou maintiens le saut. Puis vole où tu veux !",
		q = "Monter : Espace · Descendre / piqué : Ctrl · Élan : Maj · Atterrir : F. Manette : A, B, R2, Y.",
		puce = "Ton dragon",
	},
} :: { Etape }

return AideTextes
