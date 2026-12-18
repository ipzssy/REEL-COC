--!strict
-- Garde des RemoteEvents : limitation de fréquence + validation des types + profil chargé.
-- Toute connexion C->S passe par Guard.on : aucune exception non gérée ne remonte au client.

local Shared = game.ReplicatedStorage.Shared
local GameConfig = require(Shared.Config.GameConfig)
local RateLimiter = require(Shared.Logic.RateLimiter)
local Net = require(Shared.Net)
local DataService = require(script.Parent.DataService)

local Guard = {}

local limiters: { [string]: RateLimiter.RateLimiter } = {}

-- schema : liste de types attendus ("string", "number", "boolean", "any"), avec bornes optionnelles.
export type ArgSpec = { kind: string, min: number?, max: number?, maxLen: number?, oneOf: { any }?, optional: boolean? }

local function valid(spec: ArgSpec, v: any): boolean
	if v == nil and spec.optional then
		return true
	end
	if spec.kind ~= "any" and typeof(v) ~= spec.kind then
		return false
	end
	if spec.kind == "number" then
		if v ~= v or v == math.huge or v == -math.huge then
			return false
		end
		if (spec.min and v < spec.min) or (spec.max and v > spec.max) then
			return false
		end
	elseif spec.kind == "string" then
		if #v > (spec.maxLen or 64) then
			return false
		end
	end
	if spec.oneOf and not table.find(spec.oneOf, v) then
		return false
	end
	return true
end

function Guard.on(
	eventName: string,
	specs: { ArgSpec },
	handler: (Player, ...any) -> (),
	limit: { Count: number, Window: number }?
)
	local l = limit or GameConfig.RateLimits.Default
	local limiter = RateLimiter.new(l.Count, l.Window)
	limiters[eventName] = limiter
	Net.event(eventName).OnServerEvent:Connect(function(player: Player, ...: any)
		if not DataService.Profiles[player] then
			return
		end
		if not limiter:allow(player, os.clock()) then
			return
		end
		local args = table.pack(...)
		if args.n > #specs then
			return
		end
		for i, spec in specs do
			if not valid(spec, args[i]) then
				return
			end
		end
		xpcall(handler, function(err)
			warn(`[Guard] {eventName} a échoué pour {player.UserId} : {err}`)
		end, player, table.unpack(args, 1, #specs))
	end)
end

-- Équivalent de Guard.on pour les RemoteFunctions (lecture seule) : même limite de fréquence, mêmes types ;
-- refus ou erreur -> nil (le client ne reste jamais bloqué).
function Guard.func(
	funcName: string,
	specs: { ArgSpec },
	handler: (Player, ...any) -> any,
	limit: { Count: number, Window: number }?
)
	local l = limit or GameConfig.RateLimits.Default
	local limiter = RateLimiter.new(l.Count, l.Window)
	limiters[funcName] = limiter
	Net.func(funcName).OnServerInvoke = function(player: Player, ...: any): any
		if not DataService.Profiles[player] then
			return nil
		end
		if not limiter:allow(player, os.clock()) then
			return nil
		end
		local args = table.pack(...)
		if args.n > #specs then
			return nil
		end
		for i, spec in specs do
			if not valid(spec, args[i]) then
				return nil
			end
		end
		local ok, res = xpcall(handler, function(err)
			warn(`[Guard] {funcName} a échoué pour {player.UserId} : {err}`)
		end, player, table.unpack(args, 1, #specs))
		return if ok then res else nil
	end
end

function Guard.forget(player: Player)
	for _, l in limiters do
		l:forget(player)
	end
end

return Guard
