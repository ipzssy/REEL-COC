--!strict
-- CQ final phase 1 : les lézards suivent-ils la production des dragons ? (logique pure, tests/transport.spec.luau)
-- Débit d'un lézard = même formule que LizardService.throughput : capacité / (2 × trajet + 0,5 s).
local Transport = {}

-- orbes par minute qu'un lézard peut porter du collecteur à la vente
function Transport.debitMin(capacite: number, vitesse: number, bonus: number, longueur: number): number
	local trajet = longueur / math.max(1e-6, vitesse * bonus)
	return capacite * 60 / (2 * trajet + 0.5)
end

-- "ok" : marge confortable ; "juste" : moins de Marge de réserve ; "deborde" : les orbes s'accumulent
Transport.Marge = 0.15 -- PROVISOIRE
function Transport.etat(productionMin: number, transportMin: number): string
	if productionMin <= 0 then
		return "ok"
	end
	if transportMin < productionMin then
		return "deborde"
	elseif transportMin < productionMin * (1 + Transport.Marge) then
		return "juste"
	end
	return "ok"
end

return Transport
