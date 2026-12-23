--!strict
-- Arène « Colisée des Blasons » (finalisation) : duels 1 contre 1, serveur AUTORITAIRE. PROVISOIRE, non testé en jeu.
-- - Le client n'envoie que des intentions (équipe, file, choix du dragon, esquive / capacité / ultime, abandon).
--   Toutes les remotes passent par Guard.on ; tout est revalidé ici (propriété des dragons, phase, recharges).
-- - Combat : AreneCombat (logique pure, pas de 0,1 s, boucle à 10 Hz) ; statistiques normalisées (seul le kit compte).
-- - Match : AreneMatch (2 manches gagnantes, choix caché, nul, abandon, déconnexion).
-- - File : AreneFile (fenêtre de cote qui s'élargit, anti-répétition) ; sans adversaire présent après le délai :
--   Reflet = copie de l'équipe d'un joueur de cote proche, pilotée par l'IA et TOUJOURS signalée « Reflet · IA ».
-- - Progression : AreneProgression (cote, points, paliers, médailles, récompenses déterminées) dans profile.arena.
-- - Entraînement : mannequin IA réglable, aucun point ni médaille.
-- - Aucune perte en cas de défaite : les dragons ne quittent pas leurs perchoirs et continuent de produire.
-- - Déconnexion pendant un match classé : défaite enregistrée avant la sauvegarde finale (DataService.Releasing),
--   sans aucune perte matérielle ni médaille ; l'adversaire gagne.
-- - Un seul duel à la fois (une seule piste) ; les autres attendent dans la file.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local DataStoreService = game:GetService("DataStoreService")

local Shared = game.ReplicatedStorage.Shared
local Cfg = require(Shared.Config.Arene)
local Catalog = require(Shared.Catalog)
local Net = require(Shared.Net)
local AreneCombat = require(Shared.Logic.AreneCombat)
local AreneMatch = require(Shared.Logic.AreneMatch)
local AreneFile = require(Shared.Logic.AreneFile)
local AreneProgression = require(Shared.Logic.AreneProgression)
local ModelFactory = require(Shared.Util.ModelFactory)
local Guard = require(script.Parent.Guard)
local Session = require(script.Parent.Session)
local DataService = require(script.Parent.DataService)
local MoveWatchService = require(script.Parent.MoveWatchService)
local Colisee = require(script.Parent.Parent.World.Colisee)

local ArenaService = {}

type Carte = {
	uid: string,
	species: string,
	nom: string,
	rarete: string,
	mutation: string?,
	depart: boolean?, -- dragon de départ : apparence exclusive
	famille: string,
	element: string,
	fiche: AreneCombat.Fiche,
}

type CoteDuel = {
	player: Player?, -- nil : IA
	nom: string,
	ia: boolean,
	reflet: number?, -- propriétaire du Reflet (UserId)
	competence: number,
	cote: number,
	equipe: { Carte },
}

type Duel = {
	id: number,
	mode: string, -- "classe" | "entrainement"
	match: AreneMatch.Match,
	cotes: { [string]: CoteDuel },
	phase: string, -- "intro" | "choix" | "combat" | "fin"
	manche: AreneCombat.Manche?,
	modeles: { [string]: Model },
	rng: Random,
	applique: boolean,
}

local file: { AreneFile.Entree } = {}
local historique: { AreneFile.Rencontre } = {}
local instantanes: { [number]: AreneFile.Instantane } = {}
local duelDe: { [Player]: { duel: Duel, cote: string } } = {}
local enCours: Duel? = nil
local prochainId = 0
local classement: { { nom: string, points: number } } = {}
local derniereEcriture: { [number]: number } = {}

local evEvent = Net.event("ArenaEvent")
local evState = Net.event("ArenaState")
local evProfil = Net.event("ArenaProfile")

-- ===== profil =====
local function arena(player: Player): { [string]: any }?
	local p = Session.profile(player)
	if not p then
		return nil
	end
	p.arena = AreneProgression.normaliser(p.arena, Cfg)
	AreneProgression.remiseSaison(p.arena, Cfg.Cote.Saison, Cfg)
	return p.arena
end

local function carte(uid: string, d: { [string]: any }): Carte?
	local sp = Catalog.Dragons[d.species]
	if not sp then
		return nil
	end
	local f = AreneCombat.fiche(sp.archetype, sp.element, Cfg)
	if not f then
		return nil
	end
	return {
		uid = uid,
		species = sp.id,
		nom = d.name or sp.name,
		rarete = sp.rarity,
		mutation = d.mutation,
		depart = d.depart == true,
		famille = sp.archetype,
		element = sp.element,
		fiche = f,
	}
end

-- Équipe validée : dragons possédés de profile.combat.team, complétée par les premiers dragons (ordre des uid).
local function equipe(player: Player): { Carte }
	local p = Session.profile(player)
	if not p then
		return {}
	end
	p.combat = p.combat or { team = {}, wins = 0, losses = 0, rating = 0, lastFightAt = 0 }
	local out, vus = {}, {}
	for _, uid in p.combat.team or {} do
		local d = p.dragons[uid]
		local c = d and not vus[uid] and carte(uid, d)
		if c and #out < Cfg.Match.TailleEquipe then
			table.insert(out, c)
			vus[uid] = true
		end
	end
	if #out < Cfg.Match.TailleEquipe then
		local uids = {}
		for uid in p.dragons do
			table.insert(uids, uid)
		end
		table.sort(uids, function(a, b)
			return (tonumber(a) or 0) < (tonumber(b) or 0)
		end)
		for _, uid in uids do
			if #out >= Cfg.Match.TailleEquipe then
				break
			end
			local c = not vus[uid] and carte(uid, p.dragons[uid])
			if c then
				table.insert(out, c)
				vus[uid] = true
			end
		end
	end
	return out
end

local function noterInstantane(player: Player)
	local a = arena(player)
	if not a then
		return
	end
	local eq = {}
	for _, c in equipe(player) do
		-- jamais de donnée personnelle : espèce et mutation seulement
		table.insert(eq, { species = c.species, mutation = c.mutation, depart = c.depart })
	end
	instantanes[player.UserId] = { proprietaire = player.UserId, nom = player.DisplayName, cote = a.cote, equipe = eq }
end

local function carteVue(c: Carte): { [string]: any }
	return {
		uid = c.uid,
		species = c.species,
		nom = c.nom,
		rarete = c.rarete,
		mutation = c.mutation,
		depart = c.depart,
		famille = c.famille,
		element = c.element,
		capacite = Cfg.Familles[c.famille].nom,
		ultime = Cfg.Ultimes[c.element].nom,
		indice = c.fiche.indice,
		pv = c.fiche.pv,
	}
end

local function envoyerProfil(player: Player)
	local a = arena(player)
	local p = Session.profile(player)
	if not a or not p then
		return
	end
	local candidats = {}
	for uid, d in p.dragons do
		local c = carte(uid, d)
		if c then
			table.insert(candidats, carteVue(c))
		end
	end
	table.sort(candidats, function(x, y)
		return x.indice > y.indice or (x.indice == y.indice and x.uid < y.uid)
	end)
	local eq = {}
	for _, c in equipe(player) do
		table.insert(eq, carteVue(c))
	end
	local attente: number? = nil
	for _, e in file do
		if e.id == player.UserId then
			attente = e.depuis
		end
	end
	local serveur = {}
	for _, pl in Players:GetPlayers() do
		local x = Session.profile(pl)
		if x and x.arena and not x.adminGranted then
			table.insert(serveur, { nom = pl.DisplayName, points = math.floor(x.arena.points) })
		end
	end
	table.sort(serveur, function(x, y)
		return x.points > y.points
	end)
	evProfil:FireClient(player, {
		saison = a.saison,
		points = math.floor(a.points),
		palier = AreneProgression.palier(a.points, Cfg),
		palierMax = a.palierMax,
		medailles = a.medailles,
		-- le compteur n'est remis à zéro qu'au prochain gain : la semaine finie ne s'affiche plus
		medaillesSemaine = if a.semaine == AreneProgression.semaine(os.time()) then a.medaillesSemaine else 0,
		victoires = a.victoires,
		defaites = a.defaites,
		nuls = a.nuls,
		duels = a.duels,
		titre = a.titre,
		possede = a.possede,
		equipe = eq,
		equipeChoisie = p.combat and p.combat.team or {},
		candidats = candidats,
		enFile = attente ~= nil,
		occupe = enCours ~= nil,
		enDuel = duelDe[player] ~= nil,
		classement = classement,
		serveur = serveur,
	})
end

-- ===== personnages =====
local function racine(player: Player): BasePart?
	local ch = player.Character
	return ch and ch:FindFirstChild("HumanoidRootPart") :: BasePart?
end

local function placer(player: Player, cf: CFrame, fige: boolean)
	local r = racine(player)
	if not r then
		return
	end
	pcall(function()
		player:RequestStreamAroundAsync(cf.Position, 5)
	end)
	-- audit F108 : l'attente dure jusqu'à 5 s. Parti ou réapparu entre-temps : on relit son personnage
	r = racine(player)
	local ch = player.Character
	if not r or not ch or player.Parent ~= Players then
		return
	end
	MoveWatchService.resetPosition(player)
	r.Anchored = false
	ch:PivotTo(cf)
	r.Anchored = fige
	MoveWatchService.resetPosition(player)
end

local function rendreLaMain(player: Player)
	if player.Parent ~= Players or duelDe[player] then
		return
	end
	placer(player, CFrame.new(0, 4, Cfg.Colisee.ParvisZ - 10) * CFrame.Angles(0, math.pi, 0), false)
	player:SetAttribute("EnDuel", nil) -- jusque-là, peutJouer refuse un nouveau duel
end

-- ===== modèles des dragons sur les plots =====
local function poserDragon(duel: Duel, cote: string, c: Carte)
	local refs = Colisee.Refs
	if not refs then
		return
	end
	local ancien = duel.modeles[cote]
	if ancien then
		ancien:Destroy()
	end
	local sp = Catalog.Dragons[c.species]
	local ok, modele = pcall(ModelFactory.dragon, sp :: any, c.mutation, c.depart)
	local m: Model
	if ok and modele then
		m = modele
	else
		m = Instance.new("Model")
		local p = Instance.new("Part")
		p.Size = Vector3.new(6, 6, 10)
		p.Anchored = true
		p.Color = Catalog.rarityColor(c.rarete)
		p.Parent = m
		m.PrimaryPart = p
	end
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = false
		end
	end
	local cf = if cote == "A" then refs.plotA else refs.plotB
	local _, taille = m:GetBoundingBox()
	m:PivotTo(cf)
	local bas = m:GetBoundingBox().Position.Y - taille.Y / 2
	m:PivotTo(cf + Vector3.new(0, cf.Position.Y - bas, 0))
	m.Name = "Combattant" .. cote
	m:SetAttribute("AreneEspece", c.species)
	m:SetAttribute("AreneCote", cote)
	m:SetAttribute("AreneDuel", duel.id)
	m:SetAttribute("AreneIA", duel.cotes[cote].ia)
	m.Parent = refs.modele
	duel.modeles[cote] = m
end

local function retirerDragons(duel: Duel)
	for k, m in duel.modeles do
		m:Destroy()
		duel.modeles[k] = nil
	end
end

-- ===== envoi aux participants =====
local function humains(duel: Duel): { [string]: Player }
	local h = {}
	for k, c in duel.cotes do
		if c.player and c.player.Parent == Players then
			h[k] = c.player
		end
	end
	return h
end

local function adverse(cote: string): string
	return if cote == "A" then "B" else "A"
end

local function descriptif(duel: Duel, cote: string): { [string]: any }
	local c = duel.cotes[cote]
	local eq = {}
	for _, x in c.equipe do
		table.insert(eq, carteVue(x))
	end
	return { nom = c.nom, ia = c.ia, reflet = c.reflet ~= nil, equipe = eq }
end

local function versHumains(duel: Duel, nom: string, data: (string) -> { [string]: any })
	for cote, pl in humains(duel) do
		evEvent:FireClient(pl, nom, data(cote))
	end
end

-- ===== résultats (une seule fois par duel, idempotent) =====
local function appliquerResultats(duel: Duel)
	if duel.applique then
		return
	end
	duel.applique = true
	local m = duel.match
	local t = os.time()
	for cote, c in duel.cotes do
		local pl = c.player
		local bilan: AreneProgression.Bilan? = nil
		if pl and duel.mode == "classe" then
			local a = arena(pl)
			local p = Session.profile(pl)
			if a and p then
				local score = AreneMatch.score(m, cote)
				bilan = AreneProgression.appliquer(
					a,
					{ score = score, coteAdverse = duel.cotes[adverse(cote)].cote, abandon = m.abandon == cote, t = t },
					Cfg
				)
				p.combat = p.combat or { team = {}, wins = 0, losses = 0, rating = 0, lastFightAt = 0 }
				if score == 1 then
					p.combat.wins = (p.combat.wins or 0) + 1
				elseif score == 0 then
					p.combat.losses = (p.combat.losses or 0) + 1
				end
				p.combat.rating = a.cote
				p.combat.lastFightAt = t
			end
		end
		-- Reflet victorieux : petite part de médailles pour son propriétaire s'il est présent (rien s'il perd)
		local autre = duel.cotes[adverse(cote)]
		if c.ia and c.reflet and duel.mode == "classe" and m.gagnant == cote and autre.player then
			local proprio = Players:GetPlayerByUserId(c.reflet)
			local a = proprio and arena(proprio)
			if proprio and a then
				local g = AreneProgression.refletVictorieux(a, t, Cfg)
				if g > 0 then
					Session.notify(proprio, "Reward", `Ton Reflet a gagné un duel : +{g} médailles draconiques`)
				end
			end
		end
		if pl and pl.Parent == Players then
			local b = bilan :: any
			evEvent:FireClient(pl, "resultat", {
				mode = duel.mode,
				score = AreneMatch.score(m, cote),
				raison = m.raison,
				abandon = m.abandon,
				toi = cote,
				manches = m.manches,
				bilan = b,
				adversaire = autre.nom,
				adversaireIA = autre.ia,
			})
		end
	end
	if duel.mode == "classe" then
		local a, b = duel.cotes.A, duel.cotes.B
		if a.player and b.player then
			AreneFile.noter(historique, a.player.UserId, b.player.UserId, os.clock(), Cfg)
		end
	end
