--!strict
-- Tutoriel en 16 étapes : progression PURE, testée avec Lune, branchée par TutorialService (serveur) et affichée par
-- UI/Tutoriel (client). Aucune récompense, aucun texte : seulement l'ordre et les conditions.
-- Le serveur signale des faits réels (« un œuf a été volé ») ; le client ne peut ni avancer ni terminer une étape.
-- state.step : 1 à 16 = étape en cours, 17 = terminé. state.count : avancement dans l'étape (ex. 2 orbes sur 3).
-- `done(facts)` : étape déjà satisfaite par la sauvegarde (joueur qui a joué sans suivre la flèche) : elle est sautée.

local Tutorial = {}

export type State = { step: number, count: number, paused: boolean, skipped: boolean }
export type Facts = {
	placedDragons: number,
	orbsSold: number,
	money: number,
	lizardUpgrades: number,
	lizards: number,
	eggsSecured: number,
	incubating: number,
	hatched: number,
	eggsHeld: number?, -- œufs gardés dans l'inventaire (hors œuf porté) ; CQ V10 final
	eggExposed: number?, -- 1 : un œuf est porté HORS du village (pas encore à l'abri) ; CQ V10 final
}
type Step = { id: string, event: string, count: number, done: ((Facts) -> boolean)? }

Tutorial.SavingsGoal = 200 -- PROVISOIRE (planche 18)

-- ORDRE PROVISOIRE (2026-12-11, mesure en jeu) : le vol et l'éclosion de l'œuf passent juste après la première vente.
-- Le joueur gagne de l'argent pendant ce temps et le 2ᵉ dragon double presque la production avant les deux achats
-- (200 pièces puis 250) : environ 5 minutes d'attente en moins, sans changer aucun prix. Ordre de la planche 18 :
-- base, dragon, orbe, lézard, récolte, vente, économies, amélioration, Roll, adoption, sauvage, vol, abri, incubation,
-- éclosion, Index.

Tutorial.Steps = {
	{ id = "rejoindre_base", event = "entered_base", count = 1 },
	{
		id = "poser_dragon",
		event = "dragon_placed",
		count = 1,
		done = function(f: Facts)
			return f.placedDragons >= 1
		end,
	},
	{ id = "premiere_orbe", event = "orb_produced", count = 1 },
	{ id = "lezard_transporte", event = "lizard_delivered", count = 1 },
	{ id = "ramasser_orbes", event = "orb_picked", count = 3 },
	{
		id = "vendre",
		event = "orbs_sold",
		count = 1,
		done = function(f: Facts)
			return f.orbsSold >= 1
		end,
	},
	{ id = "zone_sauvage", event = "entered_wild", count = 1 },
	{ id = "voler_oeuf", event = "egg_stolen", count = 1 },
	{
		id = "oeuf_a_l_abri",
		event = "egg_secured",
		count = 1,
		-- CQ V10 final (mesuré : 8 -> 10 alors que l'œuf volé était encore dans la Prairie) : un ancien œuf mis à l'abri
		-- ne valide pas l'étape tant que l'œuf porté est exposé.
		done = function(f: Facts)
			return f.eggsSecured >= 1 and (f.eggExposed or 0) == 0
		end,
	},
	{
		id = "incuber",
		event = "egg_incubated",
		count = 1,
		done = function(f: Facts)
			return f.incubating + f.hatched >= 1
		end,
	},
	{
		id = "eclosion",
		event = "egg_hatched",
		count = 1,
		done = function(f: Facts)
			return f.hatched >= 1
		end,
	},
	{
		id = "economies",
		event = "money_changed",
		count = 1,
		done = function(f: Facts)
			return f.money >= Tutorial.SavingsGoal
		end,
	},
	{
		id = "ameliorer_lezards",
		event = "lizard_upgrade",
		count = 1,
		done = function(f: Facts)
			return f.lizardUpgrades >= 1
		end,
	},
	{ id = "roll", event = "rolled", count = 1 },
	{
		id = "adopter_lezard",
		event = "lizard_bought",
		count = 1,
		done = function(f: Facts)
			return f.lizards >= 2
		end,
	},
	{ id = "ouvrir_index", event = "index_opened", count = 1 },
} :: { Step }

Tutorial.Finished = #Tutorial.Steps + 1

-- identifiant -> numéro : le reste du jeu ne dépend jamais de l'ordre des étapes
Tutorial.Index = {} :: { [string]: number }
for i, s in Tutorial.Steps do
	Tutorial.Index[s.id] = i
end

-- L'œuf volé peut être repris par le gardien : on revient à « voler un œuf » tant qu'il n'est pas à l'abri.
local STEAL, SECURE = Tutorial.Index.voler_oeuf, Tutorial.Index.oeuf_a_l_abri

function Tutorial.new(step: number?): State
	return {
		step = math.clamp(math.floor(step or 1), 1, Tutorial.Finished),
		count = 0,
		paused = false,
		skipped = false,
	}
end

function Tutorial.isFinished(s: State): boolean
	return s.step >= Tutorial.Finished
end

-- L'étape à afficher (nil : terminé, passé ou en pause)
function Tutorial.current(s: State): Step?
	if s.paused or s.skipped or Tutorial.isFinished(s) then
		return nil
	end
	return Tutorial.Steps[s.step]
end

-- Saute les étapes déjà satisfaites par la sauvegarde. Renvoie un NOUVEL état.
function Tutorial.catchUp(s: State, facts: Facts): State
	local n = table.clone(s)
	while not Tutorial.isFinished(n) do
		local done = Tutorial.Steps[n.step].done
		if not done or not done(facts) then
			break
		end
		n.step += 1
		n.count = 0
	end
	return n
end

-- CQ V10 final (mesuré dans Studio) : à l'étape « pose l'œuf », un joueur qui n'a plus aucun œuf (œuf porté repris par
-- le gardien, ou perdu à la déconnexion dans la zone sauvage) restait bloqué devant une consigne impossible.
-- Il revient à « vole un œuf ». Appelé à la perte d'un œuf et au chargement de la sauvegarde. Renvoie un NOUVEL état.
function Tutorial.sansOeuf(s: State, facts: Facts): State
	local n = table.clone(s)
	if n.step == Tutorial.Index.incuber and (facts.eggsHeld or 0) + facts.incubating + facts.hatched == 0 then
		n.step, n.count = STEAL, 0
	end
	return n
end

-- Un fait vient de se produire. Renvoie le nouvel état et vrai si une étape vient d'être terminée.
-- En pause, la progression continue : le joueur qui reprend n'a rien à refaire.
function Tutorial.advance(s: State, event: string, amount: number, facts: Facts): (State, boolean)
	if Tutorial.isFinished(s) then
		return s, false
	end
	local n = table.clone(s)
	if event == "egg_lost" then
		if n.step == SECURE then
			n.step, n.count = STEAL, 0
		end
		return Tutorial.sansOeuf(n, facts), false
	end
	local step = Tutorial.Steps[n.step]
	-- une étape à condition attend la condition, pas seulement le signal (« money_changed » à 12 pièces ne suffit pas)
	if step.done then
		n = Tutorial.catchUp(n, facts)
	elseif step.event == event and amount > 0 then
		n.count += amount
		if n.count >= step.count then
			n.step += 1
			n.count = 0
			n = Tutorial.catchUp(n, facts)
		end
	end
	return n, n.step > s.step
end

-- CQ V10 (validé) : le PREMIER Roll fait à l'étape « roll » donne un lézard Commun (adoption 250 pièces), une seule fois
-- par profil (`used` = drapeau enregistré dans la sauvegarde). Hors tutoriel, en pause ou après : tirage normal.
function Tutorial.guaranteedRoll(s: State?, used: boolean?): boolean
	if not s or used then
		return false
	end
	local step = Tutorial.current(s)
	return step ~= nil and step.id == "roll"
end

-- Choix déterministe d'un Commun parmi `ids` (triés) avec un nombre r dans [0, 1[.
function Tutorial.pickCommon(ids: { string }, r: number): string?
	if #ids == 0 then
		return nil
	end
	local sorted = table.clone(ids)
	table.sort(sorted)
	return sorted[math.clamp(math.floor(r * #sorted) + 1, 1, #sorted)]
end

-- « Plus tard » (vrai) ou « Reprendre » (faux, aussi après « Passer »)
function Tutorial.pause(s: State, paused: boolean): State
	local n = table.clone(s)
	n.paused = paused
	n.skipped = n.skipped and paused
	return n
end

-- « Passer le tutoriel » : plus rien à l'écran, sans rien donner ni retirer. L'étape est gardée : le joueur peut
-- reprendre depuis les Réglages (demande de l'utilisateur, 2026-12-11).
function Tutorial.skip(s: State): State
	local n = table.clone(s)
	n.paused = false
	n.skipped = not Tutorial.isFinished(s)
	return n
end

return Tutorial
