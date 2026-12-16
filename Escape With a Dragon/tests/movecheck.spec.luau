-- Refonte V2, phase 1 : contrôle serveur des déplacements (aucune sanction injustifiée).
local M = require("../src/ReplicatedStorage/Shared/Logic/MoveCheck")
return function(T)
	-- Vitesses légitimes : marche 18, porteur d'œuf, monture rapide, sprint d'entraînement
	for _, ws in { 18, 14.9, 26, 40, 60 } do
		-- 0,5 s de déplacement à la vitesse exacte, puis avec 40 % de poussée physique : jamais « rapide »
		T.eq(M.judgeStep(ws * 0.5, 0.5, ws), "ok", "vitesse exacte acceptée " .. ws)
		T.eq(M.judgeStep(ws * 1.4 * 0.5, 0.5, ws), "ok", "poussée +40 % acceptée " .. ws)
	end
	-- Pic de latence : 1 s de déplacement reçu en 0,5 s à 18 -> 36 studs/s > 18 × 1,5 + 6 = 33 : mesure « rapide »,
	-- mais un pic isolé ne lève JAMAIS de signalement
	local t = M.newTracker()
	T.ok(not M.feed(t, M.judgeStep(18, 0.5, 18)), "pic isolé : pas de signalement")
	T.ok(not M.feed(t, "ok"), "retour à la normale")
	T.eq(t.flags, 0, "aucun signalement après un pic")
	-- Vitesse modifiée par un tricheur (×3) pendant 3 mesures : un seul signalement
	local c = M.newTracker()
	local raised = 0
	for _ = 1, 10 do
		if M.feed(c, M.judgeStep(54 * 0.5, 0.5, 18)) then
			raised += 1
		end
	end
	T.eq(raised, 1, "vitesse ×3 continue : un seul signalement")
	T.eq(c.flags, 1, "compteur de signalements")
	-- Téléportation (réapparition, retour à la base) : comptée, jamais signalée
	local tp = M.newTracker()
	T.eq(M.judgeStep(500, 0.5, 18), "saut", "500 studs en un pas = saut")
	T.ok(not M.feed(tp, "saut"), "un saut ne lève pas de signalement")
	T.eq(tp.jumps, 1, "saut compté")
	T.eq(M.judgeStep(0, 0, 18), "ok", "dt nul ignoré")
	-- Œuf : retour du biome 10 (2 400 studs) à 18 studs/s = 133 s ; plausible
	T.ok(M.eggPlausible(2406, 134.4, 18), "retour réel mesuré en Studio (essai 4) plausible")
	-- Même trajet en 30 s : impossible même avec la tolérance
	T.ok(not M.eggPlausible(2406, 30, 18), "retour en 30 s refusé")
	-- Tolérance : 1,5 × plus rapide que la vitesse maximale reste accepté (latence, monture)
	T.ok(M.eggPlausible(1800, 1800 / (18 * 1.5) + 0.01, 18), "limite exacte acceptée")
	T.eq(M.minEggSeconds(100, 0), 0, "vitesse nulle : pas de minimum")

	-- §0.4 : contrôle 3D en vol (aucune sanction automatique)
	T.eq(M.judgeStep3D(9, 7.2, 0.5, 18, 0), "ok", "saut à pied : montée de 7,2 studs acceptée")
	T.eq(M.judgeStep3D(28, 10, 0.5, 56, 20), "ok", "vol en élan et montée")
	T.eq(M.judgeStep3D(20, -17, 0.5, 40, 20), "ok", "piqué : la descente n'est jamais jugée")
	T.eq(M.judgeStep3D(13, 13, 0.5, 40, 22), "ok", "décollage (bond de 26 studs/s)")
	T.eq(M.judgeStep3D(5, 30, 0.5, 40, 20), "rapide", "montée de 60 studs/s : trop rapide")
	T.eq(M.judgeStep3D(45, 0, 0.5, 40, 20), "rapide", "vol horizontal à 90 studs/s pour 40 permis")
	T.eq(M.judgeStep3D(0, 80, 0.5, 40, 20), "saut", "80 studs vers le haut d'un coup : téléportation comptée")
	T.eq(M.judgeStep3D(10, 10, 0, 40, 20), "ok", "dt nul ignoré")
	-- retour d'œuf en volant : le temps minimal suit la vitesse de vol avec l'œuf
	T.ok(M.eggPlausible(2400, 2400 / (32 * 1.5) + 0.1, 32), "retour en vol à 32 studs/s plausible")
	T.ok(not M.eggPlausible(2400, 2400 / (32 * 1.5) - 5, 32), "plus rapide que le vol permis : refusé")
end
