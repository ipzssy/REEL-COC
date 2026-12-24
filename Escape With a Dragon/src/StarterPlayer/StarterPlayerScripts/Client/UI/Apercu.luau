--!strict
-- Phase 7 (CQ) : aperçus 3D des menus (Roll, Fusion) avec indicateur de chargement.
-- Le modèle est montré dans un ViewportFrame (rien n'est ajouté au monde). Tant que ses maillages et textures ne sont pas
-- arrivés, un anneau tourne avec « Chargement… » au lieu d'un cadre vide. Les menus sont reconstruits à chaque état reçu
-- du serveur : l'aperçu est gardé par emplacement et simplement replacé, sans être rechargé ni clignoter.
local ContentProvider = game:GetService("ContentProvider")
local UserInputService = game:GetService("UserInputService")

local function coin(o: Instance, rayon: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, rayon)
	c.Parent = o
end

local Apercu = {}
Apercu.reduit = false -- réglage « Réduire les animations » (posé par le HUD)

export type Options = {
	cle: string, -- emplacement (ex. « Roll1 »)
	contenu: string, -- ce qui est montré (ex. « Brindeflamme|Or ») : change → nouveau modèle
	modele: () -> Model,
	fond: Color3,
	recul: number?, -- distance de la caméra, en fois la taille du modèle
	fixe: boolean?, -- portrait d'une carte : le clic doit atteindre la carte (sinon le doigt fait tourner le modèle)
	seul: boolean?, -- aucune image derrière : un modèle incomplet vaut mieux qu'un cadre vide
}
type Cache = { contenu: string, vp: ViewportFrame }
local cache: { [string]: Cache } = {}
local charge: { [string]: boolean } = {} -- contenus déjà téléchargés
local rate: { [string]: boolean } = {} -- contenus dont un maillage ou une texture n'a pas pu être téléchargé
-- Un ViewportFrame ne dessine un nouveau modèle que 1,0 à 1,2 s après son apparition à l'écran, même si tout est déjà
-- téléchargé (vidéo Studio du 2026-12-11) : l'indicateur reste visible jusque-là, sinon le cadre paraît vide.
local TEMPS_DESSIN = 1.4
local DELAI_MAX = 12 -- secondes : au-delà, le modèle est montré tel quel (connexion très lente)

-- L'aperçu est-il réellement à l'écran (menu ouvert, pas sorti de la liste déroulante) ?
local function visible(vp: ViewportFrame): boolean
	if not vp:IsDescendantOf(game) then
		return false
	end
	local liste = vp:FindFirstAncestorWhichIsA("ScrollingFrame")
	if not liste then
		return true
	end
	local haut, bas = liste.AbsolutePosition.Y, liste.AbsolutePosition.Y + liste.AbsoluteSize.Y
	return vp.AbsolutePosition.Y < bas and vp.AbsolutePosition.Y + vp.AbsoluteSize.Y > haut
end

-- Faux quand l'aperçu a été détruit avec un menu fermé : un objet détruit ne peut plus être replacé.
local function vivant(vp: ViewportFrame): boolean
	return vp:FindFirstChildOfClass("WorldModel") ~= nil
end
-- Un grand menu fermé se détruit en plusieurs images (Kit.jeter) : son aperçu est encore là, mais plus pour longtemps.
local function jete(vp: ViewportFrame): boolean
	return vp.Parent ~= nil and (vp:FindFirstAncestor("Jete") ~= nil or not vp:IsDescendantOf(game))
end

-- CQ intégration V2 : l'indicateur ne cache plus rien. L'image du dragon reste visible derrière l'aperçu (fond
-- transparent) ; un petit anneau « 3D… » tourne au bord jusqu'à ce que le modèle soit prêt.
local function indicateur(vp: ViewportFrame): Frame
	local f = Instance.new("Frame")
	f.Name = "Chargement"
	-- audit F309 : dans le coin du haut, il recouvrait « Niv. 1 » sur la carte d'éclosion au téléphone
	f.AnchorPoint = Vector2.new(1, 0.5)
	f.Position = UDim2.new(1, -6, 0.5, 0)
	f.Size = UDim2.fromScale(0.3, 0.22)
	f.SizeConstraint = Enum.SizeConstraint.RelativeYY
	f.BackgroundColor3 = Color3.new(0, 0, 0)
	f.BackgroundTransparency = 0.55
	f.BorderSizePixel = 0
	f.ZIndex = 3
	coin(f, 8)
	local anneau = Instance.new("Frame")
	anneau.Name = "Anneau"
	anneau.AnchorPoint = Vector2.new(0.5, 0.5)
	anneau.Position = UDim2.fromScale(0.5, 0.4)
	anneau.Size = UDim2.fromScale(0.5, 0.5)
	anneau.SizeConstraint = Enum.SizeConstraint.RelativeYY
	anneau.BackgroundTransparency = 1
	anneau.ZIndex = 4
	coin(anneau, 100)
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
	texte.Size = UDim2.fromScale(0.9, 0.26)
	texte.Position = UDim2.fromScale(0.05, 0.7)
	texte.BackgroundTransparency = 1
	texte.Font = Enum.Font.FredokaOne
	texte.TextScaled = true
	texte.TextColor3 = Color3.new(1, 1, 1)
	texte.Text = "3D…"
	texte.ZIndex = 4
	texte.Parent = f
	-- sur une petite carte, ces lettres faisaient 2 à 8 pixels : l'anneau qui tourne suffit
	local function lisible()
		texte.TextTransparency = if texte.AbsoluteSize.Y >= 9 then 0 else 1
	end
	texte:GetPropertyChangedSignal("AbsoluteSize"):Connect(lisible)
	f.Parent = vp
	lisible()
	return f
