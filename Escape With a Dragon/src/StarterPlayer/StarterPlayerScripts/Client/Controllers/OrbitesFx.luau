--!strict
-- V315 (2026-12-19) : orbes et lucioles en orbite (collecteur magique des bases, nids d'incubation). Le serveur pose
-- des pièces ancrées marquées de l'attribut « Orbite » (centre, rayon, vitesse, phase, houle) ; ce contrôleur les
-- anime LOCALEMENT (aucune réplication). Seules les pièces visibles et proches (≤ 160 studs) sont recalculées.

local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local OrbitesFx = {}

type Orbite = { part: BasePart, centre: Vector3, rayon: number, vitesse: number, phase: number, houle: number }

local orbites: { [BasePart]: Orbite } = {}
local DISTANCE = 160

local function ajouter(d: Instance)
	if d:IsA("BasePart") and d:GetAttribute("Orbite") == true then
		local c = d:GetAttribute("OrbiteCentre")
		orbites[d] = {
			part = d,
			centre = if typeof(c) == "Vector3" then c else d.Position,
			rayon = (d:GetAttribute("OrbiteRayon") :: number?) or 2,
			vitesse = (d:GetAttribute("OrbiteVitesse") :: number?) or 1,
			phase = (d:GetAttribute("OrbitePhase") :: number?) or 0,
			houle = (d:GetAttribute("OrbiteHoule") :: number?) or 0.5,
		}
	end
end

function OrbitesFx.start()
	task.spawn(function()
		local monde = workspace:WaitForChild("Monde", 60)
		if not monde then
			return
		end
		for _, d in monde:GetDescendants() do
			ajouter(d)
		end
		monde.DescendantAdded:Connect(ajouter)
		monde.DescendantRemoving:Connect(function(d)
			if d:IsA("BasePart") then
				orbites[d] = nil
			end
		end)
		RunService.RenderStepped:Connect(function()
			local cam = workspace.CurrentCamera
			local perso = Players.LocalPlayer.Character
			local root = perso and perso:FindFirstChild("HumanoidRootPart") :: BasePart?
			local ref = if cam then cam.CFrame.Position elseif root then root.Position else Vector3.zero
			local t = os.clock()
			for p, o in orbites do
				if p.Transparency < 1 and (o.centre - ref).Magnitude <= DISTANCE then
					local a = t * o.vitesse + o.phase
					p.CFrame = CFrame.new(
						o.centre
							+ Vector3.new(
								math.cos(a) * o.rayon,
								math.sin(t * 1.7 + o.phase) * o.houle,
								math.sin(a) * o.rayon
							)
					)
				end
			end
		end)
	end)
end

return OrbitesFx
