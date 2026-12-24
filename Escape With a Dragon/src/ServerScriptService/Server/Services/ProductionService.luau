--!strict
-- Production d'orbes en VOLS GROUPÉS (2026-12-17, PROVISOIRE) : l'habitat de chaque dragon placé produit les orbes
-- au même rythme qu'avant (une par durée d'« aller-retour », jour/nuit compris), le dragon les emporte par lots au
-- collecteur. Le serveur gère uniquement les minuteries et l'économie ; le vol est animé côté client
-- (Controllers/Visuals) à partir des attributs du perchoir (aucune réplication de CFrame par image).

local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")

local Shared = game.ReplicatedStorage.Shared
local GameConfig = require(Shared.Config.GameConfig)
local Layout = require(Shared.Config.Layout)
local Catalog = require(Shared.Catalog)
local Economy = require(Shared.Logic.Economy)
local Neon = require(Shared.Util.Neon)
local DayNight = require(Shared.Logic.DayNight)
local MutationStats = require(Shared.Logic.MutationStats)
local VolsGroupes = require(Shared.Logic.VolsGroupes)
local PremiereExperience = require(Shared.Logic.PremiereExperience)
local ProductionMonture = require(Shared.Logic.ProductionMonture)
local TrajectoireVol = require(Shared.Logic.TrajectoireVol)
local HabitatsVol = require(Shared.Config.HabitatsVol)
local Session = require(script.Parent.Session)
local Guard = require(script.Parent.Guard)
local DataService = require(script.Parent.DataService)
local BaseService = require(script.Parent.BaseService)
local WorldBuilder = require(script.Parent.Parent.World.WorldBuilder)

local ProductionService = {}

ProductionService.ORB_COLORS = {
	Feu = Color3.fromRGB(255, 110, 40),
	Glace = Color3.fromRGB(140, 220, 255),
	Electricite = Color3.fromRGB(255, 240, 70),
	Nature = Color3.fromRGB(110, 230, 90),
	Eau = Color3.fromRGB(60, 150, 255),
	Terre = Color3.fromRGB(190, 140, 80),
	Vent = Color3.fromRGB(200, 255, 230),
	Lumiere = Color3.fromRGB(255, 250, 200),
	Tenebres = Color3.fromRGB(110, 40, 160),
	Cristal = Color3.fromRGB(230, 140, 255),
	Cosmos = Color3.fromRGB(90, 70, 255),
	Neant = Color3.fromRGB(30, 20, 40),
	Poison = Color3.fromRGB(150, 255, 60),
	Metal = Color3.fromRGB(190, 200, 210),
	-- Lot 25 (F486) : le vrai or du jeu. L'ambre du lot 23 compensait un néon trop jaune, corrigé depuis à la source (Util/Neon) :
	-- les orbes sortaient orange
	Or = Color3.fromRGB(255, 196, 62),
}

function ProductionService.isNight(): boolean
	local dn = GameConfig.DayNight
	return DayNight.forced(
		DayNight.state(os.time(), dn.CycleSeconds, dn.DaySeconds),
		game.ReplicatedStorage:GetAttribute("AdminCycle")
	).isNight
end

-- Valeur brute d'une orbe (hors multiplicateurs de vente/Rebirth/amis appliqués à la vente).
function ProductionService.orbValue(dragon: { [string]: any }): number
	local species = Catalog.Dragons[dragon.species]
	local size = Catalog.Sizes[dragon.size]
	local mutation = Catalog.Mutations[dragon.mutation]
	return Economy.orbValue({
		species = dragon.species,
		level = dragon.level,
		sizeMult = size and size.powerMult or 1,
		mutation = dragon.mutation,
		power = MutationStats.power(dragon.power or 0, mutation),
	}, {
		rarityMult = Catalog.Rarities[species.rarity].productionMult,
		mutationMult = mutation and mutation.mult or 1,
		baseProduction = species.baseStats.baseProduction,
		sellUpgradeLevel = 0,
		sellPerLevel = 0,
		rebirths = 0,
		rebirthPerLevel = 0,
		friendBonus = 0,
		boostMult = 1,
		indexBonus = 0,
	})
end

-- Vitesse de vol avec l'amélioration individuelle « Vitesse de vol » (phase 6).
function ProductionService.flightSpeed(dragon: { [string]: any }): number
	local species = Catalog.Dragons[dragon.species]
	return Economy.dragonSpeed(
		MutationStats.speed(species.baseStats.speed, Catalog.Mutations[dragon.mutation]),
		dragon.speedLevel or 0,
		GameConfig.DragonUpgrades.Speed.PerLevel
	)