end

local function creer(o: Options): ViewportFrame
	local vp = Instance.new("ViewportFrame")
	vp.Name = "Apercu"
	vp.BackgroundColor3 = o.fond
	vp.BackgroundTransparency = 1 -- le fond de la carte reste derrière le modèle (lot 25 : un aplat vif le remplaçait)
	vp.Active = not o.fixe
	vp.Ambient = Color3.fromRGB(190, 190, 205)
	vp.LightColor = Color3.new(1, 1, 1)
	vp.LightDirection = Vector3.new(0.5, -1, 0.7)
	coin(vp, 10)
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
	local voile: Frame? = indicateur(vp)
	if not charge[o.contenu] then
		task.spawn(function()
			local echecs = 0
			pcall(function()
				ContentProvider:PreloadAsync({ m }, function(_, statut)
					if statut == Enum.AssetFetchStatus.Failure then
						echecs += 1
					end
				end)
			end)
			charge[o.contenu] = true
			if echecs > 0 then
				rate[o.contenu] = true
			end
		end)
	end
	-- glisser pour faire tourner le dragon (souris ou doigt) ; la rotation lente reprend au relâchement
	local tourne, glisse, dernierX = 0, false, 0
	vp.InputBegan:Connect(function(i: InputObject)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			glisse, dernierX = true, i.Position.X
		end
	end)
	local suivi = UserInputService.InputChanged:Connect(function(i: InputObject)
		if
			glisse
			and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch)
		then
			tourne += (i.Position.X - dernierX) * 0.012
			dernierX = i.Position.X
		end
	end)
	local fin = UserInputService.InputEnded:Connect(function(i: InputObject)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			glisse = false
		end
	end)
	vp.Destroying:Connect(function()
		suivi:Disconnect()
		fin:Disconnect()
	end)
	-- Rotation lente. Elle est aussi NÉCESSAIRE : un ViewportFrame n'est pas redessiné quand son maillage finit de se
	-- télécharger, l'aperçu restait vide au premier affichage (test Studio du 2026-12-11).
	task.defer(function() -- après l'enregistrement dans le cache
		local vu, avant = 0, os.clock() -- temps passé à l'écran
		local angle, precedent = 0, os.clock()
		while cache[o.cle] and cache[o.cle].vp == vp and vivant(vp) and not jete(vp) do
			local t = os.clock()
			if not glisse and not Apercu.reduit then
				angle += (t - precedent) * 0.5
			end
			precedent = t
			if voile then
				local trait = (voile :: any).Anneau.UIStroke.UIGradient :: UIGradient
				trait.Rotation = (t * 320) % 360
				if visible(vp) then
					vu += t - avant
				end
				avant = t
				if (charge[o.contenu] and vu > TEMPS_DESSIN) or vu > DELAI_MAX then
					voile:Destroy()
					voile = nil
					if rate[o.contenu] and not o.seul then -- modèle incomplet : on garde l'image, sans aperçu vide par-dessus
						vp.Visible = false
					end
					cam.FieldOfView = 30.1 -- « Réduire les animations » : immobile, il n'est redessiné que si sa caméra change
				end
			end
			local a = angle + tourne
			local dir = Vector3.new(-math.sin(a), 0.4, -math.cos(a)).Unit
			-- phase 2 : respiration au repos (la créature semble gonfler doucement ; le modèle n'est pas animé dans un
			-- ViewportFrame) ; coupée par « Réduire les animations »
			local souffle = if Apercu.reduit then 0 else math.sin(t * 1.7)
			local cible = cf.Position + Vector3.new(0, size.Y * 0.012 * souffle, 0)
			cam.CFrame = CFrame.lookAt(cible + dir * recul * (1 - 0.018 * souffle), cible)
			task.wait(if vp:IsDescendantOf(game) then 1 / 24 else 0.25)
		end
		vp:Destroy()
	end)
	return vp
end

local function garde(o: Options): Cache?
	local c = cache[o.cle]
	return if c and c.contenu == o.contenu and vivant(c.vp) and not jete(c.vp) then c else nil
end
-- Déjà créé ? (lot 25 : une scène prépare l'aperçu de sa carte)
function Apercu.existe(o: Options): boolean
	return garde(o) ~= nil
end
-- Aperçu de l'emplacement `cle`, placé dans `parent`.
function Apercu.montrer(parent: GuiObject, position: UDim2, taille: UDim2, o: Options): ViewportFrame
	local c: Cache = garde(o) or { contenu = o.contenu, vp = creer(o) }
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
