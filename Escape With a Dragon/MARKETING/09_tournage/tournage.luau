--!strict
-- PLATEAU DE TOURNAGE (Roblox Studio uniquement, jamais embarqué dans le jeu : ce dossier n'est pas synchronisé par Rojo).
-- À exécuter pendant un test Play, vue CLIENT, dans la place privée. Ne modifie ni le serveur ni la sauvegarde.
-- Pilotage : game.ReplicatedStorage.Tournage:Invoke(commande, options)
--   "preparer", { vertical = true }   cache menus, étiquettes et pseudos ; vertical = image couchée de 90°, à redresser
--                                     au montage (champ `pivoter`) : un écran 1920×1080 donne du vrai 1080×1920
--   "lumiere", "jour" | "dore" | "nuit" | "mystere" | "jeu"   (effet local ; "jeu" = éclairage réel)
--   "plan", { type = "orbite", cible = "Monde.Base1", rayon = 40, hauteur = 12, de = 0, a = 120, duree = 4 }
--   "plan", { type = "trajet", points = { {x,y,z}, ... }, regard = "chemin" | {x,y,z}, duree = 3 }
--   "plan", { type = "suivi", cible = "moi", decalage = {0,6,16}, duree = 10 }        (arrière ; z négatif = de face)
--   "plan", { type = "approche", cible = "...", de = 40, a = 12, hauteur = 4, angle = 30, duree = 1.5 }
--   options communes : fov (hauteur de l'image finale, 60 par défaut), fovFin, visee (décalage vertical), tremble (0 à 1),
--                      courbe = "Sine" | "Quad" | "Back" | "Linear"
--   "cinematique"  laisse la caméra du jeu (éclosion, fusion) mais garde l'image couchée
--   "etat" | "fin" (tout est remis comme avant)

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")

assert(RunService:IsStudio(), "tournage : Studio uniquement")
assert(RunService:IsClient(), "tournage : exécuter dans la vue CLIENT")

local ETAPE = "Tournage"
local player = Players.LocalPlayer
local old = ReplicatedStorage:FindFirstChild("Tournage")
if old and old:IsA("BindableFunction") then
	old:Invoke("fin")
	old:Destroy()
end

type Options = { [string]: any }
type Pose = (t: number) -> (CFrame, number)

local vertical = false
local prepared = false
local cinematic = false
local pose: Pose? = nil
local started, duration, shake = 0, 1, 0
local ease = Enum.EasingStyle.Sine
local hidden: { [Instance]: any } = {}
local light: { [string]: any }? = nil
local lightBefore: { [string]: any } = {}
local cameraBefore: { type: Enum.CameraType, fov: number }? = nil
local watch: RBXScriptConnection? = nil
local turned: CFrame? = nil -- dernière image couchée en mode cinématique

local LIGHTS: { [string]: { [string]: any } } = {
	jour = { ClockTime = 13, Brightness = 2.6, Ambient = Color3.fromRGB(130, 125, 140) },
	dore = { ClockTime = 17.4, Brightness = 2.4, Ambient = Color3.fromRGB(150, 115, 105) },
	nuit = { ClockTime = 0, Brightness = 1.6, Ambient = Color3.fromRGB(75, 75, 125) },
	mystere = { ClockTime = 5.4, Brightness = 1.1, Ambient = Color3.fromRGB(80, 55, 110) },
}

-- Champ vertical de l'image finale -> champ vertical de l'écran (couché, il correspond à la largeur finale 9/16)
local function screenFov(fov: number): number
	if not vertical then
		return fov
	end
	return math.deg(2 * math.atan(math.tan(math.rad(fov / 2)) * 9 / 16))
end

local function vec(v: any): Vector3
	return if typeof(v) == "Vector3" then v else Vector3.new(v[1], v[2], v[3])
end

-- "moi", "Monde.Base1" (chemin depuis workspace), instance ou {x,y,z} -> fonction qui donne la position à chaque image
local function target(what: any): () -> CFrame
	if what == nil or what == "moi" then
		return function()
			local c = player.Character
			return if c then c:GetPivot() else CFrame.new()
		end
	end
	if typeof(what) == "table" or typeof(what) == "Vector3" then
		local cf = CFrame.new(vec(what))
		return function()
			return cf
		end
	end
	local inst: any = what
	if typeof(what) == "string" then
		inst = workspace
		for _, name in string.split(what, ".") do
			inst = inst:FindFirstChild(name) or error(`cible introuvable : {what} (arrêt sur {name})`)
		end
	end
	assert(inst:IsA("PVInstance"), `cible sans position : {what}`)
	return function()
		return (inst :: PVInstance):GetPivot()
	end
end

local function makePose(o: Options): Pose
	local fovA: number = o.fov or 60
	local fovB: number = o.fovFin or fovA
	local aim = Vector3.new(0, o.visee or 0, 0)
	local function fov(t: number): number
		return fovA + (fovB - fovA) * t
	end
	if o.type == "trajet" then
		local pts: { Vector3 } = {}
		for _, p in o.points do
			table.insert(pts, vec(p))
		end
		assert(#pts >= 2, "trajet : au moins 2 points")
		-- courbe Catmull-Rom : la caméra passe par tous les points sans cassure
		local function at(t: number): Vector3
			local s = math.clamp(t, 0, 1) * (#pts - 1)
			local i = math.min(math.floor(s) + 1, #pts - 1)
			local u = s - (i - 1)
			local p0, p1, p2, p3 = pts[math.max(i - 1, 1)], pts[i], pts[i + 1], pts[math.min(i + 2, #pts)]
			return 0.5
				* (
					2 * p1
					+ (p2 - p0) * u
					+ (2 * p0 - 5 * p1 + 4 * p2 - p3) * u * u
					+ (3 * p1 - p0 - 3 * p2 + p3) * u * u * u
				)
		end
		local look = if o.regard == nil or o.regard == "chemin" then nil else target(o.regard)
		return function(t)
			local here = at(t)
			local there = if look
				then look().Position + aim
				else (if t < 0.98 then at(t + 0.02) else here + (here - at(t - 0.02)))
			return CFrame.lookAt(here, there), fov(t)
		end
	end
	local where = target(o.cible)
	if o.type == "orbite" then
		return function(t)
			local a = math.rad((o.de or 0) + ((o.a or 90) - (o.de or 0)) * t)
			local c = where().Position + aim
			local r = o.rayon or 30
			return CFrame.lookAt(c + Vector3.new(math.sin(a) * r, o.hauteur or 8, math.cos(a) * r), c), fov(t)
		end
	elseif o.type == "approche" then
		return function(t)
			local a, c = math.rad(o.angle or 0), where().Position + aim
			local r = (o.de or 40) + ((o.a or 12) - (o.de or 40)) * t
			return CFrame.lookAt(c + Vector3.new(math.sin(a) * r, o.hauteur or 4, math.cos(a) * r), c), fov(t)
		end
	elseif o.type == "suivi" then
		local offset = vec(o.decalage or { 0, 6, 16 })
		local smooth: CFrame? = nil
		return function(t)
			local cf = where()
			-- repère horizontal : les sauts et les penchants de la cible ne secouent pas l'image
			local flat = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z)
			local base =
				CFrame.lookAt(cf.Position, cf.Position + (if flat.Magnitude > 0.01 then flat else Vector3.zAxis))
			local goal = CFrame.lookAt(base:PointToWorldSpace(offset), cf.Position + aim)
			smooth = if smooth then (smooth :: CFrame):Lerp(goal, 0.18) else goal
			return smooth :: CFrame, fov(t)
		end
	end
	error(`type de plan inconnu : {o.type}`)
end

local function hide(inst: Instance)
	if hidden[inst] ~= nil then
		return
	end
	if inst:IsA("LayerCollector") then -- menus et étiquettes flottantes
		hidden[inst] = inst.Enabled
		inst.Enabled = false
	elseif inst:IsA("Humanoid") then
		hidden[inst] = inst.DisplayDistanceType
		inst.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	end
end

local function restoreCamera()
	local cam = workspace.CurrentCamera
	if cameraBefore then
		cam.CameraType = cameraBefore.type
		cam.FieldOfView = cameraBefore.fov
		cameraBefore = nil
	end
end

local function finish()
	RunService:UnbindFromRenderStep(ETAPE)
	if watch then
		watch:Disconnect()
		watch = nil
	end
	for inst, value in hidden do
		if inst:IsA("Humanoid") then
			inst.DisplayDistanceType = value
		else
			(inst :: any).Enabled = value
		end
	end
	hidden = {}
	if light then
		for k, v in lightBefore do
			(Lighting :: any)[k] = v
		end
		light = nil
	end
	pose, cinematic, vertical = nil, false, false
	restoreCamera()
	if prepared then
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, true)
		prepared = false
	end
end

local function frame()
	local cam = workspace.CurrentCamera
	if light then
		-- le cycle jour/nuit du serveur réécrit ces valeurs : on les repose à chaque image
		for k, v in light do
			(Lighting :: any)[k] = v
		end
	end
	if pose then
		local t = math.clamp((os.clock() - started) / duration, 0, 1)
		local cf, fov = pose(TweenService:GetValue(t, ease, Enum.EasingDirection.InOut))
		if shake > 0 then
			local n = os.clock() * 9
			cf *= CFrame.Angles(math.noise(n, 1) * 0.03 * shake, math.noise(n, 2) * 0.03 * shake, 0)
		end
		cam.CameraType = Enum.CameraType.Scriptable
		cam.FieldOfView = screenFov(fov)
		cam.CFrame = if vertical then cf * CFrame.Angles(0, 0, math.pi / 2) else cf
	elseif cinematic and vertical and cam.CameraType == Enum.CameraType.Scriptable then
		if cam.CFrame ~= turned then -- plan fixe de la cinématique : ne pas tourner une 2e fois
			cam.CFrame *= CFrame.Angles(0, 0, math.pi / 2)
			turned = cam.CFrame
		end
	end
end

local bridge = Instance.new("BindableFunction")
bridge.Name = "Tournage"
bridge.OnInvoke = function(command: string, options: any): string
	if command == "preparer" then
		finish()
		vertical = options ~= nil and options.vertical == true
		prepared = true
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false)
		if not (options and options.menus) then
			for _, root in { player:WaitForChild("PlayerGui") :: Instance, workspace :: Instance } do
				for _, d in root:GetDescendants() do
					hide(d)
				end
			end
			watch = workspace.DescendantAdded:Connect(hide)
		end
		RunService:BindToRenderStep(ETAPE, Enum.RenderPriority.Last.Value + 10, frame)
		return `plateau prêt ({if vertical then "image couchée 1080×1920" else "image droite"})`
	elseif command == "lumiere" then
		if options == "jeu" then
			if light then
				for k, v in lightBefore do
					(Lighting :: any)[k] = v
				end
			end
			light = nil
			return "éclairage réel du jeu"
		end
		local preset = LIGHTS[options] or error(`éclairage inconnu : {options}`)
		if not light then
			for k in preset do
				lightBefore[k] = (Lighting :: any)[k]
			end
		end
		light = preset
		return `éclairage {options}`
	elseif command == "plan" then
		assert(prepared, 'commencer par Invoke("preparer", { vertical = true })')
		local made = makePose(options)
		local cam = workspace.CurrentCamera
		cameraBefore = cameraBefore or { type = cam.CameraType, fov = cam.FieldOfView }
		ease = (Enum.EasingStyle :: any)[options.courbe or "Sine"]
		duration, shake, cinematic = options.duree or 3, options.tremble or 0, false
		started, pose = os.clock(), made
		return `plan {options.type} lancé, {duration} s`
	elseif command == "cinematique" then
		pose = nil
		restoreCamera()
		cinematic = true
		return "caméra du jeu"
	elseif command == "etat" then
		local s = workspace.CurrentCamera.ViewportSize
		return `écran {s.X}×{s.Y}, vertical={vertical}, plan={pose ~= nil}, éléments cachés={(function()
			local n = 0
			for _ in hidden do
				n += 1
			end
			return n
		end)()}`
	elseif command == "fin" then
		finish()
		return "tout est rétabli"
	end
	error(`commande inconnue : {command}`)
end
bridge.Parent = ReplicatedStorage
return "plateau de tournage installé"
