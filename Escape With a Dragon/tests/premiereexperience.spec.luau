-- V253 : première expérience (Shared/Logic/PremiereExperience) : attente du dragon de départ, 1er lot avancé.
local PE = require("../src/ReplicatedStorage/Shared/Logic/PremiereExperience")
local GC = require("../src/ReplicatedStorage/Shared/Config/GameConfig")

return function(t)
	local cfg = { DureeOrbePremierLot = 1, AttenteMax = 20, AttenteApresBienvenue = 8, DelaiApresCaresse = 1.2 }
	-- client muet : départ au plus tard AttenteMax après le chargement
	local e = PE.nouvelle("u1", 100, cfg)
	t.ok(not PE.liberee(e, 119.9), "attend le joueur")
	t.ok(PE.liberee(e, 120), "jamais plus de AttenteMax secondes")
	-- accueil puis caresse : départ avancé, jamais retardé
	local f = PE.nouvelle("u1", 0, cfg)
	PE.bienvenue(f, 5.5, cfg)
	t.eq(f.libereA, 13.5, "après l'accueil : au plus 8 s d'attente")
	PE.bienvenue(f, 9, cfg)
	t.eq(f.libereA, 13.5, "accueil compté une seule fois")
	PE.caresse(f, 9, cfg)
	t.eq(f.libereA, 10.2, "caresse : départ juste après le geste")
	PE.caresse(f, 9.5, cfg)
	t.eq(f.libereA, 10.2, "caresse comptée une seule fois")
	-- caresse tardive : ne retarde jamais un départ déjà prévu
	local g = PE.nouvelle("u1", 0, cfg)
	PE.caresse(g, 19.5, cfg)
	t.eq(g.libereA, 20, "une caresse ne retarde jamais le départ")
	-- durée d'orbe : avancée pour le 1er lot seulement, jamais plus longue que la normale
	t.eq(PE.dureeOrbe(true, true, 10.3, cfg), 1, "1er lot avancé")
	t.eq(PE.dureeOrbe(true, false, 10.3, cfg), 10.3, "lots suivants : durée normale")
	t.eq(PE.dureeOrbe(false, true, 10.3, cfg), 10.3, "autre dragon : durée normale")
	t.eq(PE.dureeOrbe(true, true, 0.5, cfg), 0.5, "jamais plus lent que la normale")
	-- réglages PROVISOIRES de GameConfig cohérents avec les objectifs (accueil ≤ 6 s)
	local P = GC.PremiereExperience
	t.ok(P.Bienvenue.Duree <= 6, "accueil de 6 s au plus")
	t.ok(P.AttenteApresBienvenue + P.Bienvenue.Duree <= P.AttenteMax, "plafonds cohérents")
	t.ok(P.DureeOrbePremierLot > 0, "durée d'orbe positive")
end
