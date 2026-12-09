local W = require("../src/ReplicatedStorage/Shared/Logic/WeightedRoll")
return function(T)
	local entries = { { id = "a", weight = 90, rank = 0 }, { id = "b", weight = 10, rank = 1 } }
	local p = W.probabilities(entries)
	T.near(p.a, 0.9, 1e-9)
	T.near(p.b, 0.1, 1e-9)
	T.eq(W.pick(entries, 0), "a")
	T.eq(W.pick(entries, 0.95), "b")
	T.eq(W.pick(entries, 0.999999), "b")
	local lucky = W.probabilities(W.applyLuck(entries, 1))
	T.ok(lucky.b > 0.18 and lucky.b < 0.19, "chance double le rang 1")
	T.eq(W.pick({}, 0.5), nil, "liste vide")
	-- distribution empirique
	local n = 0
	math.randomseed(42)
	for _ = 1, 20000 do
		if W.pick(entries, math.random()) == "b" then
			n += 1
		end
	end
	T.ok(math.abs(n / 20000 - 0.1) < 0.01, `fréquence empirique {n / 20000}`)
end
