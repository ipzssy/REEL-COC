--!strict
-- Joue les animations Blender (assets Animation) sur les créatures locales via leur Animator.
-- Le déplacement reste calculé par Visuals (minuteries serveur) ; ce module choisit l'animation adaptée
-- (boucle d'état + gestes ponctuels), avec fondu enchaîné. Sans jeu d'animations : ne fait rien.

local RunService = game:GetService("RunService")

local Shared = game.ReplicatedStorage.Shared
local Animations = require(Shared.Config.Animations)
local CorpsVivant = require(Shared.Logic.CorpsVivant)
local DragonDepart = require(Shared.Config.DragonDepart)
local HabitatsVol = require(Shared.Config.HabitatsVol)
local CreatureSons = require(script.Parent.CreatureSons)

local CreatureAnim = {}

-- V248 : replis supplémentaires quand une famille n'a pas la piste (aucune fausse animation n'est fabriquée) :
-- le serpentin n'a pas de « Marche » mais ondule (« Nage »). Amphiptère et Raie n'ont ni Marche ni Nage : aucun repli,
-- Visuals ne les fait pas glisser sur l'habitat (voir CreatureAnim.resout).
local REPLIS: { [string]: { string } } = {
	Marche = { "Nage" },
}
local DESYNCHRO = HabitatsVol.Desynchro

type Entry = {
	animator: Animator,
	set: { [string]: number },
	tracks: { [string]: AnimationTrack },
	loop: string?,
	reprise: boolean, -- revient dans le champ : pose reprise sans fondu (pas de « déploiement » visible)
	paused: boolean, -- LOD : créature lointaine, animations coupées (squelette au repos)
	vitesse: number, -- profil de la famille (Animations.Profils)
	gestes: { [string]: number },
	-- V248 : désynchronisation (graine stable par créature : attribut « GraineAnim », sinon tirage)
	graine: number,
	varBoucle: number, -- multiplie la cadence des boucles (±DESYNCHRO.Vitesse)
	varGeste: number, -- multiplie la vitesse des gestes (±DESYNCHRO.Gestes)
}

local entries: { [Model]: Entry | false } = setmetatable({}, { __mode = "k" }) :: any

local function entry(model: Model): Entry?
	local e = entries[model]
	if e ~= nil then
		if e == false then
			return nil
		end
		return e :: any
	end
	local setName = model:GetAttribute("AnimSet") :: string?
	local set = setName and Animations.Sets[setName]
	if not set then
		entries[model] = false
		return nil
	end
	local ac: AnimationController? = model:FindFirstChildWhichIsA("AnimationController")
	if not ac then
		local nac = Instance.new("AnimationController")
		nac.Parent = model
		ac = nac
	end
	local animator: Animator? = (ac :: AnimationController):FindFirstChildWhichIsA("Animator")
	if not animator then
		local na = Instance.new("Animator")
		na.Parent = ac
		animator = na
	end
	local profil = (Animations.Profils :: any)[model:GetAttribute("Famille") or ""]
	local graine = (model:GetAttribute("GraineAnim") :: number?) or math.random()
	local g2 = (graine * 7.31 + 0.17) % 1
	local ne: Entry = {
		animator = animator :: Animator,
		set = set,
		tracks = {},
		loop = nil,
		reprise = false,
		paused = false,
		vitesse = if profil then profil.vitesse else 1,
		gestes = if profil then profil.gestes else {},
		graine = graine,
		varBoucle = 1 + (graine * 2 - 1) * DESYNCHRO.Vitesse,
		varGeste = 1 + (g2 * 2 - 1) * DESYNCHRO.Gestes,
	}
	entries[model] = ne
	return ne
end

-- Nom réellement disponible (avec remplacements), ou nil.
local function resolve(e: Entry, name: string): string?
	if e.set[name] then
		return name
	end
	for _, alt in (Animations.Fallback[name] or {}) :: { string } do
		if e.set[alt] then
			return alt
		end
	end
	for _, alt in (REPLIS[name] or {}) :: { string } do
		if e.set[alt] then
			return alt
		end
	end
	return nil
end

local function track(e: Entry, name: string): AnimationTrack?
	local t = e.tracks[name]
	if t then
		return t
	end
	local id = e.set[name]
	if not id then
		return nil
	end
	local a = Instance.new("Animation")
	a.AnimationId = "rbxassetid://" .. id
	local ok, res = pcall(function()
		return e.animator:LoadAnimation(a)
	end)
	if not ok then
		return nil
	end
	e.tracks[name] = res
	return res
