--!strict
-- Chemin de lumière posé au sol (audit avant lancement, F2) : ruban doré, filet clair et flèches qui glissent vers le
-- but. Les points de passage viennent de Shared/Logic/CheminLumiere : le chemin sort par la porte et suit la route,
-- il ne traverse plus les murs. Un seul chemin à la fois, partagé par l'introduction (IntroFx) et les conseils
-- (UI/Tutoriel). Affichage local : aucune collision, aucun coût quand il est rangé.
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local Shared = game.ReplicatedStorage:WaitForChild("Shared")
local CheminLumiere = require(Shared.Logic.CheminLumiere)
local Images = require(Shared.Config.Images)

local CheminSol = {}

local lp = Players.LocalPlayer
local OR = Color3.fromRGB(255, 205, 80)
local CLAIR = Color3.fromRGB(255, 240, 180)
local PORTEE = 110 -- studs affichés devant le joueur (le but a sa propre colonne de lumière)
local PAS = 14 -- longueur d'un tronçon : le ruban suit le relief du sol
local MAX = 14 -- points au plus
local FLECHES = 13
local ESPACE = 8 -- studs entre deux flèches
local VITESSE = 7 -- studs/s, glissement des flèches vers le but
local DEBUT = 3.5 -- studs laissés libres devant les pieds
-- Au-dessus du sol trouvé. Audit F312 : à 0,18, le ruban passait sous les allées (0,20) et sous les pavés des biomes
-- (jusqu'à 0,5), que le rayon ne voit pas : le « chemin doré » annoncé était invisible par endroits.
local HAUT_RUBAN, HAUT_FLECHE = 0.32, 0.56

type P = CheminLumiere.P
type Pieces = {
	dossier: Folder,
	attaches: { Attachment },
	rubans: { Beam },
	filets: { Beam },
	fleches: { Part },
}
local pieces: Pieces? = nil
local proprietaire: string? = nil -- « intro » ou « conseil » : seul celui qui montre le chemin peut le ranger
local sol: { Vector3 } = {} -- points au sol, du joueur vers le but
local longueur = 0 -- longueur totale restante (jusqu'au but, même au-delà de la portée)
local dernier = 0

local rayon = RaycastParams.new()
rayon.FilterType = Enum.RaycastFilterType.Exclude

local function ruban(parent: Instance, a: Attachment, b: Attachment, largeur: number, tr: number, c: Color3): Beam
	local r = Instance.new("Beam")
	r.Attachment0, r.Attachment1 = a, b
	r.FaceCamera = false -- posé à plat (l'axe Y des attaches donne la largeur)
	r.Width0, r.Width1 = largeur, largeur
	r.Segments = 1
	r.ZOffset = 1 -- audit F312 : dessiné un peu devant, les pavés plus hauts que le sol ne le cachent plus
	r.LightEmission, r.LightInfluence = 0.6, 0
	r.Color = ColorSequence.new(c)
	r.Transparency = NumberSequence.new(tr)
	r.Enabled = false
	r.Parent = parent
	return r
end

local function creer(): Pieces
	local dossier = Instance.new("Folder")
	dossier.Name = "CheminLumiere"
	local ancre = Instance.new("Part")
	ancre.Name = "Ancre"
	ancre.Size = Vector3.one * 0.2
	ancre.Transparency = 1
	ancre.Anchored, ancre.CanCollide, ancre.CanQuery, ancre.CanTouch, ancre.CastShadow =
		true, false, false, false, false
	ancre.CFrame = CFrame.identity
	ancre.Parent = dossier
	local attaches: { Attachment }, rubans: { Beam }, filets: { Beam } = {}, {}, {}
	for i = 1, MAX do
		local a = Instance.new("Attachment")
		a.Parent = ancre
		attaches[i] = a
		if i > 1 then
			rubans[i - 1] = ruban(ancre, attaches[i - 1], a, 3.4, 0.55, OR)
			filets[i - 1] = ruban(ancre, attaches[i - 1], a, 0.55, 0.3, CLAIR)
		end
	end
	local rect = Images.Rects.pas
	local fleches: { Part } = {}
	for i = 1, FLECHES do
		local p = Instance.new("Part")
		p.Name = "Fleche"
		p.Size = Vector3.new(4, 0.1, 4)
		p.Transparency = 1
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		local g = Instance.new("SurfaceGui")
		g.Face = Enum.NormalId.Top
		g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		g.PixelsPerStud = 32
		g.LightInfluence = 0
		g.Brightness = 1.5
		g.Parent = p
		local im = Instance.new("ImageLabel")
		im.BackgroundTransparency = 1
		im.Size = UDim2.fromScale(1, 1)
		im.Image = Images.Ids[rect[1]]
		im.ImageRectOffset = Vector2.new(rect[2], rect[3])
		im.ImageRectSize = Vector2.new(rect[4], rect[4])
		im.Parent = g
		fleches[i] = p
	end
	return { dossier = dossier, attaches = attaches, rubans = rubans, filets = filets, fleches = fleches }
end

-- Hauteur du sol sous un point (le rayon part bas : il passe sous l'arche et sous la tête de dragon de l'entrée)
local function auSol(x: number, z: number, secours: number): number
	local h = Workspace:Raycast(Vector3.new(x, 7, z), Vector3.new(0, -16, 0), rayon)
	return if h then h.Position.Y else secours
end

-- Recalcule les points affichés (15 fois par seconde) : points de passage + tronçons fixes comptés depuis le but
local function calculer(reste: { P }, pos: Vector3)
	table.clear(sol)
	local ignore: { Instance } = { Workspace.CurrentCamera :: any }
	for _, j in Players:GetPlayers() do
		if j.Character then
			table.insert(ignore, j.Character)
		end
	end
	local loc = Workspace:FindFirstChild("VisuelsLocaux")
	if loc then
		table.insert(ignore, loc)
	end
	rayon.FilterDescendantsInstances = ignore
	longueur = 0
	local a: P = { x = pos.X, z = pos.Z }
	local y = auSol(a.x, a.z, 1)
	table.insert(sol, Vector3.new(a.x, y, a.z))
	for _, b in reste do
		local dx, dz = b.x - a.x, b.z - a.z
		local l = math.sqrt(dx * dx + dz * dz)
		if l > 0.05 then
			-- tronçons comptés à partir de `b` : ils ne bougent pas quand le joueur avance
			local n = math.floor((l - 1) / PAS)
			for k = n, 0, -1 do
				local t = 1 - k * PAS / l
				if #sol < MAX and longueur + l * t <= PORTEE then
					local x, z = a.x + dx * t, a.z + dz * t
					y = auSol(x, z, y)
					table.insert(sol, Vector3.new(x, y, z))
				end
			end
			longueur += l
		end
		a = b
	end
end

local function poserRubans(p: Pieces)
	for i = 1, MAX do
		local q = sol[i]
		if q then
			local avant, apres = sol[math.max(1, i - 1)], sol[math.min(#sol, i + 1)]
			local d = (apres - avant) * Vector3.new(1, 0, 1)
			d = if d.Magnitude > 0.01 then d.Unit else Vector3.zAxis
			if i == 1 then
				local l = ((sol[2] or q) - q).Magnitude
				q += d * math.min(DEBUT, l * 0.8)
			end
			p.attaches[i].CFrame =
				CFrame.fromMatrix(q + Vector3.new(0, HAUT_RUBAN, 0), Vector3.yAxis, Vector3.new(-d.Z, 0, d.X))
		end
		if i > 1 then
			p.rubans[i - 1].Enabled = i <= #sol
			p.filets[i - 1].Enabled = i <= #sol
		end
	end
end

local function poserFleches(p: Pieces, fixe: boolean)
	-- distance au but constante modulo ESPACE : les flèches avancent dans le monde, sans suivre le joueur
	local s = (longueur + (if fixe then 0 else os.clock() * VITESSE)) % ESPACE
	local i, debut = 1, 0
	for k, f in p.fleches do
		local d = s + (k - 1) * ESPACE
		while sol[i + 1] and debut + (sol[i + 1] - sol[i]).Magnitude < d do
			debut += (sol[i + 1] - sol[i]).Magnitude
			i += 1
		end
		local a, b = sol[i], sol[i + 1]
		if a and b and d >= DEBUT then
			local v = b - a
			local q = a + v.Unit * (d - debut)
			local plat = v * Vector3.new(1, 0, 1)
			f.CFrame = CFrame.lookAlong(
				q + Vector3.new(0, HAUT_FLECHE, 0),
				if plat.Magnitude > 0.01 then plat.Unit else Vector3.zAxis
			)
			f.Parent = p.dossier
		else
			f.Parent = nil
		end
	end
end

-- À appeler à chaque image par `cle` (« intro » ou « conseil ») : `chemin` complet (CheminLumiere.versNid / versBase),
-- `fixe` : flèches immobiles.
function CheminSol.montrer(cle: string, chemin: { P }, fixe: boolean?)
	local char = lp.Character
	local racine = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not racine then
		CheminSol.ranger(cle)
		return
	end
	proprietaire = cle
	local p = pieces
	if not p or not p.attaches[1]:IsDescendantOf(p.dossier) then
		p = creer()
		pieces = p
	end
	local q = p :: Pieces
	local now = os.clock()
	if now - dernier > 1 / 15 or #sol == 0 then
		dernier = now
		local pos = racine.Position
		calculer(CheminLumiere.reste(chemin, { x = pos.X, z = pos.Z }, 6), pos)
		poserRubans(q)
	end
	poserFleches(q, fixe == true)
	if q.dossier.Parent ~= Workspace.CurrentCamera then
		q.dossier.Parent = Workspace.CurrentCamera
	end
end

function CheminSol.ranger(cle: string)
	local p = pieces
	if p and p.dossier.Parent and proprietaire == cle then
		p.dossier.Parent = nil
		table.clear(sol)
	end
end

return CheminSol