end

-- Durée de production d'UNE orbe (l'ancienne durée d'aller-retour, inchangée : le taux ne bouge pas).
function ProductionService.tripDuration(dragon: { [string]: any }): number
	local species = Catalog.Dragons[dragon.species]
	local p = GameConfig.Production
	return Economy.tripSeconds(
		species.baseStats.tripSeconds,
		ProductionService.flightSpeed(dragon),
		p.ReferenceSpeed,
		ProductionService.isNight(),
		GameConfig.DayNight.NightProductionMult
	)
end

-- Taux théorique (orbes/s, valeur moyenne) utilisé par la progression hors connexion.
function ProductionService.rates(profile: { [string]: any }): (number, number)
	local perSecond, valueSum = 0, 0
	local uidM = ProductionMonture.uid(profile.dragons, nil) -- V324 corrections : monture choisie, rythme réduit
	for uid, d in profile.dragons do
		local poids = if d.slot and d.slot <= profile.productionSlots
			then 1
			elseif uid == uidM then GameConfig.Production.MontureRatio
			else 0
		if poids > 0 then
			local species = Catalog.Dragons[d.species]
			local dur = Economy.tripSeconds(
				species.baseStats.tripSeconds,
				ProductionService.flightSpeed(d),
				GameConfig.Production.ReferenceSpeed,
				false,
				1
			)
			perSecond += poids / dur
			valueSum += poids * ProductionService.orbValue(d) / dur
		end
	end
	return perSecond, if perSecond > 0 then valueSum / perSecond else 0
end

local function orbFolder(base: WorldBuilder.BaseRefs): Folder
	local f = base.model:FindFirstChild("Orbes") :: Folder?
	if not f then
		local nf = Instance.new("Folder")
		nf.Name = "Orbes"
		nf.Parent = base.model
		return nf
	end
	return f
end

local function makeOrb(color: Color3, size: number): Part
	local orb = Instance.new("Part")
	orb.Name = "Orbe"
	orb.Shape = Enum.PartType.Ball
	orb.Size = Vector3.one * size
	-- CQ V4 : coque teintée + cœur lumineux (une sphère Neon pleine éblouissait sous le bloom). Lot 23 : coque lisse
	-- et non plus en verre, qui mêlait sa couleur à l'eau du bassin (or sur bleu = marron) ; cœur élargi (0,42 avant)
	orb.Material = Enum.Material.SmoothPlastic
	orb.Transparency = 0.3
	orb.Color = color
	orb.Anchored = true
	orb.CanCollide = false
	orb.CanQuery = false
	orb.CanTouch = false
	orb.CastShadow = false
	local core = Instance.new("Part")
	core.Name = "Coeur"
	core.Shape = Enum.PartType.Ball
	core.Size = Vector3.one * size * 0.93 -- Lot 25 : à 0,85, la coque dessinait un large anneau olive autour du cœur
	core.Material = Enum.Material.Neon
	-- couleur d'élément lisible, pas de blanc saturé. Lot 24 (F441) : corrigée pour le néon (l'or virait au jaune citron).
	-- Lot 25 (F486) : la coque arrête une partie de la lumière du cœur
	core.Color = Neon.pour(color:Lerp(Color3.new(1, 1, 1), 0.08), nil, 0.7)
	core.Anchored = false
	core.Massless = true
	core.CanCollide = false
	core.CanQuery = false
	core.CanTouch = false
	core.CastShadow = false
	core.CFrame = orb.CFrame
	-- Lot 23 : Weld au lieu de WeldConstraint. L'orbe est placée avant d'entrer dans le monde, où une WeldConstraint
	-- n'emporte rien : le cœur restait à l'origine du monde, l'orbe paraissait éteinte. Une Weld le ramène au centre.
	local w = Instance.new("Weld")
	w.Part0, w.Part1 = orb, core
	w.Parent = core
	core.Parent = orb
	return orb
end
ProductionService.makeOrb = makeOrb

