--!strict
-- Grands éléments de l'interface « Nuit draconique » (charte : UI/CHARTE_INTERFACE.md) : bandeau de couleur des fenêtres,
-- boutons de l'écran de jeu, phrase avec ses boutons, fond des cartes selon la rareté.
local Kit = require(script.Parent.Kit)

local dim, creer = Kit.dim, Kit.creer
local hex = Color3.fromHex
local k = ColorSequenceKeypoint.new

local Royaume = {}

-- position, couleur, position, couleur…
function Royaume.degrade(o: GuiObject, rot: number, ...: any): UIGradient
	local v, pts = { ... }, {}
	for i = 1, #v, 2 do
		table.insert(pts, k(v[i], v[i + 1]))
	end
	o.BackgroundColor3 = Kit.BLANC
	return creer("UIGradient", o, { Rotation = rot, Color = ColorSequence.new(pts) })
end

-- verre sombre : petit panneau posé sur le jeu, sans cadre
function Royaume.verre(parent: Instance, p: Kit.Props): Frame
	local f = Kit.boite(parent, p, { fond = Kit.NOIR, coin = 0.8 })
	f.BackgroundTransparency = 0.35
	return f
end

-- bandeau de couleur en haut d'un panneau : rayures de lumière, écailles de dragon vers la droite, filet sombre dessous
function Royaume.tete(p: GuiObject, couleur: Color3, ht: number, coin: number): Frame
	local t = creer("Frame", p, { Name = "Tete", Size = dim(1, 0, 0, ht), BackgroundColor3 = couleur, ZIndex = 2 })
	Kit.coin(t, coin, "haut")
	local n = NumberSequenceKeypoint.new
	local e = Kit.ecailles(t, coin, 0.3, "haut")
	creer("UIGradient", e, { Transparency = NumberSequence.new({ n(0, 1), n(0.45, 1), n(1, 0.1) }) })
	Kit.rayures(t, coin, 0.08, 0.13, "haut")
	creer("Frame", t, {
		Name = "Filet",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = dim(1, 0, 0, 0.2),
		BackgroundColor3 = Kit.NOIR,
	})
	return t
end

-- Bouton de l'écran de jeu : couleur du menu, rayures de lumière, grande icône. Carré (nom sous l'icône) ou large (nom à
-- droite). l, h en rem. Renvoie le réglage de sa pastille et le bouton.
function Royaume.case(
	parent: Instance,
	cle: string,
	icone: string,
	nom: string,
	couleur: Color3,
	ordre: number,
	l: number,
	h: number,
	clic: () -> ()
): ((string?) -> (), TextButton)
	local b = creer("TextButton", nil, { Text = "", LayoutOrder = ordre, Size = dim(0, l, 0, h) })
	Kit.coin(b, 0.9)
	Kit.contour(b, 0.2)
	local face, teindre = Kit.relief(b, 0.9)
	teindre(couleur, couleur:Lerp(Kit.NOIR, 0.5))
	local large = l > h * 1.4
	Kit.rayures(face, 0.9, if large then 0.35 else 0.55, 0.12)
	if large then
		local ti = h * 1.08
		Kit.icone(face, icone, ti, {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = dim(0, 0.35, 0.46, 0),
			ZIndex = 2,
		})
		Kit.titre(face, nom, h * 0.36, {
			Name = "Nom",
			Position = dim(0, ti + 0.75, 0, 0),
			Size = dim(1, -ti - 1.1, 1, 0),
			ZIndex = 3,
		}, { contour = 0.16, ajuste = true })
	else
		Kit.icone(face, icone, h * 0.74, {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = dim(0.5, 0, 0, h * 0.01),
			ZIndex = 2,
		})
		Kit.titre(face, nom, h * 0.205, {
			Name = "Nom",
			AnchorPoint = Vector2.new(0.5, 1),
			Position = dim(0.5, 0, 1, 0),
			Size = dim(1, -0.3, 0, h * 0.3),
			ZIndex = 3,
		}, { contour = 0.15, ajuste = true, x = Enum.TextXAlignment.Center })
	end
	Kit.cliquable(b, cle, clic)
	b.Parent = parent
	return Kit.pastille(b), b
