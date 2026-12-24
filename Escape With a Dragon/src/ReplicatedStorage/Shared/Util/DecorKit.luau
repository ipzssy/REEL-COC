--!strict
-- Échange des formes de prototype par les modèles Blender du kit de base (blender/base/fbx/*.fbx), importés dans
-- ReplicatedStorage.Assets.Decor.<Nom> par tools/studio/install_assets.luau (origine au sol, avant = -Z,
-- texture cuite en SurfaceAppearance ; liste des assets : blender/ASSET_IDS.md).
-- La pièce d'origine est CONSERVÉE (attributs, positions de gameplay, collisions, lumières, billboards) mais
-- rendue invisible : aucun système serveur ne dépend du visuel. Sans modèle importé, rien ne change.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DecorKit = {}

-- Règle : motif Lua du nom de pièce -> modèle du kit.
--  hide      : préfixes des pièces sœurs du même élément à masquer (toutes, ou seulement à moins de `near` studs)
--  near      : rayon horizontal pour `hide` et `needs` (éléments répétés dans un même dossier : arbres, lanternes)
--  needs     : préfixe d'une pièce sœur qui doit exister à moins de `near` studs (distingue cerisier / arbre)
--  ground    : poser le modèle sur le sol de la base (élément composé de plusieurs étages)
--  width     : largeur visée (studs) ; heightOfPart : hauteur visée = hauteur de la pièce × facteur
--  tint      : teinte appliquée à la texture (CQ V4 : entonnoir doré moins « plastique »)
--  dome      : ajoute un dôme de verre transparent (un MeshPart texturé ne peut pas être à moitié transparent)
--  enfonce   : studs sous le sol (Lot 24 : le pied arrondi des cerisiers et leurs pétales géants étaient posés sur l'herbe)
type Rule = {
	pattern: string,
	asset: string,
	hide: { string }?,
	near: number?,
	needs: string?,
	ground: boolean?,
	width: number?,
	heightOfPart: number?,
	dome: boolean?,
	tint: Color3?, -- teinte multipliée sur la texture (SurfaceAppearance.Color)
	enfonce: number?,
}
DecorKit.Rules = {
	{ pattern = "^Perchoir%d+$", asset = "Perchoir" },
	{
		pattern = "^Entonnoir$",
		asset = "Entonnoir",
		hide = { "EntonnoirEtage", "EntonnoirCol" },
		ground = true,
		tint = Color3.fromRGB(225, 190, 150),
	},
	{ pattern = "^Comptoir$", asset = "StandVente", hide = { "StandPoteau", "Auvent" }, ground = true },
	{ pattern = "^Incubateur%d+$", asset = "Incubateur", ground = true, width = 8, dome = true },
	{ pattern = "^Roll%d+$", asset = "StationRoll", ground = true, width = 8 },
	{ pattern = "^PanneauAmeliorations$", asset = "PanneauAmeliorations", ground = true, width = 16 },
	{
		pattern = "^Tronc$",
		asset = "Cerisier",
		needs = "Fleurs",
		hide = { "Fleurs" },
		near = 14,
		heightOfPart = 1.6,
		enfonce = 0.35,
	},
	{
		pattern = "^Tronc$",
		asset = "ArbreVert",
		needs = "Feuillage",
		hide = { "Feuillage" },
		near = 14,
		heightOfPart = 1.5,
	},
	{ pattern = "^LanternePoteau$", asset = "Lanterne", hide = { "Lanterne" }, near = 3, heightOfPart = 1.15 },
} :: { Rule }

function DecorKit.find(name: string): Model?
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local decor = assets and assets:FindFirstChild("Decor")
	local m = decor and decor:FindFirstChild(name)
	if m and m:IsA("Model") then
		return m
	end
	return nil
end

local function groundY(part: BasePart): number?
	local sol = part.Parent and part.Parent:FindFirstChild("Sol")
	if sol and sol:IsA("BasePart") then
		return sol.Position.Y + sol.Size.Y / 2
	end
	return nil
end

-- Demi-hauteur de la pièce dans le repère monde (pièces tournées, ex. cylindres couchés).
local function halfHeight(part: BasePart): number
	local cf, s = part.CFrame, part.Size
	return (math.abs(cf.RightVector.Y) * s.X + math.abs(cf.UpVector.Y) * s.Y + math.abs(cf.LookVector.Y) * s.Z) / 2
end

local function horizontal(a: Vector3, b: Vector3): number
	return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude
end

local function siblingsNear(part: BasePart, prefix: string, near: number?): { BasePart }
	local out = {}
	for _, sib in (part.Parent :: Instance):GetChildren() do
		if
			sib ~= part
			and sib:IsA("BasePart")
			and string.sub(sib.Name, 1, #prefix) == prefix
			and (near == nil or horizontal(sib.Position, part.Position) <= near)
		then
			table.insert(out, sib)
		end
	end
	return out
end

-- Pose le modèle du kit au pied de la pièce (orientation horizontale de la pièce), ou sur le sol de la base.
function DecorKit.swap(part: BasePart, rule: Rule): Model?
	local src = DecorKit.find(rule.asset)
	if not src then
		return nil
	end
	local m = src:Clone()
	local _, size = m:GetBoundingBox()
	local k = 1
	if rule.width then
		k = rule.width / math.max(size.X, size.Z)
	elseif rule.heightOfPart then
		k = halfHeight(part) * 2 * rule.heightOfPart / size.Y
	end
	if math.abs(k - 1) > 0.01 then
		m:ScaleTo(m:GetScale() * k)
	end
	local look = part.CFrame.LookVector
	local flat = Vector3.new(look.X, 0, look.Z)
	local yaw = if flat.Magnitude > 0.1 then CFrame.lookAt(Vector3.zero, flat) else CFrame.new()
	local y = part.Position.Y - halfHeight(part)
	if rule.ground then
		y = groundY(part) or y
	end
	local foot = CFrame.new(part.Position.X, y - (rule.enfonce or 0), part.Position.Z) * yaw
	m:PivotTo(foot)
	local parts: { BasePart } = {}
	for _, d in m:GetDescendants() do
		if rule.tint and d:IsA("SurfaceAppearance") then
			d.Color = rule.tint
		end
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = false
			d.CanQuery = false
			d.CanTouch = false
			table.insert(parts, d)
		end
	end
	if rule.dome then
		local _, s2 = m:GetBoundingBox()
		-- demi-sphère visible : la moitié basse est cachée dans le socle
		local r = math.max(s2.X, s2.Z) * 0.36
		local dome = Instance.new("Part")
		dome.Name = "Dome"
		dome.Shape = Enum.PartType.Ball
		dome.Size = Vector3.one * r * 2
		dome.CFrame = foot * CFrame.new(0, s2.Y, 0)
		dome.Material = Enum.Material.Glass
		dome.Color = Color3.fromRGB(215, 240, 255)
		dome.Transparency = 0.88
		dome.CastShadow = false
		dome.Anchored = true
		dome.CanCollide = false
		dome.CanQuery = false
		dome.CanTouch = false
		dome.Parent = m
	end
	m.Parent = part.Parent
	part.Transparency = 1
	-- Perchoir verrouillé : le modèle reflète l'attribut Unlocked posé par BaseService (atténué si verrouillé)
	local function sync()
		local locked = part:GetAttribute("Unlocked") == false
		for _, bp in parts do
			bp.Transparency = if locked then 0.55 else 0
		end
	end
	part:GetAttributeChangedSignal("Unlocked"):Connect(sync)
	sync()
	return m
end

-- Parcourt un modèle et échange tout ce qui a un modèle importé. Renvoie le nombre d'échanges.
function DecorKit.apply(root: Instance): number
	local n = 0
	for _, d in root:GetDescendants() do
		if not d:IsA("BasePart") or d.Transparency >= 1 then
			continue
		end
		for _, rule in DecorKit.Rules do
			if not string.match(d.Name, rule.pattern) or not DecorKit.find(rule.asset) then
				continue
			end
			if rule.needs and #siblingsNear(d, rule.needs, rule.near) == 0 then
				continue
			end
			if DecorKit.swap(d, rule) then
				n += 1
				local hide: { string } = rule.hide or {}
				for _, prefix in hide do
					for _, sib in siblingsNear(d, prefix, rule.near) do
						sib.Transparency = 1
						sib.CanCollide = false
					end
				end
			end
			break
		end
	end
	return n
end

return DecorKit
