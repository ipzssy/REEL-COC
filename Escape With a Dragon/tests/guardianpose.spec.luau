local GP = require("../src/ReplicatedStorage/Shared/Logic/GuardianPose")
return function(T)
	local function m(i)
		return GP.mode(i)
	end
	-- choix du mode
	T.eq(m({ t = 0, chasing = false, moving = false, near = false }), "Sommeil", "seul au nid : sommeil")
	T.eq(m({ t = 0, chasing = false, moving = false, near = true }), "Eveil", "voleur proche : éveil")
	T.eq(
		m({ t = 0, chasing = true, moving = false, near = true, sinceRoar = 0.2 }),
		"Rugissement",
		"début de poursuite"
	)
	T.eq(m({ t = 0, chasing = true, moving = true, near = true, sinceRoar = 2 }), "Poursuite", "après le réveil")
	T.eq(m({ t = 0, chasing = false, moving = true, near = false, sinceCatch = 0.3 }), "Capture", "capture prioritaire")
	T.eq(m({ t = 0, chasing = false, moving = true, near = false, sinceGiveUp = 0.5 }), "Abandon", "abandon")
	T.eq(m({ t = 0, chasing = false, moving = true, near = false, sinceGiveUp = 5 }), "Retour", "retour au nid")
	T.eq(m({ t = 0, chasing = false, moving = false, near = true, sinceIntro = 0.5 }), "Rugissement", "présentation")
	T.eq(m({ t = 0, chasing = false, moving = false, near = true, sinceIntro = 3 }), "Eveil", "après la présentation")
	-- amplitudes bornées (aucune pose ne fait basculer le modèle)
	for _, i in
		{
			{ t = 0, chasing = false, moving = false, near = false },
			{ t = 0, chasing = false, moving = false, near = true },
			{ t = 0, chasing = true, moving = false, near = true, sinceRoar = 0.7 },
			{ t = 0, chasing = true, moving = true, near = true, sinceRoar = 3 },
			{ t = 0, chasing = false, moving = false, near = false, sinceCatch = 0.5 },
			{ t = 0, chasing = false, moving = true, near = false, sinceGiveUp = 0.1 },
			{ t = 0, chasing = false, moving = true, near = false },
		}
	do
		for k = 0, 40 do
			i.t = k * 0.173
			local p = GP.compute(i)
			T.ok(math.abs(p.pitch) <= 0.35, "tangage borné " .. p.mode)
			T.ok(math.abs(p.yaw) <= 0.25, "lacet borné " .. p.mode)
			T.ok(p.hover >= 0 and p.hover <= 3.5, "hauteur bornée " .. p.mode)
			T.ok(p.wing >= -0.5 and p.wing <= 0.8, "ailes bornées " .. p.mode)
			T.ok(math.abs(p.head) <= 0.6, "tête bornée " .. p.mode)
			T.ok(math.abs(p.headYaw) <= GP.MaxLook, "rotation de tête bornée " .. p.mode)
			T.ok(p.stride >= 0 and p.stride <= 0.6, "pas bornés " .. p.mode)
			T.ok(p.legFold >= 0 and p.legFold <= 0.8, "pattes repliées bornées " .. p.mode)
			T.ok(math.abs(p.tail) <= 0.35, "queue bornée " .. p.mode)
			T.ok(math.abs(p.breath) <= 0.4, "respiration bornée " .. p.mode)
			T.ok(p.jaw >= 0 and p.jaw <= 0.85, "gueule bornée (jamais à l'envers) " .. p.mode)
		end
	end
	-- V5 : terrestres au sol, regard vers le joueur, respiration au sommeil
	for k = 0, 40 do
		local i = { t = k * 0.13, chasing = true, moving = true, near = true, sinceRoar = 3, ground = true, look = 2 }
		local p = GP.compute(i)
		T.eq(p.hover, 0, "un gardien terrestre ne vole pas en poursuite")
		T.ok(p.stride > 0.4, "un gardien terrestre court (pattes)")
		T.ok(math.abs(p.headYaw) <= 0.4, "regard borné pendant la course")
		local f = GP.compute({ t = k * 0.13, chasing = true, moving = true, near = true, sinceRoar = 3 })
		T.ok(f.hover > 1.5 and f.legFold > 0.5 and f.stride == 0, "un gardien ailé vole, pattes repliées")
		local back = GP.compute({ t = k * 0.13, chasing = false, moving = true, near = false, ground = true })
		T.ok(back.hover == 0 and back.stride > 0.3, "un terrestre rentre au nid en marchant")
	end
	local look = GP.compute({ t = 1, chasing = false, moving = false, near = true, look = 0.3 })
	T.eq(look.headYaw, 0.3, "éveil : la tête suit le joueur")
	local lookFar = GP.compute({ t = 1, chasing = false, moving = false, near = true, look = -3 })
	T.eq(lookFar.headYaw, -GP.MaxLook, "regard limité (pas de cou cassé)")
	local b0, b1 = math.huge, -math.huge
	for k = 0, 60 do
		local p = GP.compute({ t = k * 0.1, chasing = false, moving = false, near = false })
		b0, b1 = math.min(b0, p.breath), math.max(b1, p.breath)
	end
	T.ok(b1 - b0 > 0.3, "sommeil : respiration visible")
	T.eq(GP.demo("poursuite", 1, true).ground, true, "démo d'un terrestre")
	-- le rugissement culmine au milieu et retombe
	local r0 = GP.compute({ t = 0, chasing = true, moving = false, near = true, sinceRoar = 0 })
	local r1 = GP.compute({ t = 0, chasing = true, moving = false, near = true, sinceRoar = 0.7 })
	T.ok(r1.pitch > r0.pitch + 0.2, "museau levé au milieu du rugissement")
	T.ok(r1.jaw > 0.6 and r1.head > 0.4, "gueule grande ouverte et tête relevée pendant le rugissement")
	local sl = GP.compute({ t = 0, chasing = false, moving = false, near = false })
	T.ok(sl.head < -0.2 and sl.jaw < 0.1, "sommeil : tête basse, gueule fermée")
	local cj = GP.compute({ t = 0, chasing = false, moving = false, near = false, sinceCatch = 0.25 })
	T.ok(cj.jaw > 0.7, "capture : la gueule claque")
	local ab = 0
	for k = 0, 30 do
		ab = math.max(
			ab,
			math.abs(
				GP.compute({ t = k * 0.05, chasing = false, moving = true, near = false, sinceGiveUp = 0.1 }).headYaw
			)
		)
	end
	T.ok(ab > 0.3, "abandon : la tête se secoue")
	-- la fente de capture avance puis revient
	local c1 = GP.compute({ t = 0, chasing = false, moving = false, near = false, sinceCatch = 0.5 })
	T.ok(c1.forward > 3, "fente vers l'avant")
	-- poursuite : battements perceptibles (amplitude ≥ 1 rad crête à crête)
	local lo, hi = math.huge, -math.huge
	for k = 0, 100 do
		local p = GP.compute({ t = k * 0.01, chasing = true, moving = true, near = true, sinceRoar = 3 })
		lo, hi = math.min(lo, p.wing), math.max(hi, p.wing)
	end
	T.ok(hi - lo >= 1, "battements d'ailes amples en poursuite")
	-- démonstration Admin : chaque animation demandée produit bien son mode
	local expect = {
		sommeil = "Sommeil",
		reveil = "Eveil",
		rugissement = "Rugissement",
		deplacement = "Retour",
		poursuite = "Poursuite",
		capture = "Capture",
		abandon = "Abandon",
		retour = "Retour",
	}
	for name, mode in expect do
		T.eq(GP.mode(GP.demo(name, 0.4)), mode, "démo " .. name)
	end
	local seen = {}
	for k = 0, 23 do
		seen[GP.mode(GP.demo("cycle", k + 0.5))] = true
	end
	for _, mode in expect do
		T.ok(seen[mode], "le cycle montre " .. mode)
	end
	-- lissage : converge sans dépasser
	local cur = GP.compute({ t = 0, chasing = false, moving = false, near = false })
	local tgt = GP.compute({ t = 0, chasing = true, moving = true, near = true, sinceRoar = 3 })
	for _ = 1, 120 do
		cur = GP.blend(cur, tgt, 1 / 60)
	end
	T.ok(math.abs(cur.hover - tgt.hover) < 0.01, "lissage convergent")
	local half = GP.blend(GP.compute({ t = 0, chasing = false, moving = false, near = false }), tgt, 1 / 60)
	T.ok(half.hover > 0 and half.hover < tgt.hover, "lissage progressif")
end
