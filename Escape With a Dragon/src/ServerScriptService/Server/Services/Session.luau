--!strict
-- État de session d'un joueur connecté : profil persistant + données volatiles (base, œuf porté...).
-- Point unique de mutation de l'argent et de synchronisation client.

local Players = game:GetService("Players")

local Shared = game.ReplicatedStorage.Shared
local GameConfig = require(Shared.Config.GameConfig)
local Catalog = require(Shared.Catalog)
local Economy = require(Shared.Logic.Economy)
local Net = require(Shared.Net)
local DataService = require(script.Parent.DataService)

export type Volatile = {
	baseIndex: number,
	carryingEgg: { [string]: any }?,
	chasedBy: number?, -- index de biome du gardien qui poursuit
	stunnedUntil: number,
	inWildAtNightfall: boolean,
	friendCount: number,
	joinedAt: number,
}

local Session = {}
Session.Volatile = {} :: { [Player]: Volatile }

function Session.profile(player: Player): { [string]: any }?
	return DataService.Profiles[player]
end

function Session.upgradeLevel(profile: { [string]: any }, id: string): number
	return profile.upgrades[id] or 0
end

function Session.strength(profile: { [string]: any }): number
	local u = GameConfig.Upgrades.Strength
	return 5 + Session.upgradeLevel(profile, "Strength") * u.PerLevel
end

function Session.speedBonus(profile: { [string]: any }): number
	return Session.upgradeLevel(profile, "Speed") * GameConfig.Upgrades.Speed.PerLevel
end

function Session.friendBonus(player: Player): number
	local v = Session.Volatile[player]
	local n = if v then v.friendCount else 0
	return Economy.friendBonus(n, GameConfig.Friends.BonusPerFriend, GameConfig.Friends.MaxBonus)
end

function Session.sellMultiplier(player: Player, profile: { [string]: any }): number
	return (1 + Session.upgradeLevel(profile, "OrbSellValue") * GameConfig.Upgrades.OrbSellValue.PerLevel)
		* (1 + profile.rebirths * GameConfig.Rebirth.MultiplierPerRebirth)
		* (1 + Session.friendBonus(player))
end

function Session.addMoney(player: Player, amount: number, _source: string)
	local profile = Session.profile(player)
	if not profile or amount ~= amount or amount <= 0 or amount == math.huge then
		return
	end
	amount = math.floor(amount)
	profile.money += amount
	profile.totalEarned += amount
	profile.seasonXp += math.max(1, math.floor(math.log10(amount + 1)))
	local ls = player:FindFirstChild("leaderstats")
	if ls then
		(ls:FindFirstChild("Argent") :: NumberValue).Value = profile.money
	end
end

-- Débit atomique : renvoie false sans rien modifier si les fonds manquent.
function Session.spend(player: Player, amount: number): boolean
	local profile = Session.profile(player)
	if not profile or amount ~= amount or amount < 0 then
		return false
	end
	if profile.money < amount then
		return false
	end
	profile.money -= amount
	local ls = player:FindFirstChild("leaderstats")
	if ls then
		(ls:FindFirstChild("Argent") :: NumberValue).Value = profile.money
	end
	return true
end

function Session.discover(profile: { [string]: any }, kind: string, id: string)
	profile.index[kind][id] = true
end

-- Sous-ensemble PUBLIC du profil envoyé au client (jamais de reçus ni de données internes).
function Session.sync(player: Player)
	local profile = Session.profile(player)
	local v = Session.Volatile[player]
	if not profile or not v then
		return
	end
	local eggs = {}
	for uid, e in profile.eggs do
		eggs[uid] = {
			eggId = e.eggId,
			size = e.size,
			state = e.state,
			incubator = e.incubator,
			readyAt = e.readyAt,
			rarityHint = e.rarityHint,
		}
	end
	Net.event("StateSync"):FireClient(player, {
		money = profile.money,
		backpack = profile.backpack,
		backpackCapacity = GameConfig.Backpack.Capacity,
		collector = profile.collector,
		rebirths = profile.rebirths,
		upgrades = profile.upgrades,
		productionSlots = profile.productionSlots,
		strength = Session.strength(profile),
		speed = GameConfig.Player.BaseWalkSpeed + Session.speedBonus(profile),
		friendBonus = Session.friendBonus(player),
		dragons = profile.dragons,
		lizards = profile.lizards,
		eggs = eggs,
		rollSlots = profile.rollSlots,
		index = profile.index,
		baseIndex = v.baseIndex,
		tutorialStep = profile.tutorialStep,
		settings = profile.settings,
		seasonXp = profile.seasonXp,
		carryingEgg = v.carryingEgg ~= nil,
	})
end

function Session.notify(player: Player, kind: string, text: string)
	Net.event("Notify"):FireClient(player, kind, text)
end

function Session.notifyAll(kind: string, text: string)
	Net.event("Notify"):FireAllClients(kind, text)
end

function Session.rarityName(id: string): string
	local r = Catalog.Rarities[id]
	return if r then r.name else id
end

function Session.forEach(fn: (Player, { [string]: any }, Volatile) -> ())
	for _, player in Players:GetPlayers() do
		local p, v = Session.profile(player), Session.Volatile[player]
		if p and v then
			fn(player, p, v)
		end
	end
end

return Session