end

-- ===== fond des cartes selon la rareté =====
-- aplat de la rareté, plus clair en haut ; à partir de Divin, des teintes franches qu'aucune autre carte n'a
local FONDS = {
	Divin = { "fff2ad", "f2c332", "b97a10" },
	Cosmique = { "9a8cff", "4a35e0", "1a1070" },
	Celeste = { "d2fcff", "3fcdf0", "1a74bd" },
	Transcendant = { "ff93ee", "b35cf5", "4f74ff" },
	Secret = { "6a6180", "2b2638", "0d0a14" },
	Primordial = { "ffb544", "f5360a", "4d0900" },
} :: { [string]: { string } }
function Royaume.fond(rarete: string): (Color3, Color3, Color3)
	local f = FONDS[rarete]
	if f then
		return hex(f[1]), hex(f[2]), hex(f[3])
	end
	local c = Kit.RARETE[rarete] or Kit.RARETE.Commun
	return c:Lerp(Kit.BLANC, 0.4), c, c:Lerp(Kit.NOIR, 0.3)
end

-- ===== phrase =====
-- Phrase sur verre sombre, ses boutons à droite (placée par Hud.bandeau : `haut` depuis le haut de l'écran, `cote` à laisser
-- libre de chaque côté, en rem). Sa largeur suit la phrase, qui se réduit si elle est trop longue. `ecrire` se rappelle
-- ensuite de n'importe où (seul : sans les boutons).
export type BoutonBandeau = { cle: string, texte: string, l: number, clic: () -> () }
export type Bandeau = { f: Frame, boutons: { Kit.Bouton }, ecrire: (string, boolean?) -> () }
function Royaume.bandeau(gui: ScreenGui, nom: string, liste: { BoutonBandeau }, haut: number, cote: number): Bandeau
	local tel, rem = Kit.tel(), Kit.rem
	local t = if tel then 1.6 else 1.45
	local hb = math.max(2.7, if Kit.doigt() then 42 / rem else 0) -- 42 pixels : la taille d'un doigt
	local f = Royaume.verre(gui, {
		Name = nom,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = dim(0.5, 0, 0, haut),
		Size = dim(0, 10, 0, hb + 0.9),
	})
	f.BackgroundTransparency = 0.2 -- une consigne se lit sur n'importe quel décor
	local droite = 0.5
	local boutons: { Kit.Bouton } = {}
	for i = #liste, 1, -1 do
		local b = liste[i]
		boutons[i] = Kit.bouton(f, b.texte, { cle = b.cle, c = "neutre", t = 1.05 }, {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = dim(1, -droite, 0.5, 0),
			Size = dim(0, b.l, 0, hb),
		}, b.clic)
		droite += b.l + 0.8
	end
	local texte = Kit.texte(f, "", {
		t = t,
		police = "gras",
		contour = 0.12,
		ajuste = true,
		x = Enum.TextXAlignment.Center,
	}, {
		Name = "Phrase",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = dim(0, 1.1, 0.5, 0),
	})
	local function ecrire(phrase: string, seul: boolean?)
		for _, b in boutons do
			b.o.Visible = not seul
		end
		local marges = (1.1 + (if seul then 1.1 else droite + 0.1)) * rem
		local avant = Kit.rem
		Kit.rem = rem
		local large = Kit.mesure(string.gsub(phrase, "%d", "0"), t, "gras").X -- un compteur ne fait pas trembler le cadre
		Kit.rem = avant
		texte.Text = phrase
		texte.Size = UDim2.new(1, -marges, 0, texte.Size.Y.Offset)
		f.Size = UDim2.fromOffset(
			math.min(math.ceil(large + marges) + 3, gui.AbsoluteSize.X - 2 * cote * rem),
			f.Size.Y.Offset
		)
	end
	return { f = f, boutons = boutons, ecrire = ecrire }
end

return Royaume
