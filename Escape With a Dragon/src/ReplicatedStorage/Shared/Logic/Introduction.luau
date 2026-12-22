--!strict
-- V324 (brief du propriétaire, §1) : INTRODUCTION des 90 premières secondes. Logique PURE, testée par
-- tests/introduction.spec.luau, branchée par IntroService (serveur) et affichée par Controllers/IntroFx (client).
-- Le joueur commence SANS dragon ni lézard. Étapes (durées visées, jamais imposées) :
--   oeuf        0-10 s  découvrir l'œuf lumineux et le prendre (premier vol d'œuf)
--   fuite      10-25 s  le gardien se réveille : rapporter l'œuf à la base
--   couveuse   25-30 s  déposer l'œuf dans la couveuse (chemin lumineux)
--   incubation 30-35 s  premier œuf : incubation de quelques secondes
--   monter     35-50 s  éclosion du dragon RARE garanti (cinématique), puis monter dessus
--   envol      50-65 s  décoller et passer quelques anneaux lumineux
--   piste      65-90 s  courir avec l'œuf sur la piste d'entraînement : premiers gains de vitesse
--   libre               fin : le joueur est libre
-- Le serveur ne fait avancer l'introduction que sur des faits réels (Session.fact). « passer » la termine à tout moment
-- et donne le dragon de départ s'il n'a pas encore éclos (une seule fois par profil : drapeau dragonDonne).
local Introduction = {}

export type Etat = { etape: string, dragonDonne: boolean, debut: number, fin: number? }

Introduction.Ordre = { "oeuf", "fuite", "couveuse", "incubation", "monter", "envol", "piste", "libre" }
Introduction.Rang = {} :: { [string]: number }
for i, e in Introduction.Ordre do
	Introduction.Rang[e] = i
end

-- fait -> étape atteinte (on n'avance jamais en arrière, sauf l'œuf perdu pendant la fuite)
local AVANCE: { [string]: string } = {
	egg_stolen = "fuite",
	egg_secured = "couveuse",
	egg_incubated = "incubation",
	egg_hatched = "monter",
	monte_dragon = "envol",
	intro_anneaux = "piste",
	piste_gain = "libre",
}

function Introduction.nouvelle(now: number): Etat
	return { etape = "oeuf", dragonDonne = false, debut = now }
end

-- profil existant (joueur d'avant la V324) : introduction déjà terminée, rien ne change pour lui
function Introduction.terminee(now: number): Etat
	return { etape = "libre", dragonDonne = true, debut = now, fin = now }
end

function Introduction.active(e: Etat?): boolean
	return e ~= nil and e.etape ~= "libre"
end

-- Applique un fait ; renvoie vrai si l'étape a changé.
function Introduction.fait(e: Etat, fait: string, now: number): boolean
	if e.etape == "libre" then
		return false
	end
	-- audit F122 : aussi à l'étape « couveuse » (ressorti du village avec l'œuf, puis rattrapé)
	if fait == "egg_lost" and (e.etape == "fuite" or e.etape == "couveuse") then
		e.etape = "oeuf"
		return true
	end
	local cible = AVANCE[fait]
	if not cible then
		return false
	end
	local r, rc = Introduction.Rang[e.etape], Introduction.Rang[cible]
	-- « monter » ne s'atteint que par l'éclosion ; « envol » que si le dragon est là
	if rc <= r then
		return false
	end
	if rc > Introduction.Rang.monter and not e.dragonDonne then
		return false
	end
	-- les étapes du vol d'œuf peuvent être sautées (œuf rapporté d'un coup) mais jamais celles d'après l'éclosion
	if r >= Introduction.Rang.monter and rc ~= r + 1 then
		return false
	end
	e.etape = cible
	if cible == "libre" then
		e.fin = now
	end
	return true
end

-- Le premier œuf éclos pendant l'introduction devient le dragon de départ (une seule fois).
function Introduction.eclosionDepart(e: Etat?): boolean
	return e ~= nil and Introduction.active(e) and not e.dragonDonne
end

-- « Passer » : fin immédiate. Renvoie vrai s'il faut DONNER le dragon de départ (jamais deux fois).
function Introduction.passer(e: Etat, now: number): boolean
	local donner = not e.dragonDonne
	e.dragonDonne = true
	e.etape = "libre"
	e.fin = now
	return donner
end

-- Durée réelle de l'introduction (mesure), nil tant qu'elle n'est pas finie
function Introduction.duree(e: Etat): number?
	return if e.fin then e.fin - e.debut else nil
end

return Introduction