end

-- ===== classement global (OrderedDataStore saisonnier ; Studio sans accès : présents seulement) =====
local store: OrderedDataStore? = nil
local function ecrireClassement(player: Player)
	local p = Session.profile(player)
	local a = arena(player)
	if not store or not p or not a or p.adminGranted then
		return -- comptes ayant reçu un don de l'Admin : hors classements (règle existante)
	end
	if DataService.isTrialKey(player) or player.UserId <= 0 then
		return -- audit F36 : un profil d'essai n'écrit jamais dans le classement du vrai compte
	end
	local t = os.clock()
	if t - (derniereEcriture[player.UserId] or -math.huge) < Cfg.Classement.EcritureMin then
		return
	end
	derniereEcriture[player.UserId] = t
	local valeur = math.floor(a.points)
	task.spawn(function()
		pcall(function()
			(store :: OrderedDataStore):SetAsync(tostring(player.UserId), valeur)
		end)
	end)
end

local noms: { [number]: string } = {}
local function rafraichirClassement()
	local liste = {}
	if store then
		pcall(function()
			local pages = (store :: OrderedDataStore):GetSortedAsync(false, Cfg.Classement.Taille)
			for _, e in pages:GetCurrentPage() do
				local id = tonumber(e.key) or 0
				if id > 0 and not noms[id] then
					local ok, n = pcall(Players.GetNameFromUserIdAsync, Players, id)
					noms[id] = if ok then n else nil :: any -- nouvelle tentative au prochain rafraîchissement
				end
				if noms[id] then -- audit F36 : jamais de ligne « ? »
					table.insert(liste, { nom = noms[id], points = e.value })
				end
			end
		end)
	end
	classement = liste
