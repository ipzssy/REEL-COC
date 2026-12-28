--!strict
-- V253 (contrôle qualité « chaque dragon doit donner l'impression d'être une véritable créature vivante ») :
-- animation PROCÉDURALE du corps, superposée aux pistes Blender. Logique pure (aucune API Roblox), testée par
-- tests/corpsvivant.spec.luau. Réglages : Shared/Config/HabitatsVol.Corps (PROVISOIRE).
--
-- Toutes les fonctions sont CONTINUES dans le temps (aucun saut de pose aux changements de phase) et déterministes :
-- même graine + même instant = même pose sur tous les clients ; deux dragons de graines différentes ne font jamais
-- le même mouvement au même instant (fréquences et phases décalées par la graine).
--
-- Angles rendus en DEGRÉS, convention des os Blender (X = plier / baisser, Z = tourner, Y = pencher) ; la conversion
-- vers les os Roblox (F·R·F, F = diag(-1, 1, -1), voir blender/scripts/export_anims.py) est faite par CreatureAnim.

local CorpsVivant = {}

export type Angles = { x: number, y: number, z: number }
export type Pose = { [string]: Angles }

-- Phases d'un vol (même forme que TrajectoireVol.Phases, sans dépendance).
export type Phases = {
	accroupi: number,
	decollage: number,
	finAller: number,
	finDepot: number,
	debutAtterrissage: number,
	total: number,
}

local function lisse(x: number): number
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end
CorpsVivant.lisse = lisse

