-- À coller dans la barre de commande de Studio PENDANT un test Play (côté Serveur).
-- Fait défiler les 13 apparences du vortex de la base 1 (Rebirths 0 à 12), 4 s chacune, puis remet la valeur d'origine.
-- Attendu : couleur, nom de stade, densité de particules, éclairs, orbiteurs et couronne changent à chaque palier.
local base = workspace:WaitForChild("Monde"):WaitForChild("Base1")
local original = base:GetAttribute("Rebirths") or 0
task.spawn(function()
	for r = 0, 12 do
		base:SetAttribute("Rebirths", r)
		print(("[vortex] Rebirths = %d"):format(r))
		task.wait(4)
	end
	base:SetAttribute("Rebirths", original)
	print("[vortex] terminé, valeur d'origine rétablie :", original)
end)