end

-- stèles du parvis : classement global (rafraîchi toutes les 5 min) et rangs des présents (toutes les 10 s)
local function dessinerSteles()
	local refs = Colisee.Refs
	if not refs then
		return
	end
	local liste = classement
	local serveur = {}
	for _, pl in Players:GetPlayers() do
		local x = Session.profile(pl)
		if x and x.arena and not x.adminGranted then
			table.insert(serveur, { nom = pl.DisplayName, points = math.floor(x.arena.points) })
		end
	end
	table.sort(serveur, function(x, y)
		return x.points > y.points
	end)
	for i, src in { liste, serveur } do
		local cadre = refs.steles[i]
		if cadre then
			for l = 1, 10 do
				local lab = cadre:FindFirstChild("Ligne" .. l) :: TextLabel?
				local e = src[l]
				if lab then
					lab.Text = if e
						then ("%d. %s · %s (%d)"):format(
							l,
							e.nom,
							Cfg.Paliers[AreneProgression.palier(e.points, Cfg)].nom,
							e.points
						)
						elseif l == 1 then "—"
						else ""
				end
			end
		end
	end
end

-- ===== déroulé d'un duel =====
local function attendre(duel: Duel, secondes: number): boolean
	local fin = os.clock() + secondes
	while os.clock() < fin do
		if duel.match.fini then
			return false
		end
		task.wait(0.1)
	end
	return not duel.match.fini
