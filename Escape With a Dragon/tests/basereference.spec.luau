-- Cotes de CONSTRUCTION (Layout.LocalBrut, HabitatsVol.habitatBrut) : la base est réduite ensuite d un bloc (EchelleBase).
-- Base de référence V253 (Shared/Config/BaseReference, WorldBuilder.buildBaseReference) : budget et dégagements.
-- Construit le VRAI WorldBuilder hors Studio (place produite par `rojo build`, DataModel émulé par Lune) et vérifie :
--   * budget : <= 900 pièces, <= 12 lumières, aucun BillboardGui actif dans la base 1 ;
--   * rond d'apparition : aucune pièce au-dessus du sol (y > 0,6) jusqu'à 20 studs dans un rayon de 7 studs autour de
--     Layout.LocalBrut.Spawn (0, 3, -22) (point fixé pour la première expérience) ;
--   * sortie des dragons : pour chaque habitat, rien (hors verrou, lit et brindilles) dans la colonne au-dessus du lit
--     (rayon 4,5, de sol + 0,6 à sol + 6) ni devant l'ouverture (largeur 10, 10 studs au-delà du lit, même hauteur),
--     décor des autres habitats compris ;
--   * visibilité : depuis le point d'apparition et le centre de la cour, aucune grande pièce opaque (>= 2,5 studs) ne
--     coupe la ligne de vue vers chaque dragon posé (lit + 2,5 et lit + 5).
-- Limites : pas de modèles Blender (station de fusion), pas de rendu ; Lune inverse la composante Z de CFrame.lookAt
-- (bug connu) : une version correcte est injectée dans l'environnement des modules.
local roblox = require("@lune/roblox")

local Monde = require("./construire_monde")
local construire, CFrameFix = Monde.construire, Monde.CFrameFix

