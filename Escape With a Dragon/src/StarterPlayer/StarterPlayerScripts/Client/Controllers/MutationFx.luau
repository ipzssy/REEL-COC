--!strict
-- Phase 7 : animations des mutations (client uniquement, purement visuel).
-- Les ornements 3D (couronne, cristaux, plumes, cloques, planètes, flammes, halo : ModelFactory) suivent les os animés ;
-- Arc-en-ciel : teintes qui défilent le long du dos · Radioactif : cloques et lumière qui palpitent · Spectral : corps
-- qui s'efface par vagues · Galactique et Astral : planète et étoiles en orbite.
-- Coût borné : seulement les dragons proches ET dans le champ ; au-delà, les ornements sont retirés de la scène.
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local GraphicsProfile = require(script.Parent.GraphicsProfile)

local MutationFx = {}
local COULEUR_STEP = 1 / 12

type Orn = { part: BasePart, bone: Bone, rel: CFrame, size: Vector3, orbite: number?, teinte: number?, phase: number }
type Entry = {
	root: BasePart,
	corps: BasePart?,
	light: PointLight?,
	particles: ParticleEmitter?,
	rate: number,
	folder: Folder?,
	orns: { Orn },
	scale: number,
	long: number,
	visible: boolean,
	retrait: number, -- échelle du modèle quand ses ornements ont été retirés
}
local cache: { [Model]: Entry } = {}

local function entry(model: Model): Entry
	local found = cache[model]
	if found then
		return found
	end
	local bones: { [string]: Bone } = {}
	for _, d in model:GetDescendants() do
		if d:IsA("Bone") then
			bones[d.Name] = d
		end
	end
	local root = model.PrimaryPart :: BasePart
	local folder = model:FindFirstChild("Ornements") :: Folder?
	local orns: { Orn } = {}
	if folder then
		for i, part in folder:GetChildren() do
			local bone = bones[part:GetAttribute("Os") :: string]
			if bone and part:IsA("BasePart") then
				-- audit F124 : mesurée une seule fois et gardée sur la pièce. Le modèle quitte le monde quand on s'éloigne : au
				-- retour, la pose ANIMÉE du moment devenait la pose de repos (couronne ou cristaux loin du dragon)
				if part:GetAttribute("RelRepos") == nil then
					part:SetAttribute("RelRepos", bone.WorldCFrame:ToObjectSpace(part.CFrame))
					part:SetAttribute("TailleRepos", part.Size)
				end
				table.insert(orns, {
					part = part,
					bone = bone,
					rel = part:GetAttribute("RelRepos") :: CFrame,
					size = part:GetAttribute("TailleRepos") :: Vector3,
					orbite = part:GetAttribute("Orbite") :: number?,
					teinte = part:GetAttribute("Teinte") :: number?,
					phase = i * 1.3,
				})
			end
		end
	end
	if model:GetAttribute("EchelleRepos") == nil then
		model:SetAttribute("EchelleRepos", model:GetScale())
	end
	local corps = model:FindFirstChild("Corps") :: BasePart?
	local s = (corps or root).Size
	local particles = root:FindFirstChild("MutationParticles", true) :: ParticleEmitter?
	local e: Entry = {
		root = root,
		corps = corps,
		light = root:FindFirstChild("MutationLight") :: PointLight?,
		particles = particles,
		rate = if particles then particles.Rate else 0,
		folder = folder,
		orns = orns,
		scale = model:GetAttribute("EchelleRepos") :: number,
		retrait = model:GetScale(),
		long = math.max(s.X, s.Y, s.Z),
		visible = true,
	}
	cache[model] = e
	return e
end

-- Lot 24 (F465) : un modèle mis à l'échelle pendant que ses ornements sont retirés les retrouvait à leur ancienne taille :
-- à l'éclosion, une couronne treize fois trop grande couvrait le dragon
local function remettre(model: Model, e: Entry)
	local k = model:GetScale() / e.retrait
	if math.abs(k - 1) > 1e-3 then
		for _, o in e.orns do
			o.part.Size *= k
		end
	end
	(e.folder :: Folder).Parent = model
end