-- Empilement visuel des orbes en attente dans le collecteur (max 24 instances par base).
function ProductionService.refreshCollector(player: Player)
	local base, profile = BaseService.baseOf(player), Session.profile(player)
	if not base or not profile then
		return
	end
	local folder = orbFolder(base)
	local want = math.min(profile.collector, 24)
	local have = folder:GetChildren()
	for i = #have, want + 1, -1 do
		have[i]:Destroy()
	end
	for i = #have + 1, want do
		local col = ((i - 1) % 6) - 2.5
		local row = ((i - 1) // 6) % 2
		local layer = (i - 1) // 12
		local orb = makeOrb(ProductionService.ORB_COLORS.Or, 1.25)
		orb.CFrame = base.collector.CFrame * CFrame.new(col * 1.7, 1.15 + layer * 1.25, (row - 0.5) * 2.4)
		orb.Parent = folder
	end
	base.collector:SetAttribute("Count", profile.collector)
end

-- ===== Vols groupés (2026-12-17, PROVISOIRE : Shared/Config/HabitatsVol, Shared/Logic/VolsGroupes) =====
-- L'habitat produit les orbes une à une (même minuterie qu'avant), le dragon les emporte par lots.
-- Attributs publiés sur le perchoir (aucune CFrame répliquée ; le client anime tout à partir d'eux) :
--   DragonSpecies, Mutation · VolDebut, VolDuree, VolArrivee (heure serveur et durées du dernier vol ; la position
--   se recalcule à tout instant, un client arrivé en retard reprend à la bonne phase) · OrbesHabitat (orbes prêtes
--   autour de l'habitat) · OrbesPortees (lot emporté) · Waiting (bloqué : collecteur ou habitat plein).

local function versV3(p: Vector3): TrajectoireVol.V3
	return TrajectoireVol.v(p.X, p.Y, p.Z)
end

-- Perchoir (lit de l'habitat) en repère local de base : même convention que le client (dessus du lit + 1).
function ProductionService.perchoirLocal(slot: number): TrajectoireVol.V3
	local h = HabitatsVol.habitat(slot)
	return TrajectoireVol.v(h.x, h.sol + 1, h.z)
end

-- Longueurs (aller complet par le vortex extérieur, retour) de chaque habitat : ne dépendent que de la géométrie.
-- V318 : l'aller passe par la queue du vortex derrière la base (même calcul que le client, variante médiane).
local longueurs: { [number]: { number } } = {}
local function longueursVol(slot: number): (number, number)
	local l = longueurs[slot]
	if not l then
		local perchoir = ProductionService.perchoirLocal(slot)
		-- même place de dépôt que le client (Visuals : placesDepot, V248) : durée exacte du trajet dessiné
		local places =
			TrajectoireVol.placesDepot(HabitatsVol.Habitats, versV3(Layout.Local.Collector), HabitatsVol.Depots)
		local a, r = TrajectoireVol.longueurs(
			perchoir,
			versV3(Layout.Local.Collector),
			HabitatsVol.habitat(slot).sortie,
			HabitatsVol.Vol,
			places[slot],
			versV3(Layout.Local.QueueVortex)
		)
		l = { a, r }
		longueurs[slot] = l
	end
	return l[1], l[2]
end

-- Durées d'un vol de ce dragon depuis cet habitat : (durée totale, arrivée au-dessus du collecteur).
function ProductionService.flightTimes(dragon: { [string]: any }, slot: number): (number, number)
	local cfg = HabitatsVol.Vol
	local la, lr = longueursVol(slot)
	local vit = ProductionService.flightSpeed(dragon)
	local aller = TrajectoireVol.dureeAller(la, vit, cfg, cfg.AllerVortexMin, cfg.AllerVortexMax)
	local retour = TrajectoireVol.dureeAller(lr, vit, cfg, cfg.RetourMin, cfg.RetourMax)
	return TrajectoireVol.duree(aller, cfg, retour, true)
end

type Suivi = { etat: VolsGroupes.Etat, slot: number, valeur: number, accelere: boolean? }
local suivis: { [Player]: { [string]: Suivi } } = {}

-- Première expérience (V253, PROVISOIRE : GameConfig.PremiereExperience, Shared/Logic/PremiereExperience) : le dragon
-- de départ d'un NOUVEAU profil attend le joueur (accueil, caresse) puis part avec un 1er lot avancé, une seule fois.
local premieres: { [Player]: PremiereExperience.Etat } = {}
local function premiereDe(player: Player, now: number): PremiereExperience.Etat?
	local pe = premieres[player]
	local uid = BaseService.Nouveaux[player]
	if not pe and uid then
		pe = PremiereExperience.nouvelle(uid, now, GameConfig.PremiereExperience)
		premieres[player] = pe
	end
	return pe
end

-- Crédite des orbes au collecteur (dépôt d'un lot, ou orbes rendues quand un dragon quitte son habitat).
local function crediter(player: Player, profile: { [string]: any }, n: number, valeur: number)
	if n <= 0 then
		return
	end
	profile.collector += n
	profile.collectorValue += valeur * n
	for _ = 1, n do
		Session.fact(player, "orb_produced")
	end
end

local function publier(slot: BasePart, nom: string, valeur: any)
	if slot:GetAttribute(nom) ~= valeur then
		slot:SetAttribute(nom, valeur)
	end
end

-- V324 corrections : fraction d'orbe accumulée par la monture (production réduite, Shared/Logic/ProductionMonture)
type FractionMonture = { uid: string, f: number }
local fractionsMonture: { [Player]: FractionMonture } = {}
local dernierTick = 0

local function tick()
	local now = Workspace:GetServerTimeNow()
	local dt = if dernierTick > 0 then math.clamp(now - dernierTick, 0, 2) else 0
	dernierTick = now
	local cfg = HabitatsVol.Production
	Session.forEach(function(player, profile, v)
		local base = BaseService.baseOf(player)
		if not base then
			return
		end
		local mine = suivis[player]
		if not mine then
			mine = {}
			suivis[player] = mine
		end
		local plein = profile.collector >= GameConfig.Production.MaxOrbsWaitingInCollector
		local depose = false
		local active = {}
		for uid, d in profile.dragons do
			local slot = d.slot and d.slot <= profile.productionSlots and base.slots[d.slot]
			if not slot then
				continue -- pas placé (ou habitat inexistant : MaxProductionSlots > nombre d'habitats construits)
			end
			active[uid] = true
			local s: Suivi? = mine[uid]
			if s and s.slot ~= d.slot then
				-- déplacé vers un autre habitat : rien n'est perdu, le vol en cours est abandonné
				crediter(player, profile, VolsGroupes.vider(s.etat), s.valeur)
				depose = true
				s = nil
			end
			local dureeNormale = ProductionService.tripDuration(d)
			local pe = if not s then premiereDe(player, now) else nil
			if pe and pe.uid == uid then
				if not PremiereExperience.liberee(pe, now) then
					-- il attend son joueur, posé sur son lit : dessiné par les clients, aucune orbe produite
					publier(slot, "Mutation", d.mutation)
					publier(slot, "DragonDepart", d.depart == true) -- V324 : apparence exclusive du dragon de départ
					publier(slot, "DragonSpecies", d.species)
					publier(slot, "OrbesHabitat", 0)
					publier(slot, "OrbesPortees", 0)
					publier(slot, "Waiting", false)
					continue
				end
				premieres[player] = nil
				BaseService.Nouveaux[player] = nil -- une seule fois par profil
				local premier: Suivi = {
					etat = VolsGroupes.nouveau(
						now,
						PremiereExperience.dureeOrbe(true, true, dureeNormale, GameConfig.PremiereExperience),
						cfg.ReposMin
					),
					slot = d.slot,
					valeur = 0,
					accelere = true,
				}
				s = premier
				mine[uid] = premier
			end
			if not s then
				s = {
					etat = VolsGroupes.nouveau(now, dureeNormale, cfg.ReposMin),
					slot = d.slot,
					valeur = 0,
				}
				mine[uid] = s
			end
			local suivi = s :: Suivi
			local dureeOrbe = PremiereExperience.dureeOrbe(
				suivi.accelere == true,
				suivi.etat.premier,
				dureeNormale,
				GameConfig.PremiereExperience
			)
			suivi.valeur = ProductionService.orbValue(d)
			local volDuree, volArrivee = ProductionService.flightTimes(d, d.slot)
			local e = suivi.etat
			local _, deposees = VolsGroupes.avancer(e, now, {
				dureeOrbe = dureeOrbe,
				volDuree = volDuree,
				volArrivee = volArrivee,
				depot = HabitatsVol.Vol.Depot,
				collecteurPlein = plein,
			}, cfg)
			if suivi.accelere and not e.premier then
				-- 1er lot parti : l'orbe suivante reprend la durée normale (aucune orbe avancée de plus)
				suivi.accelere = nil
				e.prodDuree = dureeNormale
			end
			if deposees > 0 then
				crediter(player, profile, deposees, suivi.valeur)
				depose = true
				plein = profile.collector >= GameConfig.Production.MaxOrbsWaitingInCollector
			end
			publier(slot, "Mutation", d.mutation) -- immédiat après une fiole ou une fusion (phase 7)
			publier(slot, "DragonDepart", d.depart == true) -- V324 : apparence exclusive du dragon de départ
			publier(slot, "DragonSpecies", d.species)
			if e.volDebut > 0 then
				publier(slot, "VolDuree", e.volDuree)
				publier(slot, "VolArrivee", e.volArrivee)
				publier(slot, "VolDebut", e.volDebut) -- en dernier : le client lit un vol complet
			end
			publier(slot, "OrbesHabitat", e.enAttente)
			publier(slot, "OrbesPortees", e.portees)
			publier(slot, "Waiting", e.attend)
		end
		-- V324 corrections : la monture produit à rythme réduit, crédité directement (aucune orbe en vol, aucun double)
		local monteUid = if v and v.mount then v.mount.uid else nil
		local uidM = ProductionMonture.uid(profile.dragons, monteUid)
		local fm = fractionsMonture[player]
		if uidM then
			local etatM: FractionMonture = if fm and fm.uid == uidM then fm else { uid = uidM, f = 0 }
			fractionsMonture[player] = etatM
			local d = profile.dragons[uidM]
			local n
			n, etatM.f = ProductionMonture.avancer(
				etatM.f,
				dt,
				ProductionService.tripDuration(d),
				GameConfig.Production.MontureRatio,
				profile.collector >= GameConfig.Production.MaxOrbsWaitingInCollector
			)
			if n > 0 then
				crediter(player, profile, n, ProductionService.orbValue(d))
				depose = true
			end
		elseif fm then
			fractionsMonture[player] = nil
		end
		for uid, s in mine do
			if not active[uid] then
				-- dragon retiré, vendu ou fusionné : ses orbes en attente ou en vol sont livrées
				crediter(player, profile, VolsGroupes.vider(s.etat), s.valeur)
				depose = depose or s.valeur > 0
				mine[uid] = nil
			end
		end
		if depose then
			ProductionService.refreshCollector(player)
		end
		for i, slot in base.slots do
			local occupied = false
			for _, d in profile.dragons do
				if d.slot == i then
					occupied = true
					break
				end
			end
			if not occupied and slot:GetAttribute("DragonSpecies") then
				for _, nom in
					{
						"DragonSpecies",
						"DragonDepart",
						"VolDebut",
						"VolDuree",
						"VolArrivee",
						"OrbesHabitat",
						"OrbesPortees",
					}
				do
					slot:SetAttribute(nom, nil)
				end
				slot:SetAttribute("Waiting", false)
			end
		end
	end)
end

function ProductionService.start()
	-- Orbes encore à l'habitat ou en vol : créditées AVANT la sauvegarde finale (DataService.Releasing est déclenché
	-- juste avant DataService.save, contrairement à PlayerRemoving dont l'ordre n'est pas garanti).
	DataService.Releasing.Event:Connect(function(p: Player, profile: { [string]: any })
		local mine = suivis[p]
		if mine then
			for _, s in mine do
				local n = VolsGroupes.vider(s.etat)
				if n > 0 then
					profile.collector += n
					profile.collectorValue += s.valeur * n
				end
			end
		end
		suivis[p] = nil
	end)
	Players.PlayerRemoving:Connect(function(p)
		-- profil encore là : Releasing (ci-dessus) va créditer les orbes en attente et en vol, puis vider ce suivi. Vidé ici,
		-- elles étaient perdues quand cet écouteur passait avant celui de DataService.
		if not DataService.Profiles[p] then
			suivis[p] = nil
		end
		premieres[p] = nil
		fractionsMonture[p] = nil
	end)
	-- « vue » : l'accueil du dragon (client, Controllers/Bienvenue) est fini ou sauté, une fois par profil ;
	-- « caresse » : le joueur a caressé un de ses dragons (invite locale « Caresser »). Aucun effet économique :
	-- seulement l'heure de départ du 1er lot (jamais plus tard que prévu) et la validation du conseil.
	Guard.on("Bienvenue", { { kind = "string", oneOf = { "vue", "caresse" } } }, function(player, action: string)
		local profile = Session.profile(player)
		if not profile then
			return
		end
		local now = Workspace:GetServerTimeNow()
		local pe = premiereDe(player, now)
		if action == "vue" then
			if type(profile.assistance) == "table" and type(profile.assistance.done) == "table" then
				profile.assistance.done.bienvenue = true
			end
			if pe then
				PremiereExperience.bienvenue(pe, now, GameConfig.PremiereExperience)
			end
			Session.sync(player)
		else
			if pe then
				PremiereExperience.caresse(pe, now, GameConfig.PremiereExperience)
			end
			Session.fact(player, "dragon_caresse")
		end
	end, { Count = 3, Window = 2 })
	task.spawn(function()
		while true do
			task.wait(0.25)
			xpcall(tick, function(err)
				warn("[Production]", err)
			end)
		end
	end)
end

return ProductionService
