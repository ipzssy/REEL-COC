--!strict
-- Audit : les murs de lumière (zone sauvage fermée la nuit, fin de la carte) étaient des rectangles aux bords francs,
-- plantés dans le ciel. Rideau d'aurore : un voile qui naît au pied de la pièce `p` (rendue invisible) et s'efface vers le
-- haut. Éteint à la création ; force = opacité au sol, lueur = part de lumière propre.
local Build = require(game.ReplicatedStorage.Shared.Util.Build)

local function rideau(p: BasePart, hauteur: number, bas: Color3, haut: Color3, force: number, lueur: number)
	p.Transparency = 1
	for _, c in { { 1, force }, { 0.3, force * 0.8 } } do
		local y0 = -p.Size.Y / 2
		local a: { Attachment } = {}
		for i, y in { y0, y0 + hauteur * c[1] } do
			-- face tournée vers l'avant et l'arrière de la pièce, largeur sur son axe X
			a[i] = Build.make("Attachment", {
				CFrame = CFrame.fromMatrix(Vector3.new(0, y, 0), Vector3.zAxis, Vector3.xAxis),
				Parent = p,
			}) :: Attachment
		end
		Build.make("Beam", {
			Name = "Rideau",
			Attachment0 = a[1],
			Attachment1 = a[2],
			Width0 = p.Size.X,
			Width1 = p.Size.X,
			FaceCamera = false,
			Segments = 12,
			LightEmission = lueur,
			LightInfluence = 0,
			Color = ColorSequence.new(bas, haut),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1 - c[2]),
				NumberSequenceKeypoint.new(0.4, 1 - c[2] * 0.45),
				NumberSequenceKeypoint.new(1, 1),
			}),
			Enabled = false,
			Parent = p,
		})
	end
end

return rideau
