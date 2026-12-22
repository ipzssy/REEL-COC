--!strict
-- Refonte V2, phase 1 : assistance contextuelle NON BLOQUANTE (remplace l'ordre imposé du tutoriel en 16 étapes).
-- Logique pure, testée avec Lune (tests/assistance.spec.luau), branchée par AssistanceService.
--  * Tout est permis dès la 1re connexion : l'assistance ne bloque, ne force, ne déplace rien.
--  * Une seule indication à la fois : la première, dans l'ordre naturel, qui n'est pas encore connue ET qui est
--    faisable maintenant (on ne montre jamais une consigne impossible). Un joueur qui fait les choses dans un autre
--    ordre valide automatiquement les indications correspondantes.
--  * Connaissances SAUVEGARDÉES (profile.assistance.done) : une indication validée ne revient jamais.
--  * Silence pendant un vol ou une poursuite (œuf porté), sur une monture et pendant un duel.
--  * CQ phase 1 : un conseil ignoré se retire seul après DisplaySeconds, puis revient de plus en plus rarement.
--  * 3 niveaux : « complet » (bulle + mise en évidence), « discret » (bulle repliée seule), « aucun » (rien).
--  * Chemin lumineux au sol : réglage séparé, désactivé par défaut (profile.assistance.path).
--  * Grimoire : toutes les pages sont consultables (CQ phase 1) ; celles vues ou validées sont marquées
--    découvertes (profile.assistance.grimoire).
-- Les identifiants sont ceux de l'ancien tutoriel (Shared/Logic/Tutorial) : les textes et les cibles d'affichage
-- existants sont réutilisés et les anciennes sauvegardes se convertissent sans perte.

local Assistance = {}

export type Facts = {
	placedDragons: number,
	unplacedDragons: number,
	orbsSold: number,
	money: number,
	lizardUpgrades: number,
	lizards: number,
	eggsSecured: number,
	incubating: number,
	hatched: number,
	eggsHeld: number,
	collector: number,
	backpack: number,
	upgradeAffordable: boolean,
	rollAffordable: boolean,
	adoptPending: boolean?, -- un lézard tiré au Roll attend d'être adopté
	upgradeBlocksAdopt: boolean?, -- l'amélioration conseillée empêcherait l'adoption recommandée juste après
	baptemeDispo: boolean?, -- V253 : baptême de l'air proposable maintenant (Shared/Logic/Bapteme.proposable)
	baptemeConnu: boolean?, -- V253 : joueur qui vole déjà ou a largement joué (Bapteme.connu) : jamais proposé
	-- V253 suite : monture rapide du dragon de départ (Shared/Logic/MontureDepart)
	revenu: number?, -- pièces gagnées depuis la création du profil (totalEarned)
	montureDispo: boolean?, -- une monture (ou le dragon de départ avec son harnais) peut être montée maintenant
	montureConnue: boolean?, -- monture choisie, selle possédée ou Renaissance : le joueur sait déjà monter
	-- Audit avant lancement (F20, F53) : suite logique après l'introduction, achats utiles
	habitats: number?, -- habitats achetés
	habitatPayable: boolean?,
	valeurOrbes: number?, -- niveaux de « Valeur des orbes »
	valeurPayable: boolean?,
	lezardsActifs: number?, -- niveaux de « Lézards actifs »
	lezardsPayable: boolean?,
}
export type Context = {
	carryingEgg: boolean, -- vol en cours (le gardien poursuit le porteur) : silence
	duel: boolean, -- duel (phases suivantes) : silence
	mounted: boolean?, -- sur une monture (vol, course) : silence
	busy: boolean?, -- CQ final phase 1 : action importante en cours (cinématique d'éclosion, combat…) : silence
	night: boolean, -- arche fermée : pas d'indication vers la zone sauvage
	now: number,
	snoozed: { [string]: number }?, -- « Plus tard » : identifiant -> fin du report (non sauvegardé)
}
export type State = {
	level: string,
	path: boolean,
	done: { [string]: boolean },
	grimoire: { [string]: boolean },
}
type Hint = {
	id: string,
	event: string?, -- fait réel qui valide l'indication
	known: ((Facts) -> boolean)?, -- validation automatique par la sauvegarde
	can: ((Facts, Context) -> boolean)?, -- faisable maintenant ?
	hidden: boolean?, -- jamais affichée (silence), seulement apprise et rangée dans le grimoire
	monte: boolean?, -- V253 suite : seule sorte d'indication montrée à dos de dragon (apprendre à voler)
}

Assistance.Levels = { "complet", "discret", "aucun" }
Assistance.SnoozeSeconds = 300 -- PROVISOIRE : « Plus tard » repousse l'indication de 5 minutes
-- CQ phase 1 : un conseil affiché sans être suivi se retire seul au bout de DisplaySeconds, puis revient après
-- IgnoreDelays[n] secondes (n = nombre de fois où il a été ignoré pendant la session). PROVISOIRE.
Assistance.DisplaySeconds = 60
Assistance.IgnoreDelays = { 120, 600, 1800 }

local function oeufFait(f: Facts): boolean
	return f.eggsSecured >= 1 or f.incubating + f.hatched >= 1
end

-- ordre naturel (celui de l'ancien tutoriel), mais aucune indication n'attend la précédente
Assistance.Hints = {
	{
		id = "rejoindre_base",
		event = "entered_base",
		known = function(f)
			return f.placedDragons >= 1
		end,
	},
	{
		id = "poser_dragon",
		known = function(f)
			return f.placedDragons >= 1
		end,
		can = function(f)
			return f.unplacedDragons >= 1
		end,
	},
	{
		id = "premiere_orbe",
		event = "orb_produced",
		known = function(f)
			return f.orbsSold >= 1
		end,
		can = function(f)
			return f.placedDragons >= 1
		end,
	},
	{
		id = "lezard_transporte",
		event = "lizard_delivered",
		known = function(f)
			return f.orbsSold >= 1
		end,
		can = function(f)
			return f.placedDragons >= 1 and f.lizards >= 1
		end,
	},
	{
		id = "ramasser_orbes",
		event = "orb_picked",
		known = function(f)
			return f.orbsSold >= 1 or f.backpack >= 1
		end,
		can = function(f)
			return f.collector >= 1
		end,
	},
	{
		id = "vendre",
		known = function(f)
			return f.orbsSold >= 1
		end,
		can = function(f)
			return f.backpack >= 1
		end,
	},
	{
		id = "zone_sauvage",
		event = "entered_wild",
		known = oeufFait,
		can = function(f, c)
			return not c.night and f.placedDragons >= 1
		end,
	},
	{
		id = "voler_oeuf",
		event = "egg_stolen",
		known = oeufFait,
		can = function(f, c)
			return not c.night and f.placedDragons >= 1
		end,
	},
	{ id = "oeuf_a_l_abri", event = "egg_secured", known = oeufFait, hidden = true }, -- pendant le vol : silence
	{
		id = "incuber",
		known = function(f)
			return f.incubating + f.hatched >= 1
		end,
		can = function(f)
			return f.eggsHeld >= 1
		end,
	},
	{
		id = "eclosion",
		known = function(f)
			return f.hatched >= 1
		end,
		can = function(f)
			return f.incubating >= 1
		end,
	},
	{ -- l'ancien objectif « économiser 200 pièces » n'est plus une consigne : seulement une page du grimoire
		id = "economies",
		known = function(f)
			return f.money >= 200
		end,
		hidden = true,
	},
	{
		id = "ameliorer_lezards",
		known = function(f)
			return f.lizardUpgrades >= 1
		end,
		-- CQ final phase 1 : après le Roll et l'adoption, et jamais si la dépense bloque l'adoption suivante
		can = function(f)
			return f.lizards >= 1 and f.upgradeAffordable and not f.upgradeBlocksAdopt
		end,
	},
	{
		-- V324 : le lancement est GRATUIT et aucun lézard n'est offert au départ : toujours faisable, connu dès le
		-- premier lézard (audit F20 : l'ancienne condition, 2 lézards et un prix, taisait le conseil)
		id = "roll",
		event = "rolled",
		known = function(f)
			return f.lizards >= 1
		end,
	},
	{
		id = "adopter_lezard",
		known = function(f)
			return f.lizards >= 1
		end,
		-- un lézard tiré attend sur son socle et le joueur a de quoi l'adopter
		can = function(f)
			return f.adoptPending == true and f.rollAffordable
		end,
	},
	{
		id = "ouvrir_index",
		event = "index_opened",
		-- CQ final phase 1 : pas de « À toi de jouer ! » tant qu'un lézard tiré attend son adoption
		can = function(f)
			return f.hatched >= 1 and not f.adoptPending
		end,
	},
	-- ===== Ajouts APRÈS les 16 étapes de l'ancien tutoriel (V253) : leurs numéros ne bougent pas (fromTutorial,
	-- AideTextes). L'ordre de PROPOSITION est fixé par Assistance.Ordre ci-dessous.
	{ -- V253 : 1re interaction, le dragon de départ (posé d'office) attend une caresse avant de décoller
		id = "caresser_dragon",
		event = "dragon_caresse",
		-- un joueur qui a déjà joué n'a pas besoin de ce conseil
		known = function(f)
			return f.orbsSold >= 1 or f.hatched >= 1 or f.lizards >= 2 or f.lizardUpgrades >= 1 or f.money >= 100
		end,
		-- V294 (2026-12-18) : jamais la nuit, le dragon dort et l'invite « Caresser » est coupée (conseil impossible)
		can = function(f, c)
			return not c.night and f.placedDragons >= 1
		end,
	},
	{ -- V253 : baptême de l'air (une fois par profil), après la 1re amélioration ou 3 min de jeu après le 1er revenu.
		-- Conditions calculées par Shared/Logic/Bapteme (AssistanceService) ; validé au décollage (« bapteme_fait »).
		id = "bapteme",
		event = "bapteme_fait",
		known = function(f)
			return f.baptemeConnu == true
		end,
		can = function(f)
			return f.baptemeDispo == true
		end,
	},
	{ -- V253 suite : monter son dragon de départ dès le premier revenu (harnais d'apprenti gratuit, bouton Monture)
		id = "monter_dragon",
		event = "monte_dragon",
		known = function(f)
			return f.montureConnue == true
		end,
		can = function(f)
			return f.montureDispo == true and (f.revenu or 0) > 0
		end,
	},
	{ -- V253 suite : apprendre à voler librement (vrai système de vol) ; montrée aussi en selle, validée au décollage
		id = "voler_libre",
		event = "vol_libre",
		monte = true,
		known = function(f)
			return f.montureConnue == true
		end,
		can = function(f)
			return f.montureDispo == true and (f.revenu or 0) > 0
		end,
	},
	-- ===== Audit avant lancement (F20, F53) : la suite, une fois le premier lézard au travail =====
	{
		id = "deuxieme_oeuf",
		known = function(f)
			-- deux dragons suffisent : introduction passée, le dragon offert ne compte ni comme œuf ni comme éclosion, et le
			-- conseil disait « ta base a encore de la place » devant une base pleine
			return f.eggsSecured >= 2 or f.hatched >= 2 or f.placedDragons + f.unplacedDragons >= 2
		end,
		can = function(f, c)
			return not c.night and f.hatched >= 1
		end,
	},
	{ -- un dragon attend une place : un habitat de plus rapporte tout de suite
		id = "agrandir_base",
		known = function(f)
			return (f.habitats or 0) >= 1
		end,
		can = function(f)
			return f.unplacedDragons >= 1 and f.habitatPayable == true and not f.upgradeBlocksAdopt
		end,
	},
	{
		id = "valeur_orbes",
		known = function(f)
			return (f.valeurOrbes or 0) >= 1
		end,
		can = function(f)
			return f.valeurPayable == true and not f.upgradeBlocksAdopt
		end,
	},
	{ -- seulement avec un deuxième lézard à mettre au travail
		id = "plus_de_lezards",
		known = function(f)
			return (f.lezardsActifs or 0) >= 1
		end,
		can = function(f)
			return f.lizards >= 2 and f.lezardsPayable == true
		end,
	},
} :: { Hint }

Assistance.Index = {} :: { [string]: number }
for i, h in Assistance.Hints do
	Assistance.Index[h.id] = i
end

function Assistance.new(level: string?): State
	-- V312 (2026-12-19) : chemin lumineux au sol ACTIF par défaut (l'aide passe par le monde, plus par des fenêtres)
	return { level = level or "complet", path = true, cheminV312 = true, done = {}, grimoire = {} }
end

-- Valide automatiquement tout ce que la sauvegarde prouve déjà. Modifie `s` ; renvoie vrai si quelque chose a changé.
function Assistance.learn(s: State, f: Facts): boolean
	local changed = false
	for _, h in Assistance.Hints do
		if not s.done[h.id] and h.known and h.known(f) then
			s.done[h.id] = true
			s.grimoire[h.id] = true
			changed = true
		end
	end
	return changed
end

-- Un fait réel vient de se produire (validation automatique). Renvoie vrai si une indication a été apprise.
function Assistance.event(s: State, event: string, f: Facts): boolean
	local changed = false
	for _, h in Assistance.Hints do
		if h.event == event and not s.done[h.id] then
			s.done[h.id] = true
			s.grimoire[h.id] = true
			changed = true
		end
	end
	return Assistance.learn(s, f) or changed
end

-- Ordre de PROPOSITION (l'ordre de Hints reste celui de l'ancien tutoriel : il sert aux textes et à la conversion des
-- anciennes sauvegardes). Audit avant lancement (F20) : récolter et vendre, tirer un lézard (gratuit), l'adopter, puis
-- un deuxième œuf et les achats qui rapportent. Monter et voler passent avant le baptême de l'air, facultatif.
Assistance.Ordre = {} :: { number }
for _, id in
	{
		"rejoindre_base",
		"poser_dragon",
		"caresser_dragon",
		"premiere_orbe",
		"lezard_transporte",
		"ramasser_orbes",
		"vendre",
		"roll",
		"adopter_lezard",
		"monter_dragon",
		"voler_libre",
		"bapteme",
		"zone_sauvage",
		"voler_oeuf",
		"oeuf_a_l_abri",
		"incuber",
		"eclosion",
		"agrandir_base",
		"deuxieme_oeuf",
		"valeur_orbes",
		"ameliorer_lezards",
		"plus_de_lezards",
		"economies",
		"ouvrir_index",
	}
do
	table.insert(Assistance.Ordre, Assistance.Index[id])
end

-- Dragons qui attendent VRAIMENT un habitat, et habitats vides. Un habitat vide accueille d'abord un dragon en réserve :
-- en acheter un de plus ne servirait à rien (audit F98).
function Assistance.habitats(places: number, occupes: number, reserve: number): (number, number)
	local vides = math.max(0, places - occupes)
	return math.max(0, reserve - vides), vides
end

-- Achat utile le plus accessible (audit F53 : 6 000 pièces dormaient au bout de 30 minutes, l'objectif de l'écran ne
-- parlait que de l'Index). Chaque prix est pondéré par ce que l'achat apporte MAINTENANT ; le plus petit gagne.
export type Achats = {
	sansHabitat: number, -- dragons qui attendent une place
	libres: number?, -- habitats vides : en acheter un de plus ne servirait à rien
	deborde: boolean, -- les orbes s'accumulent : les lézards ne suivent plus
	lezards: number, -- lézards possédés
	actifs: number, -- lézards qui peuvent travailler en même temps
	prix: { [string]: number }, -- amélioration -> prix du prochain niveau (absente : niveau maximal)
}
function Assistance.achat(a: Achats): (string?, number)
	local poids: { [string]: number } = {
		ProductionSlots = if a.sansHabitat > 0 then 0.5 elseif (a.libres or 0) > 0 then math.huge else 1.6,
		OrbSellValue = 1,
		LizardHarvestSpeed = if a.lezards == 0 then math.huge elseif a.deborde then 0.6 else 2,
		LizardSlots = if a.lezards <= a.actifs then math.huge elseif a.deborde then 0.5 else 1.8,
		RollSlots = 1.5,
		RollLuck = 2.5,
	}
	local id: string? = nil
	local note, cout = math.huge, 0
	for _, x in { "ProductionSlots", "OrbSellValue", "LizardHarvestSpeed", "LizardSlots", "RollSlots", "RollLuck" } do
		local p = a.prix[x]
		if p and p * poids[x] < note then
			id, note, cout = x, p * poids[x], p
		end
	end
	return id, cout
end

-- L'indication à montrer maintenant (nil : rien). Ne modifie pas l'état.
function Assistance.pick(s: State, f: Facts, c: Context): string?
	if s.level == "aucun" or c.carryingEgg or c.duel or c.busy then
		return nil
	end
	for _, i in Assistance.Ordre do
		local h = Assistance.Hints[i]
		if c.mounted and not h.monte then
			continue -- à dos de dragon : seulement « apprends à voler »
		end
		if not h.hidden and not s.done[h.id] and not (h.known and h.known(f)) then
			local report = c.snoozed and c.snoozed[h.id]
			if (not report or report <= c.now) and (not h.can or h.can(f, c)) then
				return h.id
			end
		end
	end
	return nil
end

-- Ancien tutoriel -> connaissances : toutes les étapes déjà passées sont connues (rien n'est perdu ni refait).
-- V253 : un tutoriel TERMINÉ (step > AnciennesEtapes) rend aussi connues les indications ajoutées depuis.
Assistance.AnciennesEtapes = 16 -- nombre d'étapes de l'ancien tutoriel (Shared/Logic/Tutorial, vérifié par le test)
function Assistance.fromTutorial(s: State, step: number?)
	local fini = step ~= nil and step > Assistance.AnciennesEtapes
	for i, h in Assistance.Hints do
		if step and (i < step or fini) then
			s.done[h.id] = true
			s.grimoire[h.id] = true
		end
	end
end

-- Premier Roll d'un joueur sans lézard (ou avec son seul lézard de départ, anciens profils) : un Commun (adoptable pour 250 pièces), une seule fois
-- par profil (`used` = drapeau enregistré). Ne dépend plus d'une étape : valable que l'aide soit active ou non.
function Assistance.guaranteedRoll(used: boolean?, lizards: number): boolean
	return not used and lizards <= 1
end

-- Premier œuf du profil : incubation plafonnée (GameConfig.Eggs.TutorialIncubationSeconds), aide ou pas.
function Assistance.firstEggFast(hatched: number): boolean
	return hatched == 0
end

-- Délai avant le retour d'un conseil ignoré pour la n-ième fois (n ≥ 1) : de plus en plus long, plafonné.
function Assistance.ignoreDelay(n: number): number
	local d = Assistance.IgnoreDelays
	return d[math.clamp(math.floor(n), 1, #d)]
end

-- CQ phase 1 (petits écrans) : facteur appliqué à toute la bulle sur téléphone pour que la consigne (1,2 rem) fasse au
-- moins MinTextPx pixels, sans que la bulle dépasse MaxWidthShare de la largeur de l'écran. 1 hors téléphone.
Assistance.MinTextPx = 12
Assistance.MaxWidthShare = 0.5
function Assistance.bubbleScale(rem: number, phone: boolean, screenWidth: number, widthRem: number): number
	if not phone or rem <= 0 then
		return 1
	end
	local wanted = Assistance.MinTextPx / (1.2 * rem)
	local cap = Assistance.MaxWidthShare * screenWidth / (widthRem * rem)
	return math.max(1, math.min(wanted, cap))
end

function Assistance.validLevel(level: any): boolean
	return level == "complet" or level == "discret" or level == "aucun"
end

return Assistance
