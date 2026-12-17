--!nocheck
-- Structures flottantes du village et des bases (V253, 2026-12-17) — À COLLER DANS LA BARRE DE COMMANDE DE STUDIO,
-- en mode Jouer (côté serveur) ou après « Run », quand Workspace.Monde est construit. Ne modifie rien : liste seulement.
-- Complète l'analyse hors Studio (tools/structures_flottantes.luau, boîtes englobantes) par de vrais lancers de rayons,
-- avec les modèles Blender du DecorKit en place.
-- Pour chaque pièce visible des dossiers Village et Base1..4 : 5 rayons vers le bas (centre et 4 coins du dessous),
-- partant juste au-dessus du bas de la pièce, longueur 1,2 stud ; s'il n'y a ni impact ni pièce qui la chevauche
-- (GetPartsInPart), la pièce est signalée. Les 12 biomes (ZoneSauvage) ne sont pas analysés.
-- Exclus (volontairement suspendus) : vortex, tornade, anneaux, cristaux magiques, lanternes à chaîne, bannières,
-- nuages, oiseaux, étincelles, limites invisibles.
local VOULUS = {
	"Vortex",
	"Tornade",
	"Anneau",
	"Cristal",
	"Flottant",
	"Nuage",
	"Oiseau",
	"Etincelle",
	"Lucioles",
	"Runes",
	"Halo",
	"Chaine",
	"Lanterne",
	"Banniere",
	"Barriere",
	"Limites",
}
local monde = workspace:FindFirstChild("Monde")
assert(monde, "Workspace.Monde absent : lancer la partie d'abord")
local function voulu(p: Instance): boolean
	local o: Instance? = p
	while o and o ~= monde do
		for _, v in VOULUS do
			if string.find(o.Name, v, 1, true) then
				return true
			end
		end
		o = o.Parent
	end
	return false
end
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude
local op = OverlapParams.new()
op.FilterType = Enum.RaycastFilterType.Exclude
local total = 0
for _, nom in { "Village", "Base1", "Base2", "Base3", "Base4" } do
	local dossier = monde:FindFirstChild(nom)
	if not dossier then
		continue
	end
	local liste = {}
	for _, p in dossier:GetDescendants() do
		if not p:IsA("BasePart") or p.Transparency >= 1 or voulu(p) then
			continue
		end
		local cf, s = p.CFrame, p.Size
		-- bas de la pièce dans le monde (boîte englobante)
		local h = math.abs(cf.UpVector.Y) * s.Y / 2
			+ math.abs(cf.RightVector.Y) * s.X / 2
			+ math.abs(cf.LookVector.Y) * s.Z / 2
		local bas = cf.Position.Y - h
		if bas <= 0.7 then
			continue -- au sol
		end
		rp.FilterDescendantsInstances = { p }
		local appui = false
		local ex = math.abs(cf.RightVector.X) * s.X / 2
			+ math.abs(cf.UpVector.X) * s.Y / 2
			+ math.abs(cf.LookVector.X) * s.Z / 2
		local ez = math.abs(cf.RightVector.Z) * s.X / 2
			+ math.abs(cf.UpVector.Z) * s.Y / 2
			+ math.abs(cf.LookVector.Z) * s.Z / 2
		for _, d in
			{
				Vector2.zero,
				Vector2.new(0.8, 0.8),
				Vector2.new(-0.8, 0.8),
				Vector2.new(0.8, -0.8),
				Vector2.new(-0.8, -0.8),
			}
		do
			local o = Vector3.new(cf.Position.X + d.X * ex, bas + 0.4, cf.Position.Z + d.Y * ez)
			if workspace:Raycast(o, Vector3.new(0, -1.2, 0), rp) then
				appui = true
				break
			end
		end
		if not appui then
			op.FilterDescendantsInstances = { p }
			appui = #workspace:GetPartsInPart(p, op) > 0
		end
		if not appui then
			table.insert(
				liste,
				string.format(
					"  %s  bas y=%.1f  %s",
					p:GetFullName(),
					bas,
					tostring(
						Vector3.new(math.round(cf.Position.X), math.round(cf.Position.Y), math.round(cf.Position.Z))
					)
				)
			)
		end
	end
	total += #liste
	print(`[Flottantes] {nom} : {#liste} pièce(s) sans appui`)
	for _, l in liste do
		print(l)
	end
end
print(`[Flottantes] TOTAL : {total}`)