end

-- Audit (F516) : gueules remises à l'endroit (Animations.MachoireInversee). L'Animator écrit l'os « Machoire », puis, juste
-- après lui (PreSimulation), sa rotation est inversée : la gueule s'ouvre au rugissement, au bâillement, à la collecte…
local machoires: { [Model]: { { os: Bone, ecrit: CFrame? } } } = {}
local lienMachoires: RBXScriptConnection? = nil

local function remettreMachoires()
	for modele, liste in machoires do
		if not modele.Parent then
			machoires[modele] = nil -- créature retirée ; reprise à sa prochaine animation si elle revient
			continue
		end
		for _, m in liste do
			local t = CorpsVivant.machoire(m.os.Transform, m.ecrit)
			if t then
				m.os.Transform = t
				m.ecrit = m.os.Transform
			end
		end
	end
end

local function suivreMachoires(model: Model)
	local jeu = model:GetAttribute("AnimSet") :: string?
	if machoires[model] or not (jeu and Animations.MachoireInversee[jeu]) then
		return
	end
	local liste: { { os: Bone, ecrit: CFrame? } } = {}
	for _, d in model:GetDescendants() do
		if d:IsA("Bone") and string.find(d.Name, "^Machoire") then
			table.insert(liste, { os = d, ecrit = nil })
		end
	end
	machoires[model] = liste
	lienMachoires = lienMachoires or RunService.PreSimulation:Connect(remettreMachoires)
end

-- Audit (F14) : boucles pendant lesquelles la créature est posée (correction des grandes ailes, voir plus bas)
local AU_SOL: { [string]: boolean } = {
	Repos = true,
	Marche = true,
	Course = true,
	Sommeil = true,
	Accueil = true,
	Collecte = true,
	Depot = true,
}
local viserAiles: (model: Model, poids: number, vite: boolean?) -> ()

-- Animation d'état en boucle (Repos, Vol, Marche…). speed : vitesse de lecture.
function CreatureAnim.loop(model: Model, name: string, speed: number?, fade: number?)
	local e = entry(model)
	if not e then
		return
	end
	local real = resolve(e, name)
	if not real or e.paused then
		return
	end
	local t = track(e, real)
	if not t then
		return
	end
	if e.loop ~= real then
		local old = e.loop and e.tracks[e.loop]
		if old then
			old:Stop(fade or 0.45) -- CQ V5 : fondu plus long, transitions moins sèches
		end
		t.Looped = true
		suivreMachoires(model)
		t:Play(if e.reprise then 0 else (fade or 0.45), 1, (speed or 1) * e.vitesse * e.varBoucle)
		-- V248 : chaque créature démarre ses boucles à sa propre phase (graine) : deux dragons qui décollent ou se
		-- reposent ensemble ne battent plus des ailes ni ne respirent au même instant
		local decalage = if e.reprise then math.random() else (e.graine + (if real == "Repos" then 0 else 0.37)) % 1
		t.TimePosition = decalage * math.max(0.1, t.Length)
		viserAiles(model, if AU_SOL[name] then 1 else 0, e.reprise)
		e.reprise = false
		e.loop = real
	elseif speed and math.abs(t.Speed - speed * e.vitesse * e.varBoucle) > 0.05 then
		-- CQ V5 : la cadence rejoint la vitesse en douceur (plus de saut de rythme)
		t:AdjustSpeed(t.Speed + (speed * e.vitesse * e.varBoucle - t.Speed) * 0.25)
	end
end

-- Geste ponctuel joué par-dessus la boucle (Recolte, Vente, Rugissement, Decollage…).
-- poids < 1 : geste mêlé à la boucle (phase 3 : collecte et dépôt en plein vol, les ailes continuent de battre).
function CreatureAnim.oneShot(model: Model, name: string, speed: number?, poids: number?)
	local e = entry(model)
	if not e or e.paused then
		return
	end
	local real = resolve(e, name)
	local t = real and track(e, real)
	if not t then
		return
	end
	t.Looped = false
	t.Priority = Enum.AnimationPriority.Action2
	suivreMachoires(model)
	t:Play(0.25, poids or 1, (speed or 1) * e.vitesse * e.varGeste)
	CreatureSons.jouer(model, name) -- lot 3 : son original si ce geste en a un
end

-- Multiplicateurs de poids des gestes propres à la famille du modèle (vide si aucun profil).
function CreatureAnim.gestes(model: Model): { [string]: number }
	local e = entry(model)
	return if e then e.gestes else {}
