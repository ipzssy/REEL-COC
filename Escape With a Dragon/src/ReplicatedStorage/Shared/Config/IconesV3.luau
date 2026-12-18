--!strict
-- Icônes V3 « Royaume draconique » (UI/icones_v3, PROPOSITION 2026-12-17) : les 23 icônes du jeu, mêmes clés que
-- Config/Icons.luau, + speedPlayer et speedLizard (V253). Fichiers à téléverser et tableau des ids : UI/icones_v3/A_TELEVERSER.md (version 256 px).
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

-- clé → "rbxassetid://…" ("" tant que l'image n'est pas téléversée). V253 : les 23 téléversées le 2026-12-17 (place
-- privée de test, fichiers icon_<clé>_256.png) ; cases V3 aussi (case_<émail>.png).
IconesV3.Ids = {
	backpack = "rbxassetid://109547333673806",
	coin = "rbxassetid://121505713863647",
	day = "rbxassetid://92667916803972",
	dragon = "rbxassetid://98694492034461",
	egg = "rbxassetid://89834952165620",
	friends = "rbxassetid://86124048480579", -- V4 (cœur ailé) ; V3 : 80909956471831
	fusion = "rbxassetid://106574696404847", -- V4 (deux essences → gemme) ; V3 : 114076252738820
	home = "rbxassetid://114457118787913",
	index = "rbxassetid://86521527178239",
	lizard = "rbxassetid://83229949860913",
	lock = "rbxassetid://104583898978608",
	mount = "rbxassetid://99811576923230",
	night = "rbxassetid://112227382730769",
	orb = "rbxassetid://101465678858398",
	rebirth = "rbxassetid://127171453770076",
	roll = "rbxassetid://117953576590815",
	settings = "rbxassetid://102362898865068",
	sparkle = "rbxassetid://111253027749405",
	speed = "rbxassetid://94063058492997",
	-- V253 : les deux icônes de vitesse de la Forge (UI/icones_v3/export/icon_speedPlayer_256.png et
	-- icon_speedLizard_256.png), À TÉLÉVERSER. Vides : l'écran Améliorations garde l'icône actuelle (V2, sinon « speed »).
	speedPlayer = "rbxassetid://110635432442540", -- V4 : téléversées le 2026-12-18
	speedLizard = "rbxassetid://105367370708880",
	stats = "rbxassetid://78132950296380", -- V4 (parchemin scellé) ; V3 : 78313017279685
	strength = "rbxassetid://72635719948728",
	upgrade = "rbxassetid://72731277104417",
	wild = "rbxassetid://79545033732548",
	-- V4 (finalisation des icônes, 2026-12-18, UI/icones_v4) : fonctions qui n'avaient pas d'icône propre.
	-- Repli si l'id est vide ou l'interrupteur coupé : Kit.REPLI_ICONE (strength, sparkle, dragon, egg, coin).
	arena = "rbxassetid://73875871204008",
	chance = "rbxassetid://106894529507033",
	production = "rbxassetid://76097518009073",
	incubation = "rbxassetid://107932287373045",
	medal = "rbxassetid://90966371530801",
	reward = "rbxassetid://70556900679742",
} :: { [string]: string }

-- Cases V3 du HUD, image carrée étirée en entier (176 px) : facultatives. Tant que l'id est vide, la case est dessinée
-- par code (UIGradient, UIStroke, UICorner) dans les mêmes couleurs.
-- V253 (2026-12-17) : cadres ALLÉGÉS case_<émail>_v2 (UI/cadres_v3/export/case_<émail>_v2.png, À TÉLÉVERSER) ; seuls
-- ceux-là sont lus par Royaume.caseV3. Les cases lourdes case_<émail> (ids ci-dessous) ne servent plus, conservées
-- pour revenir en arrière (remettre "case_" .. email dans Royaume.caseV3).
-- tranche : réservé aux futurs cadres 9 tranches (SliceCenter de UI/cadres_v3/decoupes.json), inutilisé pour les cases.
export type Cadre = { id: string, tranche: { number }? }
IconesV3.Cadres = {
	case_bleu = { id = "rbxassetid://94200689459645" },
	case_vert = { id = "rbxassetid://108484868856527" },
	case_rouge = { id = "rbxassetid://74170408418212" },
	case_orange = { id = "rbxassetid://124236170422350" },
	case_violet = { id = "rbxassetid://114665946425893" },
	case_or = { id = "rbxassetid://132375087325756" },
	case_bleu_v2 = { id = "" },
	case_vert_v2 = { id = "" },
	case_rouge_v2 = { id = "" },
	case_orange_v2 = { id = "" },
	case_violet_v2 = { id = "" },
	case_or_v2 = { id = "" },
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
