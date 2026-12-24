--!strict
-- PISTE DRACONIQUE (2026-12-18, système d'entraînement unique validé par le propriétaire ; remplace ForceService et
-- TrainingService). Serveur autoritaire :
--   - une petite piste circulaire devant CHAQUE base (Layout.Local.Piste), construite ici (décor visible de tous) ;
--   - entrer dans le cercle (Config/PisteDraconique.RayonZone) lance l'entraînement ; en sortir l'arrête aussitôt ;
--   - seul le temps RÉELLEMENT passé sur la piste, mesuré ici, fait monter le niveau (aucun gain hors ligne) ;
--   - un niveau de piste = un niveau de Force (upgrades.Strength, jamais baissé) + VitesseParNiveau stud/s (Session) ;
--   - interdit en portant un œuf, à dos de dragon ou en duel. Gratuit, aucun clic.
--   - porter un véritable œuf pendant les aventures fait aussi progresser (CFG.TauxAventure du rythme de la piste).
-- Migration : profile.piste absent -> niveau = Force déjà acquise (achats + ancienne station) ; l'ancien bonus de vitesse
-- (profile.training.level) reste un plancher (PisteDraconique.vitesse). Rien n'est retiré.
-- Attributs publiés : « Entrainement » = "piste" pendant la course, « PisteBase » (indice de la piste), « PisteNiveau »,
-- « PisteProgres » (0..1). Remote « Piste » : "quitter" (pas de relance avant d'être sorti du cercle).
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local Shared = game.ReplicatedStorage.Shared
local Layout = require(Shared.Config.Layout)
local CFG = require(Shared.Config.PisteDraconique)
local Piste = require(Shared.Logic.PisteDraconique)
local Build = require(Shared.Util.Build)
local Neon = require(Shared.Util.Neon)
local Sculptures = require(script.Parent.Parent.World.Sculptures)
local Guard = require(script.Parent.Guard)
local Session = require(script.Parent.Session)

local PisteService = {}

local sortis: { [Player]: boolean } = {}

function PisteService.centre(i: number): CFrame
	return Layout.Bases[i] * CFrame.new(Layout.Local.Piste)
end

local function rootOf(player: Player): BasePart?
	local char = player.Character
	return char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
end

-- état de la piste (migration des anciennes sauvegardes à la première lecture)
function PisteService.etat(profile: { [string]: any }): Piste.Etat
	if type(profile.piste) ~= "table" then
		profile.piste = Piste.migrer(Session.upgradeLevel(profile, "Strength"), CFG)
	end
	local e = Piste.normaliser(profile.piste, CFG)
	profile.piste = e
	return e
end

local function publier(player: Player, e: Piste.Etat)
	player:SetAttribute("PisteNiveau", e.level)
	player:SetAttribute("PisteProgres", Piste.fraction(e, CFG))
end

-- Le joueur court-il pour de vrai ? À pied, au sol, en mouvement : jamais en vol, ni immobile, ni en duel.
-- Même règle pour la piste et pour l'œuf porté en aventure (audit F50 : l'œuf entraînait un joueur immobile).
local function courtPourDeVrai(player: Player): boolean
	local v = Session.Volatile[player]
	local root = rootOf(player)
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if not v or not root or not hum or v.mount or player:GetAttribute("EnDuel") == true then
		return false
	end
	local vit = root.AssemblyLinearVelocity
	return hum.FloorMaterial ~= Enum.Material.Air and Vector3.new(vit.X, 0, vit.Z).Magnitude >= 4
end

-- indice de SA piste si le joueur est dans son cercle (immobile ou non), nil sinon
local function dansCercle(player: Player): number?
	local v = Session.Volatile[player]
	local root = rootOf(player)
	if not v or not root then
		return nil
	end
	-- 2026-12-19 : seul le PROPRIÉTAIRE s'entraîne sur sa piste (un visiteur peut la regarder, pas l'utiliser)
	for i in Layout.Bases do
		if i ~= v.baseIndex then
			continue
		end
		local rel = PisteService.centre(i):PointToObjectSpace(root.Position)
		if Vector2.new(rel.X, rel.Z).Magnitude <= CFG.RayonZone and rel.Y > -2 and rel.Y < 12 then
			return i
		end
	end
	return nil
