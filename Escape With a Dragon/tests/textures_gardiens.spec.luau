-- Lot 26 (F485) : remplissage du fond noir des textures des gardiens (tools/studio/install_textures_gardiens.luau).
-- Les fonctions « remplir » et « raccorder » sont extraites du script d'installation et essayées sur une petite image fabriquée ici.
local fs = require("@lune/fs")
local luau = require("@lune/luau")

local source = fs.readFile("tools/studio/install_textures_gardiens.luau"):gsub("\r\n", "\n")

return function(T)
	local corps = source:match("%-%- DEBUT remplir\n(.-)%-%- FIN remplir")
	T.ok(corps ~= nil, "fonction « remplir » trouvée dans le script")
	local remplir = luau.load((corps :: string) .. "\nreturn remplir", { debugName = "remplir" })()

	local L, H = 24, 16
	local ROUGE, BLEU, NOIR = 0xFF0000FF, 0xFFFF0000, 0xFF000000 -- octets R, V, B, A
	local function image(peindre: (number, number) -> number): buffer
		local b = buffer.create(L * H * 4)
		for y = 0, H - 1 do
			for x = 0, L - 1 do
				buffer.writeu32(b, (y * L + x) * 4, peindre(x, y))
			end
		end
		return b
	end
	local function lire(b: buffer, x: number, y: number): number
		return buffer.readu32(b, (y * L + x) * 4)
	end

	-- deux îlots peints, le reste sur fond noir, et une tranche fine posée sur le noir (le défaut réel)
	local function deuxIlots(x: number, y: number): number
		if x >= 2 and x <= 5 and y >= 4 and y <= 11 then
			return ROUGE
		elseif x >= 18 and x <= 21 and y >= 4 and y <= 11 then
			return BLEU
		end
		return NOIR
	end
	local px = image(deuxIlots)
	local n, gardees = remplir(px, L, H, { { 2, 4, 6, 4, 6, 12 }, { 8, 2, 8.6, 2, 8.3, 14 } })
	T.eq(n, L * H - 64, "tout le fond noir est rempli")
	T.eq(gardees, 0, "une tranche fine n'est pas prise pour une face noire")
	local intacts, plusNoir, proche = true, true, true
	for y = 0, H - 1 do
		for x = 0, L - 1 do
			local avant, apres = deuxIlots(x, y), lire(px, x, y)
			intacts = intacts and (avant == NOIR or avant == apres)
			plusNoir = plusNoir and apres ~= NOIR
			if x <= 9 then
				proche = proche and apres == ROUGE
			elseif x >= 14 then
				proche = proche and apres == BLEU
			end
		end
	end
	T.ok(intacts, "aucun pixel peint ne change")
	T.ok(plusNoir, "plus de noir autour des îlots")
	T.ok(proche, "chaque pixel prend la couleur de l'îlot le plus proche")

	-- bord adouci de l'îlot (rouge mêlé de noir) : il redevient franc, et c'est le rouge franc qui remplit le fond
	local SOMBRE = 0xFF000060
	local adoucie = image(function(x, y)
		if x >= 3 and x <= 8 and y >= 4 and y <= 11 then
			return if x == 3 or x == 8 or y == 4 or y == 11 then SOMBRE else ROUGE
		end
		return NOIR
	end)
	remplir(adoucie, L, H, {})
	T.eq(lire(adoucie, 3, 7), ROUGE, "le liseré sombre reprend la couleur franche")
	T.eq(lire(adoucie, 0, 7), ROUGE, "le fond ne reçoit pas le liseré sombre")
	T.eq(lire(adoucie, 5, 7), ROUGE, "l'intérieur ne change pas")

	-- une vraie face noire, large, garde sa couleur et la donne à ses voisins
	local noire = image(function(x, y)
		return if x >= 2 and x <= 5 and y >= 4 and y <= 11 then ROUGE else NOIR
	end)
	local _, g = remplir(noire, L, H, { { 14, 2, 22, 2, 22, 14 } })
	T.eq(g, 1, "face noire large reconnue")
	T.eq(lire(noire, 21, 4), NOIR, "la vraie face noire reste noire")
	T.eq(lire(noire, 7, 8), ROUGE, "le fond près de l'îlot est rempli")

	-- image entièrement noire : rien à propager, rien ne change
	local vide = image(function()
		return NOIR
	end)
	T.eq((remplir(vide, L, H, {})), 0, "image noire laissée telle quelle")

	-- raccord : la tranche prend la couleur de la face qu'elle touche sur le modèle, pas celle de l'îlot voisin dans l'image
	local corps2 = source:match("%-%- DEBUT raccorder\n(.-)%-%- FIN raccorder")
	T.ok(corps2 ~= nil, "fonction « raccorder » trouvée dans le script")
	local raccorder = luau.load((corps2 :: string) .. "\nreturn raccorder", { debugName = "raccorder" })()
	local VERT = 0xFF00FF00
	local function bicolore(x: number, y: number): number
		if x >= 2 and x <= 5 and y >= 4 and y <= 11 then
			return if y <= 7 then ROUGE else VERT -- moitié haute rouge, moitié basse verte
		end
		return deuxIlots(x, y)
	end
	local avant, modele = image(bicolore), image(bicolore)
	local tris = {
		{ 2, 4, 6, 4, 2, 12 }, -- face peinte, sommets 1, 2, 3
		{ 18, 4, 22, 4, 18, 12 }, -- face bleue, sans rapport
		{ 15, 3, 15.2, 12, 15.8, 7 }, -- tranche posée près du bleu, mais qui touche la première face (arête 3-1)
		{ 12, 3, 12.5, 12, 12.9, 7 }, -- tranche qui ne touche que la tranche précédente
		{ 23, 3, 23.2, 12, 23.8, 7 }, -- petite pièce seule
	}
	remplir(modele, L, H, tris)
	T.eq(lire(modele, 15, 7), BLEU, "avant raccord, la tranche a la couleur de l'îlot voisin")
	local raccords, seules =
		raccorder(modele, avant, L, H, tris, { { 1, 2, 3 }, { 4, 5, 6 }, { 3, 1, 7 }, { 1, 7, 8 }, { 9, 10, 11 } })
	T.eq(raccords, 2, "deux tranches raccordées")
	T.eq(seules, 1, "une petite pièce sans voisine")
	T.eq(lire(modele, 15, 4), VERT, "un bout de la tranche suit le bas de la face")
	T.eq(lire(modele, 15, 11), ROUGE, "l'autre bout suit le haut de la face")
	T.eq(lire(modele, 12, 11), ROUGE, "la tranche suivante est raccordée de proche en proche")
	T.ok(lire(modele, 23, 7) ~= BLEU, "la petite pièce suit la tranche d'à côté")
	local peintsIntacts = true
	for y = 0, H - 1 do
		for x = 0, L - 1 do
			peintsIntacts = peintsIntacts and (bicolore(x, y) == NOIR or bicolore(x, y) == lire(modele, x, y))
		end
	end
	T.ok(peintsIntacts, "le raccord ne touche aucun pixel peint")

	-- garde-fous du script d'installation
	T.ok(
		source:find('m:SetAttribute("TextureAvant", origine)', 1, true) ~= nil,
		"ancien identifiant gardé pour revenir en arrière"
	)
	T.ok(source:find('ETAPE == "annuler"', 1, true) ~= nil, "retour en arrière prévu")
end
