--!strict
-- Refonte V2, phase 1 : surveillance serveur des déplacements (voir Shared/Logic/MoveCheck).
-- §0.4 : contrôle 3D (vitesse horizontale et montée), limites de vol publiées par le serveur.
-- Aucune sanction : les signalements sont écrits dans la sortie serveur et comptés dans un attribut du joueur
-- (« MouvementSignalements ») pour l'administration. Seul le gain d'une action impossible est refusé (EggService).

local Players = game:GetService("Players")

local MoveCheck = require(game.ReplicatedStorage.Shared.Logic.MoveCheck)
local Vol = require(game.ReplicatedStorage.Shared.Config.Vol)

local MoveWatchService = {}

local SAMPLE_SECONDS = 0.5

type Watch = { tracker: MoveCheck.Tracker, last: Vector3?, lastAt: number }
local watches: { [Player]: Watch } = {}

-- Journal limité (les 50 derniers événements), consultable en Studio et par l'administration.
MoveWatchService.Journal = {} :: { string }

function MoveWatchService.report(player: Player, kind: string, detail: string)
	local line = `{os.date("!%H:%M:%S")} {player.UserId} {kind} : {detail}`
	table.insert(MoveWatchService.Journal, line)
	if #MoveWatchService.Journal > 50 then
		table.remove(MoveWatchService.Journal, 1)
	end
	local n = tonumber(player:GetAttribute("MouvementSignalements")) or 0
	player:SetAttribute("MouvementSignalements", n + 1)
	warn("[MoveWatch] " .. line)
end

-- Après une téléportation voulue par le jeu : on repart de la nouvelle position sans rien mesurer.
function MoveWatchService.resetPosition(player: Player)
	local w = watches[player]
	if w then
		w.last = nil
	end
end

local function sample(player: Player, w: Watch)
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local now = os.clock()
	if not root or not hum or hum.Health <= 0 or hum.Sit then
		w.last = nil
		return
	end
	local pos = root.Position
	if w.last then
		local d = Vector3.new(pos.X - w.last.X, 0, pos.Z - w.last.Z).Magnitude
		local up = pos.Y - w.last.Y
		-- §0.4 : à dos de dragon capable de voler, limites de vol données par le serveur (attributs) ; sinon, à pied
		local maxH, maxClimb = hum.WalkSpeed, 0
		local elan, montee = player:GetAttribute("VolElan"), player:GetAttribute("VolMontee")
		if player:GetAttribute("VolPermis") == true and type(elan) == "number" and type(montee) == "number" then
			maxH = math.max(maxH, elan)
			maxClimb = math.max(montee, Vol.ImpulsionDecollage)
		end
		local verdict = MoveCheck.judgeStep3D(d, up, now - w.lastAt, maxH, maxClimb)
		if MoveCheck.feed(w.tracker, verdict) then
			MoveWatchService.report(
				player,
				"vitesse anormale",
				string.format(
					"%.0f studs/s (montée %.0f) pour %.0f autorisés (montée %.0f)",
					d / (now - w.lastAt),
					up / (now - w.lastAt),
					MoveCheck.allowedSpeed(maxH),
					MoveCheck.allowedUp(maxClimb)
				)
			)
		end
	end
	w.last, w.lastAt = pos, now
end

function MoveWatchService.start()
	Players.PlayerAdded:Connect(function(player)
		watches[player] = { tracker = MoveCheck.newTracker(), last = nil, lastAt = 0 }
		player.CharacterAdded:Connect(function()
			MoveWatchService.resetPosition(player)
		end)
	end)
	for _, player in Players:GetPlayers() do
		watches[player] = watches[player] or { tracker = MoveCheck.newTracker(), last = nil, lastAt = 0 }
	end
	Players.PlayerRemoving:Connect(function(player)
		watches[player] = nil
	end)
	task.spawn(function()
		while true do
			task.wait(SAMPLE_SECONDS)
			for player, w in watches do
				sample(player, w)
			end
		end
	end)
end

return MoveWatchService
