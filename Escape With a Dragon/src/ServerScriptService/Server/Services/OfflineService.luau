--!strict
-- Progression hors connexion : calcul mathématique à partir de l'horodatage SERVEUR sauvegardé.
-- Appliqué une seule fois par chargement (lastSeen est remplacé immédiatement : pas de double crédit).

local Shared = game.ReplicatedStorage.Shared
local GameConfig = require(Shared.Config.GameConfig)
local DayNight = require(Shared.Logic.DayNight)
local OfflineProgress = require(Shared.Logic.OfflineProgress)
local Net = require(Shared.Net)
local DataService = require(script.Parent.DataService)
local Session = require(script.Parent.Session)
local ProductionService = require(script.Parent.ProductionService)
local LizardService = require(script.Parent.LizardService)
local HarvestService = require(script.Parent.HarvestService)

local OfflineService = {}

local function effective(a: number, b: number): number
	local dn = GameConfig.DayNight
	return DayNight.effectiveSeconds(a, b, dn.CycleSeconds, dn.DaySeconds, dn.NightProductionMult)
end

local function onLoaded(player: Player, profile: { [string]: any })
	if profile.lastSeen <= 0 then
		profile.lastSeen = os.time()
		return
	end
	-- audit F107 : tant que l'absence n'est pas créditée, aucune sauvegarde n'avance l'heure du dernier départ. Avant, une
	-- sauvegarde périodique (ou un départ) dans cette seconde effaçait tous les gains de l'absence.
	DataService.absenceATraiter[player] = true
	task.wait(1) -- laisse BaseService créer l'état volatil (bonus d'amis)
	if not player.Parent or DataService.enDepart(player) then
		return -- reparti aussitôt : son absence sera créditée à son prochain retour
	end
	DataService.absenceATraiter[player] = nil
	local now = os.time()
	local perSecond, avgValue = ProductionService.rates(profile)
	local r = OfflineProgress.compute({
		lastSeen = profile.lastSeen,
		now = now,
		maxSeconds = GameConfig.Offline.MaxSeconds,
		efficiency = GameConfig.Offline.Efficiency,
		orbsPerSecond = perSecond,
		avgOrbValue = avgValue,
		lizardOrbsPerSecond = LizardService.throughput(profile),
		collectorCapacity = GameConfig.Production.MaxOrbsWaitingInCollector,
		collectorStart = profile.collector,
		effectiveSeconds = effective,
	})
	profile.lastSeen = now
	-- audit F111 : les orbes déjà au collecteur gardent LEUR valeur. Avant, tout partait au prix des dragons posés
	-- aujourd'hui : 0 pièce pour un joueur qui les avait tous retirés. Les anciennes sont vendues en premier ; les
	-- orbes jetées (collecteur plein) ne comptent pas dans leur prix (audit F192).
	local moyenne = if profile.collector > 0 then profile.collectorValue / profile.collector else 0
	local anciennes = math.min(r.orbsSold, profile.collector)
	local restantes = profile.collector - anciennes
	local earned = 0
	if r.orbsSold > 0 then
		local valeur = anciennes * moyenne + (r.orbsSold - anciennes) * avgValue
		earned = HarvestService.sellRaw(player, r.orbsSold, valeur)
	end
	profile.collectorValue = restantes * moyenne + (r.collectorEnd - restantes) * avgValue
	profile.collector = r.collectorEnd
	ProductionService.refreshCollector(player)
	if r.realElapsed >= GameConfig.Offline.MinSecondsForSummary then
		local ready, pending = 0, 0
		for _, e in profile.eggs do
			if e.state == "incubating" then
				if (e.readyAt or 0) <= now then
					ready += 1
				else
					pending += 1
				end
			end
		end
		-- refonte V2 : rien à annoncer (aucun gain, aucun œuf prêt) -> aucun message
		if earned <= 0 and ready == 0 then
			Session.sync(player)
			return
		end
		Net.event("OfflineSummary"):FireClient(player, {
			awaySeconds = r.realElapsed,
			countedSeconds = r.elapsed,
			money = earned,
			orbs = r.orbsProduced,
			orbsSold = r.orbsSold,
			eggsReady = ready,
			eggsPending = pending,
		})
	end
	Session.sync(player)
end

function OfflineService.start()
	DataService.Loaded.Event:Connect(onLoaded)
end

return OfflineService
