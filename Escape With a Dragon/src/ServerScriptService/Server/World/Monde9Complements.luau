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
-- Copies de pièces déjà importées ou formes simples : aucun nouveau maillage, aucune collision, aucune requête, aucun gameplay.
local CollectionService = game:GetService("CollectionService")
local Layout = require(game.ReplicatedStorage.Shared.Config.Layout)

local Complements = {}

type Style = (p: BasePart, class: { any }, size: Vector3) -> ()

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
	local rng = Random.new(2300 + source)
	-- niveaux de détail : 3 = petit modèle, 4 = structure visible de loin (Controllers/Monde9Lod)
	local function finir(p: BasePart, niveau: number)
		p:SetAttribute("M9Lod", niveau)
		CollectionService:AddTag(p, "M9Lod")
		p.Parent = folder
		pose += 1
	end
	-- copie d'un modèle de la maquette (taille en studs ; couleurs par sommet du maillage)
	local function copie(nom: string, taille: Vector3, cf: CFrame, niveau: number, matiere: string?): BasePart?
		local modele = modeles:FindFirstChild(nom, true)
		if not (modele and modele:IsA("MeshPart")) then
			return nil
		end
		local p = modele:Clone()
		p.Name = nom
		p.Size = taille
		p.CFrame = cf
		style(p, { matiere or "vc" }, taille)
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
		saut: ((number) -> boolean)?
	)
		for i = 0, n - 1 do
			local a = math.pi * 2 * (i + rng:NextNumber(-0.22, 0.22)) / n
			if not (saut and saut(math.deg(a) % 360)) then
				local r = rayon + rng:NextNumber(-0.6, 0.9)
				local t = taille * rng:NextNumber(0.82, 1.22)
				copie(
					nom,
					t,
					CFrame.new(c + Vector3.new(math.cos(a) * r, t.Y * (0.5 - enfonce), math.sin(a) * r))
						* CFrame.Angles(0, rng:NextNumber(0, math.pi * 2), 0),
					3
				)
			end
		end
	end

	local zc = centre.Z
	if source == 1 then
		disque("BassinEau", Vector3.new(116, 2.3, zc + 75), 25.6, 0.2, Color3.fromRGB(150, 214, 255), 0.45)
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
		disque("OasisRive", Vector3.new(-70, 0.32, zc + 95), 18.5, 0.7, Color3.fromRGB(201, 170, 120))
		disque("OasisEau", Vector3.new(-70, 0.62, zc + 95), 15.6, 0.2, Color3.fromRGB(126, 214, 235), 0.35)
	elseif source == 4 then
		local c = Vector3.new(130, 1.1, zc + 75)
		couronne("M_rocher_marais_vc", 9, c, 24, Vector3.new(7.2, 4.4, 6.4), 0.25, nil)
		couronne("M_roseliere_vc", 7, c, 23, Vector3.new(11, 7, 5), 0.02, nil)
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
				"verre"
			)
		end
	elseif source == 6 then
		-- lac de lave : surface à y = 2,8 ; à l'ouest le relief descend à -1,5 vers la rivière : rochers plus hauts
		local c = Vector3.new(132, 2.8, zc + 75)
		couronne("M_rocher_lave_vc", 22, c, 44, Vector3.new(12.5, 7.6, 10.4), 0.16, function(a)
			return a > 136 and a < 222
		end)
		couronne("M_rocher_lave_vc", 34, c, 44, Vector3.new(13.5, 10.4, 11.5), 0.24, function(a)
			return not (a > 136 and a < 222)
		end)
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
	return pose
end

return Complements
