-- Vols groupés (2026-12-17) : le regroupement ne change PAS le taux de production.
local VG = require("../src/ReplicatedStorage/Shared/Logic/VolsGroupes")
local HV = require("../src/ReplicatedStorage/Shared/Config/HabitatsVol")
local TV = require("../src/ReplicatedStorage/Shared/Logic/TrajectoireVol")

local CFG = HV.Production
local PAS = 0.25 -- pas du serveur (ProductionService)

-- Ancien modèle (copie fidèle de l'ancien ProductionService.tick) : une orbe par aller-retour.
local function ancien(duree: (number) -> number, total: number): number
	local start, dur, n = 0, duree(0), 0
	local now = 0
	while now <= total do
		if now >= start + dur then
			n += 1
			start = now
			dur = duree(now)
		end
		now += PAS
	end
	return n
end

local ALLER = 4
local VOL_DUREE, VOL_ARRIVEE = TV.duree(ALLER, HV.Vol)

local function nouveau(duree: (number) -> number, total: number)
	local e = VG.nouveau(0, duree(0), CFG.ReposMin)
	local produites, deposees, departs = 0, 0, {}
	local now = 0
	while now <= total do
		local etaitEnVol = e.enVol
		local p, d = VG.avancer(e, now, {
			dureeOrbe = duree(now),
			volDuree = VOL_DUREE,
			volArrivee = VOL_ARRIVEE,
			depot = HV.Vol.Depot,
			collecteurPlein = false,
		}, CFG)
		produites += p
		deposees += d
		if e.enVol and not etaitEnVol then
			table.insert(departs, now)
		end
		now += PAS
	end
	return produites, deposees, departs, e
end

return function(T)
	local DIX_MIN = 600
	local cas = {
		{
			"jour (8 s par orbe)",
			function(_)
				return 8
			end,
		},
		{
			"nuit ×2 (4 s par orbe)",
			function(_)
				return 4
			end,
		},
		{
			"jour puis nuit à 5 min",
			function(t)
				return if t < 300 then 8 else 4
			end,
		},
		{
			"dragon lent (14 s)",
			function(_)
				return 14
			end,
		},
		{
			"dragon très rapide (1,5 s)",
			function(_)
				return 1.5
			end,
		},
	}
	for _, c in cas do
		local nom, duree = c[1], c[2]
		local attendu = ancien(duree, DIX_MIN)
		local produites, deposees, departs, e = nouveau(duree, DIX_MIN)
		T.eq(produites, attendu, `{nom} : même nombre d'orbes produites sur 10 min`)
		-- livrées = produites moins ce qui attend encore (au plus 2 lots) : un simple décalage, pas un autre taux
		local enRoute = e.enAttente + e.portees
		T.eq(deposees + enRoute, produites, `{nom} : aucune orbe perdue`)
		T.ok(enRoute <= VG.capacite(duree(DIX_MIN), VOL_DUREE, CFG), `{nom} : retard borné ({enRoute})`)
		-- plus d'allers-retours incessants : au moins ReposMin + durée du vol entre deux départs, ~IntervalleLot en général
		for i = 2, #departs do
			T.ok(departs[i] - departs[i - 1] >= VOL_DUREE + CFG.ReposMin - 1e-9, `{nom} : départs trop rapprochés`)
		end
		if duree(0) >= 4 then
			for i = 3, #departs do
				T.ok(departs[i] - departs[i - 1] >= 20, `{nom} : intervalle {departs[i] - departs[i - 1]} s < 20 s`)
			end
		end
	end
	-- sur une heure, le taux moyen livré rejoint exactement le taux d'avant (écart < 1 %)
	local function huit(_)
		return 8
	end
	local a = ancien(huit, 3600)
	local _, d = nouveau(huit, 3600)
	T.ok(math.abs(d - a) / a < 0.01, `taux sur 1 h : {d} livrées contre {a}`)

	-- premier vol rapide (débutant) : 2 orbes, soit ~16 s après la pose de jour
	local _, _, departs = nouveau(huit, 60)
	T.ok(departs[1] ~= nil and departs[1] <= 17, "premier vol en moins de 17 s")

	-- tailles de lot
	T.eq(VG.tailleLot(8, VOL_DUREE, true, CFG), CFG.PremierLot, "premier lot")
	T.eq(VG.tailleLot(8, VOL_DUREE, false, CFG), 5, "jour : 36 s / 8 s ≈ 5 orbes")
	T.eq(VG.tailleLot(4, VOL_DUREE, false, CFG), 9, "nuit : 36 s / 4 s = 9 orbes")
	T.eq(VG.tailleLot(1.5, VOL_DUREE, false, CFG), CFG.OrbesMax, "plafond")
	T.eq(VG.tailleLot(60, VOL_DUREE, false, CFG), CFG.OrbesMin, "plancher")

	-- collecteur plein : le dragon attend posé, l'habitat se remplit puis s'arrête (comme avant)
	local e = VG.nouveau(0, 8, CFG.ReposMin)
	local now, produites = 0, 0
	while now <= 600 do
		local p = VG.avancer(e, now, {
			dureeOrbe = 8,
			volDuree = VOL_DUREE,
			volArrivee = VOL_ARRIVEE,
			depot = HV.Vol.Depot,
			collecteurPlein = true,
		}, CFG)
		produites += p
		now += PAS
	end
	T.ok(not e.enVol, "collecteur plein : pas de décollage")
	T.ok(e.attend, "collecteur plein : attente signalée")
	T.eq(produites, VG.capacite(8, VOL_DUREE, CFG), "habitat plein : production arrêtée à la capacité")
	T.eq(VG.vider(e), produites, "retrait : tout est rendu")
end