end

-- Le jeu d'animations du modèle possède-t-il cette animation (sans remplacement) ?
function CreatureAnim.dispo(model: Model): { [string]: number }
	local e = entry(model)
	return if e then e.set else {}
end

-- Niveau de détail (CQ V4, mesure 4 bases pleines : les squelettes animés coûtent ~50 % des images) :
-- au-delà de la distance d'animation, toutes les pistes s'arrêtent ; au retour, la boucle d'état reprend.
function CreatureAnim.setPaused(model: Model, paused: boolean)
	local e = entry(model)
	if not e or e.paused == paused then
		return
	end
	e.paused = paused
	if paused then
		for _, t in e.tracks do
			t:Stop(0)
		end
		e.reprise = true
		e.loop = nil -- la prochaine boucle demandée reprendra
		viserAiles(model, 0, true) -- squelette au repos : pose d'origine
	end
end

-- Piste réellement jouée pour ce nom (remplacements compris), ou nil : Visuals ne fait pas « glisser » un dragon
-- sans animation de marche (V248).
function CreatureAnim.resout(model: Model, name: string): string?
	local e = entry(model)
	return if e then resolve(e, name) else nil
end

function CreatureAnim.has(model: Model): boolean
	return entry(model) ~= nil
end

-- V253 : avancement (0..1) de la boucle d'état en cours si c'est « nom » (ou son remplacement), sinon nil.
-- Sert à synchroniser le rebond du corps et le son des battements sur les ailes réellement dessinées.
function CreatureAnim.phaseBoucle(model: Model, nom: string): number?
	local e = entry(model)
	if not e or e.paused or not e.loop then
		return nil
	end
	if e.loop ~= resolve(e, nom) then
		return nil
	end
	local t = e.tracks[e.loop]
	if not t or not t.IsPlaying or t.Length <= 0 then
		return nil
	end
	return (t.TimePosition / t.Length) % 1
end

-- ===== V253 : corps vivant (os procéduraux superposés aux pistes ; Shared/Logic/CorpsVivant) =====
-- Les décalages sont écrits dans Bone.CFrame (pose de repos) : l'Animator applique ses pistes par-dessus
-- (Bone.Transform), donc pattes repliées, respiration, regard et queue s'ajoutent aux battements d'ailes sans les
-- remplacer. Conversion Blender -> Roblox : F·R·F avec F = diag(-1, 1, -1) (export_anims.py) : X et Z changent de
-- signe, Y est conservé. Paupières : convention des lézards (déjà dans le repère Roblox).
type Squelette = {
	os: { [string]: Bone },
	repos: { [string]: CFrame },
	touches: { [string]: boolean }, -- os actuellement décalés (à remettre au repos)
	yeux: { { part: BasePart, taille: Vector3 } }, -- repli des clignements sans os de paupière
	yeuxFermes: boolean,
	ailes: number, -- facteur d'allongement déjà appliqué
	-- audit (F14) : grandes ailes corrigées au sol (modèles marqués « AilesAuSol » seulement)
	aileBase: { [string]: CFrame }?, -- pose d'origine des os corrigés
	ailePoids: number, -- correction appliquée (0 en vol, 1 au sol)
	aileVise: number,
}
local squelettes: { [Model]: Squelette } = setmetatable({}, { __mode = "k" }) :: any

local function squelette(model: Model): Squelette
	local s = squelettes[model]
	if s then
		return s
	end
	local liste: { [string]: Bone }, repos: { [string]: CFrame } = {}, {}
	local yeux = {}
	for _, d in model:GetDescendants() do
		if d:IsA("Bone") then
			if not liste[d.Name] then
				liste[d.Name] = d
				repos[d.Name] = d.CFrame
			end
		elseif d:IsA("BasePart") and d.Name == "Oeil" then
			table.insert(yeux, { part = d, taille = d.Size })
		end
	end
	local aileBase: { [string]: CFrame }? = nil
	if model:GetAttribute("AilesAuSol") and DragonDepart.PoseAilesAuSol then
		local t: { [string]: CFrame } = {}
		for nom in DragonDepart.PoseAilesAuSol do
			t[nom] = repos[nom]
		end
		aileBase = t
	end
	local ns: Squelette = {
		os = liste,
		repos = repos,
		touches = {},
		yeux = yeux,
		yeuxFermes = false,
		ailes = 1,
		aileBase = aileBase,
		ailePoids = 0,
		aileVise = 0,
	}
	squelettes[model] = ns
	return ns
