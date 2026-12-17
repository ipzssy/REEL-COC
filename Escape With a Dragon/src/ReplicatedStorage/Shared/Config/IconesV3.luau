--!strict
-- Icônes V3 « Royaume draconique » (UI/icones_v3, PROPOSITION 2026-12-17) : les 23 icônes du jeu, mêmes clés que
-- Config/Icons.luau. Fichiers à téléverser et tableau des ids : UI/icones_v3/A_TELEVERSER.md (version 256 px).
--
-- Renseigner un id : coller "rbxassetid://<nombre>" dans Ids[<clé>]. Une clé vide garde l'icône actuelle
-- (V2 des maquettes dans le thème Royaume, sinon l'icône d'origine d'Icons.luau) : on peut donc téléverser
-- et activer les icônes une par une, sans jamais afficher d'image vide.
--
-- Actif : interrupteur PROVISOIRE (à déplacer dans GameConfig.UI.IconesV3 si on le souhaite). false = aucune
-- icône V3, l'interface redevient exactement celle d'avant. Les cases du HUD dessinées au style V3 suivent aussi
-- cet interrupteur (Royaume.ecusson).
local IconesV3 = {}

IconesV3.Actif = true -- PROVISOIRE

-- clé → "rbxassetid://…" ("" tant que l'image n'est pas téléversée)
IconesV3.Ids = {
	backpack = "",
	coin = "",
	day = "",
	dragon = "",
	egg = "",
	friends = "",
	fusion = "",
	home = "",
	index = "",
	lizard = "",
	lock = "",
	mount = "",
	night = "",
	orb = "",
	rebirth = "",
	roll = "",
	settings = "",
	sparkle = "",
	speed = "",
	stats = "",
	strength = "",
	upgrade = "",
	wild = "",
} :: { [string]: string }

-- Cases V3 du HUD (UI/cadres_v3/export/case_<émail>.png, 176 px, image carrée étirée en entier) : facultatives.
-- Tant que l'id est vide, la case est dessinée par code (UIGradient, UIStroke, UICorner) dans les mêmes couleurs.
-- tranche : réservé aux futurs cadres 9 tranches (SliceCenter de UI/cadres_v3/decoupes.json), inutilisé pour les cases.
export type Cadre = { id: string, tranche: { number }? }
IconesV3.Cadres = {
	case_bleu = { id = "" },
	case_vert = { id = "" },
	case_rouge = { id = "" },
	case_orange = { id = "" },
	case_violet = { id = "" },
	case_or = { id = "" },
} :: { [string]: Cadre }

-- Noms V2 (InterfaceV2, « icone_<nom> ») → clé V3 : un écran qui demande directement une icône V2 reçoit aussi la V3.
IconesV3.DEPUIS_V2 = {
	piece = "coin",
	oeuf = "egg",
	dragon = "dragon",
	lezard = "lizard",
	ameliorer = "upgrade",
	rebirth = "rebirth",
	grimoire = "index",
	reglages = "settings",
	quete = "stats",
	sac = "backpack",
	jour = "day",
	nuit = "night",
	bases = "home",
	sauvage = "wild",
	de = "roll",
	orbe = "orb",
	force = "strength",
	vitesse = "speed",
	amis = "friends",
	etoile = "sparkle",
	monture = "mount",
	cadenas = "lock",
	fusion = "fusion",
} :: { [string]: string }

local function valide(id: string?): boolean
	return id ~= nil and string.match(id, "^rbxassetid://%d+$") ~= nil
end

-- Image V3 de la clé (ou du nom V2 équivalent) si l'interrupteur est actif et l'id renseigné ; sinon nil.
function IconesV3.id(cle: string): string?
	if not IconesV3.Actif then
		return nil
	end
	local id = IconesV3.Ids[cle] or IconesV3.Ids[IconesV3.DEPUIS_V2[cle] or ""]
	return if valide(id) then id else nil
end

-- Image V3 si disponible, sinon l'image de repli fournie (icône actuelle).
function IconesV3.image(cle: string, repli: string?): string
	return IconesV3.id(cle) or repli or ""
end

-- Cadre V3 téléversé (ou nil : dessin par code).
function IconesV3.cadre(nom: string): Cadre?
	if not IconesV3.Actif then
		return nil
	end
	local c = IconesV3.Cadres[nom]
	return if c and valide(c.id) then c else nil
end

-- Nombre d'icônes V3 effectivement disponibles (contrôle et journal).
function IconesV3.compte(): (number, number)
	local n, total = 0, 0
	for _, id in IconesV3.Ids do
		total += 1
		if valide(id) then
			n += 1
		end
	end
	return n, total
end

return IconesV3
