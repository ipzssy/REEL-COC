--!strict
-- Base de référence (contrôle qualité V248 du propriétaire, 2026-12-18) : « construire une base de référence
-- magnifique… ne pas généraliser une architecture médiocre aux quatre bases ».
-- Les bases listées ici reçoivent la NOUVELLE architecture (WorldBuilder.buildBaseReference : forteresse médiévale
-- naturelle, relief, végétation, bâtiments à colombages, signalétique intégrée) ; les autres gardent l'architecture
-- précédente, pour comparer avant/après dans la même place. Le gameplay (stations, invites, perchoirs) est identique.
-- Module pur (aucune API Roblox). Voir BASE_DESIGN.md, section « Base de référence V248 ».

local BaseReference = {}

-- PROVISOIRE : seule la base 1 est construite avec la nouvelle architecture tant que le propriétaire ne l'a pas validée.
BaseReference.Bases = { [1] = true } :: { [number]: boolean }

function BaseReference.estReference(index: number): boolean
	return BaseReference.Bases[index] == true
end

return BaseReference
