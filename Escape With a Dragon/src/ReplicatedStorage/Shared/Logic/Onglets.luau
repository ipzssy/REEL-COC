--!strict
-- Place du ruban et des onglets dans l'en-tête d'une fenêtre (audit F149), logique PURE (tests/onglets.spec.luau).
-- Cinq onglets (antre des dragons) débordaient : sur téléphone et sur tablette, « Compagnons » passait sous la croix et
-- l'argent, impossible à toucher. La place est calculée avant de dessiner : le ruban rétrécit d'abord, puis disparaît
-- (l'onglet blanc et l'icône disent déjà la page) ; en dernier, les onglets se resserrent. Tout en rem.
local Onglets = {}

Onglets.Ecart = 0.45 -- entre deux éléments de la ligne
Onglets.Croix = 5.2 -- croix et sa marge
Onglets.Bourse = 7.8 -- place gardée pour l'argent (« 999,9 Qa ») ou un compteur
Onglets.Gachettes = 6.05 -- repères LB et RB de la manette, écarts compris
Onglets.MargeMin = 0.3

-- largeur : fenêtre ; gauche : ce qui précède le ruban (retrait, icône) ; textes : largeur de chaque libellé ; ruban :
-- largeur voulue. Renvoie l'échelle du ruban (nil : pas de ruban) et la marge intérieure des onglets.
function Onglets.repartir(
	largeur: number,
	gauche: number,
	textes: { number },
	ruban: number,
	manette: boolean
): (number?, number)
	local n = #textes
	local fixe = gauche + 0.4 + (n + 1) * Onglets.Ecart + Onglets.Croix + Onglets.Bourse
	if manette then
		fixe += Onglets.Gachettes
	end
	for _, t in textes do
		fixe += t
	end
	for _, marge in { 0.95, 0.7 } do
		local part = (largeur - fixe - 2 * n * marge) / math.max(0.1, ruban)
		if part >= 0.75 then
			return math.min(1, part), marge
		end
	end
	return nil, math.clamp((largeur - fixe) / (2 * n), Onglets.MargeMin, 0.95)
end

return Onglets
