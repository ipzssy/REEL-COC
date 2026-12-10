--!strict
-- Phase 7 : animation de fusion (purement visuelle ; la fusion est déjà actée par le serveur).
-- Les deux dragons tournent l'un vers l'autre, se rejoignent, éclair, puis le dragon obtenu apparaît avec sa
-- mutation. ~4 s, « Passer » pour fermer. ViewportFrame : aucun objet ajouté au monde.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Catalog = require(Shared.Catalog)
local Net = require(Shared.Net)
local ModelFactory = require(Shared.Util.ModelFactory)

local FusionFx = {}

local function fit(model: Model, target: number)
	local size = model:GetExtentsSize()
	local m = math.max(size.X, size.Y, size.Z)
	if m > 0 then
		model:ScaleTo(model:GetScale() * target / m)
	end
end

local function play(data: { [string]: any })
	local sp = Catalog.Dragons[data.species]
	if not sp then
		return
	end
	local gui = Instance.new("ScreenGui")
	gui.Name = "FusionFx"
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 50
	local bg = Instance.new("Frame")
	bg.Size = UDim2.fromScale(1, 1)
	bg.BackgroundColor3 = Color3.fromRGB(14, 8, 34)
	bg.BackgroundTransparency = 0.04
	bg.Parent = gui
	local vp = Instance.new("ViewportFrame")
	vp.Size = UDim2.fromScale(1, 0.8)
	vp.Position = UDim2.fromScale(0, 0.05)
	vp.BackgroundTransparency = 1
	vp.Ambient = Color3.fromRGB(170, 170, 190)
	vp.LightColor = Color3.new(1, 1, 1)
	vp.LightDirection = Vector3.new(-0.4, -1, -0.6)
	vp.Parent = bg
	local cam = Instance.new("Camera")
	cam.FieldOfView = 40
	cam.CFrame = CFrame.lookAt(Vector3.new(0, 3, 22), Vector3.new(0, 1.5, 0))
	cam.Parent = vp
	vp.CurrentCamera = cam
	local world = Instance.new("WorldModel")
	world.Parent = vp
	local left = ModelFactory.dragon(sp :: any, data.inputs[1])
	local right = ModelFactory.dragon(sp :: any, data.inputs[2])
	fit(left, 6)
	fit(right, 6)
	left.Parent = world
	right.Parent = world
	local title = Instance.new("TextLabel")
	title.Size = UDim2.fromScale(1, 0.1)
	title.Position = UDim2.fromScale(0, 0.83)
	title.BackgroundTransparency = 1
	title.Font = Enum.Font.FredokaOne
	title.TextScaled = true
	title.TextColor3 = Color3.new(1, 1, 1)
	title.Text = "FUSION…"
	title.Parent = bg
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 3
	stroke.Parent = title
	local flash = Instance.new("Frame")
	flash.Size = UDim2.fromScale(1, 1)
	flash.BackgroundColor3 = Color3.new(1, 1, 1)
	flash.BackgroundTransparency = 1
	flash.ZIndex = 5
	flash.Parent = gui
	local skip = Instance.new("TextButton")
	skip.Size = UDim2.fromScale(0.12, 0.07)
	skip.Position = UDim2.fromScale(0.86, 0.9)
	skip.Text = "Passer ⏭"
	skip.Font = Enum.Font.FredokaOne
	skip.TextScaled = true
	skip.BackgroundColor3 = Color3.fromRGB(30, 24, 70)
	skip.TextColor3 = Color3.new(1, 1, 1)
	skip.ZIndex = 6
	skip.Parent = gui
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

	local done = false
	local result: Model? = nil
	local t0 = os.clock()
	local conn: RBXScriptConnection
	local function finish()
		if done then
			return
		end
		done = true
		conn:Disconnect()
		gui:Destroy()
	end
	skip.Activated:Connect(finish)
	conn = RunService.RenderStepped:Connect(function()
		local t = os.clock() - t0
		if t < 1.8 then
			-- rapprochement en spirale
			local k = t / 1.8
			local d = 7 * (1 - k * k)
			local spin = t * (2 + 6 * k)
			left:PivotTo(CFrame.new(-d, 0, 0) * CFrame.Angles(0, spin, 0))
			right:PivotTo(CFrame.new(d, 0, 0) * CFrame.Angles(0, -spin, 0))
		elseif not result then
			left:Destroy()
			right:Destroy()
			flash.BackgroundTransparency = 0
			TweenService:Create(flash, TweenInfo.new(0.7), { BackgroundTransparency = 1 }):Play()
			local r = ModelFactory.dragon(sp :: any, data.mutation)
			fit(r, 8)
			r.Parent = world
			result = r
			local m = Catalog.Mutations[data.mutation]
			title.Text = string.format("✨ %s %s ✨", sp.name, if m then m.name else data.mutation)
			title.TextColor3 = Catalog.mutationColor(data.mutation)
		elseif result then
			result:PivotTo(CFrame.Angles(0, (t - 1.8) * 0.9, 0))
		end
		if t > 5 then
			finish()
		end
	end)
end

function FusionFx.start()
	Net.event("FusionReveal").OnClientEvent:Connect(play)
end

return FusionFx
