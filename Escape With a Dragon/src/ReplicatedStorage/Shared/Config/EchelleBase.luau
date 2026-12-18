--!strict
-- Bases plus compactes (corrections du propriétaire après son essai de la V296, 2026-12-18) : « Réduis encore la taille
-- des bases. Tout doit être plus proche, compact et pratique. »
-- Facteur unique appliqué à TOUTE la base : WorldBuilder construit la base aux cotes d'origine (valeurs « Brut ») puis la
-- réduit d'un bloc (Model:ScaleTo autour de l'origine de la base) ; Layout et HabitatsVol exposent au jeu les positions
-- déjà réduites du même facteur. Les 12 biomes, le village et la barrière ne sont PAS concernés.
-- PROVISOIRE : 0,8 (110 × 110 studs -> 88 × 88). Avant : 1.
return 0.8
