--!strict
-- Joue les animations Blender (assets Animation) sur les créatures locales via leur Animator.
-- Le déplacement reste calculé par Visuals (minuteries serveur) ; ce module choisit l'animation adaptée
-- (boucle d'état + gestes ponctuels), avec fondu enchaîné. Sans jeu d'animations : ne fait rien.

local Shared = game.ReplicatedStorage.Shared
local Animations = require(Shared.Config.Animations)

local CreatureAnim = {}

type Entry = {
	animator: Animator,
	set: { [string]: number },
	tracks: { [string]: AnimationTrack },
	loop: string?,
}

local entries: { [Model]: Entry | false } = setmetatable({}, { __mode = "k" }) :: any

local function entry(model: Model): Entry?
	local e = entries[model]
	if e ~= nil then
		return e or nil
	end
	local setName = model:GetAttribute("AnimSet") :: string?
	local set = setName and Animations.Sets[setName]
	local ac = model:FindFirstChildWhichIsA("AnimationController")
	if not set then
		entries[model] = false
		return nil
	end
	if not ac then
		ac = Instance.new("AnimationController")
		ac.Parent = model
	end
	local animator = (ac :: AnimationController):FindFirstChildWhichIsA("Animator")
	if not animator then
		animator = Instance.new("Animator")
		animator.Parent = ac
	end
	local ne: Entry = { animator = animator :: Animator, set = set, tracks = {}, loop = nil }
	entries[model] = ne
	return ne
end

-- Nom réellement disponible (avec remplacements), ou nil.
local function resolve(e: Entry, name: string): string?
	if e.set[name] then
		return name
	end
	for _, alt in Animations.Fallback[name] or {} do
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
	if not real then
		return
	end
	local t = track(e, real)
	if not t then
		return
	end
	if e.loop ~= real then
		local old = e.loop and e.tracks[e.loop]
		if old then
			old:Stop(fade or 0.3)
		end
		t.Looped = true
		t:Play(fade or 0.3, 1, speed or 1)
		e.loop = real
	elseif speed and math.abs(t.Speed - speed) > 0.05 then
		t:AdjustSpeed(speed)
	end
end

-- Geste ponctuel joué par-dessus la boucle (Recolte, Vente, Rugissement, Decollage…).
function CreatureAnim.oneShot(model: Model, name: string, speed: number?)
	local e = entry(model)
	if not e then
		return
	end
	local real = resolve(e, name)
	local t = real and track(e, real)
	if not t then
		return
	end
	t.Looped = false
	t.Priority = Enum.AnimationPriority.Action2
	t:Play(0.15, 1, speed or 1)
end

function CreatureAnim.has(model: Model): boolean
	return entry(model) ~= nil
end

return CreatureAnim
