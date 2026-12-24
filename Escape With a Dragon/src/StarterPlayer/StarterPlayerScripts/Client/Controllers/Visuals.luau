--!strict
-- Animation locale des créatures à partir des minuteries serveur (aucune position répliquée) :
-- dragons producteurs (vols groupés habitat -> collecteur -> habitat, vie à l'habitat), lézards, vortex, œufs rares.
-- Niveaux de détail : au-delà de FAR_DISTANCE les modèles sont masqués ; au-delà de MID_DISTANCE, mise à jour à 10 Hz.

local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local CollectionService = game:GetService("CollectionService")

local Shared = game.ReplicatedStorage.Shared
local Layout = require(Shared.Config.Layout)
local Catalog = require(Shared.Catalog)
local Lezards = require(Shared.Config.Lezards)
local ModelFactory = require(Shared.Util.ModelFactory)
local VortexFx = require(script.Parent.VortexFx)
local GraphicsProfile = require(script.Parent.GraphicsProfile)
local Champ = require(script.Parent.Champ)
local CreatureAnim = require(script.Parent.CreatureAnim)
local GameConfig = require(Shared.Config.GameConfig)
local DayNight = require(Shared.Logic.DayNight)
local ComportementDragon = require(Shared.Logic.ComportementDragon)
local Inclinaison = require(Shared.Logic.Inclinaison)
local TrajectoireVol = require(Shared.Logic.TrajectoireVol)
local HabitatsVol = require(Shared.Config.HabitatsVol)
local CorpsVivant = require(Shared.Logic.CorpsVivant)
local CreatureSons = require(script.Parent.CreatureSons)

local Visuals = {}
Visuals.Settings = { hideOthers = false, reducedEffects = false }

local FAR_DISTANCE = GraphicsProfile.get().creatureFar -- 260 (téléphone) … 420 (PC)
local MID_DISTANCE = 180
local ANIM_FAR = GraphicsProfile.get().animFar -- LOD : squelettes figés au-delà (CQ V4, mesure 4 bases)
local LIZARD_FAR = math.min(FAR_DISTANCE, 180) -- les lézards (petits) disparaissent plus tôt

type OrbeHab = { part: Part, nait: number, k: number }
type DragonVis = {
	model: Model,
	species: string,
	mutation: string,
	lastUpdate: number,
	stage: string?,
	animated: boolean,
	-- phase 3 : vie au perchoir (gestes, sommeil la nuit)
	geste: number, -- horloge du prochain geste
	graine: number, -- tirage stable : ce dragon dort-il la nuit ?
	boucleRepos: string?, -- « Repos » ou « Sommeil » en cours
	-- lot 2 : relation avec le propriétaire
	salut: number, -- horloge du dernier salut
	proprioLoin: boolean, -- le propriétaire était hors du rayon au dernier contrôle
	caresse: ProximityPrompt?, -- invite locale « Caresser » (dragons du joueur seulement, purement visuelle)
	-- lot 3 : inclinaison dans les virages
	cap: number,
	roulis: number,
	-- vols groupés (2026-12-17)
	yaw: number?, -- orientation lissée (nil : à recaler sans rotation visible)
	tangage: number,
	volCle: string?, -- vol publié en cache (VolDebut|VolDuree|VolArrivee|habitat)
	vol: TrajectoireVol.Vol?,
	lot: number, -- orbes emportées par le vol en cours
	ailes: string, -- « Vol » ou « Plane »
	ailesDepuis: number,
	pasDe: Vector3, -- petit déplacement sur l'habitat (décalage horizontal)
	pasVers: Vector3,
	pasT0: number,
	prochainPas: number,
	dossier: Folder, -- orbes locales de ce dragon
	orbesHab: { OrbeHab },
	absorbees: { { part: Part, de: Vector3, t0: number } },
	portees: { BasePart },
	-- V253 : corps vivant, sons synchronisés, niveaux de détail
	taille: number, -- diagonale de la boîte englobante (cadence des ailes, roulis, hauteur des sons)
	corpsT: number, -- horloge de la dernière pose procédurale
	corpsActif: boolean, -- des os sont décalés (à remettre au repos en s'éloignant)
	phaseAile: number?, -- avancement de la boucle d'ailes à l'image précédente (son de battement)
	tPrec: number, -- instant du vol à l'image précédente (son d'atterrissage au contact)
	phasePrec: string,
	dernierCf: CFrame?, -- dernière CFrame posée (aucun PivotTo si rien ne bouge)
}
local dragonVis: { [Instance]: DragonVis } = {}
local lizardVis: { [Instance]: Model } = {}

-- Phase 3, lot 2 : le dragon posé du joueur le salue quand il approche et se laisse caresser (invite locale,
-- aucun effet de jeu : rien n'est envoyé au serveur).
local function relation(v: DragonVis, root: BasePart, dispo: { [string]: any }, dort: boolean, frameClock: number)
	local perso = game.Players.LocalPlayer.Character
	local hrp = perso and perso:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not hrp then
		return
	end
	local d = (hrp.Position - root.Position).Magnitude
	if dispo.Salut and ComportementDragon.salue(d, v.proprioLoin, v.salut, frameClock, dort) then
		CreatureAnim.oneShot(v.model, "Salut")
		v.salut = frameClock
		v.geste = frameClock + ComportementDragon.delai(math.random())
	end
	v.proprioLoin = d > ComportementDragon.RAYON_SALUT
	if dispo.Caresse and not v.caresse then
		local p = Instance.new("ProximityPrompt")
		p.ActionText = "Caresser"
		p.ObjectText = (Catalog.Dragons[v.species] :: any).name or v.species
		p.KeyboardKeyCode = Enum.KeyCode.F -- E reste réservé aux œufs et aux bassins
		p.HoldDuration = 0
		p.MaxActivationDistance = 12
		p.RequiresLineOfSight = false
		p.Style = Enum.ProximityPromptStyle.Default
		p.Triggered:Connect(function()
			CreatureAnim.oneShot(v.model, "Caresse")
			v.geste = os.clock() + ComportementDragon.delai(math.random()) -- frameClock = os.clock() de l'image
		end)
		p.Parent = root
		v.caresse = p
	end
	if v.caresse then
		v.caresse.Enabled = not dort
	end
end
type LizardState = {
	phase: string?,
	orb: BasePart?,
	back: number, -- hauteur de pose de l'orbe (studs)
	temper: any,
	lastPos: Vector3?,
	lastT: number,
	speed: number,
	seed: number,
	yaw: number?,
	life: any,
	-- V253 (mesure : masquer les lézards = +11 images/s) : fréquence selon la distance, PivotTo seulement s'il bouge
	prochain: number, -- horloge locale de la prochaine mise à jour
	dernierCf: CFrame?,
}
local lizardState: { [Instance]: LizardState } = {}

-- Orbe « coque translucide + cœur lumineux » (CQ V4 : une sphère Neon pleine éblouissait sous le bloom)
-- Lot 23 : même recette que ProductionService.makeOrb (coque lisse : le verre se mêlait à la couleur du fond)
local OR_ORBE = Color3.fromRGB(255, 170, 50) -- même or que ProductionService.ORB_COLORS.Or
local function glassOrb(color: Color3, size: number): Part
	local orb = Instance.new("Part")
	orb.Name = "Orbe"
	orb.Shape = Enum.PartType.Ball
	orb.Size = Vector3.one * size
	orb.Material = Enum.Material.SmoothPlastic
	orb.Transparency = 0.3
	orb.Color = color
	orb.Anchored = true
	orb.CanCollide = false
	orb.CanQuery = false
	orb.CanTouch = false
	orb.CastShadow = false
	local core = orb:Clone()
	core.Name = "Coeur"
	core.Size = Vector3.one * size * 0.85
	core.Material = Enum.Material.Neon
	core.Transparency = 0
	core.Color = color:Lerp(Color3.new(1, 1, 1), 0.08) -- couleur d'élément lisible, pas de blanc saturé
	core.Anchored = false
	core.Massless = true
	local w = Instance.new("Weld")
	w.Part0, w.Part1 = orb, core
	w.Parent = core
	core.Parent = orb
	return orb
end

local function folder(): Folder
	local f = Workspace:FindFirstChild("VisuelsLocaux") :: Folder?
	if not f then
		local nf = Instance.new("Folder")
		nf.Name = "VisuelsLocaux"
		nf.Parent = Workspace
		return nf
	end
	return f
end

-- Emplacements occupables de chaque base, relevés deux fois par seconde : parcourir tous les objets des bases à chaque
-- image coûtait plus cher que les dragons eux-mêmes.
type BaseVue = { base: Instance, index: number, slots: { BasePart } }
local bases: { BaseVue } = {}
local basesClock = -1
local function releverBases(clock: number)
	if clock - basesClock < 0.5 then
		return
	end
	basesClock = clock
	table.clear(bases)
	for _, base in (Workspace:WaitForChild("Monde")):GetChildren() do
		local index = tonumber(string.match(base.Name, "^Base(%d+)$"))
		if index then
			local slots: { BasePart } = {}
			for _, s in base:GetChildren() do
				if s:IsA("BasePart") and s:GetAttribute("DragonSpecies") then
					table.insert(slots, s)
				end
			end
			table.insert(bases, { base = base, index = index, slots = slots })
		end
	end
end

-- ===== Vols groupés et vie à l'habitat (2026-12-17, PROVISOIRE : Shared/Config/HabitatsVol) =====
-- Le serveur publie VolDebut / VolDuree / VolArrivee / OrbesHabitat / OrbesPortees sur le perchoir ; la position est
-- recalculée à chaque image par Shared/Logic/TrajectoireVol (fonction continue du temps : aucune téléportation, un
-- client arrivé en retard reprend à la bonne phase). Orientation, tangage et roulis sont lissés image par image.
local CFG_VOL = HabitatsVol.Vol
local CFG_REPOS = HabitatsVol.Repos
local CORPS = HabitatsVol.Corps -- V253 : corps vivant (PROVISOIRE)
local LOD = HabitatsVol.Lod
local ECLAT = HabitatsVol.Eclat

local function versV3(p: Vector3): TrajectoireVol.V3
	return TrajectoireVol.v(p.X, p.Y, p.Z)
end
local function versVector3(p: TrajectoireVol.V3): Vector3
	return Vector3.new(p.x, p.y, p.z)
end

-- V248 : places de dépôt (directions étalées, étages alternés) : deux dragons qui déposent en même temps ne se
-- superposent plus. Calculées une fois (fonction pure des positions des habitats, identique sur tous les clients).
local PLACES = TrajectoireVol.placesDepot(HabitatsVol.Habitats, versV3(Layout.Local.Collector), HabitatsVol.Depots)
local function placeDepot(index: number): TrajectoireVol.PlaceDepot?
	return PLACES[((index - 1) % #HabitatsVol.Habitats) + 1]
end

-- V248 : graine stable d'un emplacement (même valeur sur tous les clients et à chaque reconstruction du modèle).
local function graineDe(nom: string): number
	local h = 5381
	for i = 1, #nom do
		h = (h * 33 + string.byte(nom, i)) % 2147483647
	end
	return (h % 100003) / 100003
end

-- V248 (contrôle qualité : « réduire les effets lumineux excessifs sur les dragons pour mieux apprécier leur
-- anatomie ») : dragon PLACÉ dans un habitat seulement (l'éclosion, la vitrine et l'exploration gardent leur éclat).
-- Plus de Néon pleine surface ; veines, ornements, lumière et particules de mutation atténués mais encore lisibles.
local function attenuerEclat(model: Model)
	local corps = model:FindFirstChild("Corps") :: BasePart?
	local taille = if corps then corps.Size.Magnitude else model:GetExtentsSize().Magnitude
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			if d.Material ~= Enum.Material.Neon or d.Name == "Oeil" or d.Name == "Pupille" then
				continue
			end
			if d.Name == "Neon" then
				d.Color = d.Color:Lerp(Color3.new(0, 0, 0), ECLAT.VeinesAssombrir)
				d.Transparency = math.max(d.Transparency, ECLAT.VeinesTransparence)
			elseif d.Parent and d.Parent.Name == "Ornements" then
				d.Transparency = math.max(d.Transparency, ECLAT.OrnementsNeonTransparence)
			elseif d.Size.Magnitude > ECLAT.GrandNeon * taille then
				d.Material = Enum.Material.SmoothPlastic -- surface entière : couleur gardée, plus d'éblouissement
			else
				d.Transparency = math.max(d.Transparency, ECLAT.PetitNeonTransparence)
			end
		elseif d:IsA("PointLight") then
			d.Brightness *= ECLAT.LumiereFacteur
			d.Range = math.min(d.Range, ECLAT.LumierePortee)
		elseif d:IsA("ParticleEmitter") then
			d.Rate *= ECLAT.ParticulesTaux
			d.LightEmission = math.min(d.LightEmission, ECLAT.ParticulesEmission)
			local pts = {}
			for _, k in d.Size.Keypoints do
				table.insert(pts, NumberSequenceKeypoint.new(k.Time, k.Value * ECLAT.ParticulesTaille, k.Envelope))
			end
			d.Size = NumberSequence.new(pts)
		end
	end
	model:SetAttribute("EclatMutation", ECLAT.LumiereFacteur) -- MutationFx : pulsation de lumière atténuée d'autant
end

-- Cap (rotation Y) qui regarde dans la direction horizontale d.
local function capVers(d: Vector3, defaut: number): number
	if d.X * d.X + d.Z * d.Z < 1e-6 then
		return defaut
	end
	return math.atan2(-d.X, -d.Z)
end

-- Rapproche un angle de sa cible en douceur (taux en 1/s), par le chemin le plus court.
local function lisserAngle(a: number, cible: number, taux: number, dt: number): number
	return a + Inclinaison.ecart(a, cible) * math.min(1, taux * dt)
end

-- Petite orbe lumineuse d'habitat (une seule pièce : 8 habitats × 10 orbes × 4 bases restent légers).
local function petiteOrbe(color: Color3, parent: Instance): Part
	local p = Instance.new("Part")
	p.Name = "OrbeHabitat"
	p.Shape = Enum.PartType.Ball
	p.Size = Vector3.one * 0.7
	p.Material = Enum.Material.Neon
	p.Color = color:Lerp(Color3.new(1, 1, 1), 0.1)
	p.Transparency = 0.1
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Parent = parent
	return p
end

local function viderOrbes(v: DragonVis)
	for _, o in v.orbesHab do
		o.part:Destroy()
	end
	table.clear(v.orbesHab)
	for _, o in v.absorbees do
		o.part:Destroy()
	end
	table.clear(v.absorbees)
	for _, o in v.portees do
		o:Destroy()
	end
	table.clear(v.portees)
end

-- Orbes autour de l'habitat (accumulation visible) ; quand le dragon emporte le lot, elles filent vers lui.
local function majOrbesHabitat(
	v: DragonVis,
	n: number,
	perch: Vector3,
	color: Color3,
	clock: number,
	dragonPos: Vector3
)
	n = math.min(n, HabitatsVol.Production.OrbesVisibles)
	while #v.orbesHab > n do
		local o = table.remove(v.orbesHab) :: OrbeHab
		table.insert(v.absorbees, { part = o.part, de = o.part.Position, t0 = clock })
	end
	while #v.orbesHab < n do
		table.insert(v.orbesHab, { part = petiteOrbe(color, v.dossier), nait = clock, k = #v.orbesHab })
	end
	local rayon = HabitatsVol.RayonLit - 1.2
	for _, o in v.orbesHab do
		local a = o.k * 2.4 + v.graine * 6 -- angle d'or : orbes bien réparties
		local croit = math.clamp((clock - o.nait) / 0.45, 0, 1)
		local h = 0.9 + (o.k % 3) * 0.5 + math.sin(clock * 1.6 + o.k) * 0.15
		o.part.Size = Vector3.one * (0.7 * (0.2 + 0.8 * croit * (2 - croit)))
		o.part.Position = perch + Vector3.new(math.cos(a) * rayon, h - 1, math.sin(a) * rayon)
	end
	for i = #v.absorbees, 1, -1 do
		local o = v.absorbees[i]
		local x = (clock - o.t0) / 0.5
		if x >= 1 then
			o.part:Destroy()
			table.remove(v.absorbees, i)
		else
			o.part.Position = o.de:Lerp(dragonPos, x * x)
			o.part.Size = Vector3.one * 0.7 * (1 - x * 0.6)
		end
	end
end

-- Lot porté sous le dragon, puis lâché orbe par orbe dans le bassin pendant le dépôt.
local function majOrbesPortees(
	v: DragonVis,
	lot: number,
	t: number,
	ph: TrajectoireVol.Phases,
	cf: CFrame,
	bassin: Vector3,
	color: Color3,
	vortex: Vector3?
)
	local m = math.min(lot, HabitatsVol.Production.OrbesPorteesVisibles)
	-- V318 : le dragon part à vide ; les orbes montent du vortex vers lui pendant la collecte, puis restent sous lui
	local porte = t >= ph.arriveeVortex and t < ph.finDepot + 0.7
	if not porte then
		m = 0
	end
	while #v.portees > m do
		(table.remove(v.portees) :: BasePart):Destroy()
	end
	while #v.portees < m do
		local o = glassOrb(color, 0.9)
		o.Parent = v.dossier
		table.insert(v.portees, o)
	end
	for k, o in v.portees do
		local sous = cf * CFrame.new(((k - 1) % 3 - 1) * 0.7, -1.5 - ((k - 1) // 3) * 0.6, -0.8)
		local lache = ph.finAller + (ph.finDepot - ph.finAller) * (k / (m + 1))
		-- V318 : chaque orbe sort de la queue du vortex l'une après l'autre et file sous le dragon
		local arrive = ph.arriveeVortex + (ph.finCollecte - ph.arriveeVortex) * (k / (m + 1))
		if t < arrive and vortex then
			local x = math.clamp((t - (arrive - 0.6)) / 0.6, 0, 1)
			o.CFrame = CFrame.new(vortex:Lerp(sous.Position, x * x * (3 - 2 * x)))
			o.Transparency = if x <= 0 then 1 else 0.3
			local c = o:FindFirstChild("Coeur") :: BasePart?
			if c then
				c.Transparency = if x <= 0 then 1 else 0
			end
		elseif t < lache then
			o.CFrame = sous
			o.Transparency = 0.3
			local c = o:FindFirstChild("Coeur") :: BasePart?
			if c then
				c.Transparency = 0
			end
		else
			local x = math.clamp((t - lache) / 0.6, 0, 1)
			local cible = bassin + Vector3.new(((k * 7) % 5 - 2) * 0.9, 0, ((k * 3) % 3 - 1) * 0.9)
			o.CFrame = CFrame.new(sous.Position:Lerp(cible, x * x))
			o.Transparency = if x >= 1 then 1 else 0.3
			local coeur = o:FindFirstChild("Coeur") :: BasePart?
			if coeur then
				coeur.Transparency = if x >= 1 then 1 else 0
			end
		end
	end
end

-- Vitesse de croisière déduite du vol publié (le client ne connaît pas les améliorations du dragon).
local function croisiere(vol: TrajectoireVol.Vol): number
	return TrajectoireVol.croisiere(vol, CFG_VOL) -- V318 : aller complet par le vortex, collecte exclue
end

-- 2026-12-18 : un dragon posé entre la caméra et le joueur (ou collé à la caméra : ailes au perchoir) devient
-- translucide pour ce joueur seulement. Jamais en selle (la monture reste visible).
local VUE_TRANSLUCIDE = 0.75 -- PROVISOIRE
local function degagerVue(model: Model, camPos: Vector3, tete: Vector3?)
	local proche = tete ~= nil and (model:GetPivot().Position - camPos).Magnitude < 45
	if not proche and (model:GetAttribute("VueDegagee") or 0) == 0 then
		return -- loin et opaque : le cas de presque tous les dragons, à chaque image
	end
	local corps = model:FindFirstChildWhichIsA("BasePart", true)
	if corps and corps.LocalTransparencyModifier > 0.95 then
		return -- déjà masqué par un autre effet (baptême de l'air, fusion) : ne rien annuler
	end
	local voulu = 0
	if tete and proche then
		local cf, taille = model:GetBoundingBox()
		local demi = taille / 2
		local function dedans(q: Vector3, f: number): boolean
			return math.abs(q.X) <= demi.X * f and math.abs(q.Y) <= demi.Y * f and math.abs(q.Z) <= demi.Z * f
		end
		local c, t = cf:PointToObjectSpace(camPos), cf:PointToObjectSpace(tete)
		local gene = dedans(c, 1.1)
		for i = 1, 7 do
			if gene then
				break
			end
			gene = dedans(c:Lerp(t, i / 8), 0.8)
		end
		voulu = if gene then VUE_TRANSLUCIDE else 0
	end
	if model:GetAttribute("VueDegagee") ~= voulu then
		model:SetAttribute("VueDegagee", voulu)
		for _, d in model:GetDescendants() do
			if d:IsA("BasePart") then
				d.LocalTransparencyModifier = voulu
			end
		end
	end
end

local function updateDragons(now: number, camPos: Vector3, frameClock: number)
	local dn = GameConfig.DayNight
	local nuit = DayNight.forced(
		DayNight.state(now, dn.CycleSeconds, dn.DaySeconds),
		game.ReplicatedStorage:GetAttribute("AdminCycle")
	).isNight
	for slot, vis in dragonVis do
		local species = slot:GetAttribute("DragonSpecies")
		if not slot.Parent or species ~= vis.species or slot:GetAttribute("Mutation") ~= vis.mutation then
			vis.model:Destroy()
			vis.dossier:Destroy()
			dragonVis[slot] = nil
		end
	end
	local persoVue = game.Players.LocalPlayer.Character
	-- en selle (attribut « Monture ») : la monture n'est jamais effacée
	local tete = if game.Players.LocalPlayer:GetAttribute("Monture") ~= nil
		then nil
		else persoVue and persoVue:FindFirstChild("Head") :: BasePart?
	for _, vis in dragonVis do
		degagerVue(vis.model, camPos, tete and tete.Position)
	end
	for _, vue in bases do
		local base, baseIndex = vue.base, vue.index
		local mine = base:GetAttribute("OwnerUserId") == game.Players.LocalPlayer.UserId
		local origine = Layout.Bases[baseIndex]
		for _, slot in vue.slots do
			local species = slot:GetAttribute("DragonSpecies") :: string?
			if not species then
				continue
			end
			local vis = dragonVis[slot]
			if not vis then
				local data = Catalog.Dragons[species]
				if not data then
					continue
				end
				local model = ModelFactory.dragon(
					data :: any,
					slot:GetAttribute("Mutation") :: string?,
					slot:GetAttribute("DragonDepart") == true
				)
				local graine = graineDe(slot:GetFullName())
				-- V253 : ailes proportionnées à la morphologie (PROVISOIRE, HabitatsVol.Ailes) avant toute pose
				CreatureAnim.allongerAiles(
					model,
					CorpsVivant.facteurAiles(species, (data :: any).archetype or "", HabitatsVol.Ailes)
				)
				model:SetAttribute("GraineAnim", graine) -- CreatureAnim : phase et cadence propres à ce dragon
				attenuerEclat(model)
				model.Parent = folder()
				local dossier = Instance.new("Folder")
				dossier.Name = "OrbesDragon"
				dossier.Parent = folder()
				vis = {
					model = model,
					species = species,
					mutation = slot:GetAttribute("Mutation") :: string,
					lastUpdate = 0,
					stage = nil,
					animated = CreatureAnim.has(model),
					geste = frameClock + ComportementDragon.delai(math.random()),
					graine = graine,
					boucleRepos = nil,
					salut = -math.huge,
					proprioLoin = true,
					caresse = nil,
					cap = 0,
					roulis = 0,
					yaw = nil,
					tangage = 0,
					volCle = nil,
					vol = nil,
					lot = 0,
					ailes = "Vol",
					ailesDepuis = 0,
					pasDe = Vector3.zero,
					pasVers = Vector3.zero,
					pasT0 = -math.huge,
					prochainPas = frameClock + CFG_REPOS.PasDelaiMin * (0.5 + math.random()),
					dossier = dossier,
					orbesHab = {},
					absorbees = {},
					portees = {},
					taille = model:GetExtentsSize().Magnitude,
					corpsT = -math.huge,
					corpsActif = false,
					phaseAile = nil,
					tPrec = -1,
					phasePrec = "Repos",
					dernierCf = nil,
				}
				dragonVis[slot] = vis
			end
			local v = vis :: DragonVis
			local index = (slot:GetAttribute("Slot") :: number?) or 1
			local habitat = HabitatsVol.habitat(index)
			local perchL = TrajectoireVol.v(habitat.x, habitat.sol + 1, habitat.z)
			local perch = origine:PointToWorldSpace(versVector3(perchL))
			local dist = (perch - camPos).Magnitude
			local hidden = dist > FAR_DISTANCE or (Visuals.Settings.hideOthers and not mine)
			if hidden then
				if v.model.Parent then
					v.model.Parent = nil
					v.dossier.Parent = nil
				end
				continue
			elseif not v.model.Parent then
				v.model.Parent = folder()
				v.dossier.Parent = folder()
				v.yaw = nil -- reprise : orientation recalée sans rotation visible (le modèle était masqué)
				v.dernierCf = nil
			end
			local root = v.model.PrimaryPart :: BasePart
			local visible = Champ.visible(root.Position)
			local fige = false -- squelette en pause, aucune animation ne peut démarrer
			if v.animated then
				local far = not visible
					or dist > ANIM_FAR
					or not Champ.animee(v.model, (root.Position - camPos).Magnitude, v.stage == "Repos")
				CreatureAnim.setPaused(v.model, far)
				fige = far
				if far then
					v.stage = nil -- l'animation d'étape reprendra en se rapprochant
					v.boucleRepos = nil
				end
			end
			local ecoule = frameClock - v.lastUpdate
			if
				(dist > MID_DISTANCE and ecoule < 0.1)
				or (dist > LOD.DragonMi and ecoule < 1 / LOD.DragonMiHz) -- V253 : palier intermédiaire
				or (not visible and ecoule < Champ.HORS_CHAMP)
			then
				continue
			end
			v.lastUpdate = frameClock
			local dt = math.clamp(ecoule, 0, 0.5)
			local details = dist <= HabitatsVol.Lod.DetailsVol
			-- vol publié (le dernier ; recalculé seulement quand il change)
			local volDebut = slot:GetAttribute("VolDebut") :: number?
			local volDuree = slot:GetAttribute("VolDuree") :: number?
			local volArrivee = slot:GetAttribute("VolArrivee") :: number?
			local cle = if volDebut
					and volDuree
					and volArrivee
				then `{volDebut}|{volDuree}|{volArrivee}|{index}`
				else nil
			if cle ~= v.volCle then
				v.volCle = cle
				v.vol = if cle
					then TrajectoireVol.vol(
						perchL,
						versV3(Layout.Local.Collector),
						habitat.sortie,
						volDuree :: number,
						volArrivee :: number,
						CFG_VOL,
						placeDepot(index),
						versV3(Layout.Local.QueueVortex), -- V318 : collecte des orbes dans le vortex extérieur
						((volDebut :: number) * 0.618) % 1 -- variante du vol (stable pour un même vol)
					)
					else nil
				v.lot = 0
			end
			local vol = v.vol
			local t = if vol and volDebut then now - volDebut else -1
			local phase = if vol then TrajectoireVol.nomPhase(t, vol.phases) else "Repos"
			local enVol = phase ~= "Repos"
			local portees = slot:GetAttribute("OrbesPortees") :: number? or 0
			if portees > 0 then
				v.lot = portees -- mémorisé : l'attribut retombe à 0 au dépôt, l'animation des orbes continue
			end
			-- position (repère local -> monde)
			local posL = if vol then TrajectoireVol.position(vol, t, CFG_VOL) else perchL
			local pos = origine:PointToWorldSpace(versVector3(posL))
			local yawRepos = capVers(
				origine:VectorToWorldSpace(versVector3(TrajectoireVol.dirH(perchL, versV3(Layout.Local.Collector)))),
				0
			)
			local dort = false
			local cibleYaw, cibleTangage = yawRepos, 0
			local vy, vh = 0, 0
			if enVol then
				local suivant =
					origine:PointToWorldSpace(versVector3(TrajectoireVol.position(vol :: any, t + 0.1, CFG_VOL)))
				local d = suivant - pos
				vy = d.Y / 0.1
				vh = Vector3.new(d.X, 0, d.Z).Magnitude / 0.1
				if phase == "Collecte" then
					-- V318 : face à la tornade pendant qu'il en tire ses orbes
					local versVx = origine:PointToWorldSpace(Layout.Local.QueueVortex) - pos
					cibleYaw = capVers(versVx, v.yaw or yawRepos)
				elseif phase == "Depot" or phase == "Accroupi" then
					local versCol = origine:PointToWorldSpace(Layout.Local.Collector) - pos
					cibleYaw = if phase == "Depot" then capVers(versCol, v.yaw or yawRepos) else yawRepos
				else
					cibleYaw = capVers(d, v.yaw or yawRepos)
					cibleTangage = math.clamp(
						math.atan2(d.Y, math.max(0.05, Vector3.new(d.X, 0, d.Z).Magnitude)) * 0.5,
						-0.35,
						0.35
					)
				end
				-- petit pas en cours : ramené sur le lit pendant l'accroupissement (pas de saut au décollage)
				if phase == "Accroupi" then
					local x = math.clamp(t / CFG_VOL.Accroupi, 0, 1)
					pos += v.pasVers * (1 - x)
				else
					v.pasDe, v.pasVers, v.pasT0 = Vector3.zero, Vector3.zero, -math.huge
				end
			else
				-- repos : petits pas sur l'habitat, regard qui se promène, respiration
				local dispo: { [string]: number } = if v.animated then CreatureAnim.dispo(v.model) else {}
				dort = v.animated and ComportementDragon.boucle(dispo, nuit, v.graine) == "Sommeil"
				local x = (frameClock - v.pasT0) / CFG_REPOS.PasDuree
				-- V248 : sans piste de marche (Amphiptère, Raie), pas de petits pas : le dragon ne glisse pas sur son lit
				local peutMarcher = not v.animated or CreatureAnim.resout(v.model, "Marche") ~= nil
				if x >= 1 and details and not dort and peutMarcher and frameClock >= v.prochainPas then
					local a = math.random() * math.pi * 2
					local r = math.random() * CFG_REPOS.PasRayon
					v.pasDe = v.pasVers
					v.pasVers = Vector3.new(math.cos(a) * r, 0, math.sin(a) * r)
					v.pasT0 = frameClock
					v.prochainPas = frameClock
						+ CFG_REPOS.PasDelaiMin
						+ math.random() * (CFG_REPOS.PasDelaiMax - CFG_REPOS.PasDelaiMin)
					x = 0
					if v.animated and not fige then
						CreatureAnim.loop(v.model, "Marche", 0.5, 0.3)
						v.boucleRepos = nil -- la boucle de repos reprendra après le pas
					end
				end
				local marche = x >= 0 and x < 1
				local e = math.clamp(x, 0, 1)
				e = e * e * (3 - 2 * e)
				pos += v.pasDe:Lerp(v.pasVers, e)
				if marche then
					cibleYaw = capVers(v.pasVers - v.pasDe, v.yaw or yawRepos)
				elseif not dort and dist <= LOD.ReposFige then
					cibleYaw = yawRepos
						+ CFG_REPOS.RegardAmplitude
							* math.sin(frameClock * 0.21 + v.graine * 9)
							* math.sin(frameClock * 0.07 + v.graine * 3)
				end
				if (not v.animated or dort) and dist <= LOD.ReposFige then -- V253 : loin, corps immobile (aucun PivotTo)
					pos += Vector3.new(
						0,
						math.sin(frameClock * (if dort then 0.9 else 1.6) + v.graine * 5) * CFG_REPOS.Respiration,
						0
					)
				end
			end
			-- orientation lissée (jamais de rotation instantanée), tangage, roulis dans les virages
			if v.yaw == nil then
				v.yaw = cibleYaw
				v.cap = cibleYaw
			end
			local yaw = lisserAngle(v.yaw :: number, cibleYaw, CFG_VOL.LissageCap * (if enVol then 1 else 0.5), dt)
			v.yaw = yaw
			-- V253 : cabré pendant le freinage de l'atterrissage ; un grand dragon s'incline moins
			cibleTangage += CorpsVivant.cabre(t, if vol then vol.phases else nil, CORPS)
			v.tangage += (cibleTangage - v.tangage) * math.min(1, dt * 4)
			v.roulis = Inclinaison.suivante(
				v.roulis,
				v.cap,
				yaw,
				dt,
				enVol and phase ~= "Depot" and phase ~= "Collecte",
				Inclinaison.MAX * CorpsVivant.roulisTaille(v.taille, CORPS)
			)
			v.cap = yaw
			local cf = CFrame.new(pos) * CFrame.Angles(0, yaw, 0) * CFrame.Angles(v.tangage, 0, 0)
			if math.abs(v.roulis) > 0.002 then
				cf *= CFrame.Angles(0, 0, v.roulis)
			end
			-- V253 : rebond du corps et son de battement synchronisés sur la boucle d'ailes réellement jouée
			local phaseAile: number? = nil
			local effort = if phase == "Decollage" or phase == "Accroupi" then 1 else 0.6
			if enVol and v.ailes ~= "Plane" and phase ~= "Accroupi" then
				if v.animated then
					phaseAile = if fige then nil else CreatureAnim.phaseBoucle(v.model, "Vol")
				else
					phaseAile = (now * 1.3 * CorpsVivant.cadenceTaille(v.taille, CORPS) + v.graine) % 1
				end
			end
			if phaseAile then
				cf += Vector3.new(0, CorpsVivant.rebond(phaseAile, effort, CORPS) * (if v.animated then 1 else 2), 0)
				if visible and CorpsVivant.battementPasse(v.phaseAile, phaseAile, CORPS) then
					CreatureSons.evenement(v.model, "Battement", effort)
				end
			end
			v.phaseAile = phaseAile
			if vol and v.tPrec < vol.phases.total and t >= vol.phases.total and t < vol.phases.total + 1 then
				CreatureSons.evenement(v.model, "Atterrissage", math.clamp(v.taille / CORPS.TailleRef, 0.6, 1.3))
			end
			if phase == "Decollage" and v.phasePrec ~= "Decollage" and (not v.animated or fige) then
				CreatureSons.evenement(v.model, "Decollage") -- avec animation : joué par le geste « Decollage »
			end
			v.tPrec, v.phasePrec = t, phase
			-- animations : battements liés à la montée et à la vitesse, plané, gestes de décollage, dépôt, atterrissage
			local stage = if phase == "Retour" then "Vol" else phase
			if v.animated and not fige then
				if stage ~= v.stage then
					if stage == "Accroupi" then
						CreatureAnim.oneShot(v.model, "Collecte", 1.2, 0.6) -- rassemble ses orbes
					elseif stage == "Decollage" then
						CreatureAnim.oneShot(v.model, "Decollage")
					elseif stage == "Depot" then
						CreatureAnim.oneShot(v.model, "Depot", 1.2, 0.65)
					elseif stage == "Collecte" then
						CreatureAnim.oneShot(v.model, "Collecte", 1.2, 0.6) -- V318 : rassemble les orbes du vortex
					elseif stage == "Atterrissage" then
						CreatureAnim.oneShot(v.model, "Atterrissage")
					elseif stage == "Repos" and v.stage ~= nil then
						v.geste = frameClock + ComportementDragon.delai(math.random()) -- pas de geste juste après
						v.boucleRepos = nil
					end
					v.stage = stage
				end
				if enVol then
					local voulu, cadence = TrajectoireVol.ailes(phase, vy, vh, croisiere(vol :: any), CFG_VOL)
					if voulu ~= v.ailes and frameClock - v.ailesDepuis >= CFG_VOL.TenuePlane then
						v.ailes, v.ailesDepuis = voulu, frameClock
					end
					-- V253 : grand dragon = battements plus lents (et plus amples à l'œil : rebond du corps)
					local c = if v.ailes == "Plane" then 1 else cadence * CorpsVivant.cadenceTaille(v.taille, CORPS)
					CreatureAnim.loop(v.model, v.ailes, c, 0.35)
					v.boucleRepos = nil
				end
			end
			-- vie au repos (phase 3) : sommeil la nuit pour une partie, gestes calmes, salut et caresse
			local enPas = (frameClock - v.pasT0) < CFG_REPOS.PasDuree
			if v.animated and not fige and not enVol and not enPas then
				local dispo = CreatureAnim.dispo(v.model)
				local voulu = ComportementDragon.boucle(dispo, nuit, v.graine)
				if voulu ~= v.boucleRepos then
					CreatureAnim.loop(v.model, voulu, nil, 0.8)
					v.boucleRepos = voulu
				end
				if mine then
					relation(v, root, dispo, voulu == "Sommeil", frameClock)
				end
				if voulu == "Repos" and frameClock >= v.geste then
					local g = ComportementDragon.geste(dispo, math.random(), CreatureAnim.gestes(v.model))
					if g then
						CreatureAnim.oneShot(v.model, g)
					end
					v.geste = frameClock + ComportementDragon.delai(math.random())
				end
			elseif v.caresse then
				v.caresse.Enabled = false
			end
			-- V253 : corps vivant (pattes repliées puis tendues, respiration, regard, queue, clignements), par-dessus
			-- les pistes. Niveaux de détail : complet de près, pattes seulement à mi-distance, rien au-delà.
			local corpsVoulu = not fige and visible and dist <= LOD.CorpsSimple
			if corpsVoulu then
				local complet = dist <= LOD.CorpsComplet
				if complet or frameClock - v.corpsT >= 1 / LOD.CorpsSimpleHz then
					v.corpsT = frameClock
					local ph = if vol then vol.phases else nil
					local depuisContact = if vol and volDebut then now - volDebut - vol.phases.total else math.huge
					if depuisContact < 0 then
						depuisContact = math.huge -- en vol
					end
					local regard, regardBas = 0, 0
					if phase == "Depot" then
						regardBas = CORPS.RegardDepot
					elseif not enVol and not dort and complet then
						-- suit des yeux le joueur local qui passe tout près (tête et cou seulement)
						local perso = game.Players.LocalPlayer.Character
						local hrp = perso and perso:FindFirstChild("HumanoidRootPart") :: BasePart?
						if hrp and (hrp.Position - pos).Magnitude <= CORPS.RegardJoueur then
							regard = Inclinaison.ecart(yaw, capVers(hrp.Position - pos, yaw))
						end
					end
					local horloge = now + v.graine * 100
					local clign = if dort or not complet then 0 else CorpsVivant.clignement(horloge, v.graine, CORPS)
					local pose = CorpsVivant.pose({
						horloge = horloge,
						graine = v.graine,
						phase = phase,
						repli = CorpsVivant.repliPattes(t, ph, CORPS),
						respiration = CorpsVivant.respiration(
							if dort then horloge * 0.6 else horloge,
							v.graine,
							depuisContact,
							enVol,
							CORPS
						),
						roulis = v.roulis,
						regard = if dort then 0 else regard,
						regardBas = regardBas,
						clignement = clign,
						complet = complet,
					}, CORPS)
					CreatureAnim.corps(v.model, pose, clign)
					v.corpsActif = true
				end
			elseif v.corpsActif then
				CreatureAnim.corps(v.model, nil)
				v.corpsActif = false
			end
			-- V253 : aucun PivotTo si le dragon n'a pas bougé (posé loin : regard figé, LOD.ReposFige)
			local avant = v.dernierCf
			if
				not avant
				or (avant.Position - cf.Position).Magnitude > 0.002
				or avant.LookVector:Dot(cf.LookVector) < 0.99999
				or avant.UpVector:Dot(cf.UpVector) < 0.99999
			then
				v.model:PivotTo(cf)
				v.dernierCf = cf
			end
			-- orbes : accumulation à l'habitat, lot porté, chute dans le collecteur (détails proches seulement)
			local couleur = ModelFactory.ElementColors[(Catalog.Dragons[species] :: any).element] or Color3.new(1, 1, 1)
			if details and dist <= HabitatsVol.Lod.OrbesHabitat then
				majOrbesHabitat(v, slot:GetAttribute("OrbesHabitat") :: number? or 0, perch, couleur, frameClock, pos)
				if vol then
					local bassin = origine:PointToWorldSpace(Layout.Local.Collector + Vector3.new(0, 1.6, 0))
					local vx = origine:PointToWorldSpace(Layout.Local.QueueVortex)
					majOrbesPortees(v, v.lot, t, vol.phases, cf, bassin, couleur, vx)
				end
			elseif #v.orbesHab + #v.portees + #v.absorbees > 0 then
				viderOrbes(v)
			end
		end
	end
end

-- longueur de foulée relative (les animations sont faites pour un lézard non agrandi)
local STRIDE = ModelFactory.LizardScale
local ORB_BACK = 0.6 -- hauteur du dos / hauteur de la boîte englobante (crêtes comprises)

-- CQ V5 — circulation des lézards (repère local de la base, la vente est vers -Z) :
-- chaque lézard a SON couloir rectiligne : sa place d'attente sur la « ligne de départ » devant le réceptacle
-- et SA case sur le comptoir de vente, à la même abscisse. Couloirs espacés de 4,4 studs (lézard ~3 x 7) :
-- aucun couloir ne croise un autre, personne d'autre n'emprunte le sien.
local LANE_STEP = 4.4
local function laneX(i: number): number
	local side = if i % 2 == 0 then -1 else 1
	local k = ((i - 1) // 2) % 5
	return side * (LANE_STEP / 2 + k * LANE_STEP)
end
local function parkSlot(i: number): Vector3
	local row = (i - 1) // 10 -- au-delà de 10 lézards : rangée suivante, décalée d'un demi-couloir
	return Vector3.new(laneX(i) + row * LANE_STEP / 2, 0, Layout.Local.Collector.Z - 6 + row * 7.5)
end
local function sellPoint(i: number): Vector3
	local row = (i - 1) // 10
	return Vector3.new(laneX(i) + row * LANE_STEP / 2, 0, Layout.Local.SellZone.Z + 7)
end

-- CQ V5 — personnalité des lézards, superposée aux animations (on modifie la pose de REPOS des os,
-- l'Animator ajoute ses pistes par-dessus) : respiration, tête curieuse, queue qui ondule, clignements.
-- Axes mesurés sur le squelette v4 : X = hausser/baisser, Y = tourner, Z = incliner ; paupière : Z.
type Life = { bones: { [string]: Bone }, rest: { [string]: CFrame }, blinkAt: number, blinkEnd: number }
local LIFE_BONES = { "Torse", "Cou", "Tete", "Queue1", "Queue2", "Queue3", "Paupiere.L", "Paupiere.R" }

local function lifeOf(m: Model): Life?
	local bones, rest = {}, {}
	for _, d in m:GetDescendants() do
		if d:IsA("Bone") and table.find(LIFE_BONES, d.Name) then
			bones[d.Name] = d
			rest[d.Name] = d.CFrame
		end
	end
	if not bones.Tete then
		return nil
	end
	return { bones = bones, rest = rest, blinkAt = Workspace:GetServerTimeNow() + math.random() * 3, blinkEnd = 0 }
end

local function setBone(l: Life, name: string, rot: CFrame)
	local b = l.bones[name]
	if b then
		b.CFrame = l.rest[name] * rot
	end
end

-- tempérament par morphologie (PROVISOIRE) : regard (amplitude, vitesse), hochement, queue (amplitude, vitesse),
-- roulis du corps en marche. Le caméléon est lent et chaloupé, l'anolis hoche la tête, la salamandre ondule.
type Temper = { look: number, lookV: number, nod: number, tail: number, tailV: number, roll: number }
local CALM: Temper = { look = 1, lookV = 1, nod = 1, tail = 1, tailV = 1, roll = 0 }
local TEMPER: { [string]: Temper } = {
	Gecko = { look = 1.2, lookV = 1.3, nod = 1, tail = 1.2, tailV = 1.2, roll = 0.02 },
	Varan = { look = 0.9, lookV = 0.7, nod = 0.7, tail = 1.3, tailV = 0.8, roll = 0.05 },
	Cameleon = { look = 1.3, lookV = 0.45, nod = 0.6, tail = 0.25, tailV = 0.5, roll = 0.12 },
	Iguane = { look = 0.6, lookV = 0.6, nod = 1.8, tail = 1, tailV = 0.7, roll = 0.03 },
	Moloch = { look = 0.6, lookV = 0.8, nod = 0.6, tail = 0.5, tailV = 0.8, roll = 0.08 },
	Scinque = { look = 1, lookV = 1.5, nod = 0.6, tail = 1.7, tailV = 1.3, roll = 0 },
	Heloderme = { look = 0.7, lookV = 0.5, nod = 0.6, tail = 0.6, tailV = 0.6, roll = 0.1 },
	Uromastyx = { look = 0.8, lookV = 0.8, nod = 0.8, tail = 0.5, tailV = 0.9, roll = 0.06 },
	Anolis = { look = 1.3, lookV = 1.6, nod = 2.6, tail = 1.1, tailV = 1.4, roll = 0 },
	Salamandre = { look = 0.8, lookV = 0.7, nod = 0.7, tail = 1.8, tailV = 0.8, roll = 0.04 },
	Basilic = { look = 1.1, lookV = 1.2, nod = 1.2, tail = 1.1, tailV = 1.2, roll = 0 },
	Collerette = { look = 1.1, lookV = 1, nod = 1.4, tail = 1, tailV = 1, roll = 0.02 },
}

local function lizardLife(l: Life, now: number, seed: number, moving: boolean, temper: Temper)
	local busy = if moving then 1 else 0
	-- respiration (plus rapide en marche)
	local br = math.sin(now * (2.2 + busy * 1.6) + seed)
	setBone(l, "Torse", CFrame.Angles(br * 0.035, 0, busy * math.sin(now * 5 + seed) * temper.roll))
	-- tête : à l'arrêt elle regarde autour (deux fréquences = mouvement peu répétitif), en marche elle suit le pas
	local look = if moving
		then math.sin(now * 3 + seed) * 0.08
		else (
			math.sin(now * 0.55 * temper.lookV + seed) * 0.45
			+ math.sin(now * 1.7 * temper.lookV + seed * 2.1) * 0.12
		) * temper.look
	local nod = if moving then math.sin(now * 6 + seed) * 0.05 else math.sin(now * 0.9 + seed * 1.3) * 0.12 - br * 0.02
	nod *= temper.nod
	local tilt = if moving then 0 else math.sin(now * 0.33 + seed * 0.7) * 0.18
	setBone(l, "Cou", CFrame.Angles(nod * 0.6, look * 0.6, tilt * 0.4))
	setBone(l, "Tete", CFrame.Angles(nod * 0.4, look * 0.4, tilt * 0.6))
	-- queue : onde qui se propage de la base à la pointe
	local amp = (if moving then 0.28 else 0.16) * temper.tail
	local w = (if moving then 5 else 1.5) * temper.tailV
	for k = 1, 3 do
		setBone(l, "Queue" .. k, CFrame.Angles(0, math.sin(now * w - k * 0.8 + seed) * amp, 0))
	end
	-- clignements (parfois double)
	if now >= l.blinkAt then
		l.blinkEnd = now + 0.16
		l.blinkAt = now + (if math.random() < 0.15 then 0.3 else 2 + math.random() * 4)
	end
	local close = 0
	if now < l.blinkEnd then
		close = math.sin(math.pi * (1 - (l.blinkEnd - now) / 0.16))
	end
	setBone(l, "Paupiere.L", CFrame.Angles(0, 0, close * 1.8))
	setBone(l, "Paupiere.R", CFrame.Angles(0, 0, close * 1.8))
end

local function bezier3(p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, t: number): Vector3
	local u = 1 - t
	return p0 * (u * u * u) + p1 * (3 * u * u * t) + p2 * (3 * u * t * t) + p3 * (t * t * t)
end

-- V253 : liste triée des travailleurs d'une base, recalculée seulement quand elle change (ou chaque seconde).
local listesLezards: { [Instance]: { n: number, t: number, liste: { Instance } } } = setmetatable({}, { __mode = "k" }) :: any
-- audit F131 : chaque lézard garde SON couloir. Avant, c'était son rang dans la liste triée : un lézard de plus ou de
-- moins faisait sauter les autres de plusieurs studs sur le côté.
local couloirs: { [Instance]: number } = {}
local function couloirDe(obj: Instance, liste: { Instance }): number
	local deja = couloirs[obj]
	if deja then
		return deja
	end
	local pris: { [number]: boolean } = {}
	for _, o in liste do
		local n = couloirs[o]
		if n then
			pris[n] = true
		end
	end
	local i = 1
	while pris[i] do
		i += 1
	end
	couloirs[obj] = i
	return i
end
local function travailleursTries(workers: Instance, clock: number): { Instance }
	local c = listesLezards[workers]
	local enfants = workers:GetChildren()
	if c and c.n == #enfants and clock - c.t < 1 then
		return c.liste
	end
	table.sort(enfants, function(x, y)
		return x.Name < y.Name
	end)
	listesLezards[workers] = { n = #enfants, t = clock, liste = enfants }
	return enfants
end

local function updateLizards(now: number, camPos: Vector3, frameClock: number)
	for obj, model in lizardVis do
		if not obj.Parent then
			model:Destroy()
			lizardVis[obj] = nil
			lizardState[obj] = nil
			couloirs[obj] = nil
		end
	end
	for _, vue in bases do
		local base, baseIndex = vue.base, vue.index
		local workers = base:FindFirstChild("Travailleurs")
		if not workers then
			continue
		end
		-- CQ V5 : circulation sans chevauchement (purement visuelle, durées serveur inchangées).
		-- Chaque lézard a SA place d'attente devant le réceptacle et devant l'estrade (2 arcs de 5),
		-- l'aller vers la vente emprunte la voie droite, le retour la voie gauche (2 sous-voies chacune).
		local list = travailleursTries(workers, frameClock)
		local o = Layout.Bases[baseIndex]
		local recs = {}
		for _, obj in list do
			local i = couloirDe(obj, list)
			local model = lizardVis[obj]
			if not model then
				local sp = Catalog.Lizards[obj:GetAttribute("Species") :: string]
				if not sp then
					continue
				end
				local m = ModelFactory.lizard(sp :: any, Catalog.rarityColor(sp.rarity))
				m.Parent = folder()
				lizardVis[obj] = m
				model = m
			end
			local m = model :: Model
			local ldist = (o.Position - camPos).Magnitude
			if ldist > LIZARD_FAR then
				m.Parent = nil
				continue
			elseif not m.Parent then
				m.Parent = folder()
			end
			local phase = obj:GetAttribute("Phase") :: string?
			local start = obj:GetAttribute("PhaseStart") :: number? or now
			local dur = math.max(0.1, obj:GetAttribute("PhaseDuration") :: number? or 1)
			local t = math.clamp((now - start) / dur, 0, 1)
			local st = lizardState[obj]
			if not st then
				local id = obj:GetAttribute("Species") :: string
				local dims, spec = Lezards[id], Catalog.Lizards[id]
				st = {
					phase = nil,
					orb = nil,
					back = if dims and m:FindFirstChild("Corps")
						then dims.dos * ModelFactory.LizardScale + 0.5
						else m:GetExtentsSize().Y * ORB_BACK + 0.3,
					temper = TEMPER[if spec then spec.archetype else ""] or CALM,
					lastPos = nil,
					lastT = now,
					speed = 0,
					seed = i * 1.7,
					prochain = 0,
					dernierCf = nil,
				}
				lizardState[obj] = st
			end
			local s = st :: LizardState
			local visible = not s.lastPos or Champ.visible(s.lastPos)
			local pause = not visible
				or ldist > ANIM_FAR
				or not Champ.animee(m, ((s.lastPos or o.Position) - camPos).Magnitude, s.speed < 0.6)
			CreatureAnim.setPaused(m, pause)
			if not visible and now - s.lastT < Champ.HORS_CHAMP then
				continue
			end
			-- V253 : fréquence de mise à jour selon la distance (pleine de près, 20 Hz, puis 8 Hz)
			local dl = ((s.lastPos or o.Position) - camPos).Magnitude
			if visible then
				if frameClock < s.prochain then
					continue
				end
				local hz = if dl <= LOD.LezardProche
					then LOD.LezardPleinHz
					elseif dl <= LOD.LezardMi then LOD.LezardMiHz
					else LOD.LezardLoinHz
				s.prochain = frameClock + 1 / hz - 0.002
			end
			local park = parkSlot(i)
			local localPos: Vector3, localLook: Vector3
			if phase == "Waiting" or phase == nil then
				localPos = park
				localLook = park + Vector3.new(0, 0, 4) -- attend tourné vers le réceptacle
			else
				local toSell = phase == "ToSell"
				local sp = sellPoint(i)
				local p0, p3 = if toSell then park else sp, if toSell then sp else park
				local p1, p2 = p0:Lerp(p3, 1 / 3), p0:Lerp(p3, 2 / 3)
				-- départ échelonné (les lézards lancés ensemble ne roulent pas en convoi superposé)
				local delay = 0
				local tt = math.clamp((t - delay) / (1 - delay), 0, 1)
				local e = tt * tt * (3 - 2 * tt) * 0.35 + tt * 0.65 -- départ et arrivée en douceur
				localPos = bezier3(p0, p1, p2, p3, e)
				localLook = bezier3(p0, p1, p2, p3, math.min(1, e + 0.03))
				if (localLook - localPos).Magnitude < 0.05 then
					localLook = if toSell then Vector3.new(localPos.X, 0, localPos.Z - 1) else Vector3.new(0, 0, park.Z)
				end
			end
			table.insert(
				recs,
				{ m = m, s = s, pos = localPos, look = localLook, phase = phase, i = i, vif = not pause }
			)
		end
		for _, r in recs do
			local m, s, phase = r.m :: Model, r.s :: LizardState, r.phase
			local dtc = math.max(1 / 240, now - s.lastT)
			local localPos = r.pos
			local localLook = r.look
			-- vitesse réelle mesurée (cadence des pattes = déplacement : pas de glissement)
			local dtl = dtc
			local world = o:PointToWorldSpace(Vector3.new(localPos.X, 0, localPos.Z)) + Vector3.new(0, 0.6, 0)
			local inst = if s.lastPos then (world - (s.lastPos :: Vector3)).Magnitude / dtl else 0
			s.speed = s.speed + (math.min(inst, 40) - s.speed) * math.min(1, dtl * 6)
			s.lastPos, s.lastT = world, now
			local animated = CreatureAnim.has(m)
			if phase ~= s.phase then
				if phase == "ToSell" then
					CreatureAnim.oneShot(m, "Recolte")
				elseif s.phase == "ToSell" then
					CreatureAnim.oneShot(m, "Vente")
				end
				s.phase = phase
			end
			local personal = 0.85 + (s.seed % 0.3) -- chaque lézard respire à son rythme
			if s.speed < 0.6 then
				CreatureAnim.loop(m, "Repos", personal)
			elseif phase == "ToSell" then
				CreatureAnim.loop(m, "Transport", math.clamp(s.speed / (5 * STRIDE), 0.5, 2))
			elseif s.speed > 9 then
				CreatureAnim.loop(m, "Course", math.clamp(s.speed / (12 * STRIDE), 0.6, 2))
			else
				CreatureAnim.loop(m, "Marche", math.clamp(s.speed / (5 * STRIDE), 0.5, 2))
			end
			-- orbe porté sur le dos pendant le trajet vers la vente
			if phase == "ToSell" and not s.orb then
				local orb = glassOrb(OR_ORBE, 1.1)
				orb.Parent = m
				s.orb = orb
				s.dernierCf = nil -- V253 : l'orbe sera posée sur le dos dès cette image
			elseif phase ~= "ToSell" and s.orb then
				(s.orb :: BasePart):Destroy()
				s.orb = nil
			end
			local hop = if animated then 0 else math.abs(math.sin(now * 10)) * 0.15
			local lookW = o:PointToWorldSpace(Vector3.new(localLook.X, 0, localLook.Z)) + Vector3.new(0, 0.6, 0)
			-- orientation lissée (max ~300°/s) : les demi-tours se font en pivotant, jamais d'un coup
			local want = lookW - world
			local wantYaw = if want.Magnitude > 0.01 then math.atan2(-want.X, -want.Z) else (s.yaw or 0)
			local yaw = s.yaw or wantYaw
			local dyaw = (wantYaw - yaw + math.pi) % (2 * math.pi) - math.pi
			local maxStep = math.rad(300) * dtl
			yaw += math.clamp(dyaw, -maxStep, maxStep)
			s.yaw = yaw
			local cf = CFrame.new(world + Vector3.new(0, hop, 0)) * CFrame.Angles(0, yaw, 0)
			local proche = (world - camPos).Magnitude
			if s.speed < 0.6 and proche <= LOD.LezardProche then
				-- à l'arrêt : léger balancement du corps (la tête fait l'essentiel, voir lizardLife) ; de près seulement
				cf *= CFrame.Angles(0, math.sin(now * 0.7 + s.seed) * 0.08, 0)
			end
			-- V253 : un lézard immobile (attente au réceptacle) n'est plus déplacé à chaque image
			local avant = s.dernierCf
			local bouge = not avant
				or (avant.Position - cf.Position).Magnitude > 0.002
				or avant.LookVector:Dot(cf.LookVector) < 0.99999
			if bouge then
				m:PivotTo(cf)
				s.dernierCf = cf
			end
			if r.vif and proche < LOD.LezardVie then -- détails (regard, paupières) invisibles de plus loin
				if s.life == nil then
					s.life = lifeOf(m) or false
				end
				if s.life then
					lizardLife(s.life :: Life, now, s.seed, s.speed >= 0.6, s.temper)
				end
			end
			if s.orb and bouge then
				-- CQ V4 : posée sur le dos (la boîte englobante inclut crêtes et épines)
				(s.orb :: BasePart).CFrame = cf * CFrame.new(0, s.back, 0.35)
			end
		end
	end
end

local function updateBases(dt: number, now: number, camPos: Vector3)
	-- Tornade magique : évolue à chaque Rebirth (VortexFx + Shared/Config/VortexStages)
	VortexFx.update(dt, now, camPos, Visuals.Settings.reducedEffects)
	-- vibration des œufs rares (sauvages ou portés)
	if not Visuals.Settings.reducedEffects then
		for _, d in CollectionService:GetTagged("OeufRare") do
			if d:IsA("BasePart") and d.Anchored then
				local k = (d:GetAttribute("Shake") :: number) * 0.01
				-- audit F130 : autour de sa pose de repos. Les rotations s'ajoutaient : au bout de quelques minutes, l'œuf
				-- penchait de 20 à 60 degrés. Une autre position = le serveur l'a déplacé
				local repos = d:GetAttribute("PoseRepos") :: CFrame?
				if not repos or (repos.Position - d.Position).Magnitude > 0.05 then
					repos = d.CFrame
					d:SetAttribute("PoseRepos", repos)
				end
				d.CFrame = (repos :: CFrame) * CFrame.Angles(math.sin(now * 30) * k, 0, math.cos(now * 27) * k)
			end
		end
	end
end

function Visuals.start()
	local acc = 0
	RunService.RenderStepped:Connect(function(dt)
		local cam = Workspace.CurrentCamera
		if not cam or not Workspace:FindFirstChild("Monde") then
			return
		end
		-- audit F127 : lues une seule fois au démarrage, ces distances ignoraient la qualité choisie par le joueur
		local prof = GraphicsProfile.get()
		FAR_DISTANCE, ANIM_FAR = prof.creatureFar, prof.animFar
		LIZARD_FAR = math.min(FAR_DISTANCE, 180)
		local now = Workspace:GetServerTimeNow()
		local clock = os.clock()
		Champ.image(clock)
		releverBases(clock)
		updateDragons(now, cam.CFrame.Position, clock)
		updateLizards(now, cam.CFrame.Position, clock)
		acc += dt
		if acc > 0.05 then
			updateBases(acc, now, cam.CFrame.Position)
			acc = 0
		end
	end)
end

return Visuals
