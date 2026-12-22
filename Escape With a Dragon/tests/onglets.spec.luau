-- Audit F149 : ruban, onglets, argent et croix tiennent toujours dans l'en-tête des fenêtres, sur tous les formats.
local O = require("../src/ReplicatedStorage/Shared/Logic/Onglets")

-- largeur des mots en FredokaOne pour une taille de 1 (TextService:GetTextSize, relevé dans Studio le 2026-12-22)
local MOTS = {
	Collection = 4.09,
	Fusion = 2.61,
	Montures = 3.85,
	Selles = 2.37,
	Compagnons = 5.17,
	Dragons = 3.34,
	Lezards = 3.19,
	Oeufs = 2.19,
	Mutations = 4.11,
	Orbes = 2.41,
	Fioles = 2.38,
	Incubation = 4.24,
	MesOeufs = 3.89,
}
local GROUPES = {
	{ nom = "antre", titre = 7.41, onglets = { "Collection", "Fusion", "Montures", "Selles", "Compagnons" } },
	{ nom = "index", titre = 2.35, onglets = { "Dragons", "Lezards", "Oeufs", "Mutations" } },
	{ nom = "sac", titre = 1.5, onglets = { "Orbes", "Oeufs", "Fioles" } },
	{ nom = "oeufs", titre = 4.3, onglets = { "Incubation", "MesOeufs" } },
}
-- largeur de fenêtre (Hud.TAILLES) ; icône ; hauteur d'en-tête ; taille du titre et des onglets (1,15 au moins sur téléphone)
local FORMATS = {
	{ nom = "PC", l = 86, icone = 5.8, tete = 4.9, titre = 2.35, texte = 1.08 },
	{ nom = "Tablet", l = 75.5, icone = 5.8, tete = 4.9, titre = 2.35, texte = 1.08 },
	{ nom = "Phone", l = 77, icone = 5, tete = 4.4, titre = 2, texte = 1.15 },
	{ nom = "Console", l = 86, icone = 5.8, tete = 4.9, titre = 2.35, texte = 1.08, manette = true },
}

return function(T)
	local sansRuban, pleins = 0, 0
	for _, f in FORMATS do
		for _, g in GROUPES do
			for retrait = 0, 9 do -- place laissée aux boutons de Roblox, en haut à gauche
				local gauche = retrait + f.icone + 0.4
				local textes = {}
				for i, mot in g.onglets do
					textes[i] = MOTS[mot] * f.texte
				end
				-- Royaume.largeurRuban : texte + bouts de ruban ; au moins 3,6 fois sa hauteur
				local h = (f.tete - 1.1) * 1.25
				local ruban = math.max(h * 3.6, g.titre * f.titre * 0.86 * 1.02 + 177 * h / 72)
				local part, marge = O.repartir(f.l, gauche, textes, ruban, f.manette == true)
				local n = #textes
				local total = gauche + 0.4 + (n + 1) * O.Ecart + (if part then ruban * part else 0)
				if f.manette then
					total += O.Gachettes
				end
				for _, t in textes do
					total += t + 2 * marge
				end
				local ou = `{f.nom} · {g.nom} · retrait {retrait}`
				T.ok(
					total + O.Bourse + O.Croix <= f.l + 1e-6,
					ou .. ` : {string.format("%.1f", total)} rem, l'argent et la croix restent libres`
				)
				T.ok(marge >= O.MargeMin and marge <= 0.95, ou .. " : marge des onglets")
				T.ok(part == nil or (part >= 0.75 and part <= 1), ou .. " : ruban lisible ou absent")
				if part == nil then
					sansRuban += 1
				elseif part == 1 then
					pleins += 1
				end
			end
		end
	end
	T.ok(pleins > 0 and sansRuban > 0, "les deux cas existent : ruban entier, ruban retiré")
	-- sur ordinateur, rien ne change : ruban entier et marges d'origine
	local part, marge = O.repartir(86, 6.2, { 4.4, 2.8, 4.2, 2.6, 5.6 }, 20, false)
	T.eq(part, 1, "ordinateur : ruban entier")
	T.eq(marge, 0.95, "ordinateur : marges d'origine")
end
