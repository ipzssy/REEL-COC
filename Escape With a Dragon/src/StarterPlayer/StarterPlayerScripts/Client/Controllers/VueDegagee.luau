--!strict
-- Vue dégagée (audit F310) : ce qui passe entre la caméra et le joueur devient transparent, le temps qu'il gêne.
-- La caméra de Roblox contourne déjà les murs. Elle ne voit pas le décor sans collision (arbres et rochers des biomes,
-- cerisiers du village, crâne d'entrée des bases) : pendant une course, un feuillage couvrait jusqu'à la moitié de
-- l'écran et cachait le chemin. Chaque maillage connu (FormesDecor) est comparé à sept rayons partis de la caméra et
-- arrêtés à la hauteur du joueur : un arbre sous lequel on passe reste donc opaque. Affichage local seulement.
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")

local FormeDecor = require(game.ReplicatedStorage.Shared.Logic.FormeDecor)

local VueDegagee = {}

local VOILE = 0.8 -- transparence de ce qui gêne
-- Lot 23 : à 0,8 le néon brille encore : les yeux et les runes du crâne restaient seuls, suspendus en l'air. Jamais 1 :
-- cette valeur veut dire « masqué de loin » (Monde9Lod)
local VOILE_NEON = 0.98
local TENUE = 0.25 -- s : reste effacé un court instant, sans clignoter
local VITESSE = 7 -- par seconde
local PERIODE = 1 / 15
local PAS = 1.2 -- studs entre deux points d'un rayon
local CASE = 32 -- studs, côté des cases du plan où les pièces sont rangées
local MARGE = 16
-- direction (tangentes, à droite et vers le haut) et poids : une pièce s'efface à partir de 2, donc si elle cache le
-- joueur ou une bonne part du milieu de l'écran
local RAYONS: { { number } } = {
	{ 0, 0, 2 },
	{ 0.28, 0, 1 },
	{ -0.28, 0, 1 },
	{ 0, 0.24, 1 },
	{ 0, -0.2, 1 },
	{ 0.6, 0.08, 1 },
	{ -0.6, 0.08, 1 },
}

type Piece = {
	part: MeshPart,
	texte: string,
	cases: { { Piece } },
	groupe: { Piece }, -- pièces effacées quand celle-ci gêne (crâne : os, dents, cornes, runes, yeux, plaque)
	lien: any, -- clé de `groupes` : le crâne, ou le numéro commun d'un décor et de ses lueurs ; nil si la pièce est seule
	voile: number, -- transparence à atteindre
	plaque: boolean, -- porte le nom du propriétaire
	alpha: number,
	vu: number,
}

local textes: { [string]: string } = {} -- maillage → forme, telle qu'écrite dans FormesDecor
local formes: { [string]: FormeDecor.Forme } = {} -- lues au premier besoin
local pieces: { [Instance]: Piece } = {}
local plan: { [number]: { Piece } } = {}
local groupes: { [any]: { Piece } } = {}
local actives: { [Piece]: boolean } = {}

local function forme(texte: string): FormeDecor.Forme?
	local f = formes[texte]
	if not f then
		local lue = FormeDecor.lire(texte)
		if lue then
			formes[texte] = lue
		end
		return lue
	end
	return f
end

local function cle(ix: number, iz: number): number
	return ix * 8192 + iz
end

local function ajouter(inst: Instance)
	if pieces[inst] or not inst:IsA("MeshPart") then
		return
	end
	local parent = inst.Parent
	local crane = parent ~= nil and parent.Name == "EntreeCrane"
	local id = string.match(inst.MeshId, "%d+")
	local texte = id and textes[id]
	-- Lot 24 : les fenêtres et les lanternes d'un décor effacé restaient pleines, seules en l'air. Monde9.apply donne le même
	-- numéro (« Ensemble ») au corps et à ses lueurs : le lien se fait ici une fois, quel que soit l'ordre d'arrivée.
	local lien: any = if crane then parent else inst:GetAttribute("Ensemble")
	if not texte and not lien then
		return
	end
	local lueur = not crane and string.find(inst.Name, "_glow_", 1, true) ~= nil
	local p: Piece = {
		part = inst,
		texte = texte or "",
		cases = {},
		groupe = {},
		lien = lien,
		voile = if inst.Material == Enum.Material.Neon then VOILE_NEON else VOILE,
		plaque = crane and inst.Name == "Plaque",
		alpha = 0,
		vu = 0,
	}
	p.groupe = { p }
	if lien then
		local g = groupes[lien]
		if not g then
			g = {}
			groupes[lien] = g
		end
		table.insert(g, p)
		if not lueur then
			p.groupe = g -- une lueur suit son décor, mais ne l'efface pas : une fenêtre ne fait pas disparaître la tour
		end
	end
	pieces[inst] = p
	if not texte then
		return -- yeux et plaque du crâne, petites lueurs : suivent les autres pièces
	end
	local c, s = inst.CFrame, inst.Size / 2
	local r = MARGE
	local rx = math.abs(c.XVector.X) * s.X + math.abs(c.YVector.X) * s.Y + math.abs(c.ZVector.X) * s.Z + r
	local rz = math.abs(c.XVector.Z) * s.X + math.abs(c.YVector.Z) * s.Y + math.abs(c.ZVector.Z) * s.Z + r
	for ix = math.floor((c.X - rx) / CASE), math.floor((c.X + rx) / CASE) do
		for iz = math.floor((c.Z - rz) / CASE), math.floor((c.Z + rz) / CASE) do
			local k = cle(ix, iz)
			local l = plan[k]
			if not l then
				l = {}
				plan[k] = l
			end
			table.insert(l, p)
			table.insert(p.cases, l)
		end
	end
end

-- Lot 23 : le nom gravé ne suit pas la transparence de sa plaque : il s'éteint quand elle est à moitié effacée et se
-- rallume quand elle revient
local function voiler(p: Piece, a: number)
	p.alpha = a
	p.part.LocalTransparencyModifier = a
	local nom = if p.plaque then p.part:FindFirstChildWhichIsA("SurfaceGui") else nil
	if nom then
		nom.Enabled = a < VOILE / 2
	end
end

local function retirer(inst: Instance)
	local p = pieces[inst]
	if not p then
		return
	end
	if p.alpha > 0 and p.part.LocalTransparencyModifier < 1 then
		voiler(p, 0) -- Lot 23 : éloignée puis rechargée, c'est la même pièce qui revient : elle gardait son voile
	end
	pieces[inst] = nil
	actives[p] = nil
	for _, l in p.cases do
		local i = table.find(l, p)
		if i then
			l[i] = l[#l]
			l[#l] = nil
		end
	end
	local g = if p.lien then groupes[p.lien] else nil
	local i = g and table.find(g, p)
	if g and i then
		table.remove(g, i)
		if #g == 0 then
			groupes[p.lien] = nil
		end
	end
end

-- combien une pièce gêne : somme des poids des rayons qui la rencontrent
local function gene(p: Piece, f: FormeDecor.Forme, cam: CFrame, long: number): number
	local part = p.part
	local cf, taille = part.CFrame, part.Size
	local o = cf:PointToObjectSpace(cam.Position) / taille + Vector3.one / 2
	local total = 0
	for _, r in RAYONS do
		local d = cf:VectorToObjectSpace(cam.LookVector + cam.RightVector * r[1] + cam.UpVector * r[2]) / taille
		if FormeDecor.traverse(f, o.X, o.Y, o.Z, d.X, d.Y, d.Z, long, PAS) then
			total += r[3]
			if total >= 2 then
				return total
			end
		end
	end
	return total
end

local function chercher(cam: Camera, now: number)
	if cam.CameraType ~= Enum.CameraType.Custom then
		return -- cinématique : rien ne s'efface
	end
	local cf = cam.CFrame
	local long = (cam.Focus.Position - cf.Position).Magnitude - 1.5 -- jusqu'au joueur, sans ce qui le touche
	if long < 2 then
		return -- première personne
	end
	local vues: { [Piece]: boolean } = {}
	for t = 0, long + CASE / 2, CASE / 2 do
		local q = cf.Position + cf.LookVector * math.min(t, long)
		local proches: { Piece } = plan[cle(math.floor(q.X / CASE), math.floor(q.Z / CASE))] or {}
		for _, p in proches do
			if vues[p] then
				continue
			end
			vues[p] = true
			-- masquée de loin (Monde9Lod), ou trop loin du rayon : inutile d'aller plus loin
			local part = p.part
			if part.LocalTransparencyModifier >= 1 then
				continue
			end
			local v = part.Position - cf.Position
			local k = math.clamp(v:Dot(cf.LookVector), 0, long)
			if (v - cf.LookVector * k).Magnitude > part.Size.Magnitude / 2 + 0.65 * long then
				continue
			end
			local f = forme(p.texte)
			if f and gene(p, f, cf, long) >= 2 then
				for _, x in p.groupe do
					x.vu = now
					actives[x] = true
				end
			end
		end
	end
end

-- pour les essais : nombre de pièces suivies, nombre de pièces effacées
function VueDegagee.stats(): (number, number)
	local n, a = 0, 0
	for _ in pieces do
		n += 1
	end
	for _ in actives do
		a += 1
	end
	return n, a
end

function VueDegagee.start()
	task.spawn(function()
		local monde = Workspace:WaitForChild("Monde", 60)
		if not monde then
			return
		end
		for ligne in string.gmatch((require :: any)(script.Parent.FormesDecor), "[^\n]+") do
			local id, reste = string.match(ligne, "^(%d+) (.+)$")
			if id and reste then
				textes[id] = reste
			end
		end
		for _, d in monde:GetDescendants() do
			ajouter(d)
		end
		monde.DescendantAdded:Connect(ajouter) -- le décor arrive par morceaux
		monde.DescendantRemoving:Connect(retirer)
		local acc = 0
		RunService.RenderStepped:Connect(function(dt)
			local cam = Workspace.CurrentCamera
			if not cam then
				return
			end
			local now = os.clock()
			acc += dt
			if acc >= PERIODE then
				acc = 0
				chercher(cam, now)
			end
			for p in actives do
				local but = if now - p.vu < TENUE then p.voile else 0
				local a = p.alpha + (but - p.alpha) * math.min(1, dt * VITESSE)
				if p.part.LocalTransparencyModifier >= 1 then
					p.alpha = 0 -- masquée entre-temps par Monde9Lod : c'est lui qui la remontrera
					actives[p] = nil
				elseif but == 0 and a < 0.03 then
					voiler(p, 0)
					actives[p] = nil
				else
					voiler(p, a)
				end
			end
		end)
	end)
end

return VueDegagee
