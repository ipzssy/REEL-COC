--!strict
-- Niveaux de détail du DÉCOR (profilage phase 9, 4 bases pleines) : 170 PointLight et ~70 émetteurs de particules
-- du monde (Monde/ZoneSauvage, Village, Bases) restaient actifs quelle que soit la distance. Côté client seulement :
-- le serveur, les collisions et le gameplay ne changent pas. Lumières et particules éteintes au-delà d'une distance
-- qui dépend de l'appareil (GraphicsProfile) ; débit des particules du décor réduit sur les profils modestes.
-- PROVISOIRE : distances à confirmer par des mesures sur de vrais appareils.

local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")

local GraphicsProfile = require(script.Parent.GraphicsProfile)

local DecorLod = {}

-- distances (studs) par profil : lumières, particules
local RANGE: { [string]: { lights: number, particles: number } } = {
	PC = { lights = 240, particles = 300 },
	Console = { lights = 200, particles = 260 },
	Tablette = { lights = 120, particles = 200 },
	Telephone = { lights = 70, particles = 160 },
}

-- server : état voulu par le jeu (réplication) ; expect : dernière valeur écrite ici (pour distinguer nos écritures)
type Entry = { inst: Light | ParticleEmitter, pos: () -> Vector3?, server: boolean, expect: boolean?, rate: number? }

local entries: { [Instance]: Entry } = {}
local list: { Entry } = {}
local dirty = false

local function posOf(inst: Instance): () -> Vector3?
	return function()
		local p = inst.Parent
		if p and p:IsA("Attachment") then
			return p.WorldPosition
		elseif p and p:IsA("BasePart") then
			return p.Position
		end
		return nil
	end
end

local function add(inst: Instance)
	if entries[inst] then
		return
	end
	if inst:IsA("Light") or inst:IsA("ParticleEmitter") then
		local e: Entry = {
			inst = inst :: any,
			pos = posOf(inst),
			server = (inst :: any).Enabled,
			rate = if inst:IsA("ParticleEmitter") then inst.Rate else nil,
		}
		-- le jeu allume / éteint lui-même certains effets (nids, œufs) : on suit sa volonté, jamais l'inverse
		inst:GetPropertyChangedSignal("Enabled"):Connect(function()
			local v = (inst :: any).Enabled
			if v ~= e.expect then
				e.server = v
			end
		end)
		entries[inst] = e
		dirty = true
	end
end

local function remove(inst: Instance)
	if entries[inst] then
		entries[inst] = nil
		dirty = true
	end
end

-- pour les tests : nombre d'éléments suivis et actifs
function DecorLod.stats(): (number, number)
	local n, on = 0, 0
	for _, e in entries do
		n += 1
		if (e.inst :: any).Enabled then
			on += 1
		end
	end
	return n, on
end

function DecorLod.start()
	local monde = Workspace:WaitForChild("Monde", 30)
	if not monde then
		return
	end
	for _, d in monde:GetDescendants() do
		add(d)
	end
	monde.DescendantAdded:Connect(add) -- streaming : le décor arrive par morceaux
	monde.DescendantRemoving:Connect(remove)
	local acc = 0
	local cursor = 1
	RunService.Heartbeat:Connect(function(dt)
		acc += dt
		if acc < 0.1 then
			return
		end
		acc = 0
		if dirty then
			list = {}
			for _, e in entries do
				table.insert(list, e)
			end
			dirty = false
			cursor = 1
		end
		local cam = Workspace.CurrentCamera
		if not cam or #list == 0 then
			return
		end
		local prof = GraphicsProfile.get()
		local r = RANGE[prof.name] or RANGE.PC
		local camPos = cam.CFrame.Position
		-- une partie de la liste à chaque passage (pas de pic sur une seule image)
		for _ = 1, math.min(#list, 60) do
			if cursor > #list then
				cursor = 1
			end
			local e = list[cursor]
			cursor += 1
			local p = e.pos()
			if not p then
				continue
			end
			local d = (p - camPos).Magnitude
			local inst = e.inst :: any
			if e.rate then
				local want = e.server and d < r.particles and prof.particles > 0
				if inst.Enabled ~= want then
					e.expect = want
					inst.Enabled = want
				end
				local rate = (e.rate :: number) * math.max(prof.particles, 0.25)
				if inst.Rate ~= rate then
					inst.Rate = rate
				end
			else
				local want = e.server and d < r.lights
				if inst.Enabled ~= want then
					e.expect = want
					inst.Enabled = want
				end
			end
		end
	end)
end

return DecorLod
