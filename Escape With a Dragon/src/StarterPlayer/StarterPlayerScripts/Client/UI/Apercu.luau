--!strict
-- Phase 7 (CQ) : aperçus 3D des menus (Roll, Fusion) avec indicateur de chargement.
-- Le modèle est montré dans un ViewportFrame (rien n'est ajouté au monde). Tant que ses maillages et textures ne sont pas
-- arrivés, un anneau tourne avec « Chargement… » au lieu d'un cadre vide. Les menus sont reconstruits à chaque état reçu
-- du serveur : l'aperçu est gardé par emplacement et simplement replacé, sans être rechargé ni clignoter.
local ContentProvider = game:GetService("ContentProvider")

local Theme = require(script.Parent.Theme)

local Apercu = {}

export type Options = {
	cle: string, -- emplacement (ex. « Roll1 »)
	contenu: string, -- ce qui est montré (ex. « Brindeflamme|Or ») : change → nouveau modèle
	modele: () -> Model,
	fond: Color3,
	recul: number?, -- distance de la caméra, en fois la taille du modèle
}
type Cache = { contenu: string, vp: ViewportFrame }
local cache: { [string]: Cache } = {}
local charge: { [string]: boolean } = {} -- contenus déjà chargés une fois : plus d'indicateur
local DELAI_MAX = 12 -- secondes : au-delà, le modèle est montré tel quel (connexion très lente)

local function indicateur(vp: ViewportFrame): Frame
	local f = Instance.new("Frame")
	f.Name = "Chargement"
	f.Size = UDim2.fromScale(1, 1)
	f.BackgroundColor3 = vp.BackgroundColor3
	f.BorderSizePixel = 0
	f.ZIndex = 3
	Theme.corner(f, 10)
	local anneau = Instance.new("Frame")
	anneau.Name = "Anneau"
	anneau.AnchorPoint = Vector2.new(0.5, 0.5)
	anneau.Position = UDim2.fromScale(0.5, 0.42)
	anneau.Size = UDim2.fromScale(0.4, 0.4)
	anneau.SizeConstraint = Enum.SizeConstraint.RelativeYY
	anneau.BackgroundTransparency = 1
	anneau.ZIndex = 4
	Theme.corner(anneau, 100)
	local trait = Instance.new("UIStroke")
	trait.Thickness = 4
	trait.Color = Color3.new(1, 1, 1)
	trait.Parent = anneau
	local fondu = Instance.new("UIGradient") -- un quart de l'anneau visible : il tourne
	fondu.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.45, 0.2),
		NumberSequenceKeypoint.new(0.6, 0.9),
		NumberSequenceKeypoint.new(1, 0.9),
	})
	fondu.Parent = trait
	anneau.Parent = f
	local texte = Instance.new("TextLabel")
	texte.Size = UDim2.fromScale(0.9, 0.16)
	texte.Position = UDim2.fromScale(0.05, 0.76)
	texte.BackgroundTransparency = 1
	texte.Font = Enum.Font.FredokaOne
	texte.TextScaled = true
	texte.TextColor3 = Color3.new(1, 1, 1)
	texte.Text = "Chargement…"
	texte.ZIndex = 4
	texte.Parent = f
	f.Parent = vp
	return f
end

local function creer(o: Options): ViewportFrame
	local vp = Instance.new("ViewportFrame")
	vp.Name = "Apercu"
	vp.BackgroundColor3 = o.fond
	vp.Ambient = Color3.fromRGB(190, 190, 205)
	vp.LightColor = Color3.new(1, 1, 1)
	vp.LightDirection = Vector3.new(0.5, -1, 0.7)
	Theme.corner(vp, 10)
	local monde = Instance.new("WorldModel")
	monde.Parent = vp
	local m = o.modele()
	m:PivotTo(CFrame.new())
	m.Parent = monde
	local cf, size = m:GetBoundingBox()
	local cam = Instance.new("Camera")
	cam.FieldOfView = 30
	cam.Parent = vp
	vp.CurrentCamera = cam
	local recul = size.Magnitude * (o.recul or 1.4)
	local voile: Frame? = if charge[o.contenu] then nil else indicateur(vp)
	if voile then
		task.spawn(function()
			pcall(function()
				ContentProvider:PreloadAsync({ m })
			end)
			charge[o.contenu] = true
		end)
	end
	-- Rotation lente. Elle est aussi NÉCESSAIRE : un ViewportFrame n'est pas redessiné quand son maillage finit de se
	-- télécharger, l'aperçu restait vide au premier affichage (test Studio du 2026-12-11).
	task.defer(function() -- après l'enregistrement dans le cache
		local debut = os.clock()
		while cache[o.cle] and cache[o.cle].vp == vp do
			local t = os.clock()
			if voile then
				local trait = (voile :: any).Anneau.UIStroke.UIGradient :: UIGradient
				trait.Rotation = (t * 320) % 360
				if charge[o.contenu] or t - debut > DELAI_MAX then
					voile:Destroy()
					voile = nil
				end
			end
			local dir = Vector3.new(-math.sin(t * 0.5), 0.4, -math.cos(t * 0.5)).Unit
			cam.CFrame = CFrame.lookAt(cf.Position + dir * recul, cf.Position)
			task.wait(if vp:IsDescendantOf(game) then 1 / 24 else 0.25)
		end
		vp:Destroy()
	end)
	return vp
end

-- Aperçu de l'emplacement `cle`, placé dans `parent`.
function Apercu.montrer(parent: GuiObject, position: UDim2, taille: UDim2, o: Options): ViewportFrame
	local ancien = cache[o.cle]
	local c: Cache = if ancien and ancien.contenu == o.contenu then ancien else { contenu = o.contenu, vp = creer(o) }
	cache[o.cle] = c -- un aperçu remplacé se détruit tout seul
	c.vp.Position, c.vp.Size = position, taille
	c.vp.Parent = parent
	return c.vp
end

-- À appeler avant de vider un menu : les aperçus sont détachés au lieu d'être détruits.
function Apercu.detacher(menu: Instance)
	for _, c in cache do
		if c.vp:IsDescendantOf(menu) then
			c.vp.Parent = nil
		end
	end
end

return Apercu
