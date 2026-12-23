--!strict
-- CQ final phase 1 : filet de sécurité « le personnage retrouve toujours sa mobilité après une capture ».
-- Constat de la capture longue : après une capture, vitesse restée à 0 CÔTÉ JOUEUR alors que le serveur l'avait remise
-- à 18 (cause probable : un outil de test de Studio ; non confirmée sur un vrai client). Si la vitesse locale reste à 0
-- plus de 2 s après la fin connue de l'étourdissement, on remet la vitesse à pied calculée comme le serveur (jamais
-- plus : la vérification des déplacements du serveur reste la référence).
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local State = require(script.Parent.State)
local Donnees = require(script.Parent.Parent.UI.Donnees)

local Mobilite = {}

local MARGE = 2 -- PROVISOIRE : secondes après la fin de l'étourdissement

function Mobilite.doitDebloquer(vitesse: number, maintenant: number, etourdiFin: number?, assis: boolean): boolean
	if vitesse > 0.5 or assis then
		return false
	end
	return maintenant >= (etourdiFin or 0) + MARGE
end

function Mobilite.start()
	local joueur = Players.LocalPlayer
	task.spawn(function()
		while true do
			task.wait(1)
			local char = joueur.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local s = State.Current
			local fin = joueur:GetAttribute("EtourdiFin")
			if hum and s and hum.Health > 0 then
				if
					Mobilite.doitDebloquer(
						hum.WalkSpeed,
						Workspace:GetServerTimeNow(),
						if type(fin) == "number" then fin else nil,
						hum.Sit
					)
				then
					hum.WalkSpeed = Donnees.vitesseAPied(s, joueur:GetAttribute("CarryingEgg") == true)
					warn("[Mobilite] vitesse locale bloquée à 0 : remise à " .. hum.WalkSpeed)
				end
			end
		end
	end)
end

return Mobilite
