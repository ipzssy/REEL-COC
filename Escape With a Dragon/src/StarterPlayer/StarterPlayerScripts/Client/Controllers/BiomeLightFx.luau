--!strict
-- Phase 9, lot 3 : exposition locale par biome (Logic/BiomeLight), appliquée à la caméra du joueur.
-- Purement visuel et local : aucune incidence sur le jeu ni sur les autres joueurs. DayNightService ne touche pas
-- à ExposureCompensation. Désactivable pour le tournage via l'attribut joueur « ExpositionFixe ».

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = game:GetService("ReplicatedStorage").Shared
local Layout = require(Shared.Config.Layout)
local BiomeLight = require(Shared.Logic.BiomeLight)
local Monde9Fx = require(script.Parent.Monde9Fx)

local BiomeLightFx = {}

function BiomeLightFx.start()
	local base = Lighting.ExposureCompensation -- réglage d'origine du lieu
	local current = 0 -- part propre au biome
	RunService.RenderStepped:Connect(function(dt)
		local cam = Workspace.CurrentCamera
		if not cam then
			return
		end
		local fixed = Players.LocalPlayer:GetAttribute("ExpositionFixe") == true
		local d = Layout.WildEntranceZ - cam.Focus.Position.Z
		local nuit = Monde9Fx.partNuit(Lighting.ClockTime)
		local target = if fixed then 0 else BiomeLight.at(d, Layout.BiomeLength, Layout.BiomeCount, nuit)
		current += (target - current) * (1 - math.exp(-3 * dt))
		Lighting.ExposureCompensation = base + current
	end)
end

return BiomeLightFx
