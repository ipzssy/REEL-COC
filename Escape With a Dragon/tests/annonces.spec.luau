--!nocheck
-- Audit avant lancement (C15) : une annonce d'œuf rare au plus toutes les 20 secondes, tous biomes confondus. Exécute le
-- VRAI passage d'EggService (pris tel quel dans le fichier) avec une horloge et un catalogue remplacés.
local fs = require("@lune/fs")
local luau = require("@lune/luau")

local source = string.gsub(fs.readFile("src/ServerScriptService/Server/Services/EggService.luau"), "\r", "")
local ecart = tonumber(string.match(source, "local ANNONCE_MIN = (%d+)"))
local passage = string.match(source, '\n(\tif\n\t\tnot rendu\n.-notifyAll%("RareEgg".-\n\tend)\n')

return function(T)
	T.ok(ecart ~= nil and passage ~= nil, "règle d'annonce trouvée dans EggService")
	if not ecart or not passage then
		return
	end
	local rangs = { Commun = 1, Legendaire = 5, Mythique = 6 }
	local maintenant, annonces = 100, 0
	local E = {
		os = {
			clock = function()
				return maintenant
			end,
		},
		Catalog = {
			rarityRank = function(r)
				return rangs[r]
			end,
		},
		Session = {
			rarityName = function(r)
				return r
			end,
			notifyAll = function(genre)
				T.eq(genre, "RareEgg", "genre de l'annonce")
				annonces += 1
			end,
		},
		ANNONCE_MIN = ecart,
	}
	local apparition = luau.load(
		"local E = ...\nlocal os, Catalog, Session, ANNONCE_MIN = E.os, E.Catalog, E.Session, E.ANNONCE_MIN\n"
			.. "local derniereAnnonce = -math.huge\n"
			.. "return function(content, rendu, biome)\n"
			.. passage
			.. "\nend",
		{ debugName = "EggService (annonce)" }
	)(E)
	local function oeuf(rarete, rendu)
		apparition({ rarity = rarete }, rendu, { name = "Biome" })
	end
	oeuf("Commun")
	T.eq(annonces, 0, "œuf commun : rien")
	for _ = 1, 12 do -- douze œufs légendaires en trois secondes
		oeuf("Legendaire")
		maintenant += 0.25
	end
	T.eq(annonces, 1, "rafale d'œufs légendaires : une seule annonce")
	maintenant = 100 + ecart - 0.5
	oeuf("Mythique")
	T.eq(annonces, 1, "toujours une seule juste avant la fin du délai")
	maintenant = 100 + ecart + 0.5
	oeuf("Mythique", {})
	T.eq(annonces, 1, "œuf rendu au nid après un vol raté : pas d'annonce")
	oeuf("Mythique")
	T.eq(annonces, 2, "annonce suivante une fois le délai passé")
end
