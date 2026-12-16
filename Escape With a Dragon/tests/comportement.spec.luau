local C = require("../src/ReplicatedStorage/Shared/Logic/ComportementDragon")
return function(T)
	local tout = {
		Regard = 1,
		Baillement = 1,
		Secoue = 1,
		Toilettage = 1,
		Etirement = 1,
		Content = 1,
		Flaire = 1,
		Gratte = 1,
		Sommeil = 1,
	}
	-- répartition conforme aux poids
	local n, compte = 10000, {}
	for i = 0, n - 1 do
		local g = C.geste(tout, i / n)
		compte[g] = (compte[g] or 0) + 1
	end
	T.eq(compte.Regard, 2500, "Regard : 5 / 20")
	T.eq(compte.Content, 500, "Content : 1 / 20, rare")
	T.eq(compte.Flaire, 1500, "Flaire : 3 / 20 (lot 2)")
	-- seuls les gestes disponibles
	T.eq(C.geste({ Regard = 1 }, 0.99), "Regard", "un seul geste disponible")
	T.eq(C.geste({ Vol = 1, Repos = 1 }, 0.5), nil, "aucun geste de vie : rien")
	T.eq(C.geste({}, 0), nil, "jeu vide")
	-- délais bornés
	T.eq(C.delai(0), C.DELAI_MIN, "délai minimal")
	T.ok(C.delai(0.999) < C.DELAI_MAX, "délai maximal exclu")
	-- sommeil : la nuit seulement, une partie des dragons, jamais sans animation
	T.eq(C.boucle(tout, false, 0.1), "Repos", "le jour : repos")
	T.eq(C.boucle(tout, true, 0.1), "Sommeil", "la nuit, graine basse : dort")
	T.eq(C.boucle(tout, true, 0.9), "Repos", "la nuit, graine haute : reste éveillé")
	T.eq(C.boucle({ Repos = 1 }, true, 0.1), "Repos", "sans animation Sommeil : repos")
	local dorment = 0
	for i = 0, 999 do
		if C.boucle(tout, true, i / 1000) == "Sommeil" then
			dorment += 1
		end
	end
	T.eq(dorment, 350, "35 % des dragons dorment la nuit")
	-- grande livraison : profil de famille (multiplicateurs de poids)
	local n2, c2 = 20000, {}
	for i = 0, n2 - 1 do
		local g = C.geste(tout, i / n2, { Content = 3, Regard = 0 })
		c2[g] = (c2[g] or 0) + 1
	end
	T.eq(c2.Regard, nil, "profil : Regard à 0, jamais tiré")
	T.eq(c2.Content, 3529, "profil : Content ×3 → 3 / 17 (Regard retiré)")
	-- lot 2 : salut au propriétaire
	T.ok(C.salue(10, true, -100, 0, false), "entre dans le rayon : salue")
	T.ok(not C.salue(10, false, -100, 0, false), "déjà proche : ne resalue pas")
	T.ok(not C.salue(30, true, -100, 0, false), "trop loin")
	T.ok(not C.salue(10, true, -5, 0, false), "a salué il y a 5 s")
	T.ok(not C.salue(10, true, -100, 0, true), "endormi : ne salue pas")
end
