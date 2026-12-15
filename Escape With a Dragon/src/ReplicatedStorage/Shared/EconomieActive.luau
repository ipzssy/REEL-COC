--!strict
-- CQ V3 interfaces : variante économique de CETTE place (serveur et client calculent la même chose).
local GameConfig = require(script.Parent.Config.GameConfig)
local EconomieVariante = require(script.Parent.Logic.EconomieVariante)
local Economy = require(script.Parent.Logic.Economy)

local nom, variante = EconomieVariante.choisir(GameConfig.Economie, game.PlaceId)

local EconomieActive = { nom = nom, variante = variante }

function EconomieActive.coutAmelioration(id: string, u: { Base: number, Growth: number }, level: number): number
	return EconomieVariante.coutAmelioration(id, u, level, variante, GameConfig.Economie.Implante, Economy.upgradeCost)
end

return EconomieActive
