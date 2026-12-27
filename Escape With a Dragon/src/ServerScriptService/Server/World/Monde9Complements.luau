--!strict
-- Lot 23 (audit avant lancement, défauts relevés sur les images 3D) : pièces ajoutées au décor des maquettes pour cacher de
-- vrais défauts de construction, sans toucher à la structure des biomes :
--   désert    socles du sphinx et de la colonnade du temple (ils flottaient à 4 studs du sable), oasis (disque bleu peint
--             posé sur le sable : rive de sable mouillé et surface d'eau) ;
--   prairie   surface d'eau du bassin du sanctuaire (disque bleu mat) ;
--   marais    rive de rochers et de roseaux autour de l'étang (et du même étang au biome 10) ;
--   glace     congère, givre et cristal au pied nu des poteaux de la porte ;
--   volcan    rive de rochers autour du lac de lave de la forteresse (disque plat au bord net) ;
--   céleste   nuages au pied des trois chutes du palais, qui s'arrêtaient à deux studs du sol ;
--   primordial le dallage s'arrêtait net au-dessus de la mer : mer de nuages et îles au bout du monde.
-- Lot 24 (images du vrai jeu) :
--   prairie   bassin du sanctuaire posé 1 à 2 studs trop haut côté chemin (soubassement et rive de rochers), pont qui
--             s'arrêtait au milieu de l'eau (marches et îlot jusqu'au kiosque), dos de la falaise du village habillé ;
--   désert    oasis : l'eau dépassait de sa rive ; rochers rouges sur la coupure nette avec le marais ;
--   volcan    rive de rochers et croûtes sombres le long des coulées de lave, îlots sous le nid 2 et le gardien ;
--   cristal   pieds des grands arcs (deux pavés lisses décalés) habillés de roche en couches (refaite au lot 25) et de cristaux.
-- Lot 25 (images du vrai jeu) : pont aux couleurs de sa maquette, rive de l'oasis en pente, rochers sur les lames de raccord.
-- Lot 26 : forêt, falaise ouest nue entre la cascade et le désert (colonnes de roche, comme de l'autre côté de la cascade).
-- Lot 25 (céleste et primordial) : lampes éteintes de la porte, socle de deux flèches du palais, bec de marbre de deux chutes.
-- Copies de pièces déjà importées ou formes simples : aucun nouveau maillage, aucune collision, aucune requête, aucun gameplay.
local CollectionService = game:GetService("CollectionService")
local Build = require(game.ReplicatedStorage.Shared.Util.Build)
local Layout = require(game.ReplicatedStorage.Shared.Config.Layout)

local Complements = {}

-- Côté est, la paroi qui raccorde un biome au suivant commence par une lame toute droite, haute de quelques décimètres, au
-- milieu de l'herbe ou du sable : x où elle dépasse un demi-stud, par biome (relevé sur les reliefs ; 3-4 déjà couverte).
local LAMES = {
	[1] = 95.2,
	[2] = 92.5,
	[4] = 98.7,
	[5] = 96,
	[6] = 97.5,
	[7] = 95.5,
	[8] = 97.2,
	[9] = 97.7,
	[10] = 102.5,
	[11] = 97.2,
}
local ROCHES = {
	"M_rocher_mousse_vc",
	"M_rocher_foret_vc",
	"M_rocher_rouge_vc",
	"M_rocher_marais_vc",
	"M_rocher_glace_vc",
	"M_rocher_lave_vc",
	"M_roc_metal_vc",
	"M_strate8_0_vc",
	"M_nuage_vc",
}

type Style = (p: BasePart, class: { any }, size: Vector3) -> ()

-- Listes de pièces, séparées par « ; » : rang du modèle, x, y du dessous, z (depuis le centre du biome), longueur, hauteur,
-- largeur, lacet en degrés. Hauteurs relevées sur le relief des maquettes (build/mailles).
-- Biome 1 : rive ouest du bassin, rochers sous les fleurs, îlot du pont, dos de la falaise du village (côté est, puis ouest).
local PRAIRIE = { "M_rocher_mousse_vc", "M_strate1_0_vc", "M_arbre_clair_vc", "M_cerisier_vc" }
local PRAIRIE_LISTE = [[
1 105.9 0.8 101.4 7 3.3 5.8 155 ; 1 100.3 0.1 98.9 6.4 3 5.1 135 ; 1 95.8 -0.3 95.7 7.3 3.1 5.9 148
1 92.2 -0.5 90.7 7.7 3.9 6.2 117 ; 1 89.5 -0.5 84.7 6.6 3.5 5.3 112 ; 1 87.8 -0.5 79.2 7.9 3.1 5.1 90
1 87.6 -0.5 72.5 8 3.4 5.6 79 ; 1 88.7 -0.5 65.7 8.3 3.4 5.7 82 ; 1 92.2 -0.5 59.6 8.1 4 5.6 64
1 96.5 -0.3 54.1 6.6 3.3 6.1 45 ; 1 101.1 0.4 50.8 8.5 4 5.8 30
1 87.2 -0.6 101.3 9 3.1 8.6 20 ; 1 88.2 -0.6 94.5 7.4 3 8 70 ; 1 87.4 -0.6 57.6 8.6 3 7.8 200 ; 1 93.8 -0.5 51.4 10 2.9 8.6 130
1 108.3 1.2 66.5 6 3 5 40 ; 1 106.2 1.2 73.5 5.5 2.7 6 150 ; 1 112.3 1.2 77.3 5.5 2.5 4.5 230 ; 1 123.6 1.2 64.2 6 3.2 5 300
1 97.6 -0.5 126 8.6 6.2 7.6 60 ; 1 104.7 -0.5 125.5 12 7.8 10 10 ; 1 114 -0.4 125 15 9.4 11 200 ; 1 125 -0.4 125.5 15.5 11 11.5 75 ; 1 136 -0.4 125 15 14.5 12 140
2 147 -1.5 124.5 18 29 13 8 ; 3 119.5 0.6 118.5 13 20 13 60 ; 4 131.5 0.6 117.5 15 24 17 210 ; 1 -96.9 -0.5 126 8 5.8 7.4 200
1 -103.4 -0.5 126 11 10.5 9 100 ; 3 -99 0 121 12 18 12 130
]]
-- Biome 2 : la falaise ouest n'avait plus une seule colonne de roche au sud de la cascade ; l'autre moitié en a cinq.
local FORET = { "M_strate2_0_vc", "M_strate2_1_vc", "M_strate2_2_vc", "M_rocher_foret_vc" }
local FORET_LISTE = [[
2 -108.4 -2.5 -42.5 33.5 61 17 84 ; 3 -109.6 -3 -66.5 34 66 18.5 262 ; 1 -107.2 -3 -90 30 57 19 96 ; 2 -108.8 -2 -111.5 30 50 15.5 275
4 -96.4 -0.6 -54.5 9 4.4 8 40 ; 4 -97.6 -0.6 -78.6 11 6.2 9.4 160
]]
-- Biome 3 : palmiers nains entre les rochers de l'oasis et dalles basses côté nid 1 ; rochers sur la frontière avec le marais
-- (biome 4 : les siens, et des roseaux).
local DESERT = { "M_rocher_rouge_vc", "M_palme_vc" }
local OASIS_LISTE = [[
2 -86.6 -0.4 90 5.4 6.6 5.2 30 ; 2 -81.5 -0.4 109.5 6 7.4 5.8 140 ; 2 -56.2 -0.4 104.8 5 6 4.8 250
1 -69.2 -0.5 79.5 4.6 1.3 2.8 357 ; 1 -65.5 -0.5 80.2 4.4 1.2 2.6 163 ; 1 -62 -0.5 81.7 4.6 1.4 2.8 329
]]
local FRONTIERE_LISTE = [[
1 47.5 -0.7 -129.4 11 4.6 7.4 12 ; 1 61 -0.7 -130.6 9.4 3.2 6.6 200 ; 1 73.5 -0.8 -129.2 13 5.8 8.6 345
1 87 -0.6 -130.4 8 2.9 6 120 ; 1 95.5 -0.7 -129.6 11 7.6 9 80
]]
local MARAIS = { "M_rocher_marais_vc", "M_roseliere_vc" }
local MARAIS_LISTE = [[
1 54.2 -0.6 129.4 8 3.2 6 30 ; 1 81.2 -0.7 129 9 4.2 7 150 ; 1 67 -0.6 128.8 7.4 2.8 5.6 260
2 42.6 -0.2 126.6 9 5.4 4 15 ; 2 61 -0.2 126 8 4.6 3.6 200 ; 2 76.5 -0.2 125.8 10 6 4.4 170 ; 2 90.5 -0.2 126 9 5.2 4 350
]]
-- Biome 8 : pieds des grands arcs. Lot 25 : une colonne de falaise entière par pied (dessous enterré), à l'échelle de la
-- falaise voisine ; elle cache le pavé lisse et son raccord sans noyer les grottes, le repaire ni la cascade.
local ARCS = { "M_strate8_1_vc", "M_strate8_2_vc" }
local ARCS_LISTE = [[
2 104 -35 98 34 92 30 76 ; 1 113 -35 45 34 92 30 104 ; 1 100 -35 -50 38 92 22 90 ; 1 112 -35 -100 30 92 22 90
1 -100 -35 100 38 92 22 270 ; 1 -112 -35 50 38 92 22 270 ; 1 -100 -35 -47 38 92 22 256 ; 2 -112 -35 -100 38 92 22 256
]]
-- Biome 6 : croûtes refroidies (4) sur les tronçons droits et les angles des coulées, puis rive de rochers le long de la
-- lave qui reste visible. Rien sur le chemin, les nids ni le gardien.
local DOUVE = { "M_rocher_lave_vc", "M_roc_lave_g_vc", "M_rocher_lave_vc", "M_roc_lave_vc", "M_obsidienne_vc" }
local VOLCAN = { "M_rocher_lave_vc", "M_rocher_lave_vc", "M_roc_lave_vc", "M_roc_lave_g_vc" }
local VOLCAN_LISTE = [[
4 -82.5 -1.4 -83.5 27 2.6 16 190 ; 4 -92 -1.4 -74 23 3.6 15 272 ; 4 88 -1.4 -67 30 4.2 25 265
4 87 -1.4 2 31 4 25 276 ; 4 85 -1.4 53 25 2.8 16 343 ; 4 92 -1.4 68 31 3.6 16 272
3 -47.6 -1.9 -127.9 9.4 3.7 6.3 359 ; 3 -56.6 -2 -126 9 3.4 6.8 223 ; 1 -40.2 -2 -123.6 8.9 3.8 5.1 311
1 -61.7 -1.6 -119.7 7.9 5.1 5 75 ; 1 -36.2 -1.5 -115.8 5.9 2.9 4.7 89 ; 1 -61.2 -0.7 -111.2 9.4 3.1 5.1 118
2 -39.8 -1.6 -109.2 6.2 3.1 5.7 248 ; 1 -52.7 -1.9 -101.9 7.5 3.2 5.5 113 ; 1 -41.4 -1.8 -101.1 15.4 4.3 6.8 84
1 -53.1 -2 -95.5 8.3 3.8 7 252 ; 3 -63.1 -2 -91.6 11 3.4 5.4 203 ; 2 -43.5 -1.6 -89.8 9.7 2.8 5 255
3 -71.4 -2 -88.5 6 3.3 6.2 77 ; 1 -48.4 -1.5 -84.7 6 2.7 7 202 ; 3 -54.5 -1.5 -82.1 9.2 5.1 6.7 18
2 -85.8 -1.9 -70.8 7.6 3.8 5.2 208 ; 3 -75.9 -2 -68.8 10.1 3.4 4.5 349 ; 1 -91.5 -1.7 -65 6 3.3 6.2 105
2 -85.7 -1.2 -60.3 7.9 4.9 6.8 173 ; 3 -79.8 -1.5 -58.1 6.4 4.3 5.3 348 ; 1 -60.7 -1.9 -54.8 7.3 3.5 6 143
1 -75.6 -1.2 -54.2 8.9 3 6.7 126 ; 3 -56 -1.8 -49.1 9 3.3 6.1 309 ; 2 -69.5 -1.3 -47.5 11.3 2.9 6.7 304
1 -52.8 -1.8 -43.6 6 3.7 5.6 102 ; 1 -63.7 -1.1 -40.1 12 4.9 6.2 111 ; 1 -51.3 -1.4 -35.5 13.2 5.1 5.7 270
2 -61.8 -1.6 -31.3 9.7 2.8 4.9 98 ; 2 -48.9 -1.7 -25.5 11.5 3.6 5.1 318 ; 3 -59.8 -2 -22.8 8.7 4.9 5.8 292
1 -42.5 -1.8 -18.7 11.3 3.7 5.1 153 ; 3 -56.1 -1.7 -16.7 7.3 3.5 5.6 123 ; 3 -36.9 -2 -12.7 6 3.6 5.2 100
1 -51.3 -1.3 -11.9 7.3 2.7 5.4 313 ; 1 -46.9 -1.7 -8.1 6.1 3.4 5.3 331 ; 1 -40.5 -1.7 -6.9 6 4.4 6.7 217
1 53.8 -2 -94.5 10.3 3.9 6.9 15 ; 1 63.3 -1.3 -90.6 7.3 2.7 5.9 309 ; 2 44.4 -1.8 -89.8 11.4 3.5 6.5 241
2 67.1 -1.8 -82.8 11.4 3 5.1 134 ; 3 74 -1.9 -79.8 8.7 3.5 6 170 ; 3 42.1 -1.7 -79.6 9.4 3.1 5 93
1 81 -1.8 -77.2 6 4.5 6.6 144 ; 3 46.1 -1.4 -73.1 6.1 5.2 6.1 143 ; 3 60.9 -0.9 -70.9 9.1 3.7 5.9 173
3 52.8 -0.8 -70.4 8.6 3.3 6.9 160 ; 2 67.3 -1.5 -69.2 7.1 3.3 6.4 1 ; 1 73.3 -2 -67.7 7.1 3.5 6.7 357
1 65.3 -1.8 -59.3 6 3.5 6.8 211 ; 2 61 -1.9 -54.1 9 5.6 5.5 62 ; 3 77.6 -1.2 -52.6 11.4 5.1 5.6 211
1 71.3 -1.7 -48.7 9 3.6 6.9 228 ; 1 56.9 -1.9 -46.9 8.7 3.1 5.1 64 ; 2 67.8 -1.5 -41.3 11.8 3.1 6.2 70
2 55.3 -1.6 -36.2 14.8 4.5 4.8 105 ; 3 66.6 -1.9 -31.5 8.3 5 6.2 61 ; 1 44.2 -1.9 -17.8 7.4 4.6 6.2 17
1 77.4 -1.7 -12.4 11.5 3 5 177 ; 3 41.3 -1.9 -10.8 9.2 3.3 6.6 103 ; 1 47.4 -1.2 -4.6 9.8 3.7 5.6 161
1 49.6 -1.8 8.1 11.5 5.7 5.9 185 ; 3 40 -2 12.4 10.5 4.5 6.4 59 ; 3 75.1 -1.6 16.6 14.4 3.4 6.2 353
3 63.9 -1.4 17.9 11.5 3 5.4 181 ; 3 55.2 -2 19.5 9 5.5 4.9 197 ; 3 39.9 -1.6 21.3 8.9 5.2 5 321
3 56.6 -1.4 28.4 11 4.6 6.4 290 ; 1 44.3 -1.2 28.7 12.6 3.6 6.2 103 ; 2 45.9 -1.5 37.4 8 3.1 6.3 109
1 57.8 -1.5 37.9 10.1 2.9 5.5 296 ; 3 46.8 -1.8 43.1 6 5.3 5.9 296 ; 2 69.1 -1.7 44.1 7.5 3.3 6.3 164
1 76.6 -2 46.4 6 5 5.5 314 ; 1 49.4 -1.2 48.5 7.4 3 6.6 121 ; 1 54.6 -1.7 52.9 7.8 3.6 6.6 152
3 64.4 -1.2 54.9 7.5 3.1 6.6 337 ; 3 71 -1.4 56.3 8.7 4.1 6 157
]]

function Complements.poser(
	folder: Instance,
	modeles: Instance,
	index: number,
	source: number,
	centre: Vector3,
	style: Style,
	teinte: { number }?
): number
	local pose = 0
	local zc = centre.Z
	local rng = Random.new(2300 + source)
	-- niveaux de détail : 3 = petit modèle, 4 = structure visible de loin (Controllers/Monde9Lod)
	local function finir(p: BasePart, niveau: number)
		p:SetAttribute("M9Lod", niveau)
		CollectionService:AddTag(p, "M9Lod")
		p.Parent = folder
		pose += 1
	end
	-- copie d'un modèle de la maquette (taille en studs ; couleurs par sommet du maillage)
	local function copie(nom: string, taille: Vector3, cf: CFrame, niveau: number, matiere: { any }?): BasePart?
		local modele = modeles:FindFirstChild(nom, true)
		if not (modele and modele:IsA("MeshPart")) then
			return nil
		end
		local p = modele:Clone()
		p.Name = nom
		p.Size = taille
		p.CFrame = cf
		style(p, matiere or { "vc" }, taille)
		if teinte then
			p.Color = Color3.new(teinte[1], teinte[2], teinte[3])
		end
		finir(p, niveau)
		return p
	end
	local function bloc(nom: string, taille: Vector3, cf: CFrame, couleur: Color3)
		local p = Instance.new("Part")
		p.Name = nom
		p.Size = taille
		p.CFrame = cf
		style(p, { "vc" }, taille)
		p.Color = couleur
		finir(p, 4)
	end
	-- pièces d'une liste (voir PRAIRIE_LISTE) ; les plus hautes se voient de loin
	local function semer(noms: { string }, liste: string)
		for piece in liste:gmatch("[^;\n]+") do
			local q = {}
			for n in piece:gmatch("%S+") do
				table.insert(q, tonumber(n) :: number)
			end
			if #q == 8 then
				local cf = CFrame.new(q[2], q[3] + q[6] / 2, zc + q[4]) * CFrame.Angles(0, math.rad(q[8]), 0)
				copie(noms[q[1]], Vector3.new(q[5], q[6], q[7]), cf, if q[6] > 7 or q[5] > 20 then 4 else 3)
			end
		end
	end
	-- disque horizontal ; surface d'eau quand « transparence » est donnée
	local function disque(
		nom: string,
		centreDessus: Vector3,
		rayon: number,
		ep: number,
		couleur: Color3,
		transparence: number?
	)
		local p = Instance.new("Part")
		p.Name = nom
		p.Shape = Enum.PartType.Cylinder
		p.Size = Vector3.new(ep, rayon * 2, rayon * 2)
		p.CFrame = CFrame.new(centreDessus - Vector3.new(0, ep / 2, 0)) * CFrame.Angles(0, 0, math.pi / 2)
		style(p, { "vc" }, p.Size)
		p.CastShadow = false
		p.Color = couleur
		if transparence then
			p.Material = Enum.Material.Glass
			p.Transparency = transparence
			p.Reflectance = 0.12
		end
		finir(p, 4)
	end
	-- rive : « n » copies en couronne ; sol(angle) = hauteur du relief au bord, « noye » = part enfoncée sous la surface
	local function couronne(
		nom: string,
		n: number,
		c: Vector3,
		rayon: number,
		taille: Vector3,
		enfonce: number,
		saut: ((number) -> boolean)?,
		autres: { string }? -- lot 24 : modèles et proportions variés (les rochers de la douve se ressemblaient tous)
	)
		for i = 0, n - 1 do
			local a = math.pi * 2 * (i + rng:NextNumber(-0.22, 0.22)) / n
			if not (saut and saut(math.deg(a) % 360)) then
				local r = rayon + rng:NextNumber(-0.6, 0.9)
				local t = taille * rng:NextNumber(0.82, 1.22)
				local modele = nom
				if autres then
					modele = autres[1 + i % #autres]
					t *= Vector3.new(rng:NextNumber(0.75, 1.15), rng:NextNumber(0.7, 1.25), rng:NextNumber(0.8, 1.15))
				end
				copie(
					modele,
					t,
					CFrame.new(c + Vector3.new(math.cos(a) * r, t.Y * (0.5 - enfonce), math.sin(a) * r))
						* CFrame.Angles(0, rng:NextNumber(0, math.pi * 2), 0),
					3
				)
			end
		end
	end

	if source == 1 then
		-- lot 24 : la maquette attend un sol à 1,8 stud, le relief est à 0 côté chemin : la tranche du bassin s'y voyait
		disque("BassinSocle", Vector3.new(116, 1.95, zc + 75), 27.2, 2.4, Color3.fromRGB(142, 134, 156))
		disque("BassinEau", Vector3.new(116, 2.3, zc + 75), 25.6, 0.2, Color3.fromRGB(150, 214, 255), 0.45)
		-- lot 24 : le pont s'arrêtait au milieu de l'eau ; trois marches descendent sur un îlot, au pied du kiosque
		-- Lot 25 : teintes exactes du pont de la maquette. Le jeu montre la couleur brute d'un sommet, sans conversion : les
		-- valeurs converties du lot 24 donnaient des marches presque blanches à côté du pont lilas.
		local pierre, clair = Color3.fromRGB(176, 161, 191), Color3.fromRGB(201, 184, 217)
		local sombre = Color3.fromRGB(145, 133, 156)
		for k = 0, 2 do
			local haut = 6.4 - k * 1.05
			bloc(
				"PontMarche",
				Vector3.new(8.6, haut - 1.2, 2.2),
				CFrame.new(116, (haut + 1.2) / 2, zc + 58 + k * 2.1),
				if k % 2 == 0 then pierre else clair
			)
		end
		for _, s in { -1, 1 } do
			local cote = CFrame.new(116 + s * 3.8, 0, zc)
			bloc(
				"PontRampe",
				-- un stud plus profond sous le même dessus : des triangles de ciel passaient entre la rampe et les marches
				Vector3.new(1.1, 3.6, 7.6),
				cote * CFrame.new(0, 6.7, 60.3) * CFrame.Angles(math.rad(26.6), 0, 0) * CFrame.new(0, -0.5, 0),
				clair
			)
			bloc("PontBorne", Vector3.new(2, 5.4, 2), cote * CFrame.new(0, 5.3, 64.2), sombre)
			bloc("PontBorneChapeau", Vector3.new(2.7, 0.6, 2.7), cote * CFrame.new(0, 8.2, 64.2), clair)
		end
		disque("PontIlot", Vector3.new(116.5, 3.2, zc + 69.8), 7.5, 1.9, pierre)
		disque("PontIlot", Vector3.new(110.6, 2.9, zc + 71.5), 4.8, 1.6, sombre)
		semer(PRAIRIE, PRAIRIE_LISTE)
	elseif source == 2 then
		semer(FORET, FORET_LISTE)
	elseif source == 3 then
		local gres, gresSombre = Color3.fromRGB(205, 158, 92), Color3.fromRGB(178, 132, 72)
		local axe = zc + 75 -- axe du temple
		-- pattes du sphinx (dessous à 4,2) ; celui de droite, noyé dans le rocher du nid perché, est retiré du maillage
		bloc("SocleSphinx", Vector3.new(26, 4.4, 11), CFrame.new(80.5, 2, axe - 26), gres)
		bloc("SocleSphinxPied", Vector3.new(28, 1.4, 13), CFrame.new(80.5, 0.5, axe - 26), gresSombre)
		for _, s in { -1, 1 } do -- colonnade
			bloc("SocleColonnes", Vector3.new(38, 4.4, 5.4), CFrame.new(94, 2, axe + s * 13), gres)
			bloc("SocleColonnesPied", Vector3.new(40, 1.4, 7.4), CFrame.new(94, 0.5, axe + s * 13), gresSombre)
		end
		-- lot 24 : l'eau était plus haute que sa rive, deux assiettes empilées. Sable mouillé et eau presque à ras du sol,
		-- rochers tout autour qui la dépassent et cachent son bord rond ; de simples dalles basses du côté du nid 1
		local oasis = Vector3.new(-70, 0, zc + 95)
		-- lot 25 : bord en pente ; la tranche du disque faisait un trait sombre tout autour, au soleil
		local rive = Build.forme(
			folder,
			"OasisRive",
			"Talus",
			Vector3.new(47, 0.75, 47),
			CFrame.new(oasis - Vector3.new(0, 0.65, 0)),
			Color3.fromRGB(196, 166, 112)
		)
		if rive then
			rive.CastShadow = false
			finir(rive, 4)
		else
			disque("OasisRive", oasis + Vector3.new(0, 0.1, 0), 18.8, 0.6, Color3.fromRGB(196, 166, 112))
		end
		disque("OasisEau", oasis + Vector3.new(0, 0.26, 0), 15.4, 0.4, Color3.fromRGB(96, 200, 226), 0.3)
		couronne("M_rocher_rouge_vc", 15, oasis, 16, Vector3.new(6.2, 2.7, 4.6), 0.36, function(a)
			return a > 268 and a < 308
		end)
		semer(DESERT, OASIS_LISTE)
		if index == 3 then
			-- lot 24 : le sable devenait brun d'un coup, sur une ligne droite, côté est : rochers des deux pays sur la frontière
			semer(DESERT, FRONTIERE_LISTE)
		end
	elseif source == 4 then
		local c = Vector3.new(130, 1.1, zc + 75)
		couronne("M_rocher_marais_vc", 9, c, 24, Vector3.new(7.2, 4.4, 6.4), 0.25, nil)
		couronne("M_roseliere_vc", 7, c, 23, Vector3.new(11, 7, 5), 0.02, nil)
		-- lot 25 : le temple englouti n'était qu'un pavé sombre et nu sur ses colonnes : pilastres d'angle, bandeau, toit à
		-- degrés et porte, en pierre moussue plus claire (même temple au biome 10, sous sa teinte de nuit)
		local function pierre(r: number, v: number, b: number): Color3
			local p = Color3.fromRGB(r, v, b)
			return if teinte then Color3.new(p.R * teinte[1], p.G * teinte[2], p.B * teinte[3]) else p
		end
		local mousse, claire, noire = pierre(74, 98, 70), pierre(96, 116, 92), pierre(12, 20, 18)
		local temple = CFrame.new(135, 0, zc + 79)
		for _, sx in { -1, 1 } do
			for _, sz in { -1, 1 } do
				bloc("TemplePilastre", Vector3.new(2.4, 14.6, 2.4), temple * CFrame.new(sx * 7, 17, sz * 7), mousse)
			end
		end
		bloc("TempleBandeau", Vector3.new(16.6, 1.5, 16.6), temple * CFrame.new(0, 21.4, 0), claire)
		for k, m in { { 18.6, 1.7 }, { 14, 1.6 }, { 9.4, 1.5 }, { 4.6, 2.4 } } do -- degrés du toit, de bas en haut
			local y = 24.9 + (k - 1) * 1.55 + (if k == 4 then 0.4 else 0)
			bloc(
				"TempleToit",
				Vector3.new(m[1], m[2], m[1]),
				temple * CFrame.new(0, y, 0),
				if k % 2 == 1 then claire else mousse
			)
		end
		-- porte côté chemin : encadrement et ouverture sombre
		bloc("TemplePorte", Vector3.new(0.5, 7.6, 4.6), temple * CFrame.new(-7.6, 13.8, 0), noire)
		for _, sz in { -1, 1 } do
			bloc("TempleMontant", Vector3.new(1.3, 8, 1.2), temple * CFrame.new(-7.8, 14, sz * 2.8), claire)
		end
		bloc("TempleLinteau", Vector3.new(1.6, 1.4, 7.6), temple * CFrame.new(-7.9, 18.4, 0), mousse)
		if index == 4 then -- lot 24 : même frontière, côté marais
			semer(MARAIS, MARAIS_LISTE)
		end
	elseif source == 5 then
		local porte = zc + Layout.BiomeLength / 2
		for _, s in { -1, 1 } do
			local pied = CFrame.new(s * 42, 0, porte)
			copie(
				"M_congere_vc",
				Vector3.new(19, 4.4, 14),
				pied * CFrame.new(s * 1.5, 0.4, 0.5) * CFrame.Angles(0, s * 0.4, 0),
				4
			)
			copie(
				"M_aiguilles_givre_vc",
				Vector3.new(8.2, 11.4, 6.2),
				pied * CFrame.new(s * 5.4, 4.6, 3.4) * CFrame.Angles(0, 1.1 * s, 0),
				4
			)
			copie(
				"M_aiguilles_givre_vc",
				Vector3.new(6.4, 8.8, 4.9),
				pied * CFrame.new(s * 4.6, 3.5, -4.8) * CFrame.Angles(0, 2.6 * s, 0),
				4
			)
			local cristal = pied * CFrame.new(s * -4.6, 1.2, 4.6) * CFrame.Angles(0, 0.7 * s, 0)
			copie("M_cristal_glace_vc", Vector3.new(4.2, 2.1, 4.1), cristal, 4)
			copie(
				"M_cristal_glace_verre",
				Vector3.new(4.9, 10.5, 5.1),
				cristal * CFrame.new(-0.3, 4.4, -0.6),
				4,
				{ "verre" }
			)
		end
	elseif source == 6 then
		-- lac de lave : surface à y = 2,8 ; à l'ouest le relief descend à -1,5 vers la rivière : rochers plus hauts
		local c = Vector3.new(132, 2.8, zc + 75)
		couronne("M_rocher_lave_vc", 22, c, 44, Vector3.new(12.5, 7.6, 10.4), 0.16, function(a)
			return a > 136 and a < 222
		end, DOUVE)
		couronne("M_rocher_lave_vc", 34, c, 44, Vector3.new(13.5, 10.4, 11.5), 0.24, function(a)
			return not (a > 136 and a < 222)
		end, DOUVE)
		-- lot 24 : la lave coulait sous le nid 2 et sous les pattes du gardien : dalle de roche plate, à ras de leurs pieds
		local dalle = Color3.fromRGB(70, 48, 42)
		disque("IlotNid", Vector3.new(62, 0.3, zc), 11, 1.2, dalle)
		disque("IlotGardien", Vector3.new(61, 0.33, zc - 18), 12, 1.2, dalle)
		semer(VOLCAN, VOLCAN_LISTE)
	elseif source == 8 then
		-- pied des grands arcs. Lot 25 : les copies écrasées du lot 24 (14 couches dans 16 studs) se lisaient comme une pile
		-- de papier et laissaient un trou clair entre elles. Puis deux cristaux au plus visible, juste après la porte
		semer(ARCS, ARCS_LISTE)
		for _, q in
			{
				{ nom = "M_geode_rose_vc", lueur = "M_geode_rose_glow_ff79e6", x = 96.5, z = 115.5, l = 0.86, a = 0.4 },
				{ nom = "M_geode_cyan_vc", lueur = "M_geode_cyan_glow_7fe6ff", x = 88.5, z = 111, l = 0.7, a = 2.5 },
			}
		do
			local pied = CFrame.new(q.x, 0, zc + q.z) * CFrame.Angles(0, q.a, 0)
			copie(q.nom, Vector3.new(9.2, 4.8, 9) * q.l, pied * CFrame.new(0, 1.6, 0), 3)
			local pointes = pied * CFrame.new(0.8, 10.4 * q.l, 0.4)
			copie(q.lueur, Vector3.new(11.4, 22, 10.5) * q.l, pointes, 4, { "glow", q.lueur:sub(-6) })
		end
	end

	if source == 9 then
		local nuage = if teinte then Color3.new(0.8, 0.76, 1) else Color3.new(1, 1, 1)
		for _, q in { Vector3.new(100, 2.6, 19.2), Vector3.new(126, 2.6, -39.8), Vector3.new(193.4, 3, -15.8) } do
			for k = 0, 1 do
				local ecart = Vector3.new(rng:NextNumber(-3, 3) + (k - 0.5) * 7, k * 0.6, rng:NextNumber(-3, 3))
				local p = copie(
					"M_nuage_vc",
					Vector3.new(17, 6.4, 12) * rng:NextNumber(0.85, 1.1),
					CFrame.new(q.X, q.Y, zc + q.Z) * CFrame.Angles(0, rng:NextNumber(0, math.pi * 2), 0) + ecart,
					3
				)
				if p then
					p.Color = nuage
					p.CastShadow = false
				end
			end
		end
		-- lot 25 : les deux lampes de la porte, prises dans la pierre de son maillage, restaient éteintes (vert olive).
		-- Coiffées d'une lampe allumée des autres colonnes, à peine plus grande ; elle s'efface avec la porte
		local lampe, porte =
			folder:FindFirstChild("M_colonne_monumentale_glow_ffef9f"), folder:FindFirstChild("U_PorteSolaire9_vc")
		if lampe and lampe:IsA("BasePart") and porte then
			for _, x in { -53.85, 54.15 } do
				local p = lampe:Clone()
				p.Name = "U_PorteSolaire9_glow_ffef9f"
				p.Size = Vector3.new(4.33, 4.95, 4.22)
				p.CFrame = CFrame.new(x, 68.4, zc + 124.05)
				p:SetAttribute("Ensemble", porte:GetAttribute("Ensemble"))
				finir(p, 4)
			end
		end
		-- lot 25 : deux flèches du palais s'arrêtaient à un stud du sol, sans pied : même socle que les grandes colonnes
		local t = if teinte then { 0.84, 0.79, 1 } else { 1, 1, 1 } -- biome 12 : teinte de ses monuments (Monde9, MONUMENT_12)
		local function couleur(r: number, v: number, b: number): Color3
			return Color3.fromRGB(r * t[1], v * t[2], b * t[3])
		end
		for _, z in { 49.5, 100.5 } do
			bloc("SocleFleche", Vector3.new(7.4, 2.6, 7.4), CFrame.new(96.5, 1.1, zc + z), couleur(227, 211, 177))
		end
		-- lot 25 : deux chutes du palais sortaient du milieu de la paroi, le haut en dents. Bec de marbre au bord du plateau, comme
		-- les marches de l'escalier : l'eau sort de dessous (la troisième, derrière le palais, ne se voit de nulle part)
		for _, q in { Vector3.new(103.8, 33.9, 87.9), Vector3.new(127.8, 33.9, 33.7) } do
			local bec = CFrame.lookAt(q, Vector3.new(148, q.Y, 75)) + Vector3.new(0, 0, zc)
			bloc("SourcePalais", Vector3.new(12.5, 2.6, 5.4), bec, couleur(246, 238, 219))
			bloc("SourcePalais", Vector3.new(13.1, 0.6, 6), bec * CFrame.new(0, -1.6, 0), couleur(255, 176, 62))
		end
	end

	if index == Layout.BiomeCount and source == 9 then
		-- bout du monde : le chemin se perd dans une mer de nuages
		local fin = Layout.EndZ
		local nuage, ile = Color3.fromRGB(226, 220, 255), Color3.fromRGB(196, 186, 240)
		local function flotte(nom: string, taille: Vector3, x: number, y: number, z: number, couleur: Color3)
			local p =
				copie(nom, taille, CFrame.new(x, y, fin + z) * CFrame.Angles(0, rng:NextNumber(0, math.pi * 2), 0), 4)
			if p then
				p.Color = couleur
				p.CastShadow = false
			end
		end
		for i, x in { -92, -46, 0, 46, 92 } do
			flotte("M_nuage_vc", Vector3.new(50, 17, 34), x, -5.5 + (i % 2) * 1.5, -20 - (i % 2) * 5, nuage)
		end
		for i, x in { -132, -66, 4, 70, 136 } do
			flotte("M_nuage_vc", Vector3.new(88, 30, 58), x, -7 + (i % 2) * 3, -64 - (i % 3) * 9, nuage)
		end
		for i, x in { -170, -58, 62, 176 } do
			flotte("M_nuage_vc", Vector3.new(128, 44, 84), x, -6 + (i % 2) * 5, -138 - (i % 2) * 16, nuage)
		end
		flotte("M_ile_vc", Vector3.new(41, 43, 41), -74, 40, -118, ile)
		flotte("M_ile_vc", Vector3.new(54, 57, 54), 88, 58, -170, ile)
	end
	-- lot 25 : trois rochers du pays (ou nuages) par lame de raccord, du plus bas au plus haut
	local lame = LAMES[index]
	if lame then
		for k, r in { { -2.2, 5, 2, 4 }, { 2.6, 9.5, 4.4, 6.6 }, { 7.4, 9.5, 7, 8.4 } } do
			local taille = Vector3.new(r[2], r[3], r[4])
			local lieu = Vector3.new(lame + r[1], r[3] * 0.24, zc - Layout.BiomeLength / 2 + (k % 2 - 0.5))
			copie(
				ROCHES[source],
				taille,
				CFrame.new(lieu) * CFrame.Angles(0, k * 2.1 + index, 0),
				if k == 1 then 3 else 4
			)
		end
	end
	return pose
end

return Complements
