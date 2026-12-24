--!strict
-- Récolte manuelle (sac à dos 15) et vente. Les orbes portées sont visibles dans le dos du joueur,
-- sans collision ni masse : elles ne gênent ni la caméra ni les déplacements.

local Shared = game.ReplicatedStorage.Shared
local GameConfig = require(Shared.Config.GameConfig)
local Session = require(script.Parent.Session)
local ProductionService = require(script.Parent.ProductionService)
local DataService = require(script.Parent.DataService)
local WorldBuilder = require(script.Parent.Parent.World.WorldBuilder)

local HarvestService = {}

local function refreshBackpackVisual(player: Player, count: number)
	local char = player.Character
	local torso = char and (char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")) :: BasePart?
	if not char or not torso then
		return
	end
	local pack = char:FindFirstChild("SacOrbes") :: Model?
	if not pack then
		local m = Instance.new("Model")
		m.Name = "SacOrbes"
		m.Parent = char
		pack = m
	end
	local p = pack :: Model
	local have = p:GetChildren()
	for i = #have, count + 1, -1 do
		have[i]:Destroy()
	end
	for i = #have + 1, count do
		local col = (i - 1) % 3 - 1
		local row = (i - 1) // 3
		-- 0,75 stud et 1,4 stud derrière le torse : visibles même avec une cape ou des accessoires de dos
		-- (en Studio, des orbes de 0,55 à 0,85 stud étaient entièrement cachées par l'avatar).
		local orb = ProductionService.makeOrb(ProductionService.ORB_COLORS.Or, 0.75)
		orb.Anchored = false
		orb.Massless = true
		orb.CanCollide = false
		orb.CanQuery = false
		orb.CFrame = torso.CFrame * CFrame.new(col * 0.78, -0.9 + row * 0.72, 1.4)
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = torso
		weld.Part1 = orb
		weld.Parent = orb
		orb.Parent = p
	end
end
HarvestService.refreshBackpackVisual = refreshBackpackVisual

local function ownsBase(player: Player, base: WorldBuilder.BaseRefs): boolean
	return base.model:GetAttribute("OwnerUserId") == player.UserId
end

function HarvestService.harvest(player: Player)
	local profile = Session.profile(player)
	if not profile or profile.collector <= 0 then
		return
	end
	local room = GameConfig.Backpack.Capacity - profile.backpack
	if room <= 0 then
		Session.notify(player, "Info", "Sac plein ! Marche sur le tapis vert de ta base pour vendre.")
		return
	end
	local take = math.min(room, profile.collector)
	local avg = profile.collectorValue / profile.collector
	local value = avg * take
	profile.collector -= take
	profile.collectorValue = math.max(0, profile.collectorValue - value)
	profile.backpack += take
	profile.backpackValue += value
	profile.orbsHarvested += take
	refreshBackpackVisual(player, profile.backpack)
	ProductionService.refreshCollector(player)
	Session.fact(player, "orb_picked", take)
	Session.sync(player)
end

-- Vend `count` orbes de valeur brute `rawValue` (utilisé aussi par les lézards).
function HarvestService.sellRaw(player: Player, count: number, rawValue: number): number
	local profile = Session.profile(player)
	if not profile or count <= 0 then
		return 0
	end
	-- CQ final phase 1 : les décimales des orbes ne sont plus perdues ; le reste (< 1 pièce) passe à la vente suivante
	local v = Session.Volatile[player] :: any
	local brut = rawValue * Session.sellMultiplier(player, profile) + (if v then v.resteVente or 0 else 0)
	local money = math.floor(brut + 1e-9)
	if v then
		v.resteVente = math.clamp(brut - money, 0, 1)
	end
	Session.addMoney(player, money, "OrbSale")
	profile.orbsSold += count
	return money
end

function HarvestService.sellBackpack(player: Player)
	local profile = Session.profile(player)
	if not profile or profile.backpack <= 0 then
		return
	end
	local n, v = profile.backpack, profile.backpackValue
	profile.backpack = 0
	profile.backpackValue = 0
	local earned = HarvestService.sellRaw(player, n, v)
	profile.stats.soldByHand = (profile.stats.soldByHand or 0) + n
	Session.fact(player, "orbs_sold", n)
	refreshBackpackVisual(player, 0)
	-- V324 (brief §10) : animation côté client (orbes qui quittent le sac, pièces, son, montant RÉEL)
	player:SetAttribute("VenteMontant", earned)
	player:SetAttribute("VenteOrbes", n)
	player:SetAttribute("VenteId", ((player:GetAttribute("VenteId") :: number?) or 0) + 1)
	Session.sync(player)
end

local function prompt(parent: BasePart, action: string, object: string, hold: number): ProximityPrompt
	local p = Instance.new("ProximityPrompt")
	p.ActionText = action
	p.ObjectText = object
	p.HoldDuration = hold
	p.MaxActivationDistance = 14
	p.RequiresLineOfSight = false
	p.Parent = parent
	return p
end

function HarvestService.start()
	for _, base in WorldBuilder.Bases do
		prompt(base.collector, "Récolter", "Orbes", 0.25).Triggered:Connect(function(player)
			if ownsBase(player, base) then
				HarvestService.harvest(player)
			end
		end)
		-- V324 (brief §10) : plus de touche « Vendre » : marcher sur le tapis vert vend tout le sac.
		-- sellBackpack vide le sac AVANT de payer : deux contacts simultanés ne paient jamais deux fois.
		local debounce: { [Player]: number } = {}
		setmetatable(debounce :: any, { __mode = "k" }) -- joueurs partis oubliés
		base.sellZone.Touched:Connect(function(hit)
			local char = hit.Parent
			local player = char and game.Players:GetPlayerFromCharacter(char)
			if player and ownsBase(player, base) and (debounce[player] or 0) < os.clock() then
				debounce[player] = os.clock() + 0.5
				HarvestService.sellBackpack(player)
			end
		end)
	end
	DataService.Loaded.Event:Connect(function(player: Player, profile)
		local function montrer()
			task.wait(1)
			refreshBackpackVisual(player, profile.backpack)
		end
		player.CharacterAdded:Connect(montrer)
		if player.Character then -- le personnage est souvent là avant le profil : son sac restait vide à l'écran
			montrer()
		end
	end)
end

return HarvestService
