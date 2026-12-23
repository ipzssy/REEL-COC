--!strict
-- Textes de l'assistance contextuelle (refonte V2) : bulle de conseil (Tutoriel.luau) et pages du grimoire
-- (Réglages > Aide). Même ordre que Shared/Logic/Assistance.Hints.
-- t : titre · x : consigne · q : pourquoi · puce : étiquette à côté du numéro · interface : la cible est un bouton
-- xTactile, qTactile : les mêmes sur téléphone et tablette, quand x ou q nomme des touches du clavier
type Etape = {
	t: string,
	x: string,
	q: string,
	xTactile: string?,
	qTactile: string?,
	puce: string?,
	interface: boolean?,
	pan: string?,
}
-- même ordre qu'Assistance.Hints ; ailleurs, toujours ID.<identifiant>, jamais un numéro. Aussi les pages du grimoire.
local AideTextes = {
	{
		t = "Bienvenue !",
		x = "Suis le chemin doré jusqu'à ta base.",
		q = "Perdu ? Le bouton Accueil te ramène chez toi.",
		pan = "Ta base",
	},
	{
		t = "Ton premier dragon",
		x = "Pose ton dragon dans un habitat libre de ta base.",
		q = "Un dragon posé travaille seul, même quand tu es loin.",
	},
	{
		t = "La première orbe",
		x = "Ton dragon emporte ses orbes jusqu'au collecteur.",
		q = "Il repart dès que son habitat en a produit assez.",
		puce = "Observe",
	},
	{
		t = "Un lézard au travail",
		x = "Ton lézard porte les orbes du collecteur jusqu'à la vente.",
		q = "Des lézards plus rapides, c'est plus de pièces.",
		puce = "Observe",
	},
	{
		t = "Récolte tes orbes",
		x = "Va au collecteur, au milieu de ta base, et prends les orbes de ton dragon.",
		q = "Ton sac en contient 15 au maximum.",
	},
	{
		t = "Vends tes orbes",
		x = "Marche sur le tapis vert « Vente » : ton sac se vide contre des pièces.",
		q = "La vente se fait toute seule, sans bouton.",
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
		t = "Rapporte l'œuf !",
		x = "Au village, tu es à l'abri : passe l'arche avant que le gardien ne te rattrape.",
		q = "S'il t'attrape, l'œuf tombe : reprends-le vite, avant qu'il ne le ramène au nid.",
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
		t = "Des lézards plus rapides",
		x = "Ouvre Améliorer et achète « Vitesse des lézards ».",
		q = "Chaque niveau rend tes lézards 8 % plus rapides.",
		puce = "Menu Améliorer",
		interface = true,
	},
	{
		t = "Tire un lézard, c'est gratuit !",
		x = "Actionne le grand levier devant les socles de ta base.",
		q = "Tu ne paies que si tu adoptes le lézard tiré. Attention : relancer remplace ceux que tu n'as pas adoptés.",
		puce = "Socles de Roll",
	},
	{
		t = "Adopte ton lézard",
		x = "Approche-toi de son socle et choisis « Adopter ».",
		q = "Il portera tes orbes à la vente, même quand tu es loin.",
		puce = "Socles de Roll",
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
		x = "Approche-toi de ton dragon et caresse-le.",
		q = "Content, il part aussitôt chercher ses premières orbes. Ordinateur : touche F.",
		qTactile = "Content, il part aussitôt chercher ses premières orbes.",
		puce = "Ton dragon",
	},
	{ -- V253 : baptême de l'air (bouton « Voler ! » dans la bulle, ou invite « Voler » sur le dragon)
		t = "Baptême de l'air",
		x = "Ton dragon t'invite à voler 45 secondes au-dessus du village. Touche « Voler ! ».",
		q = "Monter : Espace · Descendre : C · Élan : Maj. Il te ramène à ta base à la fin.",
		qTactile = "Les boutons Monter, Descendre et Élan sont à droite de l'écran. Il te ramène à ta base à la fin.",
		puce = "Ton dragon",
	},
	-- V253 suite : monture rapide du dragon de départ et vrai vol libre (même ordre qu'Assistance.Hints)
	{
		t = "Monte sur ton dragon",
		x = "Touche le bouton Monture (ou « Monter ! ») : il te prend sur son dos.",
		q = "Son harnais est gratuit. En balade, il produit la moitié de ses orbes, puis il rentre seul à son habitat.",
		puce = "Bouton Monture",
		interface = true,
	},
	{
		t = "Apprends à voler",
		x = "Décolle : touche F (manette : Y) ou maintiens le saut. Puis vole où tu veux !",
		xTactile = "Décolle : bouton « Voler » ou maintiens le saut. Puis vole où tu veux !",
		q = "Monter : Espace · Descendre ou piquer : C · Élan : Maj · Atterrir : F. Manette : A, B, R2, Y.",
		qTactile = "Les boutons Monter, Descendre, Élan et Atterrir sont à droite de l'écran.",
		puce = "Ton dragon",
	},
	-- audit avant lancement : la suite, une fois le premier lézard au travail (même ordre qu'Assistance.Hints)
	{
		t = "Un deuxième dragon",
		x = "Retourne voler un œuf dans la Prairie : ta base a encore de la place.",
		q = "Chaque dragon posé produit ses propres orbes.",
	},
	{
		t = "Agrandis ta base",
		x = "Un dragon attend une place : ouvre Améliorer et achète un habitat.",
		q = "Un dragon posé rapporte sans arrêt, même quand tu voles.",
		puce = "Menu Améliorer",
		interface = true,
	},
	{
		t = "Des orbes plus précieuses",
		x = "Ouvre Améliorer et achète « Valeur des orbes ».",
		q = "Chaque niveau ajoute 10 % à toutes tes ventes.",
		puce = "Menu Améliorer",
		interface = true,
	},
	{
		t = "Un lézard de plus au travail",
		x = "Ouvre Améliorer et achète « Lézards actifs ».",
		q = "Deux lézards portent deux fois plus d'orbes.",
		puce = "Menu Améliorer",
		interface = true,
	},
} :: { Etape }

return AideTextes
