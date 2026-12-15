--!strict
-- CQ V3 interfaces : choix de la variante économique et prix qui en dépendent (logique pure, testée par Lune).
-- La variante demandée (GameConfig.Economie.Active) n'est appliquée que sur une place privée listée ; partout
-- ailleurs, et pour toute valeur inconnue, c'est F4 : le jeu principal ne peut pas basculer par erreur.
local V = {}

export type Config = {
	Active: string,
	PlacesPrivees: { number },
	Variantes: { [string]: { [string]: any } },
	Implante: { [string]: boolean },
}

function V.choisir(cfg: Config, placeId: number): (string, { [string]: any })
	local nom = cfg.Active
	if nom ~= "F4" and cfg.Variantes[nom] and table.find(cfg.PlacesPrivees, placeId) then
		return nom, cfg.Variantes[nom]
	end
	return "F4", cfg.Variantes.F4 or {}
end

-- Prix du prochain niveau `level` de l'amélioration `id` (même formule que tests/progression_sim.luau).
-- Seuls les mécanismes marqués `Implante` agissent.
function V.coutAmelioration(
	id: string,
	u: { Base: number, Growth: number },
	level: number,
	variante: { [string]: any },
	implante: { [string]: boolean },
	upgradeCost: (number, number, number) -> number -- Economy.upgradeCost (les modules de logique ne se requièrent pas)
): number
	local soft = variante.strengthSoft
	if id == "Strength" and soft and implante.strengthSoft and level >= soft.from then
		return upgradeCost(u.Base, u.Growth, soft.from) * soft.growth ^ (level - soft.from)
	end
	return upgradeCost(u.Base, u.Growth, level)
end

return V
