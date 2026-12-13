--!strict
-- Tutoriel (phase 8) : relie les faits réels du jeu à la progression pure (Shared/Logic/Tutorial).
-- Le client affiche les étapes ; il ne peut que mettre en pause, reprendre, passer, ou signaler l'ouverture de l'Index.

local Players = game:GetService("Players")

local Shared = game.ReplicatedStorage.Shared
local Layout = require(Shared.Config.Layout)
local Tutorial = require(Shared.Logic.Tutorial)
local DataService = require(script.Parent.DataService)
local Session = require(script.Parent.Session)
local Guard = require(script.Parent.Guard)

local TutorialService = {}

local function compter(t: { [string]: any }, f: ((any) -> boolean)?): number
	local n = 0
	for _, v in t do
		if not f or f(v) then
			n += 1
		end
	end
	return n
end

function TutorialService.facts(p: { [string]: any }, player: Player?): Tutorial.Facts
	local expose = player ~= nil
		and player:GetAttribute("CarryingEgg") == true
		and not player:GetAttribute("EggSecured")
	return {
		placedDragons = compter(p.dragons, function(d)
			return d.slot ~= nil
		end),
		orbsSold = p.stats.soldByHand or 0, -- ventes du joueur : celles des lézards ne comptent pas
		money = p.money,
		lizardUpgrades = p.upgrades.LizardHarvestSpeed or 0,
		lizards = compter(p.lizards),
		eggsSecured = p.stats.eggsSecured or p.stats.eggsStolen or 0,
		incubating = compter(p.eggs, function(e)
			return e.state == "incubating"
		end),
		hatched = p.stats.eggsHatched or 0,
		eggsHeld = compter(p.eggs, function(e)
			return e.state == "inventory"
		end),
		eggExposed = if expose then 1 else 0,
	}
end

-- Sauvegarde d'avant la phase 8 : un joueur qui a déjà sa collection ne refait pas l'apprentissage.
function TutorialService.migrer(p: { [string]: any }): Tutorial.State
	local ancien = compter(p.dragons) >= 2 or p.rebirths > 0 or (p.orbsSold or 0) >= 200
	return Tutorial.new(if ancien then Tutorial.Finished else 1)
end

function TutorialService.fact(player: Player, event: string, amount: number)
	local p = Session.profile(player)
	local t = p and p.tutorial
	if not p or not t or Tutorial.isFinished(t) then
		return
	end
	local n, fait = Tutorial.advance(t, event, amount, TutorialService.facts(p, player))
	p.tutorial = n
	if n.step ~= t.step or n.count ~= t.count then
		Session.sync(player)
	end
	if fait and Tutorial.isFinished(n) then
		Session.notify(player, "Reward", "Tutoriel terminé : le village est à toi !")
	end
end

-- Étape « ramasse 3 orbes » : le lézard du joueur lui laisse les orbes du bassin.
function TutorialService.start()
	Session.onFact = TutorialService.fact
	DataService.Loaded.Event:Connect(function(player: Player, p)
		local t = p.tutorial or TutorialService.migrer(p)
		local f = TutorialService.facts(p)
		p.tutorial = Tutorial.sansOeuf(Tutorial.catchUp(t, f), f)
		p.tutorialStep = nil -- ancien compteur, jamais affiché
		Session.sync(player)
	end)
	Guard.on(
		"Tutorial",
		{ { kind = "string", oneOf = { "pause", "resume", "skip" } } },
		function(player, action: string)
			local p = Session.profile(player)
			if not p or not p.tutorial then
				return
			end
			p.tutorial = if action == "skip"
				then Tutorial.skip(p.tutorial)
				else Tutorial.pause(p.tutorial, action == "pause")
			Session.sync(player)
		end
	)
	Guard.on("IndexOpened", {}, function(player)
		TutorialService.fact(player, "index_opened", 1)
	end)
	-- positions : coeur de sa base, entrée de la zone sauvage
	task.spawn(function()
		while true do
			task.wait(0.4)
			for _, player in Players:GetPlayers() do
				local p, v = Session.profile(player), Session.Volatile[player]
				-- CQ V10 final : en pause (« Plus tard »), la progression continue aussi pour les étapes de position
				-- (mesuré : l'étape 1 restait bloquée en pause et le joueur refaisait les étapes suivantes en reprenant).
				local t = p and p.tutorial
				local etape = if t and not t.skipped and not Tutorial.isFinished(t) then Tutorial.Steps[t.step] else nil
				local char = player.Character
				local r = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
				if etape and v and r then
					if etape.event == "entered_base" then
						if (Layout.toWorld(v.baseIndex, Vector3.new(0, 3, 4)) - r.Position).Magnitude < 24 then
							TutorialService.fact(player, "entered_base", 1)
						end
					elseif etape.event == "entered_wild" and Layout.biomeAt(r.Position) > 0 then
						TutorialService.fact(player, "entered_wild", 1)
					end
				end
			end
		end
	end)
end

return TutorialService
