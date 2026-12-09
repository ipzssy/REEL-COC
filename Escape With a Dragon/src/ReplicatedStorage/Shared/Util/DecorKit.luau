--!strict
-- Échange des formes de prototype par les modèles Blender du kit de base (blender/base/fbx/*.fbx), une fois
-- importés dans ReplicatedStorage.Assets.Decor.<Nom> (Studio > 3D Importer, voir BLENDER_ASSETS.md).
-- La pièce d'origine est CONSERVÉE (attributs, positions de gameplay, collisions) mais rendue invisible :
-- aucun système serveur ne dépend du visuel. Sans modèle importé, rien ne change.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DecorKit = {}

-- Règles d'échange : motif Lua du nom de pièce -> modèle du kit. `hide` : préfixes des pièces sœurs du même
-- élément à masquer aussi ; `ground` : poser le modèle sur le sol de la base (élément composé de plusieurs étages).
type Rule = { pattern: string, asset: string, hide: { string }?, ground: boolean? }
DecorKit.Rules = {
	{ pattern = "^Perchoir%d+$", asset = "Perchoir" },
	{ pattern = "^Entonnoir$", asset = "Entonnoir", hide = { "EntonnoirEtage", "EntonnoirCol" }, ground = true },
	{ pattern = "^Comptoir$", asset = "StandVente", hide = { "StandPoteau", "Auvent" }, ground = true },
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

-- Pose le modèle du kit au pied de la pièce (même orientation), ou sur le sol de la base si `ground`.
function DecorKit.swap(part: BasePart, assetName: string, ground: boolean?): Model?
	local src = DecorKit.find(assetName)
	if not src then
		return nil
	end
	local m = src:Clone()
	local _, size = m:GetBoundingBox()
	local foot = part.CFrame * CFrame.new(0, -part.Size.Y / 2, 0)
	local gy = if ground then groundY(part) else nil
	if gy then
		foot = CFrame.new(foot.Position.X, gy, foot.Position.Z) * foot.Rotation
	end
	m:PivotTo(foot * CFrame.new(0, size.Y / 2, 0))
	local parts: { BasePart } = {}
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = false
			d.CanQuery = false
			d.CanTouch = false
			table.insert(parts, d)
		end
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
		if not d:IsA("BasePart") then
			continue
		end
		for _, rule in DecorKit.Rules do
			if string.match(d.Name, rule.pattern) and DecorKit.find(rule.asset) then
				if DecorKit.swap(d, rule.asset, rule.ground) then
					n += 1
					local hide: { string } = rule.hide or {}
					for _, prefix in hide do
						for _, sib in (d.Parent :: Instance):GetChildren() do
							if sib:IsA("BasePart") and string.sub(sib.Name, 1, #prefix) == prefix then
								sib.Transparency = 1
							end
						end
					end
				end
				break
			end
		end
	end
	return n
end

return DecorKit