local parts: { BasePart } = {}
local poses: { CFrame } = {}

local function step(t: number, couleurs: boolean)
	local cam = Workspace.CurrentCamera
	if not cam then
		return
	end
	local camCf = cam.CFrame
	local profil = GraphicsProfile.get()
	table.clear(parts)
	table.clear(poses)
	for _, inst in CollectionService:GetTagged("MutationFx") do
		local model = inst :: Model
		if not model:IsA("Model") or not model.PrimaryPart or not model:IsDescendantOf(Workspace) then
			continue
		end
		local e = entry(model)
		local ecart = e.root.Position - camCf.Position
		local proche = ecart.Magnitude < profil.animFar
		if proche ~= e.visible then
			e.visible = proche
			if e.folder then
				if proche then
					remettre(model, e)
				else
					e.retrait = model:GetScale()
					e.folder.Parent = nil
				end
			end
			if e.particles then
				e.particles.Enabled = proche
			end
			if e.light then
				e.light.Enabled = proche and profil.lights
			end
		end
		if not proche or (ecart.Magnitude > 25 and camCf.LookVector:Dot(ecart.Unit) < 0.2) then
			continue
		end
		local mut = model:GetAttribute("Mutation")
		local scale = model:GetScale() / e.scale
		for _, o in e.orns do
			local cf: CFrame
			if o.orbite then
				local a = t * 0.9 + o.orbite * math.pi * 2 / 3
				local r = e.long * scale * (if o.orbite > 3 then 0.5 else 0.38)
				local y = math.sin(a * 1.4 + o.orbite) * r * 0.3 + r * 0.35
				cf = CFrame.new(o.bone.TransformedWorldCFrame.Position)
					* CFrame.new(math.cos(a) * r, y, math.sin(a) * r)
					* CFrame.Angles(0, t * 1.5, 0)
			else
				cf = o.bone.TransformedWorldCFrame * (o.rel.Rotation + o.rel.Position * scale)
				if mut == "Spectral" then
					cf *= CFrame.Angles(math.sin(t * 3 + o.phase) * 0.14, 0, math.sin(t * 2.3 + o.phase) * 0.12)
				end
			end
			table.insert(parts, o.part)
			table.insert(poses, cf)
			if couleurs and o.teinte then
				o.part.Color = Color3.fromHSV((o.teinte - t * 0.22) % 1, 0.72, 1)
			elseif couleurs and mut == "Radioactif" then
				o.part.Size = o.size * scale * (1 + 0.13 * math.sin(t * 3.2 + o.phase))
			end
		end
		if couleurs then
			if e.light and mut == "Radioactif" then
				-- V248 : dragon placé dans un habitat : pulsation atténuée (Visuals pose « EclatMutation »)
				local eclat = (model:GetAttribute("EclatMutation") :: number?) or 1
				e.light.Brightness = (0.4 + 0.8 * (0.5 + 0.5 * math.sin(t * 4))) * eclat
			elseif e.light and mut == "ArcEnCiel" then
				e.light.Color = Color3.fromHSV((t * 0.2) % 1, 0.6, 1)
			elseif mut == "Spectral" and e.corps then
				e.corps.Transparency = 0.36 + 0.16 * math.sin(t * 1.8)
			end
		end
	end
	if #parts > 0 then
		Workspace:BulkMoveTo(parts, poses, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

function MutationFx.start()
	CollectionService:GetInstanceRemovedSignal("MutationFx"):Connect(function(inst)
		local e = cache[inst :: Model]
		if e and e.folder and not e.folder.Parent then
			remettre(inst :: Model, e) -- retiré de loin : rendu au modèle (détruit avec lui ou réaffiché plus tard)
		end
		cache[inst :: Model] = nil
	end)
	local acc = 0
	-- après Visuals (RenderStepped) et l'Animator : les ornements lisent la pose définitive de l'image
	RunService:BindToRenderStep("MutationFx", Enum.RenderPriority.Last.Value, function(dt)
		acc += dt
		local couleurs = acc >= COULEUR_STEP
		if couleurs then
			acc = 0
		end
		step(os.clock(), couleurs)
	end)
end

return MutationFx
