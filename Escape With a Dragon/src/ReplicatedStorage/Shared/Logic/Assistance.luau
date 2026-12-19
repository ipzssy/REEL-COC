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
			return f.upgradeAffordable and not f.upgradeBlocksAdopt
		end,
	},
	{
		id = "roll",
		event = "rolled",
		known = function(f)
			return f.lizards >= 2
		end,
		can = function(f)
			return f.placedDragons >= 1
		end,
	},
	{
		id = "adopter_lezard",
		known = function(f)
			return f.lizards >= 2
		end,
		can = function(f)
			return f.rollAffordable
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

-- CQ final phase 1 : ordre de PROPOSITION (l'ordre de Hints reste celui de l'ancien tutoriel : il sert aux textes
-- et à la conversion des anciennes sauvegardes). Le Roll et l'adoption passent avant la première amélioration.
-- V253 : la caresse du dragon de départ passe juste après la pose (apparition -> salut -> caresse -> 1re orbe...).
Assistance.Ordre = {} :: { number }
do
	local deplaces =
		{ ameliorer_lezards = true, caresser_dragon = true, bapteme = true, monter_dragon = true, voler_libre = true }
	for i, h in Assistance.Hints do
		-- V253 suite : monter son dragon et voler librement passent AVANT le baptême de l'air (facultatif) : le vrai
		-- vol est proposé dès le 1er revenu ; le baptême ne vient qu'ensuite, s'il n'est pas devenu inutile
		if h.id == "zone_sauvage" then
			table.insert(Assistance.Ordre, Assistance.Index.monter_dragon)
			table.insert(Assistance.Ordre, Assistance.Index.voler_libre)
		end
		-- V253 : le baptême de l'air passe avant la zone sauvage (il n'est proposable qu'après la 1re amélioration ou
		-- 3 min de jeu : il ne coupe jamais le début, et découvrir le vol au village précède la 1re poursuite)
		if h.id == "zone_sauvage" then
			table.insert(Assistance.Ordre, Assistance.Index.bapteme)
		end
		if not deplaces[h.id] then
			table.insert(Assistance.Ordre, i)
		end
		if h.id == "poser_dragon" then
			table.insert(Assistance.Ordre, Assistance.Index.caresser_dragon)
		elseif h.id == "adopter_lezard" then
			table.insert(Assistance.Ordre, Assistance.Index.ameliorer_lezards)
		end
	end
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

-- Premier Roll d'un joueur qui n'a que son lézard de départ : un Commun (adoptable pour 250 pièces), une seule fois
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
