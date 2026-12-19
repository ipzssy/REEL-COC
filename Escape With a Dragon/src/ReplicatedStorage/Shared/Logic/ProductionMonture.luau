--!strict
-- V324 corrections (2026-12-19, retour du propriétaire : « le joueur ne doit pas perdre l'intégralité de ses revenus
-- lorsqu'il monte son seul dragon »). Logique pure (aucune API Roblox), testée par tests/productionmonture.spec.luau ;
-- utilisée par ProductionService (serveur, crédit au collecteur) et UI/Donnees (client, « +X /min » du HUD).
--
-- Règles :
--  * La monture du joueur (rôle « mount », hors habitat) et le dragon de départ PENDANT la balade (il a quitté son
--    habitat) produisent à GameConfig.Production.MontureRatio de leur rythme normal.
--  * Aucune orbe ne vole : la production réduite est créditée DIRECTEMENT au collecteur, orbe entière par orbe entière
--    (aucune duplication : le dragon n'a pas d'habitat, donc aucun vol groupé ne compte la même orbe).
--  * Collecteur plein : la production réduite s'arrête, comme celle des habitats (rien n'est accumulé en douce).

local ProductionMonture = {}

export type Dragon = { slot: number?, role: string?, [string]: any }

-- uid du dragon qui produit au rythme réduit, nil sinon. `monteUid` = dragon actuellement monté (ou nil).
function ProductionMonture.uid(dragons: { [string]: Dragon }, monteUid: string?): string?
	if monteUid then
		local d = dragons[monteUid]
		if d and not d.slot then
			return monteUid
		end
	end
	for uid, d in dragons do
		if d.role == "mount" and not d.slot then
			return uid
		end
	end
	return nil
end

-- Avance la fraction d'orbe accumulée de `dt` secondes. Renvoie (orbes entières à créditer, nouvelle fraction).
function ProductionMonture.avancer(
	fraction: number,
	dt: number,
	dureeOrbe: number,
	ratio: number,
	collecteurPlein: boolean
): (number, number)
	if collecteurPlein or dureeOrbe <= 0 or ratio <= 0 or dt <= 0 then
		return 0, fraction
	end
	local f = fraction + dt * ratio / dureeOrbe
	local n = math.floor(f + 1e-9) -- (arrondi des petits pas de 0,25 s)
	return n, math.max(0, f - n)
end

return ProductionMonture