end

local RAD = math.pi / 180

-- Écrit la correction des ailes au sol dans la pose de repos : corps() et l'Animator s'y ajoutent sans rien changer.
local function poserAiles(s: Squelette, poids: number)
	s.ailePoids = poids
	local bases = s.aileBase
	if not bases then
		return
	end
	for nom, base in bases do
		local a = (DragonDepart.PoseAilesAuSol :: any)[nom]
		s.repos[nom] = base * CFrame.identity:Lerp(CFrame.Angles(-a.x * RAD, a.y * RAD, -a.z * RAD), poids)
		local b = s.os[nom]
		if b and not s.touches[nom] then
			b.CFrame = s.repos[nom]
		end
	end
end

local DUREE_AILES = 0.35 -- secondes : passage de la pose de vol à la pose au sol
local ailesEnMouvement: { [Model]: boolean } = {}
local lienAiles: RBXScriptConnection? = nil

viserAiles = function(model: Model, poids: number, vite: boolean?)
	if not model:GetAttribute("AilesAuSol") then
		return
	end
	local s = squelette(model)
	s.aileVise = poids
	if vite then
		poserAiles(s, poids)
	end
	if s.ailePoids == poids then
		return
	end
	ailesEnMouvement[model] = true
	if lienAiles then
		return
	end
	lienAiles = RunService.Heartbeat:Connect(function(dt: number)
		for m in ailesEnMouvement do
			local q = squelette(m)
			local pas = dt / DUREE_AILES
			local reste = q.aileVise - q.ailePoids
			if not m.Parent or math.abs(reste) <= pas then
				poserAiles(q, q.aileVise)
				ailesEnMouvement[m] = nil
			else
				poserAiles(q, q.ailePoids + math.sign(reste) * pas)
			end
		end
		if next(ailesEnMouvement) == nil and lienAiles then
			lienAiles:Disconnect()
			lienAiles = nil
		end
	end)
end

-- Os de l'aile éloignés de leur parent (membrane plus grande). À appeler UNE fois, avant tout corps().
-- Retourne le nombre d'os modifiés (0 : squelette sans aile ou facteur 1).
function CreatureAnim.allongerAiles(model: Model, facteur: number): number
	local s = squelette(model)
	if facteur <= 1.001 or s.ailes ~= 1 then
		return 0
	end
	local n = 0
	for _, d in model:GetDescendants() do
		if d:IsA("Bone") and (string.find(d.Name, "^AileAvantBras") or string.find(d.Name, "^Doigt")) then
			local cf = d.CFrame
			d.CFrame = cf - cf.Position + cf.Position * facteur
			if s.os[d.Name] == d then
				s.repos[d.Name] = d.CFrame
				local b = s.aileBase and s.aileBase[d.Name]
				if b then -- la pose d'origine s'allonge aussi (la correction au sol n'est qu'une rotation)
					(s.aileBase :: any)[d.Name] = b - b.Position + b.Position * facteur
				end
			end
			n += 1
		end
	end
	s.ailes = facteur
	return n
end

-- Applique une pose procédurale (degrés, convention Blender) ; nil : remet les os touchés au repos.
function CreatureAnim.corps(model: Model, pose: { [string]: { x: number, y: number, z: number } }?, clignement: number?)
	local s = squelette(model)
	for nom in s.touches do
		if not pose or not pose[nom] then
			local b = s.os[nom]
			if b then
				b.CFrame = s.repos[nom]
			end
			s.touches[nom] = nil
		end
	end
	if pose then
		for nom, a in pose do
			local b = s.os[nom]
			if b then
				local rot = if string.find(nom, "^Paupiere")
					then CFrame.Angles(0, 0, a.z / 100 * 1.8) -- clignement (0..100) comme les lézards
					else CFrame.Angles(-a.x * RAD, a.y * RAD, -a.z * RAD)
				b.CFrame = s.repos[nom] * rot
				s.touches[nom] = true
			end
		end
	end
	-- clignement sans os de paupière : les yeux (pièces « Oeil ») s'aplatissent un instant
	if #s.yeux > 0 and not s.os["Paupiere.L"] then
		local c = if pose then clignement or 0 else 0
		if c > 0.05 or s.yeuxFermes then
			for _, o in s.yeux do
				o.part.Size = Vector3.new(o.taille.X, o.taille.Y * (1 - 0.85 * c), o.taille.Z)
			end
			s.yeuxFermes = c > 0.05
		end
	end
end

return CreatureAnim
