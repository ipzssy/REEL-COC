-- Tableau d'équilibrage de la Piste draconique : `lune run tools/tableau_piste.luau`
local CFG = require("../src/ReplicatedStorage/Shared/Config/PisteDraconique")
local P = require("../src/ReplicatedStorage/Shared/Logic/PisteDraconique")
print("niveau | temps du niveau | cumul | vitesse + | force (portage sans ralentir)")
for _, n in { 1, 2, 3, 5, 8, 10, 15, 20, 25, 30, 40, 50 } do
	local cumul = P.secondesCumulees(n, CFG)
	print(
		string.format(
			"%3d | %6.0f s | %7.1f min | +%.1f | %d (%.0f kg)",
			n,
			P.secondes(n, CFG) or 0,
			cumul / 60,
			P.vitesse(n, 0, CFG),
			n,
			(5 + 2 * n) * 0.5
		)
	)
end
