-- Points de vue de la dernière vérification 3D (audit avant lancement). Studio doit être affiché : fenêtre réduite, la 3D est
-- noire. Aucun effet sur le jeu : les décors de Rebirth ci-dessous sont posés sur des bases sans joueur, pendant un Play.
-- 1. Play avec un profil d'essai isolé (ServerStorage « ProfilVierge »).
-- 2. Serveur : workspace.Monde.Base2/Base3/Base4:SetAttribute("Rebirths", 1 / 6 / 3), attendre 2 s.
-- 3. Capture de chaque vue : { défaut, texte, caméra, point visé, "nuit" si la vue se juge la nuit }.
-- Vérifié le 2026-12-23 (lancer de rayon) : aucune vue n'est bouchée par un mur visible.
local V = Vector3.new
return {
	{ "F31 F238", "incubateurs vus de l'entrée", V(-97, 7, -97), V(-114.6, 3.5, -122) },
	{ "F287", "cristaux au pied d'un incubateur", V(-119, 4, -115.5), V(-123.4, 1.2, -123) },
	{ "F137", "cristaux du collecteur", V(-106.5, 4, -97), V(-110.1, 2, -99.5) },
	{ "F137", "grand cristal du village", V(10, 32, -33), V(0, 29.2, -45) },
	{ "F288", "tapis de vente", V(-104, 7, -73), V(-112.6, 0.1, -81.8) },
	{ "F289", "abreuvoir des lézards", V(-106.5, 3.6, -105), V(-110.5, 0.9, -108.2) },
	{ "F290", "bannière d'une tour d'angle", V(-97, 6.5, -117), V(-87.6, 4, -126) },
	{ "F293", "statue de la piste", V(-123, 5, -98.6), V(-127.7, 3.4, -102.6) },
	{ "F285", "levier du Roll, 6 Rebirths (base 3)", V(-118, 7, 13), V(-126, 1.5, 24) },
	{ "F294", "seuil de la porte, 1 Rebirth (base 2)", V(74, 6, -95), V(90, 0, -95) },
	{ "F295", "cour, 6 Rebirths (base 3)", V(-93, 20, 5), V(-125, 0, 5) },
	{ "F295", "rempart extérieur, 6 Rebirths (base 3)", V(-62, 16, -34), V(-92, 5, -6) },
	{ "F299", "habitats fermés, 3 Rebirths (base 4)", V(112, 16, 5), V(140, 1, 0) },
	{ "F292", "trophées du village", V(-20.5, 7, -29), V(-26.1, 4.6, -36.5) },
	{ "F292", "lanterne du village", V(34, 9, -14), V(41.6, 8.5, -21) },
	{ "F292", "fleurs du village", V(16.5, 4, -2), V(20.7, 1.1, -6.5) },
	{ "F286", "bannières des tours du Colisée", V(62, 26, 266), V(46.4, 18, 226.4) },
	{ "F291", "herses du Colisée", V(94, 9, 186), V(68, 8, 185) },
	{ "F284", "abords de la piste du Colisée", V(20, 12, 146), V(44, 0, 172) },
	{ "F92", "paroi entre les biomes 2 et 3", V(78, 10, -738), V(112, 6, -718) },
	{ "F92", "paroi entre les biomes 3 et 4", V(78, 10, -998), V(112, 6, -978) },
	{ "F92", "pied de la paroi, biome 2", V(70, 12, -690), V(104, 3, -722) },
	{ "F81", "étang du biome 4", V(98, 18, -1008), V(130, 0.5, -1035) },
	{ "F81", "étang du biome 10", V(98, 18, -2568), V(130, 0.5, -2595) },
	{ "F146", "derrière la base 1, vers l'ouest", V(-235, 60, -45), V(-150, 0, -68) },
	{ "F94", "barrière de nuit, porte 1", V(0, 12, -128), V(0, 18, -200), "nuit" },
	{ "F94", "bout du monde, biome 12", V(0, 16, -3236), V(0, 26, -3322), "nuit" },
	{ "F283 F197", "nid 1 du biome 1", V(-40, 12, -246), V(-62, 4, -260), "nuit" },
}
