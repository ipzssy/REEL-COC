--!nocheck
-- CQ V6 : analyse économique (SIMULATION, graine 7) Ancien / F4 : revenus dans le temps, effet des Renaissances,
-- revenus hors ligne, périodes creuses (aucun achat, aucune Renaissance, aucun jalon pendant le jeu).
-- lune run tools/analyse_economie_f4 > REFERENCES/maquettes_phase9/v3_simulations/analyse_economie_f4.txt
local Sim = require("../tests/progression_sim")
local GC = require("../src/ReplicatedStorage/Shared/Config/GameConfig")
local E = require("../src/ReplicatedStorage/Shared/Logic/Economy")
local STRATS = { "actif", "prudent", "equipe", "occasionnel", "soir" }
local function f(x)
	return E.format(math.floor(x + 0.5))
end
for _, bal in { "Ancien", "F4" } do
	GC.Balance.Active = bal
	print(string.rep("=", 100))
	print("RÉGLAGE " .. bal)
	for _, key in STRATS do
		local st = Sim.STRATEGIES[key]
		local trace = { events = {}, samples = {} }
		local hours = if st.session then 240 else 80
		local r = Sim.run({ seed = 7, strategy = st, maxHours = hours, targetRebirths = 50, trace = trace })
		print(string.rep("-", 100))
		print(
			string.format(
				"%s (%s) : %d Renaissances en %d h simulées, biome final %d",
				key,
				st.name,
				#r.rebirthTimes,
				hours,
				r.biome
			)
		)
		-- revenus / minute à quelques instants
		local line = {}
		for _, h in { 1, 2, 5, 10, 20, 40, 80, 160, 240 } do
			for _, s in trace.samples do
				if s.t >= h * 3600 then
					table.insert(
						line,
						string.format(
							"%dh %s/min (R%d, B%d, v%d f%d)",
							h,
							f(s.income * 60),
							s.rebirths,
							s.biome,
							s.speed,
							s.strength
						)
					)
					break
				end
			end
		end
		print("  revenus : " .. table.concat(line, " · "))
		-- effet d'une Renaissance : revenu 30 min avant / 30 min après / 2 h après
		local rb = {}
		for i, rt in r.rebirthTimes do
			if i <= 3 or i == 5 or i == 10 or i == 20 then
				local before, after, after2
				for _, s in trace.samples do
					if s.t <= rt then
						before = s.income
					end
					if not after and s.t > rt then
						after = s.income
					end
					if not after2 and s.t > rt + 7200 then
						after2 = s.income
					end
				end
				if before and after then
					table.insert(
						rb,
						string.format(
							"R%d : ×%.2f juste après, ×%.2f 2 h après",
							i,
							after / before,
							(after2 or after) / before
						)
					)
				end
			end
		end
		print("  Renaissances : " .. table.concat(rb, " · "))
		print(string.format("  hors ligne : %s pièces gagnées hors connexion", f(r.offlineEarned)))
		-- périodes creuses (jeu continu uniquement) : écarts > 20 min entre deux événements
		if not st.session then
			local evs = trace.events
			table.sort(evs, function(a, b)
				return a.t < b.t
			end)
			local gaps, longest, last = {}, 0, 0
			for _, e in evs do
				local g = e.t - last
				if g > 20 * 60 then
					table.insert(gaps, string.format("%.1f→%.1f h (%d min)", last / 3600, e.t / 3600, g // 60))
				end
				longest = math.max(longest, g)
				last = e.t
			end
			print(string.format("  périodes creuses > 20 min : %d ; la plus longue %d min", #gaps, longest // 60))
			if #gaps > 0 then
				print("    " .. table.concat(gaps, " · ", 1, math.min(#gaps, 12)))
			end
		else
			-- jeu par sessions : événements par séance de jeu
			local per = {}
			for _, e in trace.events do
				local day = e.t // 86400
				per[day] = (per[day] or 0) + 1
			end
			local s = {}
			for d = 0, 9 do
				table.insert(s, string.format("J%d %d", d + 1, per[d] or 0))
			end
			print("  événements par jour (séance) : " .. table.concat(s, " · "))
		end
	end
end
