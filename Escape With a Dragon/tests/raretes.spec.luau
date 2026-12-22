-- Audit F60 : le nom d'une rareté se lit partout. Contraste (méthode WCAG) d'au moins 4,5 sur les deux fonds utilisés :
-- cartouche brun des socles de Roll et parchemin du panneau des probabilités.
local fs = require("@lune/fs")
local serde = require("@lune/serde")
local C = require("../src/ReplicatedStorage/Shared/Config/CouleursRarete")
local CARTOUCHE, PARCHEMIN = "462c1a", "fcecc4"

local function canal(v: number): number
	v /= 255
	return if v <= 0.03928 then v / 12.92 else ((v + 0.055) / 1.055) ^ 2.4
end
local function luminance(h: string): number
	h = string.gsub(h, "#", "")
	local r, g, b =
		tonumber(string.sub(h, 1, 2), 16), tonumber(string.sub(h, 3, 4), 16), tonumber(string.sub(h, 5, 6), 16)
	return 0.2126 * canal(r) + 0.7152 * canal(g) + 0.0722 * canal(b)
end
local function contraste(a: string, b: string): number
	local x, y = luminance(a), luminance(b)
	return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05)
end

return function(T)
	local D = serde.decode("json", fs.readFile("DRAGON_DATABASE.json"))
	T.eq(#D.rarities, 12, "12 raretés")
	for _, r in D.rarities do
		local sombre, clair = C.SurSombre[r.id] or r.color, C.SurClair[r.id] or r.color
		T.ok(contraste(sombre, CARTOUCHE) >= 4.5, r.id .. " : lisible sur fond sombre")
		T.ok(contraste(clair, PARCHEMIN) >= 4.5, r.id .. " : lisible sur parchemin")
	end
end
