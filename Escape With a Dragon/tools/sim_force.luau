--!nocheck
-- Entraînement de FORCE du personnage (corrections du propriétaire, 2026-12-16) : SIMULATION d'équilibrage.
-- Compare, avec le simulateur de progression du jeu (tests/progression_sim, modèle « v10 », règle « porte ×1,2 »,
-- valeurs actuelles de GameConfig = configuration M0 de tools/analyse_cq_eco), deux façons d'obtenir la Force :
--   achat        : jeu actuel, la Force s'achète en pièces au panneau (référence) ;
--   entrainement : la Force est GRATUITE mais un niveau L n'est disponible qu'après le temps d'entraînement cumulé
--                  de Config/EntrainementForce (répétitions × cadence), en supposant que le joueur consacre la part
--                  `part` de son temps de jeu à la station (ex. 0,05 = 3 min par heure).
-- Le temps passé à la station n'est PAS retiré du temps de vol d'œufs du simulateur (limite connue, petite : la
-- part est indiquée dans le rapport). Rien n'est modifié dans GameConfig : changements EN MÉMOIRE seulement.
--
-- Usage : lune run tools/sim_force.luau <profil> <graine_debut> <graine_fin> [part1,part2,...]
--   (variable d'environnement SANS_ACHAT=1 : saute la référence « achat », déjà connue)
--   profils : base | prudent | explorateur
local Sim = require("../tests/progression_sim")
local GC = require("../src/ReplicatedStorage/Shared/Config/GameConfig")
local E = require("../src/ReplicatedStorage/Shared/Logic/Economy")
local EF = require("../src/ReplicatedStorage/Shared/Logic/EntrainementForce")
local CFG = require("../src/ReplicatedStorage/Shared/Config/EntrainementForce")
local process = require("@lune/process")
-- PISTE=1 (2026-12-18) : courbe de la Piste draconique (système unique) à la place de l'ancienne station de Force
local PISTE = process.env.PISTE == "1"
local PCFG = require("../src/ReplicatedStorage/Shared/Config/PisteDraconique")
local PL = require("../src/ReplicatedStorage/Shared/Logic/PisteDraconique")
local function cumulSecondes(L: number): number
	return if PISTE then PL.secondesCumulees(L, PCFG) else EF.secondesCumulees(L, CFG)
end
GC.Balance.Active = "F4"

local S = Sim.STRATEGIES
local function lcg(seed)
	local x = (seed * 7919 + 104729) % 2147483647
	return function()
		x = (x * 48271) % 2147483647
		return x / 2147483647
	end
end
local function between(r, a, b)
	return a + (b - a) * r()
end
-- mêmes profils que tools/analyse_cq_eco.luau (joueurs gratuits, sans Robux)
local PROFILS = {
	prudent = function(r)
		return table.clone(S.prudent), { skill = between(r, 0.88, 1.05), fixe = between(r, 7, 15) }
	end,
	base = function(r)
		return table.clone(S.actif), { skill = between(r, 0.88, 1.08), fixe = between(r, 6, 14) }
	end,
	explorateur = function(r)
		local st = table.clone(S.actif)
		st.curiosite = between(r, 0.08, 0.16)
		st.minSucc = between(r, 0.35, 0.5)
		return st, { skill = between(r, 0.95, 1.12), fixe = between(r, 5, 10) }
	end,
}

local nom = process.args[1] or "base"
local S0 = tonumber(process.args[2]) or 1
local S1 = tonumber(process.args[3]) or 10
local PARTS = {}
for p in string.gmatch(process.args[4] or "0.05", "[^,]+") do
	table.insert(PARTS, tonumber(p))
end
local mk = assert(PROFILS[nom], "profil inconnu : " .. nom)

local HMAX = 50
local STEP = 120 -- relevé toutes les 2 min de jeu
local POINTS = {}
for s = STEP, HMAX * 3600, STEP do
	table.insert(POINTS, s)
end
local NIVEAUX = { 2, 5, 10, 15, 20, 25, 30, 35, 40, 45, 50 }
local REPERES = { 3600, 5 * 3600, 10 * 3600, 25 * 3600, 50 * 3600 }

local function pct(v, p)
	local s = table.clone(v)
	table.sort(s)
	if #s == 0 then
		return nil
	end
	local i = math.clamp(math.floor(p * (#s - 1) + 1.5), 1, #s)
	return s[i]
end

-- Le simulateur ne donne pas son horloge : on la lit grâce au relevé `trace` (il écrit trace.nextSample = t + 1800 à
-- chaque pas quand la valeur lue est nil). `samples` renvoie une table jetable.
local horloge = 0
local function traceEspion()
	return setmetatable({ events = {} }, {
		__index = function(_, k)
			if k == "samples" then
				return {}
			end
			return nil
		end,
		__newindex = function(_, k, v)
			if k == "nextSample" then
				horloge = v - 1800
			end
		end,
	})
end

local SENTINELLE = 250.000123 -- prix de base marqué : reconnaît la Force dans E.upgradeCost
local coutReel = E.upgradeCost
local partActive: number? = nil

local function run(seed: number, mode: string, part: number?)
	local r = lcg(seed * 31 + #nom)
	local strat, hz = mk(r)
	local base = GC.Upgrades.Strength.Base
	if mode == "entrainement" then
		partActive = part
		GC.Upgrades.Strength.Base = SENTINELLE
		E.upgradeCost = function(b, g, lv)
			if b == SENTINELLE then
				-- niveau lv+1 disponible quand le temps d'entraînement cumulé (÷ part du temps de jeu) est écoulé
				local besoin = cumulSecondes(lv + 1) / (partActive :: number)
				return if horloge >= besoin then 0.001 else math.huge
			end
			return coutReel(b, g, lv)
		end
	end
	horloge = 0
	local ok, x = pcall(Sim.run, {
		seed = seed,
		strategy = strat,
		eggModel = "v10",
		unified = true,
		-- PISTE=1 : le bonus de vitesse de la piste (niveau de piste = niveau de Force) entre dans les poursuites
		pisteVitesse = if PISTE
				and mode == "entrainement"
				and process.env.SANS_VITESSE ~= "1"
			then function(n)
				return PL.vitesse(n, 0, PCFG) * PCFG.VitesseAvecOeuf -- poursuites : un œuf est porté
			end
			else nil,
		chaseRule = "porte",
		chaseFactor = 1.2,
		skill = hz.skill,
		calib = { fixe = hz.fixe },
		cost = { base = 25000, growth = 7, minGrowth = 1.15, decay = 0.76 },
		maxHours = 5000,
		targetRebirths = 99,
		maxPlayHours = HMAX,
		snapshots = POINTS,
		trace = traceEspion(),
	})
	GC.Upgrades.Strength.Base = base
	E.upgradeCost = coutReel
	assert(ok, x)
	local premier = {}
	local aux = {}
	for _, s in x.snapshots do
		for _, L in NIVEAUX do
			if not premier[L] and s.strength >= L then
				premier[L] = s.played
			end
		end
		for i, p in REPERES do
			if s.played == p then
				aux[i] = s
			end
		end
	end
	return premier, aux
end

local function resume(titre: string, mode: string, part: number?)
	local tps = {} -- [L] = { secondes }
	local rep = {} -- [i] = { biome = {}, rb = {}, force = {}, gagne = {} }
	local atteint = {}
	for _, L in NIVEAUX do
		tps[L], atteint[L] = {}, 0
	end
	for i in REPERES do
		rep[i] = { biome = {}, rb = {}, force = {}, gagne = {} }
	end
	local N = 0
	for seed = S0, S1 do
		local premier, aux = run(seed, mode, part)
		N += 1
		for _, L in NIVEAUX do
			if premier[L] then
				table.insert(tps[L], premier[L])
				atteint[L] += 1
			end
		end
		for i, s in aux do
			table.insert(rep[i].biome, s.biomeVole)
			table.insert(rep[i].rb, s.rebirths)
			table.insert(rep[i].force, s.strength)
			table.insert(rep[i].gagne, s.earned)
		end
	end
	print(string.format("== %s (profil %s, %d graines)", titre, nom, N))
	local l = {}
	for _, L in NIVEAUX do
		local m = pct(tps[L], 0.5)
		table.insert(
			l,
			string.format("F%d %s (%d/%d)", L, if m then string.format("%.1f h", m / 3600) else "—", atteint[L], N)
		)
	end
	print("  temps de jeu médian pour atteindre la Force : " .. table.concat(l, " · "))
	for i, p in REPERES do
		local R = rep[i]
		if #R.biome > 0 then
			print(
				string.format(
					"  à %2d h : biome volé méd. %s · Renaissances méd. %s · Force méd. %s · gagné méd. %s",
					p // 3600,
					tostring(pct(R.biome, 0.5)),
					tostring(pct(R.rb, 0.5)),
					tostring(pct(R.force, 0.5)),
					E.format(pct(R.gagne, 0.5))
				)
			)
		end
	end
end

-- coût en pièces de la Force achetée (référence)
local cumul, lignes = 0, {}
for lv = 0, GC.Upgrades.Strength.Max - 1 do
	cumul += coutReel(GC.Upgrades.Strength.Base, GC.Upgrades.Strength.Growth, lv)
	if table.find(NIVEAUX, lv + 1) then
		table.insert(lignes, string.format("F%d %s", lv + 1, E.format(cumul)))
	end
end
print("Prix cumulé de la Force achetée : " .. table.concat(lignes, " · "))
local tl = {}
for _, L in NIVEAUX do
	table.insert(tl, string.format("F%d %.0f min", L, cumulSecondes(L) / 60))
end
print("Entraînement cumulé (cadence maximale) : " .. table.concat(tl, " · "))

if not process.env.SANS_ACHAT then
	resume("ACHAT (jeu actuel)", "achat", nil)
end
for _, part in PARTS do
	resume(
		string.format("ENTRAÎNEMENT gratuit, %.0f %% du temps de jeu à la station", part * 100),
		"entrainement",
		part
	)
end
