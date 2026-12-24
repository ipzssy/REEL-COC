--!strict
-- Aide à la construction d'instances (géométrie de prototype et objets d'interface).

local Build = {}

export type Props = { [string]: any }

function Build.make(className: string, props: Props?, children: { Instance }?): Instance
	local inst = Instance.new(className)
	local parent: Instance? = nil
	if props then
		for k, v in props do
			if k == "Parent" then
				parent = v
			else
				(inst :: any)[k] = v
			end
		end
	end
	if children then
		for _, c in children do
			c.Parent = inst
		end
	end
	if parent then
		inst.Parent = parent
	end
	return inst
end

-- Cristaux taillés : sans eux, chaque « cristal » du village et des bases était un simple pavé de verre (audit F137).
-- Deux maillages à facettes, créés dans Studio par tools/studio/install_cristaux.luau et rangés dans
-- ServerStorage.Monde9Meshes.Cristaux : « Double » (deux pointes, cristal qui flotte) et « Pointe » (planté dans le sol).
-- Même taille, même matière, même nombre de pièces. Absents (essais hors Studio) : le pavé reste.
local FLOTTANTS = { CristalCollecteur = true, CristalFlottant = true }
local function cristal(name: string, size: Vector3): BasePart?
	if name ~= "Cristal" and not FLOTTANTS[name] then
		return nil
	end
	local meshes = game:GetService("ServerStorage"):FindFirstChild("Monde9Meshes")
	local dossier = meshes and meshes:FindFirstChild("Cristaux")
	local modele = dossier and dossier:FindFirstChild(if FLOTTANTS[name] or size.X >= 2 then "Double" else "Pointe")
	return if modele and modele:IsA("BasePart") then modele:Clone() else nil
end

function Build.part(
	parent: Instance,
	name: string,
	size: Vector3,
	cf: CFrame,
	color: Color3,
	material: Enum.Material?,
	props: Props?
): Part
	local p = (cristal(name, size) or Instance.new("Part")) :: Part
	p.Name = name
	p.Anchored = true
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if props then
		for k, v in props do
			(p :: any)[k] = v
		end
	end
	p.Parent = parent
	return p
end

function Build.shape(
	parent: Instance,
	name: string,
	shape: Enum.PartType,
	size: Vector3,
	cf: CFrame,
	color: Color3,
	material: Enum.Material?,
	props: Props?
): Part
	local p = Build.part(parent, name, size, cf, color, material, props)
	p.Shape = shape
	return p
end

function Build.wedge(
	parent: Instance,
	name: string,
	size: Vector3,
	cf: CFrame,
	color: Color3,
	material: Enum.Material?
): WedgePart
	local w = Instance.new("WedgePart")
	w.Name = name
	w.Anchored = true
	w.Size = size
	w.CFrame = cf
	w.Color = color
	w.Material = material or Enum.Material.SmoothPlastic
	w.Parent = parent
	return w
end

-- Lot 23 : petites formes modelées par code (tools/studio/install_formes.luau), rangées dans
-- ServerStorage.Monde9Meshes.Formes : « Cone » (toit de tour évasé), « Disque » (cylindre qui peut devenir ovale), « Tige » et
-- « Corolle » (fleur), « Coupe » (trophée), « Anneau » (margelle ronde), « Talus » (disque au bord en pente ; seule forme qui
-- peut porter un joueur). Chaque forme est dessinée à la taille 1, posée sur son pied : `pied` = point du sol,
-- `echelle` = multiplicateur sur chaque axe. Décor sans collision. nil si la forme n'est pas installée (tests Lune, place sans
-- modèles) : l'appelant garde alors son assemblage de pièces simples.
function Build.forme(
	parent: Instance,
	name: string,
	forme: string,
	echelle: Vector3,
	pied: CFrame,
	color: Color3,
	material: Enum.Material?,
	props: Props?
): MeshPart?
	local meshes = game:GetService("ServerStorage"):FindFirstChild("Monde9Meshes")
	local dossier = meshes and meshes:FindFirstChild("Formes")
	local modele = dossier and dossier:FindFirstChild(forme)
	if not (modele and modele:IsA("MeshPart")) then
		return nil
	end
	local p = modele:Clone()
	p.Name = name
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Size = (modele:GetAttribute("Taille") :: Vector3) * echelle
	p.CFrame = pied * CFrame.new((modele:GetAttribute("Centre") :: Vector3) * echelle)
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.CastShadow = p.Size.Magnitude > 6
	if props then
		for k, v in props do
			(p :: any)[k] = v
		end
	end
	p.Parent = parent
	return p
end

function Build.light(parent: Instance, color: Color3, range: number, brightness: number): PointLight
	local l = Instance.new("PointLight")
	l.Color = color
	l.Range = range
	l.Brightness = brightness
	l.Shadows = false
	l.Parent = parent
	return l
end

function Build.billboard(parent: Instance, text: string, color: Color3, size: UDim2?, offset: Vector3?): BillboardGui
	local bb = Instance.new("BillboardGui")
	bb.Size = size or UDim2.fromOffset(240, 60)
	bb.StudsOffset = offset or Vector3.new(0, 4, 0)
	bb.AlwaysOnTop = false
	bb.MaxDistance = 220
	bb.LightInfluence = 0
	local label = Instance.new("TextLabel")
	label.Name = "Label"
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextColor3 = color
	label.TextScaled = true
	label.Font = Enum.Font.FredokaOne
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 2.5
	stroke.Color = Color3.new(0, 0, 0)
	stroke.Parent = label
	label.Parent = bb
	bb.Parent = parent
	return bb
end

return Build
