--!strict
-- Œufs à prendre dans un biome (guidage de l'introduction et des conseils). Lit seulement les enfants « Oeuf » du dossier
-- du biome : l'ancienne recherche parcourait tout le Workspace (13 600 objets, 35 ms par recherche, une fois par seconde :
-- un à-coup visible, mesuré le 2026-12-22).
local Workspace = game:GetService("Workspace")

local Nids = {}

Nids.HauteurSol = 20 -- au-dessus : nid perché, réservé aux joueurs qui volent

-- Œuf libre le plus proche de `pos` dans le biome ; `auSol` : ignore les nids perchés.
function Nids.proche(biome: number, pos: Vector3, auSol: boolean): (BasePart?, ProximityPrompt?)
	local monde = Workspace:FindFirstChild("Monde")
	local zone = monde and monde:FindFirstChild("ZoneSauvage")
	local dossier = zone and zone:FindFirstChild(string.format("Biome%02d", biome))
	local piece, invite, d = nil :: BasePart?, nil :: ProximityPrompt?, math.huge
	if not dossier then
		return nil, nil
	end
	for _, o in dossier:GetChildren() do
		if o.Name == "Oeuf" then
			local p = if o:IsA("BasePart") then o elseif o:IsA("Model") then o.PrimaryPart else nil
			local x = o:FindFirstChildWhichIsA("ProximityPrompt", true)
			if p and x and x.Enabled and x.ActionText == "Voler l'œuf" then
				local dd = (p.Position - pos).Magnitude
				if dd < d and not (auSol and p.Position.Y > Nids.HauteurSol) then
					piece, invite, d = p, x, dd
				end
			end
		end
	end
	return piece, invite
end

return Nids
