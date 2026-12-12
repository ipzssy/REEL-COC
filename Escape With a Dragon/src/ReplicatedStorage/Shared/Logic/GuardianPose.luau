--!strict
-- Phase 9, lot 3 : poses procédurales des 12 gardiens exclusifs (logique pure, testée dans tests/guardianpose.spec).
-- Le client (Controllers/GuardianFx) lit l'état serveur (attributs Chasing / Capture, déplacement de la hitbox),
-- choisit un mode, puis applique la pose cible avec un lissage. Aucune incidence sur la poursuite : la hitbox
-- serveur reste seule juge des captures.
--
-- Modes : Sommeil (seul au nid) · Eveil (voleur à proximité) · Rugissement (début de poursuite, pendant le réveil
-- serveur) · Poursuite (vol rasant, battements rapides) · Capture (fente vers l'avant) · Abandon (secoue la tête)
-- · Retour (vol plané vers le nid).

export type Input = {
	t: number, -- horloge (s)
	chasing: boolean,
	moving: boolean, -- la hitbox se déplace (retour au nid)
	near: boolean, -- un joueur est proche du nid
	sinceRoar: number?, -- secondes depuis le début de la poursuite
	sinceCatch: number?, -- secondes depuis la dernière capture
	sinceGiveUp: number?, -- secondes depuis la fin d'une poursuite
	sinceIntro: number?, -- secondes depuis la présentation (première approche d'un joueur)
}

export type Pose = {
	mode: string,
	pitch: number, -- rad, positif = museau vers le haut
	yaw: number, -- rad, secousse de tête
	hover: number, -- studs au-dessus du sol
	forward: number, -- studs vers l'avant (fente de capture)
	wing: number, -- rad, positif = ailes levées ; négatif = repliées
	head: number, -- rad, tête autour du cou : positif = relevée
	headYaw: number, -- rad, tête tournée (secousse de l'abandon)
	jaw: number, -- rad, ouverture de la gueule (0 = fermée)
}

local GuardianPose = {}

GuardianPose.RoarSeconds = 1.4 -- = GameConfig.Guardian.WakeSeconds (le gardien rugit pendant son réveil)
GuardianPose.CatchSeconds = 1.0
GuardianPose.GiveUpSeconds = 1.2

local function bump(k: number): number
	-- 0 -> 1 -> 0 sur k ∈ [0, 1]
	return math.sin(math.pi * math.clamp(k, 0, 1))
end

function GuardianPose.mode(i: Input): string
	if i.sinceCatch and i.sinceCatch < GuardianPose.CatchSeconds then
		return "Capture"
	end
	if i.chasing then
		if i.sinceRoar and i.sinceRoar < GuardianPose.RoarSeconds then
			return "Rugissement"
		end
		return "Poursuite"
	end
	if i.sinceIntro and i.sinceIntro < GuardianPose.RoarSeconds then
		return "Rugissement"
	end
	if i.sinceGiveUp and i.sinceGiveUp < GuardianPose.GiveUpSeconds then
		return "Abandon"
	end
	if i.moving then
		return "Retour"
	end
	if i.near then
		return "Eveil"
	end
	return "Sommeil"
end

function GuardianPose.compute(i: Input): Pose
	local t = i.t
	local mode = GuardianPose.mode(i)
	local p: Pose =
		{ mode = mode, pitch = 0, yaw = 0, hover = 0, forward = 0, wing = 0, head = 0, headYaw = 0, jaw = 0 }
	if mode == "Sommeil" then
		-- respiration lente, tête basse, ailes repliées
		p.pitch = -0.05 + 0.02 * math.sin(t * 1.3)
		p.wing = -0.35 + 0.03 * math.sin(t * 1.3)
		p.head = -0.28 + 0.03 * math.sin(t * 1.3)
		p.jaw = 0.02 + 0.02 * math.sin(t * 1.3)
	elseif mode == "Eveil" then
		-- tête relevée, respiration plus rapide, ailes entrouvertes
		p.pitch = 0.04 + 0.02 * math.sin(t * 2.4)
		p.wing = 0.05 * math.sin(t * 2.4)
		p.head = 0.08
		p.headYaw = 0.25 * math.sin(t * 0.7) -- surveille les alentours
		p.jaw = 0.06
	elseif mode == "Rugissement" then
		local k = (if i.chasing then i.sinceRoar else i.sinceIntro) or 0
		k /= GuardianPose.RoarSeconds
		p.pitch = 0.26 * bump(k)
		p.yaw = 0.035 * math.sin(t * 38) * bump(k)
		p.wing = 0.75 * bump(math.min(1, k * 1.6))
		p.head = 0.55 * bump(k)
		p.jaw = 0.75 * bump(math.min(1, k * 1.3))
	elseif mode == "Poursuite" then
		p.pitch = -0.1
		p.hover = 2.5 + 0.6 * math.sin(t * 7)
		p.wing = 0.15 + 0.55 * math.sin(t * 7)
		p.head = -0.15
		p.jaw = 0.3 + 0.12 * math.sin(t * 7) -- gueule ouverte, haletante
	elseif mode == "Capture" then
		local k = (i.sinceCatch or 0) / GuardianPose.CatchSeconds
		p.pitch = -0.3 * bump(k)
		p.forward = 3.5 * bump(k)
		p.hover = 1.2
		p.wing = 0.7 * bump(k)
		p.head = -0.35 * bump(k)
		p.jaw = 0.8 * bump(math.min(1, k * 2)) -- claquement
	elseif mode == "Abandon" then
		local k = (i.sinceGiveUp or 0) / GuardianPose.GiveUpSeconds
		p.yaw = 0.22 * math.sin(t * 9) * (1 - k)
		p.pitch = -0.05
		p.hover = 1.5
		p.wing = 0.2
		p.headYaw = 0.45 * math.sin(t * 9) * (1 - k)
		p.head = -0.1
		p.jaw = 0.12
	else -- Retour
		p.pitch = -0.05
		p.hover = 1.5 + 0.3 * math.sin(t * 3)
		p.wing = 0.2 + 0.3 * math.sin(t * 3)
		p.jaw = 0.05
	end
	return p
end

-- Démonstration Admin (spawn.gardien) : entrée imposée pour une animation ; « cycle » enchaîne les 8 (3 s chacune).
GuardianPose.DemoOrder =
	{ "sommeil", "reveil", "rugissement", "deplacement", "poursuite", "capture", "abandon", "retour" }
function GuardianPose.demo(name: string, t: number): Input
	local phase = t % 3
	if name == "cycle" then
		name = GuardianPose.DemoOrder[math.floor(t / 3) % #GuardianPose.DemoOrder + 1]
	end
	local i: Input = { t = t, chasing = false, moving = false, near = false }
	if name == "reveil" then
		i.near = true
	elseif name == "rugissement" then
		i.near, i.sinceIntro = true, phase * (GuardianPose.RoarSeconds / 2) -- rugit, puis reste éveillé
	elseif name == "deplacement" or name == "retour" then
		i.moving = true
	elseif name == "poursuite" then
		i.chasing, i.moving, i.near, i.sinceRoar = true, true, true, 99
	elseif name == "capture" then
		i.sinceCatch = phase / 1.5 -- fente, puis pause
	elseif name == "abandon" then
		i.moving, i.sinceGiveUp = true, phase * (GuardianPose.GiveUpSeconds / 2.5)
	end
	return i
end

-- Lissage exponentiel d'une pose vers la cible (dt en secondes)
function GuardianPose.blend(cur: Pose, target: Pose, dt: number, rate: number?): Pose
	local a = 1 - math.exp(-(rate or 8) * dt)
	return {
		mode = target.mode,
		pitch = cur.pitch + (target.pitch - cur.pitch) * a,
		yaw = cur.yaw + (target.yaw - cur.yaw) * a,
		hover = cur.hover + (target.hover - cur.hover) * a,
		forward = cur.forward + (target.forward - cur.forward) * a,
		wing = cur.wing + (target.wing - cur.wing) * a,
		head = cur.head + (target.head - cur.head) * a,
		headYaw = cur.headYaw + (target.headYaw - cur.headYaw) * a,
		jaw = cur.jaw + (target.jaw - cur.jaw) * a,
	}
end

return GuardianPose
