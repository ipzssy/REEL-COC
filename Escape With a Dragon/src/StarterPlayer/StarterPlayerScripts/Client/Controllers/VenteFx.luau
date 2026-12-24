--!strict
-- V324 (brief §10) : animation de la vente automatique sur le tapis vert. Le SERVEUR vend (HarvestService.sellBackpack)
-- et publie le montant réel (attributs VenteMontant / VenteOrbes / VenteId) ; ce client ne fait que l'effet :
-- orbes qui jaillissent du sac vers le tapis, gerbe de pièces, montant qui monte, tintement. Rien n'est calculé ici.
-- ÉCRIT, NON TESTÉ EN JEU.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Neon = require(game.ReplicatedStorage.Shared.Util.Neon)

local VenteFx = {}

local lp = Players.LocalPlayer
local SON_PIECES = "rbxassetid://121247814490694" -- son ORIGINAL déjà téléversé (passage de niveau), aigu et joyeux

local function son()
	local s = Instance.new("Sound")
	s.SoundId = SON_PIECES
	s.Volume = 0.6
	s.PlaybackSpeed = 1.25
	s.Parent = Workspace.CurrentCamera
	s:Play()
	task.delay(3, function()
		s:Destroy()
	end)
end

local function orbe(depart: Vector3, arrivee: Vector3, delai: number)
	task.delay(delai, function()
		local p = Instance.new("Part")
		p.Shape = Enum.PartType.Ball
		p.Size = Vector3.new(0.7, 0.7, 0.7)
		p.Material = Enum.Material.Neon
		p.Color = Neon.OR -- Lot 24 (F441) : l'or des orbes du collecteur ; ce bleu clair au néon s'affichait blanc
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		p.Position = depart
		p.Parent = Workspace.CurrentCamera
		local haut = (depart + arrivee) / 2 + Vector3.new(0, 3, 0)
		local t1 = TweenService:Create(p, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Position = haut,
		})
		t1:Play()
		t1.Completed:Wait()
		local t2 = TweenService:Create(p, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			Position = arrivee,
			Size = Vector3.new(0.2, 0.2, 0.2),
		})
		t2:Play()
		t2.Completed:Wait()
		p:Destroy()
	end)
end

local function pieces(sol: Vector3)
	local a = Instance.new("Attachment")
	a.WorldPosition = sol
	a.Parent = Workspace.Terrain
	local e = Instance.new("ParticleEmitter")
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	e.Color = ColorSequence.new(Color3.fromRGB(255, 214, 90), Color3.fromRGB(255, 180, 40))
	e.LightEmission = 0.8
	e.Size = NumberSequence.new(0.9, 0)
	e.Lifetime = NumberRange.new(0.6, 1)
	e.Speed = NumberRange.new(10, 18)
	e.SpreadAngle = Vector2.new(35, 35)
	e.Acceleration = Vector3.new(0, -30, 0)
	e.EmissionDirection = Enum.NormalId.Top
	e.Rate = 0
	e.Parent = a
	e:Emit(30)
	task.delay(1.6, function()
		a:Destroy()
	end)
end

local function montant(root: BasePart, n: number)
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(220, 56)
	bb.StudsOffsetWorldSpace = Vector3.new(0, 3, 0)
	bb.AlwaysOnTop = true
	bb.Adornee = root
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Size = UDim2.fromScale(1, 1)
	l.Font = Enum.Font.FredokaOne
	l.TextScaled = true
	l.Text = "🪙 +" .. tostring(n)
	l.TextColor3 = Color3.fromRGB(255, 220, 90)
	local st = Instance.new("UIStroke")
	st.Thickness = 3
	st.Parent = l
	l.Parent = bb
	bb.Parent = lp:WaitForChild("PlayerGui")
	TweenService:Create(bb, TweenInfo.new(1.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		StudsOffsetWorldSpace = Vector3.new(0, 6.5, 0),
	}):Play()
	task.delay(0.8, function()
		TweenService:Create(l, TweenInfo.new(0.5), { TextTransparency = 1 }):Play()
		TweenService:Create(st, TweenInfo.new(0.5), { Transparency = 1 }):Play()
	end)
	task.delay(1.4, function()
		bb:Destroy()
	end)
end

local function jouer()
	local char = lp.Character
	local root = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then
		return
	end
	local n = (lp:GetAttribute("VenteMontant") :: number?) or 0
	local orbes = math.clamp((lp:GetAttribute("VenteOrbes") :: number?) or 1, 1, 8)
	local sol = root.Position - Vector3.new(0, 2.8, 0)
	local dos = (root.CFrame * CFrame.new(0, 0.6, 0.9)).Position
	for k = 1, orbes do
		orbe(dos, sol + Vector3.new(math.random(-15, 15) / 10, 0, math.random(-15, 15) / 10), (k - 1) * 0.06)
	end
	task.delay(0.45, function()
		pieces(sol)
		son()
		montant(root, n)
	end)
end

function VenteFx.start()
	lp:GetAttributeChangedSignal("VenteId"):Connect(jouer)
end

return VenteFx
