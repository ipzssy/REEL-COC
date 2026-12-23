--!strict
-- Forme grossière d'un décor sans collision (audit F310) : une grille de cases pleines ou vides dans la boîte de son
-- maillage. Logique pure, sans API Roblox (tests/formedecor.spec.luau). Les données viennent de
-- tools/studio/formes_decor.luau (Client/Controllers/FormesDecor) ; Controllers/VueDegagee s'en sert.
local FormeDecor = {}

export type Forme = { x: number, y: number, z: number, cases: { boolean } }

local LETTRES = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local VALEUR: { [number]: number } = {}
for i = 1, #LETTRES do
	VALEUR[string.byte(LETTRES, i)] = i - 1
end

-- « 10 8 10 AAB… » : nombre de cases en x, y et z, puis six cases par lettre, x d'abord, puis y, puis z
function FormeDecor.lire(texte: string): Forme?
	local a, b, c, lettres = string.match(texte, "^(%d+) (%d+) (%d+) (%S+)$")
	local x, y, z = tonumber(a), tonumber(b), tonumber(c)
	if not x or not y or not z or not lettres then
		return nil
	end
	local n = x * y * z
	if #lettres ~= math.ceil(n / 6) then
		return nil
	end
	local cases = table.create(n, false)
	for i = 1, #lettres do
		local v = VALEUR[string.byte(lettres, i)]
		if not v then
			return nil
		end
		for k = 0, 5 do
			local j = (i - 1) * 6 + k + 1
			if j <= n and bit32.extract(v, k) == 1 then
				cases[j] = true
			end
		end
	end
	return { x = x, y = y, z = z, cases = cases }
end

-- position dans la boîte, de 0 à 1 sur chaque axe ; faux en dehors
function FormeDecor.plein(f: Forme, u: number, v: number, w: number): boolean
	if u < 0 or v < 0 or w < 0 or u >= 1 or v >= 1 or w >= 1 then
		return false
	end
	return f.cases[1 + math.floor(u * f.x) + f.x * (math.floor(v * f.y) + f.y * math.floor(w * f.z))]
end

-- vrai si le segment o + t·d (t de 0 à `long`, unités de la boîte) rencontre une case pleine ; un point tous les `pas`
function FormeDecor.traverse(
	f: Forme,
	ox: number,
	oy: number,
	oz: number,
	dx: number,
	dy: number,
	dz: number,
	long: number,
	pas: number
): boolean
	local t0, t1 = 0, long
	for _, a in { { ox, dx }, { oy, dy }, { oz, dz } } do
		local o, d = a[1], a[2]
		if math.abs(d) < 1e-9 then
			if o < 0 or o >= 1 then
				return false
			end
		else
			local e, s = -o / d, (1 - o) / d
			t0, t1 = math.max(t0, math.min(e, s)), math.min(t1, math.max(e, s))
		end
	end
	local t = t0
	while t <= t1 do
		if FormeDecor.plein(f, ox + dx * t, oy + dy * t, oz + dz * t) then
			return true
		end
		t += pas
	end
	return false
end

return FormeDecor
