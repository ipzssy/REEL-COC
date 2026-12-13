--!strict
-- CQ V9 (2026-12-13) : ambiances sonores des biomes 1-9, sons ORIGINAUX synthétisés (tools/sons_biomes.py, aucun
-- échantillon extérieur). Une boucle par biome ; fondu progressif aux frontières (même largeur que la brume) ; silence
-- au village et dans les bases. Deux volumes indépendants (Réglages > Son) : « Ambiance des biomes » (groupe
-- SoundService.Ambiance) et « Effets sonores » (groupe SoundService.Effets, utilisé par les gardiens, l'éclosion, la
-- fusion). Volumes de mixage PROVISOIRES : non écoutés par Claude (il ne peut pas entendre), à régler à l'oreille.

local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local Workspace = game:GetService("Workspace")

local Shared = game:GetService("ReplicatedStorage").Shared
local Layout = require(Shared.Config.Layout)
local State = require(script.Parent.State)

local Ambiance = {}

-- PROVISOIRE : niveau de chaque boucle avant le volume du joueur. CQ V10 : gains égalisés à -21 LUFS mesurés
-- (ffmpeg ebur128 : de -17,6 à -23,9 LUFS avant correction, soit 6,3 dB d'écart entre biomes)
Ambiance.Sons = {
	[1] = { id = "rbxassetid://113256747359204", gain = 0.45 },
	[2] = { id = "rbxassetid://135360156313321", gain = 0.41 },
	[3] = { id = "rbxassetid://139665770868670", gain = 0.34 },
	[4] = { id = "rbxassetid://87329013308251", gain = 0.5 },
	[5] = { id = "rbxassetid://101112226853596", gain = 0.36 },
	[6] = { id = "rbxassetid://128818260241424", gain = 0.55 },
	[7] = { id = "rbxassetid://75707893453168", gain = 0.7 },
	[8] = { id = "rbxassetid://129047004158350", gain = 0.51 },
	[9] = { id = "rbxassetid://98060756724155", gain = 0.36 },
} :: { [number]: { id: string, gain: number } }
Ambiance.Blend = 60 -- studs de fondu de part et d'autre d'une frontière
Ambiance.Lissage = 1.5 -- secondes pour atteindre le volume visé (pas de saut brutal)

local function group(name: string): SoundGroup
	local g = SoundService:FindFirstChild(name)
	if not g then
		g = Instance.new("SoundGroup")
		g.Name = name
		g.Parent = SoundService
	end
	return g :: SoundGroup
end

-- poids de chaque biome à la position z (0 hors des biomes)
function Ambiance.poids(z: number): { [number]: number }
	local d = Layout.WildEntranceZ - z
	local out = {}
	if d < -Ambiance.Blend then
		return out
	end
	local b = math.max(1, math.floor(d / Layout.BiomeLength) + 1)
	local within = d - (b - 1) * Layout.BiomeLength
	if within < Ambiance.Blend and b > 1 then
		local w = 0.5 * (1 - within / Ambiance.Blend)
		out[b - 1], out[b] = w, 1 - w
	elseif Layout.BiomeLength - within < Ambiance.Blend then
		local w = 0.5 * (1 - (Layout.BiomeLength - within) / Ambiance.Blend)
		out[b + 1], out[b] = w, 1 - w
	elseif d < 0 then -- devant l'entrée du biome 1 : montée progressive
		out[1] = math.clamp(1 + d / Ambiance.Blend, 0, 1)
	else
		out[b] = 1
	end
	return out
end

function Ambiance.start()
	local ambiance = group("Ambiance")
	local effets = group("Effets")
	local sons: { [number]: Sound } = {}
	for b, s in Ambiance.Sons do
		if s.id ~= "rbxassetid://0" then
			local snd = Instance.new("Sound")
			snd.Name = "Ambiance" .. b
			snd.SoundId = s.id
			snd.Looped = true
			snd.Volume = 0
			snd.SoundGroup = ambiance
			snd.Parent = ambiance
			sons[b] = snd
		end
	end
	local function appliquer()
		local st = State.Current
		local r = st and st.settings or {}
		ambiance.Volume = if type(r.volAmbiance) == "number" then r.volAmbiance else 0.5
		effets.Volume = if type(r.volEffets) == "number" then r.volEffets else 1
	end
	appliquer()
	State.Changed.Event:Connect(appliquer)
	RunService.Heartbeat:Connect(function(dt: number)
		local cam = Workspace.CurrentCamera
		if not cam then
			return
		end
		local w = Ambiance.poids(cam.Focus.Position.Z)
		local k = math.clamp(dt / Ambiance.Lissage, 0, 1)
		for b, snd in sons do
			local cible = (w[b] or 0) * Ambiance.Sons[b].gain
			snd.Volume += (cible - snd.Volume) * k
			if snd.Volume > 0.003 and not snd.IsPlaying then
				snd:Play()
			elseif snd.Volume <= 0.003 and cible == 0 and snd.IsPlaying then
				snd:Pause() -- boucle inaudible : arrêtée (aucun coût)
			end
		end
	end)
end

-- Rattache un son d'effet au volume « Effets sonores » du joueur.
function Ambiance.effet(snd: Sound)
	snd.SoundGroup = group("Effets")
end

return Ambiance