return function(T)
	local ok, game, HV, Layout, BaseReference = pcall(construire)
	T.ok(ok, "construction de la base hors Studio : " .. tostring(game))
	if not ok then
		return
	end
	T.ok(BaseReference.estReference(1), "la base 1 est la base de référence")
	local b1 = game.Workspace:FindFirstChild("Monde") and game.Workspace.Monde:FindFirstChild("Base1")
	T.ok(
		b1 ~= nil and b1:GetAttribute("ArchitectureReference") == true,
		"Base1 construite en architecture de référence"
	)
	if not b1 then
		return
	end
	local origin = Layout.Bases[1]
	local Vector3, CFrame = roblox.Vector3, CFrameFix

	-- 1. Budget
	local pieces, lumieres, bb = 0, 0, 0
	for _, d in b1:GetDescendants() do
		if d:IsA("BasePart") then
			pieces += 1
		elseif d:IsA("PointLight") or d:IsA("SpotLight") or d:IsA("SurfaceLight") then
			lumieres += 1
		elseif d:IsA("BillboardGui") and d.Enabled then
			bb += 1
		end
	end
	T.ok(pieces <= 900, `base 1 : {pieces} pièces (<= 900)`)
	T.ok(lumieres <= 12, `base 1 : {lumieres} lumières (<= 12)`)
	T.eq(bb, 0, "base 1 : aucun BillboardGui actif")
	for _, nom in { "Collecteur", "ZoneVente", "PanneauAmeliorations", "Vortex", "Sol", "Dalle", "CristalCollecteur" } do
		T.ok(b1:FindFirstChild(nom) ~= nil, `pièce de gameplay {nom} présente`)
	end
	-- audit F137 : les cristaux sont de vrais cristaux à facettes, plus des pavés de verre
	local taille, paves = b1.CristalCollecteur.Size, 0
	T.ok(b1.CristalCollecteur:IsA("MeshPart"), "cristal du collecteur : maillage à facettes")
	T.ok(taille.Y > 1.5 * taille.X and taille.Y < 2.2 * taille.X, "cristal du collecteur : proportions gardées")
	for _, d in game.Workspace.Monde:GetDescendants() do
		if d.Name == "Cristal" and d.ClassName == "Part" then
			paves += 1
		end
	end
	T.eq(paves, 0, "village et bases : aucun cristal en forme de pavé")
	-- audit F146 : les collines commencent 4 à 14 studs après le mur (WorldAmbience) ; la pelouse doit passer dessous,
	-- sinon on voit la mer entre les deux
	for _, nom in { "Sol", "ReserveColisee" } do
		local bord = game.Workspace.Monde.Village[nom].Size.X / 2
		T.ok(bord >= Layout.VillageSize.X / 2 + 16, `pelouse {nom} : passe sous les collines ({bord})`)
	end

	-- audit F199 : devant le panneau PRODUCTION (client, UI/Pupitres), ses cases passent avant « Fusionner ». Même touche
	-- E : l'invite la plus proche gagne. Cotes de jeu, repère de la base.
	local invite = b1:FindFirstChild("PromptFusion", true)
	T.ok(invite ~= nil, "autel de fusion : invite présente")
	if invite then
		local autel = origin:PointToObjectSpace(invite.Parent.CFrame.Position) * Layout.Echelle
		-- Lot 24 : panneau écarté du crâne de la porte (centre à -19,8, avant -18), donc plus près de l'autel
		for _, x in { -19.8 - 13.5 / 4, -19.8 + 13.5 / 4 } do -- rangée du bas : Lézards actifs, Vitesse des lézards
			local case = Vector3.new(x, 2.94, -31.04)
			for _, recul in { 3, 4.5, 6 } do
				for _, cote in { -1, 0, 1 } do
					local joueur = case + Vector3.new(cote, 0, recul)
					T.ok(
						(autel - joueur).Magnitude > (case - joueur).Magnitude,
						`à {recul} studs du panneau PRODUCTION ({x + cote}), la case passe avant l'autel`
					)
				end
			end
		end
		-- et l'autel garde sa place quand on est devant lui
		local devant = autel + Vector3.new(5, 0, 0)
		T.ok(
			(Vector3.new(-23.2, 2.94, -31.04) - devant).Magnitude > 5,
			"devant l'autel, « Fusionner » reste la plus proche"
		)
		-- F320 : même touche que l'incubateur voisin. Devant un incubateur, œuf en main ou non, l'autel s'efface
		local Fusion = require("../src/ReplicatedStorage/Shared/Logic/Fusion")
		local nids = {}
		for i = 1, 3 do
			local p = b1:FindFirstChild("Incubateur" .. i, true)
			nids[i] = origin:PointToObjectSpace(p.CFrame.Position) * Layout.Echelle
		end
		local function visible(joueur, porte)
			local d = math.huge
			for _, n in nids do
				d = math.min(d, (n - joueur).Magnitude)
			end
			return Fusion.inviteVisible((autel - joueur).Magnitude, d, porte)
		end
		local versCour = (Vector3.new(0, nids[3].Y, 0) - nids[3]) * Vector3.new(0, 0, 1)
		for _, recul in { 2.5, 3.5, 5 } do
			for _, cote in { -2, -1, 0, 1, 2 } do
				local joueur = nids[3] + versCour.Unit * recul + Vector3.new(cote, 0, 0)
				T.ok(not visible(joueur, false), `3e incubateur ({recul} ; {cote}) : son invite passe avant l'autel`)
			end
		end
		T.ok(visible(devant, false), "devant l'autel : « Fusionner » proposé")
		T.ok(not visible(devant, true), "un œuf dans les mains : « Fusionner » s'efface")
	end

	local function aabb(ref, p)
		local _, _, _, r00, r01, r02, r10, r11, r12, r20, r21, r22 = ref:ToObjectSpace(p.CFrame):GetComponents()
		local h = p.Size / 2
		local e = Vector3.new(
			math.abs(r00) * h.X + math.abs(r01) * h.Y + math.abs(r02) * h.Z,
			math.abs(r10) * h.X + math.abs(r11) * h.Y + math.abs(r12) * h.Z,
			math.abs(r20) * h.X + math.abs(r21) * h.Y + math.abs(r22) * h.Z
		)
		local c = ref:ToObjectSpace(p.CFrame).Position
		return c - e, c + e
	end
	local function dedans(p, w)
		local l = p.CFrame:PointToObjectSpace(w)
		local hs = p.Size / 2
		return math.abs(l.X) <= hs.X and math.abs(l.Y) <= hs.Y and math.abs(l.Z) <= hs.Z
	end

	-- 2. Rond d'apparition (rayon 7, du sol à 20 studs)
	local sp = Layout.LocalBrut.Spawn
	T.ok(sp ~= nil, "Layout.LocalBrut.Spawn défini")
	local centre = Vector3.new(0, 3, -22)
	local intrus = {}
	for _, d in b1:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 1 then
			local mn, mx = aabb(origin, d)
			local cx, cz = math.clamp(centre.X, mn.X, mx.X), math.clamp(centre.Z, mn.Z, mx.Z)
			if math.sqrt((cx - centre.X) ^ 2 + (cz - centre.Z) ^ 2) < 7 and mx.Y > 0.6 and mn.Y < 20 then
				table.insert(intrus, d.Name)
			end
		end
	end
	T.eq(#intrus, 0, "rond d'apparition dégagé (" .. table.concat(intrus, ", ") .. ")")

	-- Lot 24 (F467) : aucun lézard ne traverse un meuble de la cour. Corps de 2,2 studs de large, suivi le long de chacun des
	-- dix trajets (cotes de jeu) ; distance à la vraie boîte du meuble, pas à son encombrement.
	local meubles = {}
	for _, d in b1:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 1 then
			for _, m in { "Tapis", "Cristal", "Panier", "Abreuvoir", "Margelle", "Compteur" } do
				local _, mx = aabb(origin, d)
				if string.sub(d.Name, 1, #m) == m and mx.Y * Layout.Echelle > 0.5 then
					table.insert(meubles, d)
				end
			end
		end
	end
	T.ok(#meubles > 20, `meubles de la cour relevés ({#meubles})`)
	for i = 1, 10 do
		local a, b, c, d = Layout.trajetLezard(i)
		local genes, l = {}, {}
		for pas = 0, 40 do
			local t = pas / 40
			local u = 1 - t
			local p = (a * (u * u * u) + b * (3 * u * u * t) + c * (3 * u * t * t) + d * (t * t * t)) / Layout.Echelle
			for _, m in meubles do
				local y = origin:PointToObjectSpace(m.CFrame.Position).Y
				local q = m.CFrame:PointToObjectSpace(origin:PointToWorldSpace(Vector3.new(p.X, y, p.Z)))
				local h = m.Size / 2
				local pres =
					Vector3.new(math.clamp(q.X, -h.X, h.X), math.clamp(q.Y, -h.Y, h.Y), math.clamp(q.Z, -h.Z, h.Z))
				if (q - pres).Magnitude * Layout.Echelle < 1.1 and not genes[m.Name] then
					genes[m.Name] = true
					table.insert(
						l,
						string.format("%s (à %.2f, étape %.2f)", m.Name, (q - pres).Magnitude * Layout.Echelle, t)
					)
				end
			end
		end
		T.eq(table.concat(l, ", "), "", `lézard {i} : trajet libre`)
	end
	-- lot 25 : deux couloirs passent sous l'enseigne de vente ; le plus grand lézard monte à 4,2 studs en marche, 5 dressé
	local bas = math.huge
	for _, d in b1:GetDescendants() do
		if d:IsA("BasePart") and string.sub(d.Name, 1, 13) == "EnseigneVente" then
			bas = math.min(bas, (aabb(origin, d)).Y * Layout.Echelle)
		end
	end
	T.ok(bas > 5 and bas < 6, `enseigne de vente au-dessus des lézards ({bas} studs)`)

	-- 3. Colonne au-dessus du lit et sortie horizontale devant chaque habitat
	local col = Layout.LocalBrut.Collector
	local ignores = { Lit = true, Brindille = true }
	for i = 1, #HV.Habitats do
		local h = HV.habitatBrut(i)
		if b1:FindFirstChild("Perchoir" .. i) then
			local frame = origin * CFrame.lookAt(Vector3.new(h.x, 0, h.z), Vector3.new(col.X, 0, col.Z))
			local fautes = {}
			for _, d in b1:GetDescendants() do
				if
					d:IsA("BasePart")
					and d.Transparency < 1
					and not d:FindFirstAncestor("Verrou")
					and not ignores[d.Name]
					and d.Name ~= ("Dalle" .. i)
				then
					local mn, mx = aabb(frame, d)
					if mx.Y > h.sol + 0.6 and mn.Y < h.sol + 6 and mx.X > -5.5 and mn.X < 5.5 and mn.Z < 5 then
						local touche = false
						for y = h.sol + 0.6, h.sol + 6, 0.5 do
							for x = math.max(-5, mn.X), math.min(5, mx.X), 0.5 do
								for z = math.max(-15, mn.Z), math.min(4.5, mx.Z), 0.5 do
									local colonne = x * x + z * z < 4.5 * 4.5
									if
										(colonne or z <= 0) and dedans(d, frame:PointToWorldSpace(Vector3.new(x, y, z)))
									then
										touche = true
										break
									end
								end
								if touche then
									break
								end
							end
							if touche then
								break
							end
						end
						if touche then
							table.insert(fautes, d.Parent.Name .. "." .. d.Name)
						end
					end
				end
			end
			T.eq(#fautes, 0, `habitat {i} : lit et sortie dégagés (` .. table.concat(fautes, ", ") .. ")")
		end
	end

	-- 4. Lignes de vue vers chaque dragon posé
	local function coupe(d, a, b)
		local la, lb = d.CFrame:PointToObjectSpace(a), d.CFrame:PointToObjectSpace(b)
		local dir = lb - la
		local t0, t1 = 0, 1
		local h = d.Size / 2
		for _, ax in { "X", "Y", "Z" } do
			local o, v, e = la[ax], dir[ax], h[ax]
			if math.abs(v) < 1e-9 then
				if o < -e or o > e then
					return false
				end
			else
				local u0, u1 = (-e - o) / v, (e - o) / v
				if u0 > u1 then
					u0, u1 = u1, u0
				end
				t0, t1 = math.max(t0, u0), math.min(t1, u1)
				if t0 > t1 then
					return false
				end
			end
		end
		return true
	end
	-- V312 : apparition derrière la porte (Layout.LocalBrut.Spawn)
	for nom, oeil in { apparition = Vector3.new(0, 5.5, -32), cour = Vector3.new(0, 6, 0) } do
		for i = 1, #HV.Habitats do
			local h = HV.habitatBrut(i)
			local hab = b1:FindFirstChild("Habitat" .. i)
			local caches = {}
			for _, hy in { 2.5, 5 } do
				local a = origin:PointToWorldSpace(oeil)
				local b = origin:PointToWorldSpace(Vector3.new(h.x, h.sol + hy, h.z))
				for _, d in b1:GetDescendants() do
					if
						d:IsA("BasePart")
						and d.Transparency < 0.1
						and d.Material ~= roblox.Enum.Material.Glass
						and not d:FindFirstAncestor("Verrou")
						and math.max(d.Size.X, d.Size.Y, d.Size.Z) >= 2.5
						and not ignores[d.Name]
						and not (hab and d:IsDescendantOf(hab) and (d.Name == "Socle" or d.Name == "Dalle" .. i))
						and coupe(d, a, b)
					then
						caches[d.Parent.Name .. "." .. d.Name] = true
					end
				end
			end
			local l = {}
			for k in caches do
				table.insert(l, k)
			end
			T.eq(#l, 0, `vue {nom} -> habitat {i} (` .. table.concat(l, ", ") .. ")")
		end
	end
end