end

local function pilote(duel: Duel, c: CoteDuel): AreneCombat.Pilote
	if not c.ia then
		return { ia = false, competence = 0 }
	end
	local rng = duel.rng
	return {
		ia = true,
		competence = c.competence,
		rng = function()
			return rng:NextNumber()
		end,
	}
end

local function jouerManche(duel: Duel): boolean
	local m = duel.match
	-- 1. choix caché (l'IA choisit au hasard parmi ses dragons disponibles)
	duel.phase = "choix"
	for cote, c in duel.cotes do
		if c.ia then
			local d = AreneMatch.disponibles(m, cote)
			AreneMatch.choisir(m, cote, d[duel.rng:NextInteger(1, #d)])
		end
	end
	versHumains(duel, "choix", function(cote)
		return { manche = m.manche, disponibles = AreneMatch.disponibles(m, cote), temps = Cfg.Match.TempsChoix }
	end)
	local fin = os.clock() + Cfg.Match.TempsChoix
	while os.clock() < fin and not m.fini and (m.A.choix == nil or m.B.choix == nil) do
		task.wait(0.1)
	end
	if m.fini then
		return false
	end
	local ia, ib = AreneMatch.validerChoix(m)
	local ca, cb = duel.cotes.A.equipe[ia], duel.cotes.B.equipe[ib]
	-- 2. présentation (horloge serveur : la manche commence au même instant pour tous)
	duel.phase = "intro"
	poserDragon(duel, "A", ca)
	poserDragon(duel, "B", cb)
	local intro = if m.manche == 1 then Cfg.Match.TempsIntro else Cfg.Match.TempsIntroSuite
	versHumains(duel, "intro", function(_cote)
		return { manche = m.manche, A = carteVue(ca), B = carteVue(cb), duree = intro }
	end)
	if not attendre(duel, intro) then
		return false
	end
	-- 3. combat à 10 Hz
	duel.phase = "combat"
	local manche =
		AreneCombat.nouvelleManche(ca.fiche, cb.fiche, pilote(duel, duel.cotes.A), pilote(duel, duel.cotes.B), Cfg)
	duel.manche = manche
	versHumains(duel, "combat", function(_cote)
		return { manche = m.manche }
	end)
	local accu = 0
	local fini = false
	local cx: RBXScriptConnection
	cx = RunService.Heartbeat:Connect(function(dt)
		if m.fini then
			fini = true
			cx:Disconnect()
			return
		end
		accu += dt
		local n = 0
		while accu >= Cfg.Combat.Pas and n < 3 and not manche.fini do -- rattrapage borné après un ralentissement
			accu -= Cfg.Combat.Pas
			n += 1
			local evs = AreneCombat.pas(manche)
			if #evs > 0 then
				evEvent:FireAllClients("fx", { duel = duel.id, evenements = evs })
			end
		end
		if n > 0 then -- 10 envois par seconde (Net), pas un par image : 14,5 Ko/s par duelliste au lieu de 2,4
			local etat = AreneCombat.instantane(manche)
			for _, pl in humains(duel) do
				evState:FireClient(pl, etat)
			end
		end
		if manche.fini then
			fini = true
			cx:Disconnect()
		end
	end)
	while not fini do
		task.wait(0.1)
	end
	duel.manche = nil
	if m.fini then
		return false
	end
	-- 4. fin de manche
	local score = manche.score :: number
	local termine = AreneMatch.finManche(m, score)
	versHumains(duel, "finManche", function(cote)
		return {
			manche = #m.manches,
			score = if cote == "A" then score else 1 - score,
			victoires = { A = m.A.victoires, B = m.B.victoires },
		}
	end)
	if termine then
		task.wait(Cfg.Match.TempsFinManche)
		return false
	end
	-- F319 : abandon ou départ pendant la pause, le résultat est déjà à l'écran. Une manche de plus le recouvrait
	return attendre(duel, Cfg.Match.TempsFinManche)
end

local function terminer(duel: Duel)
	duel.phase = "fin"
	appliquerResultats(duel)
	versHumains(duel, "fin", function(_cote)
		return { id = duel.id }
	end)
	retirerDragons(duel)
	for _, c in duel.cotes do
		local pl = c.player
		if pl then
			duelDe[pl] = nil
			task.delay(1.5, rendreLaMain, pl)
			if pl.Parent == Players then
				noterInstantane(pl)
				ecrireClassement(pl)
				task.delay(0.5, envoyerProfil, pl)
			end
		end
	end
	if enCours == duel then
		enCours = nil
	end
end

local function lancerDuel(mode: string, a: CoteDuel, b: CoteDuel)
	local equipesA, equipesB = {}, {}
	for _, c in a.equipe do
		table.insert(equipesA, c.uid)
	end
	for _, c in b.equipe do
		table.insert(equipesB, c.uid)
	end
	local match = AreneMatch.nouveau(mode, equipesA, equipesB, Cfg)
	if not match then
		return
	end
	prochainId += 1
	local duel: Duel = {
		id = prochainId,
		mode = mode,
		match = match,
		cotes = { A = a, B = b },
		phase = "intro",
		manche = nil,
		modeles = {},
		rng = Random.new(os.clock() * 1000 + prochainId),
		applique = false,
	}
	enCours = duel
	local refs = Colisee.Refs
	-- audit F108 : les deux côtés sont inscrits d'abord, sans aucune attente. Un départ pendant la téléportation passe alors
	-- par `abandon`, comme tout autre départ ; avant, une erreur ici laissait le Colisée « occupé » pour tout le serveur.
	for cote, c in duel.cotes do
		if c.player then
			duelDe[c.player] = { duel = duel, cote = cote }
			-- audit F38 : lu par la monture, la téléportation, la piste, le baptême de l'air et l'assistance
			c.player:SetAttribute("EnDuel", true)
		end
	end
	task.spawn(function()
		local ok, err = pcall(function()
			for cote, c in duel.cotes do
				if c.player and refs then
					placer(c.player, if cote == "A" then refs.posteA else refs.posteB, true)
				end
			end
			if duel.match.fini then
				-- parti pendant la téléportation : l'écran de combat n'est pas encore ouvert chez l'autre, on le lui dit
				for _, c in duel.cotes do
					if c.player and duelDe[c.player] then
						Session.notify(c.player, "Info", "Ton adversaire est parti : duel terminé.")
					end
				end
			else
				versHumains(duel, "debut", function(cote)
					return {
						id = duel.id,
						mode = mode,
						toi = cote,
						moi = descriptif(duel, cote),
						adversaire = descriptif(duel, adverse(cote)),
						centre = refs and refs.centre,
					}
				end)
				while jouerManche(duel) do
				end
			end
		end)
		if not ok then
			warn("[ArenaService] duel interrompu : " .. tostring(err))
			if not duel.match.fini then
				-- erreur serveur : match annulé SANS conséquence (personne n'est pénalisé)
				duel.applique = true
				duel.match.fini = true
			end
		end
		terminer(duel)
	end)
end

local function coteHumain(player: Player): CoteDuel?
	local a = arena(player)
	local eq = equipe(player)
	if not a or #eq == 0 then
		return nil
	end
	return { player = player, nom = player.DisplayName, ia = false, competence = 0, cote = a.cote, equipe = eq }
end

-- équipe d'un Reflet (instantané d'un vrai joueur) ou, à défaut, du Gardien du Colisée (catalogue)
local function coteIA(rng: Random, cote: number, competence: number, inst: AreneFile.Instantane?, nom: string): CoteDuel
	local eq = {}
	if inst then
		for i, x in inst.equipe do
			local c = carte("R" .. i, { species = x.species, mutation = x.mutation, depart = x.depart })
			if c then
				table.insert(eq, c)
			end
		end
	end
	if #eq == 0 then
		local ids = {}
		for id in Catalog.Dragons do
			table.insert(ids, id)
		end
		table.sort(ids)
		while #eq < Cfg.Match.TailleEquipe and #ids > 0 do
			local id = table.remove(ids, rng:NextInteger(1, #ids)) :: string
			local c = carte("G" .. #eq + 1, { species = id })
			if c then
				table.insert(eq, c)
			end
		end
	end
	return {
		player = nil,
		nom = nom,
		ia = true,
		reflet = inst and inst.proprietaire,
		competence = competence,
		cote = cote,
		equipe = eq,
	}
end

-- ===== file : appariements toutes les secondes =====
local function retirerDeFile(player: Player)
	for i = #file, 1, -1 do
		if file[i].id == player.UserId then
			table.remove(file, i)
		end
	end
end

local peutJouer: (Player) -> (boolean, string?)

local function boucleFile()
	if enCours or #file == 0 then
		return
	end
	-- audit F75 : un joueur en vol, poursuivi ou qui porte un œuf garde sa place et passe son tour. Avant, le duel le
	-- téléportait dans l'arène au milieu de son action.
	local prets, occupes = {}, {}
	for _, e in file do
		local pl = Players:GetPlayerByUserId(e.id)
		if pl then
			table.insert(if peutJouer(pl) then prets else occupes, e)
		end
	end
	table.clear(file)
	table.move(prets, 1, #prets, 1, file)
	local paires, reflets = AreneFile.apparier(file, historique, os.clock(), Cfg)
	table.move(occupes, 1, #occupes, #file + 1, file)
	local pairesJ = {}
	for _, p in paires do
		local pa, pb = Players:GetPlayerByUserId(p[1].id), Players:GetPlayerByUserId(p[2].id)
		if pa and pb then
			table.insert(pairesJ, { pa, pb })
		end
	end
	local premier = pairesJ[1]
	if premier then
		local a, b = coteHumain(premier[1]), coteHumain(premier[2])
		if a and b then
			lancerDuel("classe", a, b)
		end
		-- les autres paires retournent dans la file (une seule piste)
		for i = 2, #pairesJ do
			for _, pl in pairesJ[i] do
				local x = arena(pl)
				table.insert(
					file,
					{ id = pl.UserId, cote = if x then x.cote else Cfg.Cote.Depart, depuis = os.clock() }
				)
			end
		end
		for _, e in reflets do
			table.insert(file, e)
		end
		return
	end
	local e = reflets[1]
	if e then
		local pl = Players:GetPlayerByUserId(e.id)
		local a = pl and coteHumain(pl)
		if pl and a then
			local rng = Random.new(os.clock() * 7919)
			local inst = AreneFile.choisirReflet(
				(function()
					local l = {}
					for _, s in instantanes do
						table.insert(l, s)
					end
					return l
				end)(),
				e.id,
				a.cote
			)
			local nom = if inst then "Reflet de " .. inst.nom else "Gardien du Colisée"
			local b = coteIA(
				rng,
				if inst then inst.cote else a.cote,
				AreneFile.competence(if inst then inst.cote else a.cote, Cfg),
				inst,
				nom
			)
			Session.notify(pl, "Reward", "Aucun adversaire présent : duel classé contre un Reflet (IA)")
			lancerDuel("classe", a, b)
		end
		for i = 2, #reflets do
			table.insert(file, reflets[i])
		end
	end
end

-- ===== abandon / déconnexion =====
local function abandon(player: Player, raison: string)
	local d = duelDe[player]
	if not d then
		return
	end
	local duel = d.duel
	if AreneMatch.abandonner(duel.match, d.cote, raison) then
		if duel.manche then
			AreneCombat.interrompre(duel.manche)
		end
	end
	-- tout de suite : avant la sauvegarde finale si le joueur s'en va. Même quand la dernière manche vient de finir :
	-- partir dans les 2,5 s qui suivent effaçait la défaite du perdant, ou la victoire du gagnant (audit F191)
	appliquerResultats(duel)
end

-- ===== remotes (toutes via Guard.on) =====
function peutJouer(player: Player): (boolean, string?)
	local v = Session.Volatile[player]
	if duelDe[player] or player:GetAttribute("EnDuel") then
		return false, "Tu es déjà en duel"
	end
	if v and v.mount then
		return false, "Descends de ta monture avant d'entrer dans l'arène"
	end
	if v and v.carryingEgg then
		return false, "Rapporte d'abord ton œuf à ta base"
	end
	if v and v.chasedBy then
		return false, "Échappe d'abord au gardien"
	end
	if #equipe(player) == 0 then
		return false, "Il te faut au moins un dragon"
	end
	return true, nil
end

function ArenaService.start()
	local ok, s = pcall(function()
		return DataStoreService:GetOrderedDataStore(Cfg.Classement.Store)
	end)
	store = if ok then s else nil

	local L = Cfg.Limites
	-- équipe : place 1 à 3 <- dragon possédé ; un dragon déjà engagé ailleurs échange sa place ; "" vide la place
	Guard.on(
		"ArenaSetTeam",
		{ { kind = "number", min = 1, max = 3 }, { kind = "string", maxLen = 32 } },
		function(player, place, uid)
			local p = Session.profile(player)
			if not p or duelDe[player] then
				return
			end
			place = math.floor(place)
			if uid ~= "" and (not p.dragons[uid] or not carte(uid, p.dragons[uid])) then
				return -- jamais un dragon qui n'appartient pas au joueur
			end
			p.combat = p.combat or { team = {}, wins = 0, losses = 0, rating = 0, lastFightAt = 0 }
			local team = {}
			for _, c in equipe(player) do -- équipe affichée (complétée), uniquement des dragons possédés
				table.insert(team, c.uid)
			end
			if uid == "" then
				table.remove(team, math.min(place, #team + 1))
			else
				local ancienne = table.find(team, uid)
				local occupant = team[place]
				if ancienne and occupant then
					team[ancienne] = occupant
				elseif ancienne then
					table.remove(team, ancienne)
				end
				if place <= #team then
					team[place] = uid
				else
					table.insert(team, uid)
				end
			end
			p.combat.team = team
			noterInstantane(player)
			envoyerProfil(player)
		end,
		L.SetTeam
	)

	Guard.on("ArenaQueue", {
		{ kind = "string", oneOf = { "classe", "entrainement" } },
		{ kind = "string", optional = true, oneOf = { "facile", "moyen", "difficile" } },
	}, function(player, mode, difficulte)
		local okJ, pourquoi = peutJouer(player)
		if not okJ then
			Session.notify(player, "Error", pourquoi or "Impossible pour le moment")
			return
		end
		local a = arena(player)
		if not a then
			return
		end
		if mode == "entrainement" then
			if enCours then
				Session.notify(player, "Error", "Le Colisée est occupé : réessaie après ce duel")
				return
			end
			retirerDeFile(player)
			local h = coteHumain(player)
			if not h then
				return
			end
			local d = difficulte or "moyen"
			local ia = coteIA(
				Random.new(os.clock() * 104729),
				a.cote,
				Cfg.File.Entrainement[d],
				nil,
				"Mannequin d'entraînement"
			)
			lancerDuel("entrainement", h, ia)
		else
			retirerDeFile(player)
			table.insert(file, { id = player.UserId, cote = a.cote, depuis = os.clock() })
		end
		envoyerProfil(player)
	end, L.Queue)

	Guard.on("ArenaCancel", {}, function(player)
		retirerDeFile(player)
		envoyerProfil(player)
	end, L.Cancel)

	Guard.on("ArenaPick", { { kind = "number", min = 1, max = 3 } }, function(player, index)
		local d = duelDe[player]
		if d and d.duel.phase == "choix" then
			AreneMatch.choisir(d.duel.match, d.cote, math.floor(index))
		end
	end, L.Pick)

	Guard.on(
		"ArenaAction",
		{ { kind = "string", oneOf = { "esquive", "capacite", "ultime" } } },
		function(player, action)
			local d = duelDe[player]
			local manche = d and d.duel.manche
			if d and manche and d.duel.phase == "combat" then
				AreneCombat.intention(manche, d.cote, action)
			end
		end,
		L.Action
	)

	Guard.on("ArenaForfeit", {}, function(player)
		abandon(player, "abandon")
	end, L.Forfeit)

	Guard.on("ArenaClaimReward", { { kind = "string", maxLen = 32 } }, function(player, id)
		local a = arena(player)
		if not a then
			return
		end
		local okR, msg = AreneProgression.reclamer(a, id, Cfg)
		Session.notify(player, if okR then "Reward" else "Error", msg)
		envoyerProfil(player)
	end, L.Claim)

	DataService.Loaded.Event:Connect(function(player)
		arena(player)
		noterInstantane(player)
		envoyerProfil(player)
	end)
	-- audit F77 : la liste « Ton équipe » datait de la connexion (vide pour un débutant, même après ses éclosions).
	-- Le profil d'arène repart dès que la collection change, une fois par demi-seconde au plus.
	-- audit F209 : aussi au dragon de départ donné par « Passer », à un dragon libéré et à un don de l'équipe
	local COLLECTION = { egg_hatched = true, dragon_fused = true, dragon_recu = true, dragon_libere = true }
	local envoiPrevu: { [Player]: boolean } = {}
	Session.addFactListener(function(player, event)
		if not COLLECTION[event] or envoiPrevu[player] then
			return
		end
		envoiPrevu[player] = true
		task.delay(0.5, function()
			envoiPrevu[player] = nil
			if player.Parent then
				envoyerProfil(player)
			end
		end)
	end)
	-- déconnexion : défaite classée enregistrée AVANT la sauvegarde finale (aucune perte matérielle)
	DataService.Releasing.Event:Connect(function(player)
		retirerDeFile(player)
		local d = duelDe[player]
		if d and DataService.fermeture and not d.duel.match.fini then
			-- audit F109 : le serveur se ferme (mise à jour) : duel annulé SANS conséquence, personne n'a abandonné
			d.duel.applique = true
			d.duel.match.fini = true
		else
			abandon(player, "deconnexion")
		end
		duelDe[player] = nil
		-- audit F112 : le classement mondial gardait l'ancien score après un départ en plein duel ou deux duels rapprochés
		local a = arena(player)
		if a and a.duels > 0 then
			derniereEcriture[player.UserId] = nil
			ecrireClassement(player)
		end
	end)

	task.spawn(function()
		while true do
			task.wait(1)
			local okF, errF = pcall(boucleFile :: any)
			if not okF then
				warn("[ArenaService] file : " .. tostring(errF))
			end
		end
	end)
	task.spawn(function()
		while true do
			pcall(rafraichirClassement)
			task.wait(Cfg.Classement.Rafraichir)
		end
	end)
	task.spawn(function()
		while true do
			task.wait(10)
			pcall(dessinerSteles)
		end
	end)
end

ArenaService.envoyerProfil = envoyerProfil
return ArenaService