-- Pseudo-aléatoire stable dans [0, 1[ (même valeur sur tous les clients).
local function hash(a: number, b: number): number
	local x = math.sin(a * 12.9898 + b * 78.233) * 43758.5453
	return x - math.floor(x)
end
CorpsVivant.hash = hash

-- Repli des pattes à l'instant t (secondes depuis VolDebut) : 0 = pose des pistes (au sol), 1 = repliées sous le
-- corps, < 0 = tendues vers l'avant juste avant le contact. Continu sur tout l'axe du temps.
function CorpsVivant.repliPattes(t: number, ph: Phases?, cfg: { [string]: any }): number
	if not ph or t <= 0 then
		return 0
	end
	-- décollage : les pattes poussent d'abord (au sol), puis se replient
	local debut = ph.accroupi + (ph.decollage - ph.accroupi) * cfg.RepliDebut
	local monte = lisse((t - debut) / cfg.RepliDuree)
	-- atterrissage : extension progressive, tendues avant le contact, puis amorti jusqu'à la pose de repos
	local ext0 = math.max(debut + cfg.RepliDuree, ph.debutAtterrissage - cfg.ExtensionAvance)
	local contact = ph.total
	local tendue = cfg.ExtensionTendue
	if t < ext0 then
		return monte
	elseif t < contact then
		local x = lisse((t - ext0) / math.max(0.05, contact - ext0))
		return monte + (tendue - monte) * x
	end
	local x = lisse((t - contact) / cfg.Amorti)
	return tendue * (1 - x)
end

-- Respiration (degrés de flexion du torse) : souffle lent au repos, essoufflement qui s'apaise après un vol.
-- depuisContact = secondes depuis le dernier atterrissage (math.huge si aucun) ; enVol : souffle très discret.
function CorpsVivant.respiration(
	horloge: number,
	graine: number,
	depuisContact: number,
	enVol: boolean,
	cfg: { [string]: any }
): number
	local essouffle = if depuisContact >= 0 then math.exp(-depuisContact / (cfg.EssoufflementDuree / 3)) else 0
	local freq = (cfg.RespirationFreq + cfg.EssoufflementFreq * essouffle) * (0.9 + 0.2 * graine)
	local amp = (cfg.RespirationRepos + cfg.Essoufflement * essouffle) * (if enVol then 0.35 else 1)
	-- inspiration un peu plus courte que l'expiration (forme non sinusoïdale)
	local ph = (horloge * freq + graine * 3.7) % 1
	local onde = if ph < 0.4 then math.sin(ph / 0.4 * math.pi / 2) else math.cos((ph - 0.4) / 0.6 * math.pi / 2)
	return amp * (onde * 2 - 1)
end

-- Fermeture des paupières (0 = ouvertes, 1 = fermées) : intervalles irréguliers propres à chaque dragon, parfois un
-- double clignement. Déterministe (aucun état).
function CorpsVivant.clignement(horloge: number, graine: number, cfg: { [string]: any }): number
	local P = cfg.ClignePeriode
	local d = cfg.ClignDuree
	local u = horloge + graine * 17.3
	local n = math.floor(u / P)
	local ferme = 0
	for k = n - 1, n do -- un clignement peut déborder sur la période suivante
		local t0 = k * P + hash(k, graine) * (P - 3 * d)
		local function bosse(debut: number): number
			local x = (u - debut) / d
			if x <= 0 or x >= 1 then
				return 0
			end
			return math.sin(x * math.pi)
		end
		ferme = math.max(ferme, bosse(t0))
		if hash(k + 0.5, graine) < cfg.ClignDouble then
			ferme = math.max(ferme, bosse(t0 + d * 1.6))
		end
	end
	return ferme
end

-- Cadence de battement selon la taille du dragon (diagonale de la boîte englobante, studs).
function CorpsVivant.cadenceTaille(taille: number, cfg: { [string]: any }): number
	return math.clamp(math.sqrt(cfg.TailleRef / math.max(1, taille)), cfg.CadenceTailleMin, cfg.CadenceTailleMax)
end

-- Limite de roulis selon la taille (un très grand dragon s'incline moins).
function CorpsVivant.roulisTaille(taille: number, cfg: { [string]: any }): number
	local x = math.clamp((taille - cfg.TailleRef) / cfg.TailleRef, 0, 1)
	return 1 + (cfg.RoulisTaille - 1) * x
end

-- Facteur d'allongement des ailes (espèce prioritaire, sinon famille, borné).
function CorpsVivant.facteurAiles(espece: string, famille: string, tab: { [string]: any }): number
	local f = tab.Especes[espece] or tab.Familles[famille] or 1
	return math.clamp(f, 1, tab.Max)
end

-- Cabré (radians de tangage, nez vers le haut) pendant le freinage de l'atterrissage : 0 hors atterrissage, continu.
function CorpsVivant.cabre(t: number, ph: Phases?, cfg: { [string]: any }): number
	if not ph or t < ph.debutAtterrissage or t >= ph.total then
		return 0
	end
	local x = (t - ph.debutAtterrissage) / math.max(0.05, ph.total - ph.debutAtterrissage)
	return cfg.Cabre * math.sin(x * math.pi) -- monte puis s'efface au contact
end

-- Rebond du corps synchronisé sur la boucle d'ailes (phaseAile 0..1, nil = inconnue) : studs.
function CorpsVivant.rebond(phaseAile: number?, effort: number, cfg: { [string]: any }): number
	if not phaseAile then
		return 0
	end
	return cfg.Rebond * effort * math.sin((phaseAile - cfg.DecalageBattement) * 2 * math.pi)
end

-- Vrai si la boucle d'ailes vient de passer l'instant de l'abaissement (son de battement).
function CorpsVivant.battementPasse(avant: number?, apres: number?, cfg: { [string]: any }): boolean
	if not avant or not apres then
		return false
	end
	local d = cfg.DecalageBattement
	if apres >= avant then
		return avant < d and apres >= d
	end
	return avant < d or apres >= d -- la boucle a recommencé
end

export type Etat = {
	horloge: number, -- secondes (horloge locale ou serveur)
	graine: number, -- 0..1, stable par dragon
	phase: string, -- TrajectoireVol.nomPhase (« Repos » posé)
	repli: number, -- CorpsVivant.repliPattes
	respiration: number, -- CorpsVivant.respiration
	roulis: number, -- radians (Inclinaison)
	regard: number, -- radians : cible du regard relative au corps (+ = gauche), 0 = droit devant
	regardBas: number, -- degrés : museau baissé (+) ou levé (-)
	clignement: number, -- 0..1
	complet: boolean, -- faux : niveau de détail réduit (pattes seulement)
}

local function ajoute(p: Pose, os: string, x: number, y: number, z: number)
	local a = p[os]
	if a then
		a.x += x
		a.y += y
		a.z += z
	else
		p[os] = { x = x, y = y, z = z }
	end
end

-- Pose procédurale complète : décalages (degrés) par nom d'os, pour les deux côtés (.L / .R). Les os absents du
-- squelette sont ignorés par l'appelant.
function CorpsVivant.pose(e: Etat, cfg: { [string]: any }): Pose
	local p: Pose = {}
	-- pattes : repli en vol, extension avant le contact (valeurs négatives : pattes tendues vers l'avant)
	local r = e.repli
	if math.abs(r) > 1e-3 then
		local R = cfg.Repli
		for _, c in { ".L", ".R" } do
			if r > 0 then
				ajoute(p, "Cuisse" .. c, R.Cuisse * r, 0, 0)
				ajoute(p, "Tibia" .. c, R.Tibia * r, 0, 0)
				ajoute(p, "Pied" .. c, R.Pied * r, 0, 0)
				ajoute(p, "Epaule" .. c, R.Epaule * r, 0, 0)
				ajoute(p, "AvantBras" .. c, R.AvantBras * r, 0, 0)
				ajoute(p, "Main" .. c, R.Main * r, 0, 0)
			else
				-- tendues : cuisses et bras vers l'avant, genoux à peine pliés (prêtes à recevoir le poids)
				ajoute(p, "Cuisse" .. c, -R.Cuisse * 0.6 * -r, 0, 0)
				ajoute(p, "Tibia" .. c, R.Tibia * 0.25 * -r, 0, 0)
				ajoute(p, "Epaule" .. c, -R.Epaule * 0.8 * -r, 0, 0)
				ajoute(p, "AvantBras" .. c, R.AvantBras * 0.2 * -r, 0, 0)
			end
		end
	end
	if not e.complet then
		return p
	end
	local enVol = e.phase ~= "Repos"
	local g = e.graine
	-- respiration : le torse se soulève, le bassin et la base du cou suivent un peu
	ajoute(p, "Torse", -e.respiration, 0, 0)
	ajoute(p, "Bassin", e.respiration * 0.35, 0, 0)
	ajoute(p, "Cou1", e.respiration * 0.25, 0, 0)
	-- tête et cou : regard (joueur, virage, collecteur), flânerie au repos, horizon stable en virage
	local roulisDeg = math.deg(e.roulis)
	local regard = math.deg(e.regard)
	if enVol then
		regard += roulisDeg * cfg.RegardVirage
	else
		regard += cfg.RegardFlane * (math.sin(e.horloge * 0.23 * (0.85 + 0.3 * g) + g * 11) * 0.7 + math.sin(
			e.horloge * 0.61 + g * 5
		) * 0.3)
	end
	regard = math.clamp(regard, -cfg.RegardMax, cfg.RegardMax)
	local bas = e.regardBas
	if not enVol then
		bas += 3 * math.sin(e.horloge * 0.37 + g * 7)
	end
	ajoute(p, "Cou1", bas * 0.4, 0, regard * 0.35)
	ajoute(p, "Cou2", bas * 0.3, 0, regard * 0.3)
	ajoute(p, "Tete", bas * 0.3, -roulisDeg * cfg.TeteNiveau, regard * 0.35)
	-- queue : onde de la base vers la pointe ; contre-courbure dans les virages ; relevée en vol (équilibre)
	local amp = if enVol then cfg.QueueVol else cfg.QueueRepos
	local f = (if enVol then cfg.QueueFreqVol else cfg.QueueFreqRepos) * (0.85 + 0.3 * g)
	local releve = if enVol then cfg.QueueTangage else 0
	for k = 1, 5 do
		local onde = math.sin(e.horloge * f * 2 * math.pi - k * 0.75 + g * 9) * amp * (0.6 + 0.12 * k)
		ajoute(p, "Queue" .. k, -releve / 5, 0, onde - roulisDeg * cfg.QueueVirage * k / 5)
	end
	-- ailes : freinage (balayage vers l'avant) à l'atterrissage, ouverture en vol stationnaire
	local balayage = 0
	local ouverture = 0
	if e.phase == "Atterrissage" then
		balayage = cfg.AilesFreinage * cfg.SensBalayage
	elseif e.phase == "Depot" then
		ouverture = cfg.AilesStationnaire
	end
	if balayage ~= 0 or ouverture ~= 0 then
		for _, c in { ".L", ".R" } do
			local s = if c == ".L" then 1 else -1
			ajoute(p, "AileBras" .. c, 0, -s * ouverture, s * balayage)
		end
	end
	-- paupières (convention des lézards : rotation Z)
	if e.clignement > 0 then
		ajoute(p, "Paupiere.L", 0, 0, e.clignement * 100)
		ajoute(p, "Paupiere.R", 0, 0, e.clignement * 100)
	end
	return p
end

-- Audit (F516) : gueule remise à l'endroit. « lu » = rotation que porte l'os de mâchoire, « ecrit » = celle que nous y avons
-- laissée à l'image d'avant. Rend la rotation inverse à écrire, ou nil si l'Animator n'a rien rejoué depuis (créature
-- lointaine, piste arrêtée) : on ne retourne jamais deux fois la même pose.
function CorpsVivant.machoire(lu: any, ecrit: any?): any?
	if ecrit ~= nil and lu == ecrit then
		return nil
	end
	return lu:Inverse()
end

return CorpsVivant