end

function PisteService.stop(player: Player)
	local v = Session.Volatile[player]
	if v then
		v.training = nil
	end
	player:SetAttribute("Entrainement", nil)
	player:SetAttribute("PisteBase", nil)
end

-- « Quitter » : la course automatique ne reprend qu'après être SORTI du cercle
function PisteService.quitter(player: Player)
	sortis[player] = true
	PisteService.stop(player)
end

local aventure: { [Player]: number } = {} -- horloge du dernier tick avec un œuf porté (XP d'aventure)

-- applique dt secondes de piste (× taux) ; annonce et applique les gains de niveau
local function progresser(player: Player, profile: { [string]: any }, dt: number, source: string)
	local suivant, gagne = Piste.avancer(PisteService.etat(profile), dt, CFG)
	profile.piste = suivant
	publier(player, suivant)
	if gagne > 0 then
		profile.upgrades.Strength = Piste.force(suivant.level, Session.upgradeLevel(profile, "Strength"))
		Session.refreshWalkSpeed(player)
		Session.sync(player)
		-- V324 (brief §7) : plus de notification ni de fenêtre ; le client anime le gain RÉEL autour du personnage
		-- (attributs « PisteGain » = niveaux gagnés, « PisteGainId » = compteur qui déclenche l'animation)
		player:SetAttribute("PisteGain", gagne)
		player:SetAttribute("PisteGainId", ((player:GetAttribute("PisteGainId") :: number?) or 0) + 1)
		-- seule la vraie piste fait avancer l'introduction (l'aventure a son propre fait)
		Session.fact(player, if source == "Piste" then "piste_gain" else "aventure_gain", gagne)
	end
end

local function tick()
	local now = os.clock()
	for _, player in Players:GetPlayers() do
		local v = Session.Volatile[player]
		local profile = Session.profile(player)
		if not v or not profile then
			continue
		end
		local e = PisteService.etat(profile)
		if player:GetAttribute("PisteNiveau") ~= e.level then
			publier(player, e)
		end
		-- expérience d'AVENTURE : porter un véritable œuf À PIED fait progresser la piste, à taux réduit
		-- (V324, corrections : plus en vol, le vol ne donne jamais de vitesse)
		if v.carryingEgg and courtPourDeVrai(player) then
			local d = math.clamp(now - (aventure[player] or now), 0, 1)
			aventure[player] = now
			if d > 0 then
				progresser(player, profile, d * CFG.TauxAventure, "Entraînement d'aventure :")
			end
		else
			aventure[player] = nil
		end
		local cercle = dansCercle(player)
		if not cercle then
			sortis[player] = nil -- audit F123 : seulement en SORTANT du cercle, pas en s'y arrêtant
		end
		local i = if cercle and courtPourDeVrai(player) then cercle else nil
		if not i then
			if v.training then
				PisteService.stop(player) -- progression conservée
			end
			continue
		end
		if sortis[player] then
			continue
		end
		if not v.training then
			v.training = { last = now }
			player:SetAttribute("Entrainement", "piste")
			player:SetAttribute("PisteBase", i)
			publier(player, e)
			continue
		end
		local dt = math.clamp(now - v.training.last, 0, 1) -- jamais de rattrapage (pause du serveur)
		v.training.last = now
		progresser(player, profile, dt, "Piste")
	end
end

PisteService.tick = tick -- essais automatiques (tests/sauvegardes_audit)

-- ===== Construction : piste compacte, sol de runes, petites statues de dragons =====
local PIERRE = Color3.fromRGB(150, 140, 128)
local PIERRE_SOMBRE = Color3.fromRGB(96, 88, 82)
local PAVE = Color3.fromRGB(118, 104, 92)
local RUNE = Neon.OR -- Lot 24 (F441) : un vrai or (l'ancien ambre s'affichait jaune citron)
local OR = Color3.fromRGB(255, 176, 62) -- métal

local function part(m: Instance, nom: string, taille: Vector3, cf: CFrame, couleur: Color3, mat: Enum.Material): Part
	local p = Instance.new("Part")
	p.Name = nom
	p.Anchored = true
	p.Size = taille
	p.CFrame = cf
	p.Color = couleur
	p.Material = mat
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = m
	return p
end

local function disque(
	m: Instance,
	nom: string,
	r: number,
	h: number,
	y: number,
	o: CFrame,
	c: Color3,
	mat: Enum.Material
)
	local p =
		part(m, nom, Vector3.new(h, 2 * r, 2 * r), o * CFrame.new(0, y, 0) * CFrame.Angles(0, 0, math.pi / 2), c, mat)
	p.Shape = Enum.PartType.Cylinder
	return p
end

-- Lot 24 : runes en traits droits, posées juste au-dessus de la pierre. cf = repère du dessin (x vers la gauche du lecteur,
-- y vers le haut, face vers -Z) ; traits = { x1, y1, x2, y2 }, multipliés par `echelle`.
type Traits = { { number } }
local PLUME: Traits = { { 0.17, -0.5, 0.17, 0.5 }, { 0.17, 0.5, -0.25, 0.22 }, { 0.17, 0.12, -0.25, -0.16 } }
local CROC: Traits = { { -0.18, 0.5, 0.2, 0 }, { 0.2, 0, -0.18, -0.5 } }
local OEIL: Traits = {} -- paupières : une amande en huit traits
do
	local bord = { { 2.6, 0 }, { 1.45, 0.98 }, { 0, 1.4 }, { -1.45, 0.98 }, { -2.6, 0 } }
	for k = 1, 4 do
		local a, b = bord[k], bord[k + 1]
		table.insert(OEIL, { a[1], a[2], b[1], b[2] })
		table.insert(OEIL, { a[1], -a[2], b[1], -b[2] })
	end
end
local A_PLAT = CFrame.Angles(math.pi / 2, 0, 0) -- couche le dessin sur le sol, le haut vers +Z
local function decorSeul(p: BasePart)
	p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = false, false, false, false
end
local function graver(m: Instance, nom: string, cf: CFrame, echelle: number, traits: Traits, trait: number)
	for _, t in traits do
		local dx, dy = (t[3] - t[1]) * echelle, (t[4] - t[2]) * echelle
		local p = part(
			m,
			nom,
			Vector3.new(trait, math.sqrt(dx * dx + dy * dy) + trait * 0.6, 0.05),
			cf
				* CFrame.new((t[1] + t[3]) / 2 * echelle, (t[2] + t[4]) / 2 * echelle, 0)
				* CFrame.Angles(0, 0, math.atan2(-dx, dy)),
			RUNE,
			Enum.Material.Neon
		)
		decorSeul(p)
	end
end

-- petite statue de dragon assis (≈ 2,6 studs, museau vers -Z), en pièces simples. Lot 23 : ce n'est plus que le SECOURS
-- de la tête sculptée (place sans modèles, tests) ; sa plaque au néon, un rectangle jaune sans dessin, est retirée.
local function statue(m: Instance, at: CFrame): Model
	local s = Instance.new("Model")
	s.Name = "StatueDragon"
	part(s, "Socle", Vector3.new(1.6, 0.6, 1.6), at * CFrame.new(0, 0.3, 0), PIERRE_SOMBRE, Enum.Material.Slate)
	local corps =
		part(s, "Corps", Vector3.new(1.1, 1.2, 1.4), at * CFrame.new(0, 1.15, 0.1), PIERRE, Enum.Material.Slate)
	corps.Shape = Enum.PartType.Ball
	part(
		s,
		"Cou",
		Vector3.new(0.45, 0.9, 0.45),
		at * CFrame.new(0, 1.85, -0.35) * CFrame.Angles(-0.35, 0, 0),
		PIERRE,
		Enum.Material.Slate
	)
	part(s, "Tete", Vector3.new(0.6, 0.5, 0.85), at * CFrame.new(0, 2.35, -0.65), PIERRE, Enum.Material.Slate)
	part(s, "Museau", Vector3.new(0.4, 0.3, 0.4), at * CFrame.new(0, 2.28, -1.15), PIERRE, Enum.Material.Slate)
	for sx = -1, 1, 2 do
		local corne = part(
			s,
			"Corne",
			Vector3.new(0.14, 0.5, 0.14),
			at * CFrame.new(0.2 * sx, 2.7, -0.5) * CFrame.Angles(0.5, 0, -0.3 * sx),
			Color3.fromRGB(230, 220, 200),
			Enum.Material.Marble
		)
		corne.CanCollide = false
		local oeil = part(
			s,
			"Oeil",
			Vector3.new(0.12, 0.12, 0.12),
			at * CFrame.new(0.2 * sx, 2.42, -1.06),
			RUNE,
			Enum.Material.Neon
		)
		oeil.CanCollide = false
		local aile = Instance.new("WedgePart")
		aile.Name = "Aile"
		aile.Anchored = true
		aile.CanCollide = false
		aile.Size = Vector3.new(0.12, 1.1, 1.3)
		aile.CFrame = at * CFrame.new(0.6 * sx, 1.7, 0.35) * CFrame.Angles(0, 0, -0.45 * sx)
		aile.Color = PIERRE_SOMBRE
		aile.Material = Enum.Material.Slate
		aile.Parent = s
	end
	part(
		s,
		"Queue",
		Vector3.new(0.35, 0.3, 1.1),
		at * CFrame.new(0.25, 0.75, 0.95) * CFrame.Angles(0, 0.5, 0),
		PIERRE,
		Enum.Material.Slate
	)
	-- 2026-12-18 nuit : statues plus détaillées — pattes griffues, crête dorsale, queue en deux segments
	for sx = -1, 1, 2 do
		part(
			s,
			"Patte",
			Vector3.new(0.3, 0.55, 0.35),
			at * CFrame.new(0.35 * sx, 0.85, -0.45),
			PIERRE_SOMBRE,
			Enum.Material.Slate
		)
		for g = -1, 1 do
			local griffe = part(
				s,
				"Griffe",
				Vector3.new(0.07, 0.07, 0.2),
				at * CFrame.new(0.35 * sx + 0.09 * g, 0.62, -0.68),
				Color3.fromRGB(230, 220, 200),
				Enum.Material.Marble
			)
			griffe.CanCollide = false
		end
	end
	for k = 0, 2 do
		local crete = Instance.new("WedgePart")
		crete.Name = "Crete"
		crete.Anchored = true
		crete.CanCollide = false
		crete.Size = Vector3.new(0.08, 0.28 - 0.04 * k, 0.3)
		crete.CFrame = at * CFrame.new(0, 2.05 - 0.28 * k, -0.05 + 0.32 * k) * CFrame.Angles(-0.3, 0, 0)
		crete.Color = PIERRE_SOMBRE
		crete.Material = Enum.Material.Slate
		crete.Parent = s
	end
	part(
		s,
		"QueueBout",
		Vector3.new(0.22, 0.2, 0.8),
		at * CFrame.new(0.34, 0.7, 1.68) * CFrame.Angles(0, -0.6, 0),
		PIERRE,
		Enum.Material.Slate
	)
	s.Parent = m
	return s
end

local function construire(i: number, dossier: Folder)
	local m = Instance.new("Model")
	m.Name = "PisteDraconique" .. i
	local o = PisteService.centre(i)
	local R = CFG.RayonCourse
	disque(m, "Socle", R + 2.1, 0.5, 0.25, o, PIERRE_SOMBRE, Enum.Material.Slate)
	disque(m, "Couloir", R + 1.3, 0.12, 0.56, o, PAVE, Enum.Material.Cobblestone)
	-- Lot 24 : l'anneau extérieur, entièrement sous les dalles, est retiré ; celui du bord intérieur est affiné
	decorSeul(disque(m, "RunesInterieures", R - 1.06, 0.08, 0.6, o, RUNE, Enum.Material.Neon))
	disque(m, "Centre", R - 1.2, 0.14, 0.62, o, PIERRE, Enum.Material.Slate)
	-- Lot 24 : un œil de dragon au centre, tourné vers la porte (avant : trois barres croisées en astérisque)
	graver(m, "Glyphe", o * CFrame.new(0, 0.72, 0) * A_PLAT, 1, OEIL, 0.17)
	decorSeul(disque(m, "Iris", 1.12, 0.1, 0.69, o, OR, Enum.Material.Foil))
	local fente = Vector3.new(0.5, 0.06, 1.9)
	local surIris = o * CFrame.new(0, 0.73, 0)
	local noir = Color3.fromRGB(40, 28, 26)
	if not Build.forme(m, "Pupille", "Disque", fente, surIris, noir, Enum.Material.Slate) then
		decorSeul(part(m, "Pupille", fente, surIris * CFrame.new(0, 0.03, 0), noir, Enum.Material.Slate))
	end
	-- 2026-12-18 nuit (retour ChatGPT V307) : vrai parcours PAVÉ — 24 dalles par rangée, deux rangées décalées,
	-- teintes alternées, posées en léger relief sur le couloir (sans collision : la course reste fluide)
	local DALLES = 24
	for rang = 0, 1 do
		local rr = R + 0.45 + rang * 0.95
		for k = 0, DALLES - 1 do
			local a = (k + 0.5 * rang) * 2 * math.pi / DALLES
			local arc = 2 * math.pi * rr / DALLES
			local d = part(
				m,
				"Dalle",
				Vector3.new(0.85, 0.08, arc - 0.12),
				o * CFrame.Angles(0, a, 0) * CFrame.new(rr, 0.66, 0) * CFrame.Angles(0, (k % 3 - 1) * 0.04, 0),
				if (k + rang) % 2 == 0 then Color3.fromRGB(146, 128, 110) else Color3.fromRGB(124, 110, 98),
				Enum.Material.Slate
			)
			d.CanCollide = false
		end
	end
	-- Lot 24 : huit runes d'or sur des médaillons de pierre sombre, posés juste au-dessus des dalles. Avant : 48 petites
	-- pièces sous les dalles, dont il ne sortait que des miettes jaunes. Au milieu du couloir, à l'extérieur du coureur.
	for k = 0, 7 do
		local g = o * CFrame.Angles(0, (k + 0.5) * math.pi / 4, 0) * CFrame.new(R + 0.93, 0, 0)
		decorSeul(disque(m, "Medaillon", 0.86, 0.1, 0.71, g, PIERRE_SOMBRE, Enum.Material.Slate))
		-- le haut de la rune regarde le centre : elle se lit depuis la cour
		local dessin = g * CFrame.new(0, 0.77, 0) * CFrame.Angles(0, -math.pi / 2, 0) * A_PLAT
		graver(m, "RuneCouloir", dessin, 1.05, if k % 2 == 0 then PLUME else CROC, 0.14)
	end
	-- statues VISIBLES : sur une colonne de pierre ; l'entrée (+X local) reste libre. V315 : plus que deux statues,
	-- côté rempart et côté collecteur (celles de l'arrière masquaient les deux premiers habitats), un peu plus basses.
	-- Lot 23 : tête de dragon sculptée (la même qu'au portail de l'arène) au lieu de la statue en boules et en cubes.
	-- Elle regarde la porte de la base, d'où arrive le joueur. Colonne relevée de 0,8 : l'ensemble reste moins haut.
	local porte = (Layout.Bases[i] * CFrame.new(Layout.Local.Spawn)).Position
	local S = 4.2 -- longueur de la tête
	local H = if Sculptures.disponible("TeteDragon") then 2.2 else 1.4 -- hauteur de la colonne
	local dessus = H + 0.225 -- dessus du chapiteau
	for _, a in { math.rad(180), math.rad(90) } do
		local pos = (o * CFrame.Angles(0, a, 0) * CFrame.new(R + 2.6, 0, 0)).Position
		local base = CFrame.lookAt(pos, Vector3.new(porte.X, pos.Y, porte.Z))
		part(m, "Colonne", Vector3.new(1.9, H, 1.9), base * CFrame.new(0, H / 2, 0), PIERRE_SOMBRE, Enum.Material.Slate)
		part(m, "Chapiteau", Vector3.new(2.3, 0.25, 2.3), base * CFrame.new(0, H + 0.1, 0), PIERRE, Enum.Material.Slate)
		-- le cou est en arrière du pivot : la tête avance un peu pour qu'il repose sur le chapiteau, où il s'enfonce
		local pied = base * CFrame.new(0, dessus - 0.1 * S, -0.22 * S)
		local tete = Sculptures.poser(m, "TeteDragon", pied, S)
		if tete then
			for _, d in tete:GetDescendants() do
				if d:IsA("BasePart") then
					d:AddTag("TeteBase") -- modèle détaillé : masqué au loin par le client (SoclesFx)
				end
			end
			-- la sculpture est sans collision : un bloc invisible garde la statue solide, comme celle en pièces
			local appui = part(
				m,
				"TeteAppui",
				Vector3.new(0.45, 0.5, 0.6) * S,
				pied * CFrame.new(0, 0.35 * S, 0.15 * S),
				PIERRE,
				Enum.Material.Slate
			)
			appui.Transparency = 1
		else
			local st = statue(m, base * CFrame.new(0, dessus, 0))
			st:ScaleTo(1.5)
			local boite, taille = st:GetBoundingBox() -- reposer la statue agrandie sur le chapiteau
			st:PivotTo(st:GetPivot() + Vector3.new(0, pos.Y + dessus - (boite.Position.Y - taille.Y / 2), 0))
		end
	end
	-- allée pavée qui relie l'entrée à la cour de la base (+X local)
	for k = 0, 3 do
		local d = part(
			m,
			"Allee",
			Vector3.new(1.1, 0.1, 2.2),
			o * CFrame.new(R + 2.6 + k * 1.2, 0.06, 0),
			if k % 2 == 0 then Color3.fromRGB(146, 128, 110) else Color3.fromRGB(124, 110, 98),
			Enum.Material.Slate
		)
		d.CanCollide = false
	end
	-- V324 (brief §7) : panneau de bois « Piste draconique — Force + Vitesse » supprimé
	m.Parent = dossier
end

function PisteService.start()
	local monde = Workspace:FindFirstChild("Monde") or Workspace
	local ancien = monde:FindFirstChild("PistesDraconiques")
	if ancien then
		ancien:Destroy()
	end
	local dossier = Instance.new("Folder")
	dossier.Name = "PistesDraconiques"
	for i in Layout.Bases do
		construire(i, dossier)
	end
	dossier.Parent = monde
	Guard.on("Piste", { { kind = "string", oneOf = { "quitter" } } }, PisteService.quitter)
	local function suivre(player: Player)
		player.CharacterRemoving:Connect(function()
			PisteService.stop(player)
		end)
	end
	Players.PlayerAdded:Connect(suivre)
	for _, p in Players:GetPlayers() do
		suivre(p)
	end
	Players.PlayerRemoving:Connect(function(p)
		sortis[p] = nil
		aventure[p] = nil
	end)
	task.spawn(function()
		while true do
			task.wait(0.25)
			xpcall(tick, function(err)
				warn("[Piste]", err)
			end)
		end
	end)
end

return PisteService
