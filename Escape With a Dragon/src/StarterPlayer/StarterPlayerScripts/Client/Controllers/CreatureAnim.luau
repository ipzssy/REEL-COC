--!strict
-- Joue les animations Blender (assets Animation) sur les créatures locales via leur Animator.
-- Le déplacement reste calculé par Visuals (minuteries serveur) ; ce module choisit l'animation adaptée
-- (boucle d'état + gestes ponctuels), avec fondu enchaîné. Sans jeu d'animations : ne fait rien.

local Shared = game.ReplicatedStorage.Shared
local Animations = require(Shared.Config.Animations)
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
		t:Play(if e.reprise then 0 else (fade or 0.45), 1, (speed or 1) * e.vitesse * e.varBoucle)
		-- V248 : chaque créature démarre ses boucles à sa propre phase (graine) : deux dragons qui décollent ou se
		-- reposent ensemble ne battent plus des ailes ni ne respirent au même instant
		local decalage = if e.reprise then math.random() else (e.graine + (if real == "Repos" then 0 else 0.37)) % 1
		t.TimePosition = decalage * math.max(0.1, t.Length)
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

return CreatureAnim
