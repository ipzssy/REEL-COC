--!strict
-- Limiteur à fenêtre glissante par clé (joueur + remote). PUR : l'horloge est injectée.

local RateLimiter = {}
RateLimiter.__index = RateLimiter

export type RateLimiter = typeof(setmetatable(
	{} :: { count: number, window: number, hits: { [any]: { number } } },
	RateLimiter
))

function RateLimiter.new(count: number, window: number): RateLimiter
	return setmetatable({ count = count, window = window, hits = {} }, RateLimiter)
end

function RateLimiter.allow(self: RateLimiter, key: any, now: number): boolean
	local list = self.hits[key]
	if not list then
		list = {}
		self.hits[key] = list
	end
	local cutoff = now - self.window
	local n = 0
	for _, t in list do
		if t > cutoff then
			n += 1
			list[n] = t
		end
	end
	for i = #list, n + 1, -1 do
		list[i] = nil
	end
	if n >= self.count then
		return false
	end
	list[n + 1] = now
	return true
end

function RateLimiter.forget(self: RateLimiter, key: any)
	self.hits[key] = nil
end

return RateLimiter
