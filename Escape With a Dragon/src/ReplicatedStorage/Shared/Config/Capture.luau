--!strict
-- V324 (brief §15-16) : réglages du NOUVEAU SYSTÈME DE CAPTURE et de la synchro de poursuite.
-- Rattrapé par un gardien : impact court (recul + étourdissement bref), l'œuf tombe au sol à l'endroit de l'impact
-- (ramené sur le sol valide le plus proche), le joueur reste dans la zone sauvage et peut le reprendre ; le gardien
-- va le chercher et le rapporte à son nid s'il l'atteint avant. Logique pure : Shared/Logic/Capture (testée).
-- Toutes les valeurs sont PROVISOIRES (à mesurer en jeu).

local Capture = {}

Capture.EtourdissementSecondes = 0.8 -- PROVISOIRE : immobile après l'impact (remplace Eggs.CatchStunSeconds = 1,5)
Capture.ProtectionSecondes = 3.0 -- PROVISOIRE : aucun nouvel impact pendant ce délai (pas d'impacts répétés)
Capture.ReculVitesse = 34 -- PROVISOIRE : studs/s horizontaux du recul (appliqué par le client à SON personnage)
Capture.ReculHaut = 18 -- PROVISOIRE : petit saut vers le haut au recul
Capture.PrioriteVoleurSecondes = 6 -- PROVISOIRE : seul le joueur rattrapé peut reprendre l'œuf pendant ce délai
Capture.PorteeReprise = 12 -- studs : invite « Reprendre l'œuf » (distance revérifiée par le serveur)
Capture.MaintienReprise = 0.25 -- s d'appui de l'invite
Capture.DureeMaxSol = 45 -- PROVISOIRE : un œuf resté au sol (gardien occupé ou bloqué) retourne seul à son nid
Capture.DelaiGardien = 3.5 -- PROVISOIRE (V324, essai en jeu : à 0,6 s le gardien, collé à l'œuf, le reprenait avant que le joueur puisse réagir) : le gardien reprend son souffle avant d'aller chercher l'œuf
Capture.FacteurVitesseGardien = 0.7 -- PROVISOIRE : vitesse du gardien qui va chercher l'œuf (× vitesse de poursuite)
Capture.PorteeGardien = 3 -- studs au-delà de la demi-longueur du corps : le gardien ramasse l'œuf
Capture.MargeMurs = 10 -- studs : l'œuf tombé reste à cette distance des bords du couloir
Capture.MargeVillage = 12 -- studs : l'œuf tombé reste dans la zone sauvage (jamais au village)
Capture.MargeFond = 8 -- studs : jamais au-delà du fond du biome 12
Capture.HauteurSolMax = 30 -- studs : un appui plus haut (toit, arche, rocher) n'est pas un sol valide pour l'œuf
Capture.EcartSolMax = 10 -- PROVISOIRE : studs d'écart max avec le sol du chemin (rocher, arbre : inaccessible)
Capture.HauteurOeufAuSol = 0.15 -- studs : base de l'œuf au-dessus du sol trouvé

return Capture
