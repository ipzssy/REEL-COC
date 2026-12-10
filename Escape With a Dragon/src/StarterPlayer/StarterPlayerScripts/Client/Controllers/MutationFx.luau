--!strict
-- Phase 7 : animations des mutations (client uniquement, purement visuel).
-- Arc-en-ciel : teinte cyclique · Radioactif : pulsation lumineuse · Spectral : ondulation de transparence ·
-- Galactique : scintillement · Astral : anneaux orbitaux. 15 Hz, seulement les modèles proches de la caméra.
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local GraphicsProfile = require(script.Parent.GraphicsProfile)

local MutationFx = {}
local STEP = 1 / 15
local RANGE = 160

type Entry = { parts: { BasePart }, base: { [BasePart]: number }, sas: { SurfaceAppearance }, rings: { Model } }
local cache: { [Model]: Entry } = {}

local function entry(model: Model): Entry
	local found = cache[model]
	if found then
		return found
	end
	local parts, base, sas, rings = {}, {}, {}, {}
	for _, d in model:GetDescendants() do
		if d:IsA("Model") and d.Name == "AnneauAstral" then
			table.insert(rings, d)
		elseif d:IsA("BasePart") then
			if d.Parent and d.Parent.Name == "AnneauAstral" then
				continue
			elseif d.Name ~= "Oeil" and d.Name ~= "Pupille" then
				table.insert(parts, d)
				base[d] = d.Transparency
			end
		elseif d:IsA("SurfaceAppearance") then
			table.insert(sas, d)
		end
	end
	local e: Entry = { parts = parts, base = base, sas = sas, rings = rings }
	cache[model] = e
	return e
end

local function step(t: number)
	local cam = Workspace.CurrentCamera
	if not cam then
		return
	end
	local camPos = cam.CFrame.Position
	local reduced = GraphicsProfile.get().name == "Telephone"
	for _, inst in CollectionService:GetTagged("MutationFx") do
		local model = inst :: Model
		if not model:IsA("Model") or not model.Parent or not model.PrimaryPart then
			continue
		end
		local root = model.PrimaryPart :: BasePart
		if (root.Position - camPos).Magnitude > RANGE then
			continue
		end
		local mut = model:GetAttribute("Mutation")
		local e = entry(model)
		if mut == "ArcEnCiel" then
			local c = Color3.fromHSV((t * 0.25) % 1, 0.75, 1)
			for _, p in e.parts do
				p.Color = c
			end
			for _, sa in e.sas do
				sa.Color = Color3.new(1, 1, 1):Lerp(c, 0.6)
			end
		elseif mut == "Radioactif" then
			local light = root:FindFirstChild("MutationLight") :: PointLight?
			if light then
				light.Brightness = 0.4 + 0.8 * (0.5 + 0.5 * math.sin(t * 4))
			end
		elseif mut == "Spectral" and not reduced then
			local w = 0.15 * math.sin(t * 2.5)
			for _, p in e.parts do
				p.Transparency = math.clamp(e.base[p] + w, 0, 0.85)
			end
		elseif mut == "Galactique" then
			local light = root:FindFirstChild("MutationLight") :: PointLight?
			if light then
				light.Brightness = 0.5 + 0.3 * math.sin(t * 7)
			end
		end
		if #e.rings > 0 then
			local center = root.CFrame
			for _, ring in e.rings do
				local i = ring:GetAttribute("RingIndex") or 1
				local tilt = if i == 1 then 0.35 else -0.5
				ring:PivotTo(center * CFrame.Angles(tilt, t * (if i == 1 then 0.9 else -0.6), 0))
			end
		end
	end
end

function MutationFx.start()
	CollectionService:GetInstanceRemovedSignal("MutationFx"):Connect(function(inst)
		cache[inst :: Model] = nil
	end)
	local acc = 0
	RunService.RenderStepped:Connect(function(dt)
		acc += dt
		if acc < STEP then
			return
		end
		acc = 0
		step(os.clock())
	end)
end

return MutationFx
