--!nocheck
-- Audit F3 : le gardien met-il une vraie pression ? Poursuites au sol simulées avec les VRAIES règles du jeu
-- (GameConfig.Guardian, Economy, GuardianChase, GuardianHit), avant et après la « pression ».
-- lune run tools/sim_poursuites
-- Pour chaque biome, niveau de piste et taille d'œuf : écart final entre le corps du gardien et le voleur, sur un trajet
-- propre, et résultat si le voleur s'arrête 1 s ou 2 s en route. « prise » : le voleur est attrapé.
local GC = require("../src/ReplicatedStorage/Shared/Config/GameConfig")
local E = require("../src/ReplicatedStorage/Shared/Logic/Economy")
local G = require("../src/ReplicatedStorage/Shared/Logic/GuardianChase")
local H = require("../src/ReplicatedStorage/Shared/Logic/GuardianHit")
local P = require("../src/ReplicatedStorage/Shared/Config/PisteDraconique")
local GG, F4 = GC.Guardian, GC.Balance.Profiles.F4
local U = GC.Upgrades
local TAILLES = { { "Petit", 2 }, { "Moyen", 4 }, { "DemiGrand", 7 }, { "Grand", 11 }, { "Gros", 16 } }
local ENTREE, LONG = -200, 260
local DETOUR = 0.93 -- mesuré en jeu : 13 studs/s réels pour 14 affichés (décor contourné)

local function vitesses(niveau, taille)
	local libre = GC.Player.BaseWalkSpeed + math.min(P.VitesseMax, niveau * P.VitesseParNiveau)
	local force = 5 + U.Strength.PerLevel * niveau
	return libre * E.carrySpeedFactorF(
		taille[2],
		force,
		GC.Eggs.CarrySpeedPenaltyPerKg,
		GC.Eggs.MinCarrySpeedFactor,
		F4.CarryFloor[taille[1]] or 0,
		niveau,
		U.Strength.Max,
		F4.FloorStrengthRelief
	),
		libre
end

local function courir(biome, nid, u, pression, arret)
	local zc = ENTREE - LONG * (biome - 0.5)
	local depart = ({ { -62, zc - 70 }, { 62, zc }, { -62, zc + 70 } })[nid]
	local chemin = { { depart[1] * 0.15, depart[2] + 45 }, { 0, ENTREE } }
	local x, z = depart[1], depart[2]
	local sx, sy, sz = H.bodySize(biome, GG.BodyLength, GG.BodyLengthPerBiome)
	local gx, gz = 62, zc - 19
	local dx, dz = -1, 0
	local vg = E.guardianSpeed(GG.BaseSpeed, F4.GuardianSpeedPerBiome, biome)
	local t, DT, i, pause = 0, 0.02, 1, arret or 0
	local tArret = (math.abs(ENTREE - z) / u) * 0.5
	local mini = math.huge
	while t < 400 do
		t += DT
		if t >= tArret and pause > 0 then
			pause -= DT
		else
			local c = chemin[i]
			local ex, ez = c[1] - x, c[2] - z
			local d = math.sqrt(ex * ex + ez * ez)
			if d < u * DT then
				i += 1
				if i > #chemin then
					break
				end
			else
				x += ex / d * u * DT
				z += ez / d * u * DT
			end
		end
		local ex, ez = x - gx, z - gz
		local d = math.max(0.01, math.sqrt(ex * ex + ez * ez))
		dx, dz = ex / d, ez / d
		-- boîte tournée vers le voleur : avant à sz / 2 du centre
		local ecart = H.distanceToBox(0, 0, -d, sx / 2, sy / 2, sz / 2)
		if t >= GG.WakeSeconds then
			mini = math.min(mini, ecart)
			if ecart <= GG.CatchDistance then
				return "prise"
			end
			local ici = math.max(0, math.ceil((ENTREE - gz) / LONG))
			local s = G.outsideSpeed(vg, biome, ici, {
				rule = GG.OutsideRule,
				freeSpeed = u,
				carrySpeed = u,
				outsideFactor = GG.OutsideBiomeSpeedFactor,
				carryFactor = GG.OutsideCarryFactor,
				enduranceSeconds = 40,
				secondsOutside = 0,
				speedOfBiome = function(k)
					return E.guardianSpeed(GG.BaseSpeed, F4.GuardianSpeedPerBiome, k)
				end,
			})
			if pression then
				s = G.pression(s, ecart, u, GG.Pression)
			end
			gx += dx * s * DETOUR * DT
			gz += dz * s * DETOUR * DT
		end
	end
	local ex, ez = x - gx, z - gz
	return math.max(0, math.sqrt(ex * ex + ez * ez) - sz / 2)
end

local function f(v)
	return if type(v) == "string" then "prise" else string.format("%5.0f", v)
end
local bilan = {
	avant = { n = 0, prise = 0, loin = 0 },
	apres = { n = 0, prise = 0, loin = 0, change = 0, arret = 0, arretAvant = 0 },
}
for _, cas in { { 1, 0 }, { 1, 8 }, { 1, 16 }, { 2, 8 }, { 4, 12 }, { 6, 18 }, { 9, 26 }, { 12, 34 } } do
	local biome, niveau = cas[1], cas[2]
	print(
		string.format(
			"== Biome %d, piste niveau %d, gardien %.1f studs/s (nid du milieu)",
			biome,
			niveau,
			14 + 1.5 * (biome - 1)
		)
	)
	for _, taille in TAILLES do
		local u = vitesses(niveau, taille)
		local a, b = courir(biome, 2, u, false), courir(biome, 2, u, true)
		local ha, hb = courir(biome, 2, u, true, 1), courir(biome, 2, u, true, 2)
		bilan.apres.n += 1
		bilan.avant.prise += if a == "prise" then 1 else 0
		bilan.apres.prise += if b == "prise" then 1 else 0
		bilan.apres.change += if (a == "prise") ~= (b == "prise") then 1 else 0
		bilan.avant.loin += if a ~= "prise" and a > 30 then 1 else 0
		bilan.apres.loin += if b ~= "prise" and b > 30 then 1 else 0
		bilan.apres.arretAvant += if ha == "prise" then 1 else 0
		bilan.apres.arret += if hb == "prise" then 1 else 0
		print(
			string.format(
				"  %-10s porteur %4.1f | trajet propre : avant %s, après %s | après, arrêt de 1 s %s, de 2 s %s",
				taille[1],
				u,
				f(a),
				f(b),
				f(ha),
				f(hb)
			)
		)
	end
end
print(
	string.format(
		"%d cas. Trajet propre : %d prises avant, %d après (%d résultats changés). Gardien à plus de 30 studs : %d avant, %d après. Voleur pris après un arrêt de 1 s : %d, de 2 s : %d",
		bilan.apres.n,
		bilan.avant.prise,
		bilan.apres.prise,
		bilan.apres.change,
		bilan.avant.loin,
		bilan.apres.loin,
		bilan.apres.arretAvant,
		bilan.apres.arret
	)
)
