-- Images par seconde, lieu par lieu (audit avant lancement). Studio AFFICHÉ et PC au repos, sinon les chiffres ne valent rien.
-- Client, après pilote_audit (_G.CAM, _G.MESURE). Environ 7 s par lieu. Aucun effet sur le jeu ni sur la sauvegarde.
-- Bases pleines : d'abord, côté serveur, StudioTest:Invoke("fillBase") puis ("fillOthers"), et attendre 10 s.
-- Réglage : "bases" ou "biomes".
local SERIE = "bases"

local V = Vector3.new
local LIEUX = {
	bases = {
		{ "base du joueur", V(-76, 14, -95), V(-125, 6, -95) },
		{ "village, deux bases en face", V(0, 12, 40), V(0, 10, -60) },
		{ "les quatre bases vues du ciel", V(0, 150, 150), V(0, 0, -60) },
	},
	biomes = {},
}
for i = 1, 12 do
	local zc = -200 - (i - 0.5) * 260
	table.insert(LIEUX.biomes, { "biome " .. i, V(-20, 26, zc + 124), V(5, 8, zc) })
end
local lignes = {}
for _, l in LIEUX[SERIE] do
	_G.CAM(l[2], l[3])
	task.wait(3)
	table.insert(lignes, l[1] .. " : " .. _G.MESURE(4))
end
_G.CAM()
return table.concat(lignes, "\n")
