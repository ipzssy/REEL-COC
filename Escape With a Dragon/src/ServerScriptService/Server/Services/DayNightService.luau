--!strict
-- Jour (5 min) / Nuit (1 min). Le cycle dérive de l'heure serveur : le client calcule lui-même le compte à rebours.
-- Nuit : barrière fermée à l'ENTRÉE de la zone sauvage. Les joueurs déjà dedans peuvent toujours sortir ;
-- ceux sans œuf sont ramenés chez eux après le délai de grâce ; un porteur d'œuf doit finir sa course à pied.
-- Téléportations ACCUEIL / SAUVAGE (refusées pendant le transport d'un œuf ou une poursuite).

local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")

local Shared = game.ReplicatedStorage.Shared
local GameConfig = require(Shared.Config.GameConfig)
local Layout = require(Shared.Config.Layout)
local DayNight = require(Shared.Logic.DayNight)
local Session = require(script.Parent.Session)
local Guard = require(script.Parent.Guard)
local BaseService = require(script.Parent.BaseService)
local WorldBuilder = require(script.Parent.Parent.World.WorldBuilder)

local DayNightService = {}
DayNightService.Changed = Instance.new("BindableEvent") -- (isNight: boolean)
DayNightService.IsNight = false
local nuitDepuis = 0 -- os.clock() de la dernière tombée de la nuit

local function rootOf(player: Player): BasePart?
	local c = player.Character
	return c and c:FindFirstChild("HumanoidRootPart") :: BasePart?
end

local function inWild(player: Player): boolean
	local r = rootOf(player)
	return r ~= nil and Layout.biomeAt(r.Position) > 0
end

local function sendHome(player: Player)
	local v = Session.Volatile[player]
	if v and player.Character then
		-- pendant le premier vol d'œuf, on revient tourné vers la sortie (audit F1)
		player.Character:PivotTo(BaseService.homeCFrame(v.baseIndex, Session.introNuit(player)))
	end
end

local function applyLighting(night: boolean)
	local dn = GameConfig.DayNight
	TweenService:Create(Lighting, TweenInfo.new(6), {
		ClockTime = if night then dn.NightClockTime else dn.DayClockTime,
		Brightness = if night then 1 else 1.8, -- CQ V4 : 2,2 brûlait les surfaces claires (pavés, zones)
		-- CQ V5 : nuit « clair de lune » plus lisible (dragons sombres qui se fondaient dans le décor)
		Ambient = if night then Color3.fromRGB(80, 72, 135) else Color3.fromRGB(95, 95, 110),
		OutdoorAmbient = if night then Color3.fromRGB(115, 110, 170) else Color3.fromRGB(120, 120, 140),
	}):Play()
	local barrier = WorldBuilder.Barrier
	if barrier then
		for _, b in barrier:GetChildren() do
			if b:IsA("Beam") then
				b.Enabled = night -- rideau de lumière (World/Rideau)
			end
		end
	end
end

-- ouverture : le serveur démarre. Lot 24 (F440) : un joueur qui arrivait vers la fin de la nuit lisait « La nuit tombe » une
-- seconde avant le lever du jour. On annonce un changement, pas l'état trouvé en arrivant (l'horloge le montre déjà).
local function onPhase(night: boolean, ouverture: boolean)
	DayNightService.IsNight = night
	applyLighting(night)
	if night then
		nuitDepuis = os.clock()
		for _, p in Players:GetPlayers() do
			local v = Session.Volatile[p]
			if v then
				v.inWildAtNightfall = inWild(p)
				if v.inWildAtNightfall and not Session.introNuit(p) then
					Session.notify(
						p,
						"Warning",
						if v.carryingEgg -- jamais renvoyé avec son œuf : s'arrêter pour attendre le retour, c'était le perdre
							then "La nuit tombe ! Continue à courir : ramène ton œuf au village."
							else `La nuit tombe ! Retour automatique dans {GameConfig.DayNight.WildEvacuationGraceSeconds} s`
					)
				end
			end
		end
		task.delay(GameConfig.DayNight.WildEvacuationGraceSeconds, function()
			if not DayNightService.IsNight then
				return
			end
			for _, p in Players:GetPlayers() do
				local v = Session.Volatile[p]
				if v and inWild(p) and not v.carryingEgg and not Session.introNuit(p) then
					sendHome(p)
				end
			end
		end)
	end
	for _, p in Players:GetPlayers() do
		-- audit F6 : la zone reste ouverte au débutant pour son premier œuf : ne pas lui annoncer le contraire
		if not ouverture and not Session.introNuit(p) then
			if night then
				Session.notify(p, "Night", "NUIT : production ×2, incubation accélérée, zone sauvage fermée")
			else
				Session.notify(p, "Day", "JOUR : la zone sauvage est ouverte !")
			end
		end
	end
	DayNightService.Changed:Fire(night)
end

function DayNightService.start()
	local dn = GameConfig.DayNight
	local last: boolean? = nil
	task.spawn(function()
		while true do
			-- Admin (phase 9, monde.cycle) : jour ou nuit imposé, « auto » rend la main au cycle normal
			local s = DayNight.forced(
				DayNight.state(os.time(), dn.CycleSeconds, dn.DaySeconds),
				game.ReplicatedStorage:GetAttribute("AdminCycle")
			)
			if s.isNight ~= last then
				local ouverture = last == nil
				last = s.isNight
				onPhase(s.isNight, ouverture)
			end
			-- Barrière à sens unique : la nuit, quiconque ENTRE dans la zone sauvage est renvoyé.
			if s.isNight then
				for _, p in Players:GetPlayers() do
					local v = Session.Volatile[p]
					if v and not v.inWildAtNightfall and inWild(p) and not Session.introNuit(p) then
						sendHome(p)
						Session.notify(p, "Warning", "La zone sauvage est fermée la nuit")
					elseif v and v.inWildAtNightfall and not inWild(p) then
						v.inWildAtNightfall = false
					elseif
						v
						and not v.carryingEgg
						and inWild(p)
						and not Session.introNuit(p)
						and os.clock() - nuitDepuis > GameConfig.DayNight.WildEvacuationGraceSeconds + 1
						and os.clock() - v.stunnedUntil > 10 -- d'abord le temps de reprendre l'œuf tombé
					then
						sendHome(p) -- audit F121 : porteur d'œuf rattrapé après le délai : il restait dehors toute la nuit
					end
				end
			end
			task.wait(0.5)
		end
	end)

	Guard.on("Teleport", { { kind = "string", oneOf = { "Home", "Wild" } } }, function(player, where: string)
		local v = Session.Volatile[player]
		if not v or not player.Character then
			return
		end
		if player:GetAttribute("EnDuel") then -- audit F38 : jamais hors de l'arène au milieu d'un duel
			Session.notify(player, "Error", "Termine d'abord ton duel")
			return
		end
		if v.carryingEgg or v.chasedBy then
			Session.notify(player, "Error", "Impossible pendant le transport d'un œuf")
			return
		end
		if where == "Home" then
			sendHome(player)
		elseif DayNightService.IsNight and not Session.introNuit(player) then
			Session.notify(player, "Error", "La zone sauvage est fermée la nuit")
		else
			player.Character:PivotTo(Layout.WildSpawn) -- audit F69 : face à l'arche (avant : dos à la zone sauvage)
		end
	end, { Count = 2, Window = 2 })
end

return DayNightService
