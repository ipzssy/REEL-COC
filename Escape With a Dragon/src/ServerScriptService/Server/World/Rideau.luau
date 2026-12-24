--!strict
-- Audit : les murs de lumière (zone sauvage fermée la nuit, fin de la carte) étaient des rectangles aux bords francs,
-- plantés dans le ciel. Rideau d'aurore : un voile qui naît au pied de la pièce `p` (rendue invisible) et s'efface vers le
-- haut. Éteint à la création ; force = opacité au sol, lueur = part de lumière propre.
-- Lot 24 (F94) : ses côtés étaient encore deux arêtes droites et son pied une ligne blanche. Trois largeurs superposées
-- adoucissent les côtés (que les falaises cachent : prendre une pièce bien plus large que le passage) et le voile naît
-- transparent au ras du sol.
local Build = require(game.ReplicatedStorage.Shared.Util.Build)

local function rideau(p: BasePart, hauteur: number, bas: Color3, haut: Color3, force: number, lueur: number)
	p.Transparency = 1
	-- { part de la hauteur, opacité, part de la largeur } ; les trois largeurs réunies rendent l'opacité demandée
	local couches = {}
	for _, l in { 1, 0.92, 0.84 } do
		for _, c in { { 1, force }, { 0.3, force * 0.8 } } do
			table.insert(couches, { c[1], 1 - (1 - c[2]) ^ (1 / 3), l })
		end
	end
	for _, c in couches do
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
			Width0 = p.Size.X * c[3],
			Width1 = p.Size.X * c[3],
			FaceCamera = false,
			Segments = 12,
			LightEmission = lueur,
			LightInfluence = 0,
			Color = ColorSequence.new(bas, haut),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.07, 1 - c[2]),
				NumberSequenceKeypoint.new(0.4, 1 - c[2] * 0.45),
				NumberSequenceKeypoint.new(1, 1),
			}),
			Enabled = false,
			Parent = p,
		})
	end
end

return rideau
