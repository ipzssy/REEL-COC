--!nocheck
-- V312 (2026-12-19) : exporte les pièces VISIBLES du monde construit par le vrai WorldBuilder (hors Studio, Lune)
-- pour une vue aérienne CALCULÉE (tools/vue_dessus_v312.py). Ce n'est pas une capture du jeu.
-- Usage : lune run tools/vue_dessus_v312  -> build/vue_dessus.json
local fs = require("@lune/fs")
local serde = require("@lune/serde")
local Monde = require("../tests/construire_monde")

local roblox = require("@lune/roblox")
-- Model:ScaleTo n'est pas émulé par Lune : réduction autour de WorldPivot (comme dans Studio) pour une vue fidèle
roblox.implementMethod("Model", "ScaleTo", function(self, k)
	local pivot = self.WorldPivot
	for _, d in self:GetDescendants() do
		if d:IsA("BasePart") then
			local rel = pivot:ToObjectSpace(d.CFrame)
			d.CFrame = pivot * roblox.CFrame.new(rel.Position * k) * (rel - rel.Position)
			d.Size = d.Size * k
		end
	end
end)
local game, _, _, _, exiger = Monde.construire()
-- le Colisée est construit après les biomes (non émulés) : on le construit ici à part
local col = game:GetService("ServerScriptService"):FindFirstChild("Colisee", true)
pcall(function()
	exiger(col).build(game.Workspace.Monde)
end)
local monde = game.Workspace:FindFirstChild("Monde")
local sortie = {}
local function ajouter(racine, groupe)
	for _, d in racine:GetDescendants() do
		-- habitats 1 et 2 ouverts au départ (StartingProductionSlots = 2) : le serveur les ouvre en jeu (attribut
		-- Unlocked) ; ici, sans signaux, on montre leur nid et on cache leur sceau
		local function ancetre(nom: string): boolean
			local p = d.Parent
			while p do
				if p.Name == nom then
					return true
				end
				p = p.Parent
			end
			return false
		end
		local ouvertDepart = ancetre("Habitat1") or ancetre("Habitat2")
		local dansOuvert = d.Parent ~= nil and d.Parent.Name == "Ouvert"
		local dansSceau = d.Parent ~= nil and d.Parent.Name == "Sceau"
		local montre = if ouvertDepart and (dansOuvert or string.match(d.Name, "^Dalle%d"))
			then true
			elseif ouvertDepart and dansSceau then false
			else d:IsA("BasePart") and d.Transparency < 0.9
		if d:IsA("BasePart") and montre then
			local cf = d.CFrame
			local rx, ry, rz = cf:ToOrientation()
			local _ = rx
			local forme = if d:IsA("WedgePart")
				then "coin"
				elseif d:IsA("Part") then d.Shape.Name
				else "Block"
			table.insert(sortie, {
				g = groupe,
				n = d.Name,
				p = { cf.Position.X, cf.Position.Y, cf.Position.Z },
				-- axes X et Z de la pièce projetés au sol (pour dessiner le rectangle tourné)
				ax = { cf.RightVector.X, cf.RightVector.Z },
				az = { -cf.LookVector.X, -cf.LookVector.Z },
				ay = { cf.UpVector.X, cf.UpVector.Z },
				s = { d.Size.X, d.Size.Y, d.Size.Z },
				c = { d.Color.R, d.Color.G, d.Color.B },
				t = if montre and d.Transparency >= 0.9 then 0 else d.Transparency,
				f = forme,
				rz = rz,
				ry = ry,
			})
		end
	end
end
for _, enfant in monde:GetChildren() do
	if string.match(enfant.Name, "^Base%d") or enfant.Name == "Village" then
		ajouter(enfant, enfant.Name)
	end
end
local colisee = game.Workspace:FindFirstChild("ColiseeDesBlasons", true)
if colisee then
	ajouter(colisee, "Colisee")
end
if not fs.isDir("build") then
	fs.writeDir("build")
end
fs.writeFile("build/vue_dessus.json", serde.encode("json", sortie))
print(#sortie .. " pièces exportées")
